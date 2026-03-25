import 'package:equatable/equatable.dart';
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
  const ChatLoading();
}

class ChatLoaded extends ChatState {
  final List<MessageEntity> messages;
  final bool hasReachedEnd;

  const ChatLoaded({
    required this.messages,
    this.hasReachedEnd = false,
  });

  ChatLoaded copyWith({
    List<MessageEntity>? messages,
    bool? hasReachedEnd,
  }) {
    return ChatLoaded(
      messages: messages ?? this.messages,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
    );
  }

  @override
  List<Object?> get props => [messages, hasReachedEnd];
}

class ChatError extends ChatState {
  final String message;

  const ChatError({required this.message});

  @override
  List<Object?> get props => [message];
}
