import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/location_entity.dart';

/// Abstract contract for location operations.
abstract class LocationRepository {
  Future<Either<Failure, LocationEntity>> getCurrentLocation();
}
