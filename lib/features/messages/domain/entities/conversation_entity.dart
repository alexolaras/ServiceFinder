import 'message_entity.dart';

class ConversationEntity {
  final String id;
  final String providerId;
  final String providerName;
  final String providerSpecialty;
  final String providerAvatarUrl;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final bool isOnline;
  final List<MessageEntity> messages;

  ConversationEntity({
    required this.id,
    required this.providerId,
    required this.providerName,
    this.providerSpecialty = '',
    required this.providerAvatarUrl,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
    this.isOnline = false,
    this.messages = const [],
  });
}
