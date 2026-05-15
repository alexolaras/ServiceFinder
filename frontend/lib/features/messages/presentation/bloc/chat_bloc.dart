import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/chat_signalr_service.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/usecases/get_conversation_by_id_usecase.dart';
import '../../domain/usecases/get_messages_usecase.dart';
import '../../domain/usecases/mark_as_read_usecase.dart';
import '../../domain/usecases/send_message_usecase.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final GetMessagesUseCase _getMessagesUseCase;
  final SendMessageUseCase _sendMessageUseCase;
  final MarkAsReadUseCase _markAsReadUseCase;
  final GetConversationByIdUseCase _getConversationByIdUseCase;
  final ChatSignalRService _signalRService;

  StreamSubscription? _messageSubscription;
  ConversationEntity? _conversation;
  int _currentPage = 1;
  static const int _pageSize = 50;

  ChatBloc({
    required GetMessagesUseCase getMessagesUseCase,
    required SendMessageUseCase sendMessageUseCase,
    required MarkAsReadUseCase markAsReadUseCase,
    required GetConversationByIdUseCase getConversationByIdUseCase,
    required ChatSignalRService signalRService,
  })  : _getMessagesUseCase = getMessagesUseCase,
        _sendMessageUseCase = sendMessageUseCase,
        _markAsReadUseCase = markAsReadUseCase,
        _getConversationByIdUseCase = getConversationByIdUseCase,
        _signalRService = signalRService,
        super(const ChatInitial()) {
    on<ChatStarted>(_onStarted);
    on<ChatMessageSendRequested>(_onSendMessage);
    on<ChatMessageReceived>(_onMessageReceived);
    on<ChatLoadMoreRequested>(_onLoadMore);
    on<ChatConversationResolved>(_onConversationResolved);
    on<ChatLeft>(_onLeft);
  }

  Future<void> _onStarted(
    ChatStarted event,
    Emitter<ChatState> emit,
  ) async {
    _conversation = event.initialConversation;
    emit(ChatLoading(conversation: _conversation));
    _currentPage = 1;

    if (_conversation == null) {
      unawaited(_resolveConversation(event.conversationId));
    }

    await _signalRService.connect();
    await _signalRService.joinConversation(event.conversationId);

    _messageSubscription?.cancel();
    _messageSubscription = _signalRService.onMessageReceived.listen((message) {
      if (message.conversationId == event.conversationId) {
        add(ChatMessageReceived(message: message));
      }
    });

    final result = await _getMessagesUseCase(
      GetMessagesParams(
        conversationId: event.conversationId,
        page: _currentPage,
        pageSize: _pageSize,
      ),
    );

    result.fold(
      (failure) => emit(ChatError(message: failure.message)),
      (messages) => emit(ChatLoaded(
        messages: messages,
        hasReachedEnd: messages.length < _pageSize,
        conversation: _conversation,
      )),
    );

    _markAsReadUseCase(MarkAsReadParams(conversationId: event.conversationId));
  }

  Future<void> _resolveConversation(String conversationId) async {
    final result = await _getConversationByIdUseCase(conversationId);
    result.fold(
      (_) {},
      (conv) => add(ChatConversationResolved(conversation: conv)),
    );
  }

  void _onConversationResolved(
    ChatConversationResolved event,
    Emitter<ChatState> emit,
  ) {
    _conversation = event.conversation;
    final current = state;
    if (current is ChatLoaded) {
      emit(current.copyWith(conversation: event.conversation));
    } else if (current is ChatLoading) {
      emit(ChatLoading(conversation: event.conversation));
    }
  }

  Future<void> _onSendMessage(
    ChatMessageSendRequested event,
    Emitter<ChatState> emit,
  ) async {
    final result = await _sendMessageUseCase(
      SendMessageParams(
        conversationId: event.conversationId,
        text: event.text,
      ),
    );

    result.fold(
      (failure) {
        // Keep existing messages visible, don't emit error state
        // that would wipe the chat. Just log for now.
      },
      (message) {
        if (state is ChatLoaded) {
          final current = state as ChatLoaded;
          // Replace any existing message with the same ID (e.g. from a
          // SignalR echo that arrived before the API response) so the
          // authoritative is_from_user value from the API wins.
          final existingIndex =
              current.messages.indexWhere((m) => m.id == message.id);
          if (existingIndex >= 0) {
            final updated = List<MessageEntity>.from(current.messages);
            updated[existingIndex] = message;
            emit(current.copyWith(messages: updated));
          } else {
            emit(current.copyWith(
              messages: [...current.messages, message],
            ));
          }
        }
      },
    );
  }

  void _onMessageReceived(
    ChatMessageReceived event,
    Emitter<ChatState> emit,
  ) {
    if (state is ChatLoaded) {
      final current = state as ChatLoaded;
      // Avoid duplicates (message might already be added via send response)
      final exists = current.messages.any((m) => m.id == event.message.id);
      if (!exists) {
        emit(current.copyWith(
          messages: [...current.messages, event.message],
        ));
      }
    }
  }

  Future<void> _onLoadMore(
    ChatLoadMoreRequested event,
    Emitter<ChatState> emit,
  ) async {
    if (state is! ChatLoaded) return;
    final current = state as ChatLoaded;
    if (current.hasReachedEnd) return;

    _currentPage++;
    final result = await _getMessagesUseCase(
      GetMessagesParams(
        conversationId: event.conversationId,
        page: _currentPage,
        pageSize: _pageSize,
      ),
    );

    result.fold(
      (failure) => _currentPage--, // Revert page on failure
      (olderMessages) {
        emit(current.copyWith(
          messages: [...olderMessages, ...current.messages],
          hasReachedEnd: olderMessages.length < _pageSize,
        ));
      },
    );
  }

  Future<void> _onLeft(
    ChatLeft event,
    Emitter<ChatState> emit,
  ) async {
    _messageSubscription?.cancel();
    await _signalRService.leaveConversation(event.conversationId);
  }

  @override
  Future<void> close() {
    _messageSubscription?.cancel();
    return super.close();
  }
}
