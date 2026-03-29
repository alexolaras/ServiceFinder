import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/provider_entity.dart';
import '../entities/provider_filter_entity.dart';

/// Abstract contract for the provider repository.
abstract class ProviderRepository {
  Future<Either<Failure, List<ProviderEntity>>> getProviders(
    ProviderFilterEntity filter,
  );

  Future<Either<Failure, ProviderEntity>> getProviderDetail(
    String id, {
    double? latitude,
    double? longitude,
  });

  Future<Either<Failure, List<ProviderEntity>>> getNearbyProviders({
    required double latitude,
    required double longitude,
    required double radiusKm,
    String? categoryId,
  });
}
