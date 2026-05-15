import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/logger.dart';
import '../../../providers/data/datasources/provider_remote_datasource.dart';
import '../datasources/location_datasource.dart';
import '../datasources/location_signalr_service.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationDataSource _locationDataSource;
  final ProviderRemoteDataSource _providerRemoteDataSource;
  final LocationSignalRService _locationSignalRService;

  LocationRepositoryImpl({
    required LocationDataSource locationDataSource,
    required ProviderRemoteDataSource providerRemoteDataSource,
    required LocationSignalRService locationSignalRService,
  })  : _locationDataSource = locationDataSource,
        _providerRemoteDataSource = providerRemoteDataSource,
        _locationSignalRService = locationSignalRService;

  @override
  Future<Either<Failure, LocationEntity>> getCurrentLocation() async {
    try {
      final location = await _locationDataSource.getCurrentLocation();
      return Right(location);
    } on LocationException catch (e) {
      return Left(LocationFailure(message: e.message));
    } catch (e, st) {
      AppLogger.error(e, st, 'LocationRepository:getCurrentLocation');
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, void>> sendProviderLocation({
    required double latitude,
    required double longitude,
  }) async {
    try {
      await _providerRemoteDataSource.updateProviderLocation(
        latitude: latitude,
        longitude: longitude,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(e, st, 'LocationRepository:sendProviderLocation');
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Stream<ProviderLocationUpdate> get providerLocationUpdates =>
      _locationSignalRService.onProviderLocationUpdated;

  @override
  Future<Either<Failure, void>> connectToLocationHub() async {
    try {
      await _locationSignalRService.connect();
      return const Right(null);
    } catch (e, st) {
      AppLogger.error(e, st, 'LocationRepository:connectToLocationHub');
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<void> disconnectFromLocationHub() async {
    await _locationSignalRService.disconnect();
  }

  @override
  Future<void> joinBookingTracking(String bookingId) =>
      _locationSignalRService.joinBookingTracking(bookingId);

  @override
  Future<void> leaveBookingTracking(String bookingId) =>
      _locationSignalRService.leaveBookingTracking(bookingId);

  @override
  Future<void> joinTileTracking(String geohash) =>
      _locationSignalRService.joinTileTracking(geohash);

  @override
  Future<void> leaveTileTracking(String geohash) =>
      _locationSignalRService.leaveTileTracking(geohash);
}
