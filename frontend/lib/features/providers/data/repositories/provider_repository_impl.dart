import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/logger.dart';
import '../datasources/provider_local_datasource.dart';
import '../datasources/provider_remote_datasource.dart';
import '../../domain/entities/provider_entity.dart';
import '../../domain/entities/provider_filter_entity.dart';
import '../../domain/repositories/provider_repository.dart';

class ProviderRepositoryImpl implements ProviderRepository {
  final ProviderRemoteDataSource _remoteDataSource;
  final ProviderLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  ProviderRepositoryImpl({
    required ProviderRemoteDataSource remoteDataSource,
    required ProviderLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, List<ProviderEntity>>> getProviders(
    ProviderFilterEntity filter,
  ) async {
    if (!await _networkInfo.isConnected) {
      // Fallback to cache when offline
      try {
        final cached = await _localDataSource.getCachedProviders();
        return Right(cached);
      } on CacheException {
        return const Left(NetworkFailure());
      }
    }
    try {
      final providers = await _remoteDataSource.getProviders(filter);
      await _localDataSource.cacheProviders(providers);
      return Right(providers);
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        statusCode: e.statusCode,
        validationErrors: e.validationErrors,
      ));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(e, st, 'ProviderRepository:getProviders');
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, ProviderEntity>> getProviderDetail(
    String id, {
    double? latitude,
    double? longitude,
  }) async {
    if (!await _networkInfo.isConnected) {
      try {
        final cached = await _localDataSource.getCachedProviderDetail(id);
        return Right(cached);
      } on CacheException {
        return const Left(NetworkFailure());
      }
    }
    try {
      final provider = await _remoteDataSource.getProviderDetail(
        id,
        latitude: latitude,
        longitude: longitude,
      );
      await _localDataSource.cacheProviderDetail(provider);
      return Right(provider);
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        statusCode: e.statusCode,
        validationErrors: e.validationErrors,
      ));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(e, st, 'ProviderRepository:getProviderDetail');
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, List<ProviderEntity>>> getNearbyProviders({
    required double latitude,
    required double longitude,
    required double radiusKm,
    String? categoryId,
  }) async {
    if (!await _networkInfo.isConnected) {
      try {
        final cached = await _localDataSource.getCachedNearbyProviders();
        return Right(cached);
      } on CacheException {
        return const Left(NetworkFailure());
      }
    }
    try {
      final providers = await _remoteDataSource.getNearbyProviders(
        latitude: latitude,
        longitude: longitude,
        radiusKm: radiusKm,
        categoryId: categoryId,
      );
      await _localDataSource.cacheNearbyProviders(providers);
      return Right(providers);
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        statusCode: e.statusCode,
        validationErrors: e.validationErrors,
      ));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(e, st, 'ProviderRepository:getNearbyProviders');
      return const Left(UnexpectedFailure());
    }
  }
}
