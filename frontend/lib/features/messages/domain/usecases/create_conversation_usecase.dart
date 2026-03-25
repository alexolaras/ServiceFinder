import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/conversation_entity.dart';
import '../repositories/message_repository.dart';

class CreateConversationUseCase
    implements UseCase<ConversationEntity, CreateConversationParams> {
  final MessageRepository _repository;

  CreateConversationUseCase(this._repository);

  @override
  Future<Either<Failure, ConversationEntity>> call(
      CreateConversationParams params) {
    return _repository.createConversation(providerId: params.providerId);
  }
}

class CreateConversationParams extends Equatable {
  final String providerId;

  const CreateConversationParams({required this.providerId});

  @override
  List<Object?> get props => [providerId];
}
