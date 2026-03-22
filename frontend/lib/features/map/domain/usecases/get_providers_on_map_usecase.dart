import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../providers/domain/entities/provider_entity.dart';
import '../../../providers/domain/repositories/provider_repository.dart';

/// Fetches providers visible on the map given a centre and radius.
class GetProvidersOnMapUseCase
    implements UseCase<List<ProviderEntity>, MapAreaParams> {
  final ProviderRepository _providerRepository;

  GetProvidersOnMapUseCase({required ProviderRepository providerRepository})
      : _providerRepository = providerRepository;

  @override
  Future<Either<Failure, List<ProviderEntity>>> call(MapAreaParams params) {
    return _providerRepository.getNearbyProviders(
      latitude: params.latitude,
      longitude: params.longitude,
      radiusKm: params.radiusKm,
      categoryId: params.categoryId,
    );
  }
}

class MapAreaParams extends Equatable {
  final double latitude;
  final double longitude;
  final double radiusKm;
  final String? categoryId;

  const MapAreaParams({
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
    this.categoryId,
  });

  @override
  List<Object?> get props => [latitude, longitude, radiusKm, categoryId];
}
