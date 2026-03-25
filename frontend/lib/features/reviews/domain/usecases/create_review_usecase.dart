import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../providers/domain/entities/review_entity.dart';
import '../repositories/review_repository.dart';

class CreateReviewUseCase
    implements UseCase<ReviewEntity, CreateReviewParams> {
  final ReviewRepository _repository;

  CreateReviewUseCase(this._repository);

  @override
  Future<Either<Failure, ReviewEntity>> call(CreateReviewParams params) {
    return _repository.createReview(
      providerId: params.providerId,
      rating: params.rating,
      comment: params.comment,
    );
  }
}

class CreateReviewParams extends Equatable {
  final String providerId;
  final double rating;
  final String comment;

  const CreateReviewParams({
    required this.providerId,
    required this.rating,
    required this.comment,
  });

  @override
  List<Object?> get props => [providerId, rating, comment];
}
