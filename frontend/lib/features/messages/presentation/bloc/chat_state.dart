import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';

sealed class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {
  const ChatInitial();
}

class ChatLoading extends ChatState {
  final ConversationEntity? conversation;

  const ChatLoading({this.conversation});

  @override
  List<Object?> get props => [conversation];
}

class ChatLoaded extends ChatState {
  final List<MessageEntity> messages;
  final bool hasReachedEnd;
  final ConversationEntity? conversation;

  const ChatLoaded({
    required this.messages,
    this.hasReachedEnd = false,
    this.conversation,
  });

  ChatLoaded copyWith({
    List<MessageEntity>? messages,
    bool? hasReachedEnd,
    ConversationEntity? conversation,
  }) {
    return ChatLoaded(
      messages: messages ?? this.messages,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
      conversation: conversation ?? this.conversation,
    );
  }

  @override
  List<Object?> get props => [messages, hasReachedEnd, conversation];
}

class ChatError extends ChatState {
  final Failure failure;

  const ChatError({required this.failure});

  @override
  List<Object?> get props => [failure];
}
