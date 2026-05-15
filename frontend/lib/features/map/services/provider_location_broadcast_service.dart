import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../../../core/usecases/usecase.dart';
import '../../../core/utils/logger.dart';
import '../../bookings/data/datasources/booking_signalr_service.dart';
import '../../bookings/domain/entities/booking_entity.dart';
import '../../bookings/domain/usecases/get_provider_bookings_usecase.dart';
import '../data/datasources/location_signalr_service.dart';
import '../domain/usecases/send_provider_location_usecase.dart';

/// Background service that streams the authenticated provider's GPS position
/// to the LocationHub (and persists periodically via REST) for as long as they
/// hold at least one in-progress booking. Started on shell mount, stopped on
/// shell teardown or logout. No-op for non-provider users (their
/// GetProviderBookings call returns no in-progress bookings).
class ProviderLocationBroadcastService {
  final GetProviderBookingsUseCase _getProviderBookings;
  final LocationSignalRService _locationHub;
  final BookingSignalRService _bookingHub;
  final SendProviderLocationUseCase _sendLocation;

  static const _persistInterval = Duration(seconds: 30);
  static const _broadcastMinInterval = Duration(seconds: 5);
  static const _distanceFilterMeters = 15;

  StreamSubscription<Position>? _positionSub;
  StreamSubscription? _bookingSub;
  DateTime? _lastPersistedAt;
  DateTime? _lastBroadcastAt;
  bool _running = false;
  bool _isProvider = true;

  ProviderLocationBroadcastService({
    required GetProviderBookingsUseCase getProviderBookingsUseCase,
    required LocationSignalRService locationSignalRService,
    required BookingSignalRService bookingSignalRService,
    required SendProviderLocationUseCase sendProviderLocationUseCase,
  })  : _getProviderBookings = getProviderBookingsUseCase,
        _locationHub = locationSignalRService,
        _bookingHub = bookingSignalRService,
        _sendLocation = sendProviderLocationUseCase;

  Future<void> start() async {
    if (_running) return;
    _running = true;
    _isProvider = true;

    await _locationHub.connect();
    await _bookingHub.connect();

    _bookingSub?.cancel();
    _bookingSub = _bookingHub.onBookingChanged.listen((_) => _evaluate());

    await _evaluate();
  }

  Future<void> stop() async {
    _running = false;
    await _bookingSub?.cancel();
    _bookingSub = null;
    await _stopPositionStream();
  }

  Future<void> _evaluate() async {
    if (!_running) return;
    if (!_isProvider) return;

    final result = await _getProviderBookings(const NoParams());
    final hasActive = result.fold(
      (_) {
        // First failure (e.g. 404 because user isn't a provider) latches the
        // service off until the next start() call.
        _isProvider = false;
        return false;
      },
      (bookings) =>
          bookings.any((b) => b.status == BookingStatus.inProgress),
    );

    if (hasActive) {
      await _startPositionStream();
    } else {
      await _stopPositionStream();
    }
  }

  Future<void> _startPositionStream() async {
    if (_positionSub != null) return;

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        AppLogger.warning(
          'ProviderLocationBroadcastService: location services disabled',
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        AppLogger.warning(
          'ProviderLocationBroadcastService: location permission unavailable',
        );
        return;
      }

      _positionSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: _distanceFilterMeters,
        ),
      ).listen(
        _onPosition,
        onError: (e, st) => AppLogger.error(
          e,
          st,
          'ProviderLocationBroadcastService:positionStream',
        ),
      );
    } catch (e, st) {
      AppLogger.error(
        e,
        st,
        'ProviderLocationBroadcastService:_startPositionStream',
      );
    }
  }

  Future<void> _stopPositionStream() async {
    await _positionSub?.cancel();
    _positionSub = null;
    _lastPersistedAt = null;
    _lastBroadcastAt = null;
  }

  Future<void> _onPosition(Position p) async {
    final now = DateTime.now();

    if (_lastBroadcastAt == null ||
        now.difference(_lastBroadcastAt!) >= _broadcastMinInterval) {
      _lastBroadcastAt = now;
      await _locationHub.broadcastLocationUpdate(
        latitude: p.latitude,
        longitude: p.longitude,
      );
    }

    if (_lastPersistedAt == null ||
        now.difference(_lastPersistedAt!) >= _persistInterval) {
      _lastPersistedAt = now;
      await _sendLocation(ProviderLocationParams(
        latitude: p.latitude,
        longitude: p.longitude,
      ));
    }
  }
}
