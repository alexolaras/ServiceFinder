import 'package:equatable/equatable.dart';
import '../../domain/entities/message_entity.dart';

sealed class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class ChatStarted extends ChatEvent {
  final String conversationId;

  const ChatStarted({required this.conversationId});

  @override
  List<Object?> get props => [conversationId];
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
