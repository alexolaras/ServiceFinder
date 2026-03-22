import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/location_entity.dart';
import '../repositories/location_repository.dart';

class GetCurrentLocationUseCase
    implements UseCase<LocationEntity, NoParams> {
  final LocationRepository _repository;

  GetCurrentLocationUseCase(this._repository);

  @override
  Future<Either<Failure, LocationEntity>> call(NoParams params) {
    return _repository.getCurrentLocation();
  }
}
