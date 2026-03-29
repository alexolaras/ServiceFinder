// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConversationModel _$ConversationModelFromJson(Map<String, dynamic> json) =>
    ConversationModel(
      id: json['id'] as String,
      providerId: json['provider_id'] as String,
      providerName: json['provider_name'] as String,
      providerSpecialty: json['provider_specialty'] as String? ?? '',
      providerAvatarUrl: json['provider_avatar_url'] as String? ?? '',
      lastMessage: json['last_message'] as String? ?? '',
      lastMessageTime: DateTime.parse(json['last_message_time'] as String),
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      isOnline: json['is_online'] as bool? ?? false,
      displayName: json['display_name'] as String? ?? '',
      displayAvatarUrl: json['display_avatar_url'] as String? ?? '',
    );

Map<String, dynamic> _$ConversationModelToJson(ConversationModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'provider_id': instance.providerId,
      'provider_name': instance.providerName,
      'provider_specialty': instance.providerSpecialty,
      'provider_avatar_url': instance.providerAvatarUrl,
      'last_message': instance.lastMessage,
      'last_message_time': instance.lastMessageTime.toIso8601String(),
      'unread_count': instance.unreadCount,
      'is_online': instance.isOnline,
      'display_name': instance.displayName,
      'display_avatar_url': instance.displayAvatarUrl,
    };
