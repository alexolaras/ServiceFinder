import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/provider_entity.dart';
import '../repositories/provider_repository.dart';

class GetProviderDetailUseCase implements UseCase<ProviderEntity, String> {
  final ProviderRepository _repository;

  GetProviderDetailUseCase(this._repository);

  @override
  Future<Either<Failure, ProviderEntity>> call(String params) {
    return _repository.getProviderDetail(params);
  }
}
