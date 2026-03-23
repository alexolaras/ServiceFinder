import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/logger.dart';
import '../datasources/profile_remote_datasource.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  ProfileRepositoryImpl({
    required ProfileRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, ProfileEntity>> getProfile() async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final profile = await _remoteDataSource.getProfile();
      return Right(profile);
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        statusCode: e.statusCode,
        validationErrors: e.validationErrors,
      ));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(e, st, 'ProfileRepository:getProfile');
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, ProfileEntity>> updateProfile({
    String? name,
    String? phone,
    String? address,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final profile = await _remoteDataSource.updateProfile(
        name: name,
        phone: phone,
        address: address,
      );
      return Right(profile);
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        statusCode: e.statusCode,
        validationErrors: e.validationErrors,
      ));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(e, st, 'ProfileRepository:updateProfile');
      return const Left(UnexpectedFailure());
    }
  }
}
