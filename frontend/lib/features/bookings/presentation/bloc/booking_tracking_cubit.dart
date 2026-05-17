import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/services/directions_service.dart';
import '../../../../core/utils/helpers/map_helper.dart';
import '../../../map/data/datasources/location_signalr_service.dart';
import '../../../map/domain/repositories/location_repository.dart';
import 'booking_tracking_state.dart';

/// Subscribes to the per-booking provider-location feed, geocodes the booking
/// address once on start, and throttles route refreshes so the Directions API
/// is hit at most every 30s or 200m of provider movement.
class BookingTrackingCubit extends Cubit<BookingTrackingState> {
  static const Duration _reRouteInterval = Duration(seconds: 30);
  static const double _reRouteMinMoveMeters = 200;

  final LocationRepository _locationRepository;
  final DirectionsService _directionsService;
  StreamSubscription<ProviderLocationUpdate>? _sub;
  String? _providerId;
  String? _bookingId;

  DateTime? _lastRouteFetchAt;
  LatLng? _lastRoutedFrom;
  bool _routeRequestInFlight = false;

  BookingTrackingCubit({
    required LocationRepository locationRepository,
    required DirectionsService directionsService,
  })  : _locationRepository = locationRepository,
        _directionsService = directionsService,
        super(const BookingTrackingState());

  Future<void> start({
    required String bookingId,
    required String providerId,
    String? destinationAddress,
  }) async {
    _bookingId = bookingId;
    _providerId = providerId;
    emit(state.copyWith(status: BookingTrackingStatus.connecting));

    final connectResult = await _locationRepository.connectToLocationHub();
    final failed = connectResult.fold((f) => f.message, (_) => null);
    if (failed != null) {
      emit(state.copyWith(
        status: BookingTrackingStatus.error,
        errorMessage: failed,
      ));
      return;
    }

    await _locationRepository.joinBookingTracking(bookingId);

    if (destinationAddress != null && destinationAddress.trim().isNotEmpty) {
      unawaited(_resolveDestination(destinationAddress));
    }

    _sub?.cancel();
    _sub = _locationRepository.providerLocationUpdates.listen((update) {
      if (update.providerId != _providerId) return;
      final loc = LatLng(update.latitude, update.longitude);
      emit(state.copyWith(
        status: BookingTrackingStatus.active,
        providerLocation: loc,
        lastUpdated: DateTime.now(),
      ));
      _maybeRefreshRoute(loc);
    });

    emit(state.copyWith(status: BookingTrackingStatus.active));
  }

  Future<void> _resolveDestination(String address) async {
    final dest = await _directionsService.geocodeAddress(address);
    if (dest == null || isClosed) return;
    emit(state.copyWith(destination: dest));
    final from = state.providerLocation;
    if (from != null) _maybeRefreshRoute(from, force: true);
  }

  void _maybeRefreshRoute(LatLng from, {bool force = false}) {
    final dest = state.destination;
    if (dest == null || _routeRequestInFlight) return;

    if (!force) {
      final now = DateTime.now();
      final ageOk = _lastRouteFetchAt == null ||
          now.difference(_lastRouteFetchAt!) >= _reRouteInterval;
      final movedFar = _lastRoutedFrom == null ||
          MapHelper.haversineKm(_lastRoutedFrom!, from) * 1000 >=
              _reRouteMinMoveMeters;
      if (!ageOk && !movedFar) return;
    }

    _routeRequestInFlight = true;
    _lastRouteFetchAt = DateTime.now();
    _lastRoutedFrom = from;

    _directionsService
        .fetchRoute(origin: from, destination: dest)
        .then((result) {
      _routeRequestInFlight = false;
      if (result == null || isClosed) return;
      emit(state.copyWith(
        routePoints: result.polyline,
        etaSeconds: result.durationSeconds,
        distanceMeters: result.distanceMeters,
      ));
    }).catchError((_) {
      _routeRequestInFlight = false;
    });
  }

  Future<void> stop() async {
    final id = _bookingId;
    _bookingId = null;
    _providerId = null;
    _lastRouteFetchAt = null;
    _lastRoutedFrom = null;
    await _sub?.cancel();
    _sub = null;
    if (id != null) {
      await _locationRepository.leaveBookingTracking(id);
    }
  }

  @override
  Future<void> close() async {
    await stop();
    return super.close();
  }
}
