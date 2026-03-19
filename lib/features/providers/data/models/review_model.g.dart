// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReviewModel _$ReviewModelFromJson(Map<String, dynamic> json) => ReviewModel(
  id: json['id'] as String,
  userName: json['user_name'] as String,
  userAvatar: json['user_avatar'] as String?,
  rating: (json['rating'] as num).toDouble(),
  date: DateTime.parse(json['date'] as String),
  comment: json['comment'] as String,
);

Map<String, dynamic> _$ReviewModelToJson(ReviewModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_name': instance.userName,
      'user_avatar': instance.userAvatar,
      'rating': instance.rating,
      'date': instance.date.toIso8601String(),
      'comment': instance.comment,
    };
