import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/logger.dart';
import '../../domain/entities/create_provider_params.dart';
import '../../domain/entities/my_provider_entity.dart';
import '../../domain/entities/replace_availability_params.dart';
import '../../domain/entities/replace_services_params.dart';
import '../../domain/entities/update_provider_params.dart';
import '../../domain/repositories/provider_registration_repository.dart';
import '../datasources/provider_registration_remote_datasource.dart';

class ProviderRegistrationRepositoryImpl
    implements ProviderRegistrationRepository {
  final ProviderRegistrationRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  ProviderRegistrationRepositoryImpl({
    required ProviderRegistrationRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, ({MyProviderEntity provider, String accessToken, String refreshToken})>>
      createProvider(CreateProviderParams params) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final response = await _remoteDataSource.createProvider(params);
      final provider = MyProviderEntity(
        id: response.providerId,
        name: response.name,
        categoryId: response.categoryId,
        latitude: response.latitude,
        longitude: response.longitude,
        description: response.description,
        phone: response.phone,
        bio: response.bio,
        specialty: response.specialty,
      );
      return Right((
        provider: provider,
        accessToken: response.tokens.accessToken,
        refreshToken: response.tokens.refreshToken,
      ));
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        statusCode: e.statusCode,
        validationErrors: e.validationErrors,
      ));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(e, st, 'ProviderRegistrationRepository:createProvider');
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, MyProviderEntity?>> getMyProvider() async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final provider = await _remoteDataSource.getMyProvider();
      return Right(provider);
    } on ServerException catch (e) {
      // 404 means not a provider
      if (e.statusCode == 404) return const Right(null);
      return Left(ServerFailure(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(e, st, 'ProviderRegistrationRepository:getMyProvider');
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, MyProviderEntity>> updateMyProvider(
      UpdateProviderParams params) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final provider = await _remoteDataSource.updateMyProvider(params);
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
      AppLogger.error(
          e, st, 'ProviderRegistrationRepository:updateMyProvider');
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, MyProviderEntity>> replaceMyServices(
      ReplaceServicesParams params) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final provider = await _remoteDataSource.replaceMyServices(params);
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
      AppLogger.error(
          e, st, 'ProviderRegistrationRepository:replaceMyServices');
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, MyProviderEntity>> replaceMyAvailability(
      ReplaceAvailabilityParams params) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final provider = await _remoteDataSource.replaceMyAvailability(params);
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
      AppLogger.error(
          e, st, 'ProviderRegistrationRepository:replaceMyAvailability');
      return const Left(UnexpectedFailure());
    }
  }
}
