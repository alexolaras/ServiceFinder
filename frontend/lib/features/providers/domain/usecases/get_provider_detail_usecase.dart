import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/provider_entity.dart';
import '../repositories/provider_repository.dart';

class GetProviderDetailUseCase
    implements UseCase<ProviderEntity, ProviderDetailParams> {
  final ProviderRepository _repository;

  GetProviderDetailUseCase(this._repository);

  @override
  Future<Either<Failure, ProviderEntity>> call(ProviderDetailParams params) {
    return _repository.getProviderDetail(
      params.id,
      latitude: params.latitude,
      longitude: params.longitude,
    );
  }
}

class ProviderDetailParams extends Equatable {
  final String id;
  final double? latitude;
  final double? longitude;

  const ProviderDetailParams({
    required this.id,
    this.latitude,
    this.longitude,
  });

  @override
  List<Object?> get props => [id, latitude, longitude];
}
