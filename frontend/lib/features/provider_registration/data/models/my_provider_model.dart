import '../../../providers/data/models/service_model.dart';
import '../../domain/entities/my_provider_entity.dart';

class MyProviderModel extends MyProviderEntity {
  const MyProviderModel({
    required super.id,
    required super.name,
    required super.categoryId,
    super.description,
    super.phone,
    super.bio,
    super.specialty,
    required super.latitude,
    required super.longitude,
    super.isAvailable,
    super.verified,
    super.rating,
    super.reviewCount,
    super.avatarUrl,
    super.coverImageUrl,
    super.services = const [],
    super.availability = const {},
  });

  factory MyProviderModel.fromJson(Map<String, dynamic> json) {
    return MyProviderModel(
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
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: json['review_count'] as int? ?? 0,
      avatarUrl: json['avatar_url'] as String?,
      coverImageUrl: json['cover_image_url'] as String?,
      services: (json['services'] as List<dynamic>?)
              ?.map((e) => ServiceModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      availability: (json['availability'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, (v as List<dynamic>).cast<String>()),
          ) ??
          const {},
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category_id': categoryId,
        'description': description,
        'phone': phone,
        'bio': bio,
        'specialty': specialty,
        'latitude': latitude,
        'longitude': longitude,
        'is_available': isAvailable,
        'verified': verified,
        'rating': rating,
        'review_count': reviewCount,
        'avatar_url': avatarUrl,
        'cover_image_url': coverImageUrl,
        'services': services
            .map((e) => ServiceModel(
                  id: e.id,
                  name: e.name,
                  basePrice: e.basePrice,
                ).toJson())
            .toList(),
        'availability': availability,
      };
}
