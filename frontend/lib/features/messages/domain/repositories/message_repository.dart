import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/conversation_entity.dart';
import '../entities/message_entity.dart';

abstract class MessageRepository {
  Future<Either<Failure, List<ConversationEntity>>> getConversations();

  Future<Either<Failure, ConversationEntity>> getConversationById(String id);

  Future<Either<Failure, ConversationEntity>> createConversation({
    required String providerId,
  });

  Future<Either<Failure, List<MessageEntity>>> getMessages({
    required String conversationId,
    int page = 1,
    int pageSize = 50,
  });

  Future<Either<Failure, MessageEntity>> sendMessage({
    required String conversationId,
    required String text,
  });

  Future<Either<Failure, void>> markAsRead({required String conversationId});
}
