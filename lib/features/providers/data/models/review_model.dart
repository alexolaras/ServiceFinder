import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/review_entity.dart';

part 'review_model.g.dart';

@JsonSerializable()
class ReviewModel extends ReviewEntity {
  const ReviewModel({
    required super.id,
    @JsonKey(name: 'user_name') required super.userName,
    @JsonKey(name: 'user_avatar') super.userAvatar,
    required super.rating,
    required super.date,
    required super.comment,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReviewModelToJson(this);
}
