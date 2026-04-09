// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_provider_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MyProviderModel _$MyProviderModelFromJson(Map<String, dynamic> json) =>
    MyProviderModel(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: json['category_id'] as String,
      description: json['description'] as String?,
      phone: json['phone'] as String?,
      bio: json['bio'] as String?,
      specialty: json['specialty'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      isAvailable: json['is_available'] as bool? ?? true,
      verified: json['verified'] as bool? ?? false,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      avatarUrl: json['avatar_url'] as String?,
      coverImageUrl: json['cover_image_url'] as String?,
    );

Map<String, dynamic> _$MyProviderModelToJson(MyProviderModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'category_id': instance.categoryId,
      'description': instance.description,
      'phone': instance.phone,
      'bio': instance.bio,
      'specialty': instance.specialty,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'is_available': instance.isAvailable,
      'verified': instance.verified,
      'rating': instance.rating,
      'review_count': instance.reviewCount,
      'avatar_url': instance.avatarUrl,
      'cover_image_url': instance.coverImageUrl,
    };
