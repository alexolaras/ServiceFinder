import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/my_provider_entity.dart';

part 'my_provider_model.g.dart';

@JsonSerializable()
class MyProviderModel extends MyProviderEntity {
  const MyProviderModel({
    required super.id,
    required super.name,
    @JsonKey(name: 'category_id') required super.categoryId,
    super.description,
    super.phone,
    super.bio,
    super.specialty,
    required super.latitude,
    required super.longitude,
    @JsonKey(name: 'is_available') super.isAvailable,
    super.verified,
    super.rating,
    @JsonKey(name: 'review_count') super.reviewCount,
    @JsonKey(name: 'avatar_url') super.avatarUrl,
    @JsonKey(name: 'cover_image_url') super.coverImageUrl,
  });

  factory MyProviderModel.fromJson(Map<String, dynamic> json) =>
      _$MyProviderModelFromJson(json);

  Map<String, dynamic> toJson() => _$MyProviderModelToJson(this);
}
