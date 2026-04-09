import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/my_provider_entity.dart';
import '../entities/update_provider_params.dart';
import '../repositories/provider_registration_repository.dart';

class UpdateMyProviderUseCase
    implements UseCase<MyProviderEntity, UpdateProviderParams> {
  final ProviderRegistrationRepository _repository;

  UpdateMyProviderUseCase(this._repository);

  @override
  Future<Either<Failure, MyProviderEntity>> call(UpdateProviderParams params) {
    return _repository.updateMyProvider(params);
  }
}
