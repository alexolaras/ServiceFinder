import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/location_entity.dart';
import '../../data/datasources/location_signalr_service.dart';

/// Abstract contract for location operations.
abstract class LocationRepository {
  Future<Either<Failure, LocationEntity>> getCurrentLocation();

  /// Sends the provider's current location to the backend via REST.
  Future<Either<Failure, void>> sendProviderLocation({
    required double latitude,
    required double longitude,
  });

  /// Connects to the LocationHub and returns a stream of real-time
  /// provider location updates.
  Stream<ProviderLocationUpdate> get providerLocationUpdates;

  /// Connects to the LocationHub for real-time location updates.
  Future<Either<Failure, void>> connectToLocationHub();

  /// Disconnects from the LocationHub.
  Future<void> disconnectFromLocationHub();

  /// Joins a booking-specific group (fine, per-fix stream).
  Future<void> joinBookingTracking(String bookingId);
  Future<void> leaveBookingTracking(String bookingId);

  /// Joins a geohash tile group (coarse public map stream).
  Future<void> joinTileTracking(String geohash);
  Future<void> leaveTileTracking(String geohash);
}
