import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/provider_entity.dart';
import '../entities/provider_filter_entity.dart';
import '../repositories/provider_repository.dart';

class GetProvidersUseCase
    implements UseCase<List<ProviderEntity>, ProviderFilterEntity> {
  final ProviderRepository _repository;

  GetProvidersUseCase(this._repository);

  @override
  Future<Either<Failure, List<ProviderEntity>>> call(
    ProviderFilterEntity params,
  ) {
    return _repository.getProviders(params);
  }
}
