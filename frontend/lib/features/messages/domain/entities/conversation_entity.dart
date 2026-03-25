import 'package:equatable/equatable.dart';

class ConversationEntity extends Equatable {
  final String id;
  final String providerId;
  final String providerName;
  final String providerSpecialty;
  final String providerAvatarUrl;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final bool isOnline;

  const ConversationEntity({
    required this.id,
    required this.providerId,
    required this.providerName,
    this.providerSpecialty = '',
    this.providerAvatarUrl = '',
    this.lastMessage = '',
    required this.lastMessageTime,
    this.unreadCount = 0,
    this.isOnline = false,
  });

  @override
  List<Object?> get props => [
        id,
        providerId,
        providerName,
        providerSpecialty,
        providerAvatarUrl,
        lastMessage,
        lastMessageTime,
        unreadCount,
        isOnline,
      ];
}
