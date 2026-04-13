import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/my_provider_entity.dart';
import '../entities/replace_services_params.dart';
import '../repositories/provider_registration_repository.dart';

class ReplaceMyServicesUseCase
    implements UseCase<MyProviderEntity, ReplaceServicesParams> {
  final ProviderRegistrationRepository _repository;

  ReplaceMyServicesUseCase(this._repository);

  @override
  Future<Either<Failure, MyProviderEntity>> call(ReplaceServicesParams params) {
    return _repository.replaceMyServices(params);
  }
}
