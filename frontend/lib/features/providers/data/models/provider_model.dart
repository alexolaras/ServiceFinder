import '../../domain/entities/provider_entity.dart';
import 'service_model.dart';
import 'review_model.dart';

class ProviderModel extends ProviderEntity {
  const ProviderModel({
    required super.id,
    required super.name,
    required super.categoryId,
    super.description,
    super.avatarUrl,
    super.phone,
    required super.latitude,
    required super.longitude,
    super.rating,
    super.reviewCount,
    super.isAvailable,
    super.distanceKm,
    super.coverImageUrl,
    super.bio,
    super.verified,
    super.specialty,
    super.priceMin,
    super.priceMax,
    super.services = const [],
    super.reviews = const [],
    super.availability = const {},
  });

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    return ProviderModel(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: json['category_id'] as String,
      description: json['description'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      phone: json['phone'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: json['review_count'] as int? ?? 0,
      isAvailable: json['is_available'] as bool? ?? true,
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
      coverImageUrl: json['cover_image_url'] as String?,
      bio: json['bio'] as String?,
      verified: json['verified'] as bool? ?? false,
      specialty: json['specialty'] as String?,
      priceMin: (json['price_min'] as num?)?.toDouble(),
      priceMax: (json['price_max'] as num?)?.toDouble(),
      services: (json['services'] as List<dynamic>?)
              ?.map((e) => ServiceModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      reviews: (json['reviews'] as List<dynamic>?)
              ?.map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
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
        'avatar_url': avatarUrl,
        'phone': phone,
        'latitude': latitude,
        'longitude': longitude,
        'rating': rating,
        'review_count': reviewCount,
        'is_available': isAvailable,
        'distance_km': distanceKm,
        'cover_image_url': coverImageUrl,
        'bio': bio,
        'verified': verified,
        'specialty': specialty,
        'price_min': priceMin,
        'price_max': priceMax,
        'services': services
            .map((e) => ServiceModel(
                  id: e.id,
                  name: e.name,
                  basePrice: e.basePrice,
                ).toJson())
            .toList(),
        'reviews': reviews
            .map((e) => ReviewModel(
                  id: e.id,
                  userName: e.userName,
                  userAvatar: e.userAvatar,
                  rating: e.rating,
                  date: e.date,
                  comment: e.comment,
                ).toJson())
            .toList(),
        'availability': availability,
      };
}
