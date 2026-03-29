import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/conversation_entity.dart';

part 'conversation_model.g.dart';

@JsonSerializable()
class ConversationModel extends ConversationEntity {
  const ConversationModel({
    required super.id,
    @JsonKey(name: 'provider_id') required super.providerId,
    @JsonKey(name: 'provider_name') required super.providerName,
    @JsonKey(name: 'provider_specialty') super.providerSpecialty,
    @JsonKey(name: 'provider_avatar_url') super.providerAvatarUrl,
    @JsonKey(name: 'last_message') super.lastMessage,
    @JsonKey(name: 'last_message_time') required super.lastMessageTime,
    @JsonKey(name: 'unread_count') super.unreadCount,
    @JsonKey(name: 'is_online') super.isOnline,
    @JsonKey(name: 'display_name') super.displayName,
    @JsonKey(name: 'display_avatar_url') super.displayAvatarUrl,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) =>
      _$ConversationModelFromJson(json);

  Map<String, dynamic> toJson() => _$ConversationModelToJson(this);
}
