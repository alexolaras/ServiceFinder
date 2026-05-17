import 'dart:async';
import 'package:signalr_netcore/signalr_client.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../core/utils/logger.dart';
import '../../domain/entities/message_entity.dart';

class ChatSignalRService {
  final SecureStorage _secureStorage;
  HubConnection? _hubConnection;

  final _messageController = StreamController<MessageEntity>.broadcast();
  Stream<MessageEntity> get onMessageReceived => _messageController.stream;

  bool get isConnected =>
      _hubConnection?.state == HubConnectionState.Connected;

  ChatSignalRService({required SecureStorage secureStorage})
      : _secureStorage = secureStorage;

  Future<void> connect() async {
    if (isConnected) return;

    final token = await _secureStorage.getAccessToken();
    if (token == null) return;

    final hubUrl = '${AppConfig.baseUrl}/hubs/chat';

    _hubConnection = HubConnectionBuilder()
        .withUrl(
          hubUrl,
          options: HttpConnectionOptions(
            accessTokenFactory: () async {
              final t = await _secureStorage.getAccessToken();
              return t ?? '';
            },
          ),
        )
        .withAutomaticReconnect()
        .build();

    _hubConnection!.on('ReceiveMessage', _onReceiveMessage);

    _hubConnection!.onclose(({error}) {
      AppLogger.warning('SignalR connection closed: $error');
    });

    _hubConnection!.onreconnected(({connectionId}) {
      AppLogger.warning('SignalR reconnected: $connectionId');
    });

    try {
      await _hubConnection!.start();
    } catch (e, st) {
      AppLogger.error(e, st, 'ChatSignalRService:connect');
    }
  }

  void _onReceiveMessage(List<Object?>? arguments) {
    if (arguments == null || arguments.isEmpty) return;

    try {
      final data = arguments[0] as Map<String, dynamic>;
      final message = MessageEntity(
        id: data['id']?.toString() ?? '',
        conversationId: data['conversation_id']?.toString() ?? '',
        senderId: data['sender_id']?.toString() ?? '',
        text: data['text']?.toString() ?? '',
        timestamp: DateTime.tryParse(data['timestamp']?.toString() ?? '') ??
            DateTime.now(),
        isFromUser: data['is_from_user'] == true,
      );
      _messageController.add(message);
    } catch (e, st) {
      AppLogger.error(e, st, 'ChatSignalRService:_onReceiveMessage');
    }
  }

  Future<void> joinConversation(String conversationId) async {
    if (!isConnected) return;
    try {
      await _hubConnection!.invoke('JoinConversation',
          args: [conversationId]);
    } catch (e, st) {
      AppLogger.error(e, st, 'ChatSignalRService:joinConversation');
    }
  }

  Future<void> leaveConversation(String conversationId) async {
    if (!isConnected) return;
    try {
      await _hubConnection!.invoke('LeaveConversation',
          args: [conversationId]);
    } catch (e, st) {
      AppLogger.error(e, st, 'ChatSignalRService:leaveConversation');
    }
  }

  Future<void> disconnect() async {
    try {
      await _hubConnection?.stop();
    } catch (e, st) {
      AppLogger.error(e, st, 'ChatSignalRService:disconnect');
    }
    _hubConnection = null;
  }

  void dispose() {
    disconnect();
    _messageController.close();
  }
}
