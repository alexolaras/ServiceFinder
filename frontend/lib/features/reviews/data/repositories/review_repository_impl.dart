import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/logger.dart';
import '../../../providers/domain/entities/review_entity.dart';
import '../../domain/repositories/review_repository.dart';
import '../datasources/review_remote_datasource.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  final ReviewRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  ReviewRepositoryImpl({
    required ReviewRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, ReviewEntity>> createReview({
    required String providerId,
    required double rating,
    required String comment,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final review = await _remoteDataSource.createReview(
        providerId: providerId,
        rating: rating,
        comment: comment,
      );
      return Right(review);
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        statusCode: e.statusCode,
        validationErrors: e.validationErrors,
      ));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(e, st, 'ReviewRepository:createReview');
      return const Left(UnexpectedFailure());
    }
  }
}
