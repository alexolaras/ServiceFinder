import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/my_provider_entity.dart';
import '../repositories/provider_registration_repository.dart';

class GetMyProviderUseCase implements UseCase<MyProviderEntity?, NoParams> {
  final ProviderRegistrationRepository _repository;

  GetMyProviderUseCase(this._repository);

  @override
  Future<Either<Failure, MyProviderEntity?>> call(NoParams params) {
    return _repository.getMyProvider();
  }
}
