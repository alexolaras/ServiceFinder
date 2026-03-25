import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../providers/domain/entities/review_entity.dart';

abstract class ReviewRepository {
  Future<Either<Failure, ReviewEntity>> createReview({
    required String providerId,
    required double rating,
    required String comment,
  });
}
