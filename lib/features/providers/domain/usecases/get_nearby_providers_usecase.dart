import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/provider_entity.dart';
import '../repositories/provider_repository.dart';

class GetNearbyProvidersUseCase
    implements UseCase<List<ProviderEntity>, NearbyParams> {
  final ProviderRepository _repository;

  GetNearbyProvidersUseCase(this._repository);

  @override
  Future<Either<Failure, List<ProviderEntity>>> call(NearbyParams params) {
    return _repository.getNearbyProviders(
      latitude: params.latitude,
      longitude: params.longitude,
      radiusKm: params.radiusKm,
      categoryId: params.categoryId,
    );
  }
}

class NearbyParams extends Equatable {
  final double latitude;
  final double longitude;
  final double radiusKm;
  final String? categoryId;

  const NearbyParams({
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
    this.categoryId,
  });

  @override
  List<Object?> get props => [latitude, longitude, radiusKm, categoryId];
}
