import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../../providers/domain/entities/review_entity.dart';
import '../../domain/usecases/create_review_usecase.dart';

// ── State ──

abstract class CreateReviewState extends Equatable {
  const CreateReviewState();

  @override
  List<Object?> get props => [];
}

class CreateReviewInitial extends CreateReviewState {}

class CreateReviewLoading extends CreateReviewState {}

class CreateReviewSuccess extends CreateReviewState {
  final ReviewEntity review;

  const CreateReviewSuccess({required this.review});

  @override
  List<Object?> get props => [review];
}

class CreateReviewError extends CreateReviewState {
  final Failure failure;

  const CreateReviewError({required this.failure});

  @override
  List<Object?> get props => [failure];
}

// ── Cubit ──

class CreateReviewCubit extends Cubit<CreateReviewState> {
  final CreateReviewUseCase _createReviewUseCase;

  CreateReviewCubit({required CreateReviewUseCase createReviewUseCase})
      : _createReviewUseCase = createReviewUseCase,
        super(CreateReviewInitial());

  Future<void> submit({
    required String providerId,
    required double rating,
    required String comment,
  }) async {
    emit(CreateReviewLoading());
    final result = await _createReviewUseCase(CreateReviewParams(
      providerId: providerId,
      rating: rating,
      comment: comment,
    ));
    result.fold(
      (failure) => emit(CreateReviewError(failure: failure)),
      (review) => emit(CreateReviewSuccess(review: review)),
    );
  }
}
