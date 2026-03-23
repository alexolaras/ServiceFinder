import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/logger.dart';
import '../datasources/location_datasource.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationDataSource _locationDataSource;

  LocationRepositoryImpl({required LocationDataSource locationDataSource})
      : _locationDataSource = locationDataSource;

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
}
