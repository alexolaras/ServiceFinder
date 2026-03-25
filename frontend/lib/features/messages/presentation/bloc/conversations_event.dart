import 'package:equatable/equatable.dart';

sealed class ConversationsEvent extends Equatable {
  const ConversationsEvent();

  @override
  List<Object?> get props => [];
}

class ConversationsFetchRequested extends ConversationsEvent {
  const ConversationsFetchRequested();
}

class ConversationCreateRequested extends ConversationsEvent {
  final String providerId;

  const ConversationCreateRequested({required this.providerId});

  @override
  List<Object?> get props => [providerId];
}
