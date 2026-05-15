import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../map/data/datasources/location_signalr_service.dart';
import '../../../map/domain/repositories/location_repository.dart';
import 'booking_tracking_state.dart';

/// Subscribes to the public provider-location feed and filters down to a
/// single providerId so the BookingDetailsPage only animates for the relevant
/// booking. The feed itself is global (Clients.All); scoping happens here.
class BookingTrackingCubit extends Cubit<BookingTrackingState> {
  final LocationRepository _locationRepository;
  StreamSubscription<ProviderLocationUpdate>? _sub;
  String? _providerId;

  BookingTrackingCubit({required LocationRepository locationRepository})
      : _locationRepository = locationRepository,
        super(const BookingTrackingState());

  String? _bookingId;

  Future<void> start({
    required String bookingId,
    required String providerId,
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

    _sub?.cancel();
    _sub = _locationRepository.providerLocationUpdates.listen((update) {
      if (update.providerId != _providerId) return;
      emit(state.copyWith(
        status: BookingTrackingStatus.active,
        providerLocation: LatLng(update.latitude, update.longitude),
        lastUpdated: DateTime.now(),
      ));
    });

    emit(state.copyWith(status: BookingTrackingStatus.active));
  }

  Future<void> stop() async {
    final id = _bookingId;
    _bookingId = null;
    _providerId = null;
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
