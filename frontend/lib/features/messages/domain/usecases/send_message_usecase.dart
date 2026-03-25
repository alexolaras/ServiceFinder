import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/message_entity.dart';
import '../repositories/message_repository.dart';

class SendMessageUseCase implements UseCase<MessageEntity, SendMessageParams> {
  final MessageRepository _repository;

  SendMessageUseCase(this._repository);

  @override
  Future<Either<Failure, MessageEntity>> call(SendMessageParams params) {
    return _repository.sendMessage(
      conversationId: params.conversationId,
      text: params.text,
    );
  }
}

class SendMessageParams extends Equatable {
  final String conversationId;
  final String text;

  const SendMessageParams({
    required this.conversationId,
    required this.text,
  });

  @override
  List<Object?> get props => [conversationId, text];
}
