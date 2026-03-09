import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/provider_entity.dart';

part 'provider_model.g.dart';

@JsonSerializable()
class ProviderModel extends ProviderEntity {
  const ProviderModel({
    required super.id,
    required super.name,
    @JsonKey(name: 'category_id') required super.categoryId,
    super.description,
    @JsonKey(name: 'avatar_url') super.avatarUrl,
    super.phone,
    required super.latitude,
    required super.longitude,
    super.rating,
    @JsonKey(name: 'review_count') super.reviewCount,
    @JsonKey(name: 'is_available') super.isAvailable,
    @JsonKey(name: 'distance_km') super.distanceKm,
  });

  factory ProviderModel.fromJson(Map<String, dynamic> json) =>
      _$ProviderModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProviderModelToJson(this);
}
