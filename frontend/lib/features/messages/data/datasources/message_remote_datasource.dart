import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/dio_exception_handler.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

abstract class MessageRemoteDataSource {
  Future<List<ConversationModel>> getConversations();

  Future<ConversationModel> createConversation({
    required String providerId,
  });

  Future<List<MessageModel>> getMessages({
    required String conversationId,
    int page = 1,
    int pageSize = 50,
  });

  Future<MessageModel> sendMessage({
    required String conversationId,
    required String text,
  });

  Future<void> markAsRead({required String conversationId});
}

class MessageRemoteDataSourceImpl implements MessageRemoteDataSource {
  final ApiClient _apiClient;

  MessageRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  @override
  Future<List<ConversationModel>> getConversations() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.conversations);
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) =>
              ConversationModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<ConversationModel> createConversation({
    required String providerId,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.conversations,
        data: {'provider_id': providerId},
      );
      return ConversationModel.fromJson(
          response.data as Map<String, dynamic>);
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<List<MessageModel>> getMessages({
    required String conversationId,
    int page = 1,
    int pageSize = 50,
  }) async {
    try {
      final response = await _apiClient.dio.get(
        ApiEndpoints.conversationMessages(conversationId),
        queryParameters: {
          'page': page,
          'page_size': pageSize,
        },
      );
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => MessageModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<MessageModel> sendMessage({
    required String conversationId,
    required String text,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.conversationMessages(conversationId),
        data: {'text': text},
      );
      return MessageModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<void> markAsRead({required String conversationId}) async {
    try {
      await _apiClient.dio.post(
        ApiEndpoints.markConversationAsRead(conversationId),
      );
    } catch (e, st) {
      handleDioException(e, st);
    }
  }
}
