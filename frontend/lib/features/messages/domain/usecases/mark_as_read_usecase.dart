import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/message_repository.dart';

class MarkAsReadUseCase implements UseCase<void, MarkAsReadParams> {
  final MessageRepository _repository;

  MarkAsReadUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call(MarkAsReadParams params) {
    return _repository.markAsRead(conversationId: params.conversationId);
  }
}

class MarkAsReadParams extends Equatable {
  final String conversationId;

  const MarkAsReadParams({required this.conversationId});

  @override
  List<Object?> get props => [conversationId];
}
