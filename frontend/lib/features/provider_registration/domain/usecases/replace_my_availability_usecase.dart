import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/my_provider_entity.dart';
import '../entities/replace_availability_params.dart';
import '../repositories/provider_registration_repository.dart';

class ReplaceMyAvailabilityUseCase
    implements UseCase<MyProviderEntity, ReplaceAvailabilityParams> {
  final ProviderRegistrationRepository _repository;

  ReplaceMyAvailabilityUseCase(this._repository);

  @override
  Future<Either<Failure, MyProviderEntity>> call(
      ReplaceAvailabilityParams params) {
    return _repository.replaceMyAvailability(params);
  }
}
