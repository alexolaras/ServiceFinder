import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/message_entity.dart';

part 'message_model.g.dart';

@JsonSerializable()
class MessageModel extends MessageEntity {
  const MessageModel({
    required super.id,
    @JsonKey(name: 'conversation_id') required super.conversationId,
    @JsonKey(name: 'sender_id') required super.senderId,
    required super.text,
    required super.timestamp,
    @JsonKey(name: 'is_from_user') required super.isFromUser,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) =>
      _$MessageModelFromJson(json);

  Map<String, dynamic> toJson() => _$MessageModelToJson(this);
}
