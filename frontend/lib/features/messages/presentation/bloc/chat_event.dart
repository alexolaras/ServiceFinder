import 'package:equatable/equatable.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';

sealed class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class ChatStarted extends ChatEvent {
  final String conversationId;
  final ConversationEntity? initialConversation;

  const ChatStarted({
    required this.conversationId,
    this.initialConversation,
  });

  @override
  List<Object?> get props => [conversationId, initialConversation];
}

class ChatMessageSendRequested extends ChatEvent {
  final String conversationId;
  final String text;

  const ChatMessageSendRequested({
    required this.conversationId,
    required this.text,
  });

  @override
  List<Object?> get props => [conversationId, text];
}

class ChatMessageReceived extends ChatEvent {
  final MessageEntity message;

  const ChatMessageReceived({required this.message});

  @override
  List<Object?> get props => [message];
}

class ChatLoadMoreRequested extends ChatEvent {
  final String conversationId;

  const ChatLoadMoreRequested({required this.conversationId});

  @override
  List<Object?> get props => [conversationId];
}

class ChatLeft extends ChatEvent {
  final String conversationId;

  const ChatLeft({required this.conversationId});

  @override
  List<Object?> get props => [conversationId];
}

class ChatConversationResolved extends ChatEvent {
  final ConversationEntity conversation;

  const ChatConversationResolved({required this.conversation});

  @override
  List<Object?> get props => [conversation];
}
