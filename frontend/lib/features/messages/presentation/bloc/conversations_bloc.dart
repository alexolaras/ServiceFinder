import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/create_conversation_usecase.dart';
import '../../domain/usecases/get_conversations_usecase.dart';
import 'conversations_event.dart';
import 'conversations_state.dart';

class ConversationsBloc extends Bloc<ConversationsEvent, ConversationsState> {
  final GetConversationsUseCase _getConversationsUseCase;
  final CreateConversationUseCase _createConversationUseCase;

  ConversationsBloc({
    required GetConversationsUseCase getConversationsUseCase,
    required CreateConversationUseCase createConversationUseCase,
  })  : _getConversationsUseCase = getConversationsUseCase,
        _createConversationUseCase = createConversationUseCase,
        super(const ConversationsInitial()) {
    on<ConversationsFetchRequested>(_onFetch);
    on<ConversationCreateRequested>(_onCreate);
  }

  Future<void> _onFetch(
    ConversationsFetchRequested event,
    Emitter<ConversationsState> emit,
  ) async {
    emit(const ConversationsLoading());
    final result = await _getConversationsUseCase(const NoParams());
    result.fold(
      (failure) => emit(ConversationsError(message: failure.message)),
      (conversations) =>
          emit(ConversationsLoaded(conversations: conversations)),
    );
  }

  Future<void> _onCreate(
    ConversationCreateRequested event,
    Emitter<ConversationsState> emit,
  ) async {
    emit(const ConversationsLoading());
    final result = await _createConversationUseCase(
      CreateConversationParams(providerId: event.providerId),
    );
    result.fold(
      (failure) => emit(ConversationsError(message: failure.message)),
      (conversation) =>
          emit(ConversationCreated(conversation: conversation)),
    );
  }
}
