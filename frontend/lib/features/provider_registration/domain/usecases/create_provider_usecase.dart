import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/create_provider_params.dart';
import '../entities/my_provider_entity.dart';
import '../repositories/provider_registration_repository.dart';

class CreateProviderUseCase
    implements
        UseCase<
            ({MyProviderEntity provider, String accessToken, String refreshToken}),
            CreateProviderParams> {
  final ProviderRegistrationRepository _repository;

  CreateProviderUseCase(this._repository);

  @override
  Future<Either<Failure, ({MyProviderEntity provider, String accessToken, String refreshToken})>>
      call(CreateProviderParams params) {
    return _repository.createProvider(params);
  }
}
