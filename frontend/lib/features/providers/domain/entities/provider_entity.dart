import 'package:equatable/equatable.dart';
import 'service_entity.dart';
import 'review_entity.dart';

/// Domain entity representing a service provider.
class ProviderEntity extends Equatable {
  final String id;
  final String name;
  final String categoryId;
  final String? description;
  final String? avatarUrl;
  final String? phone;
  final double latitude;
  final double longitude;
  final double rating;
  final int reviewCount;
  final bool isAvailable;
  final double? distanceKm;

  // Extended fields from Figma design
  final String? coverImageUrl;
  final String? bio;
  final bool verified;
  final String? specialty;
  final double? priceMin;
  final double? priceMax;
  final List<ServiceEntity> services;
  final List<ReviewEntity> reviews;
  final Map<String, List<String>> availability;

  const ProviderEntity({
    required this.id,
    required this.name,
    required this.categoryId,
    this.description,
    this.avatarUrl,
    this.phone,
    required this.latitude,
    required this.longitude,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isAvailable = true,
    this.distanceKm,
    this.coverImageUrl,
    this.bio,
    this.verified = false,
    this.specialty,
    this.priceMin,
    this.priceMax,
    this.services = const [],
    this.reviews = const [],
    this.availability = const {},
  });

  /// Price range display (e.g. "$", "$$", "$$$")
  String get priceRangeDisplay {
    if (priceMin == null) return '\$';
    if (priceMin! < 50) return '\$';
    if (priceMin! < 100) return '\$\$';
    return '\$\$\$';
  }

  @override
  List<Object?> get props => [
        id,
        name,
        categoryId,
        description,
        avatarUrl,
        phone,
        latitude,
        longitude,
        rating,
        reviewCount,
        isAvailable,
        distanceKm,
        coverImageUrl,
        bio,
        verified,
        specialty,
        priceMin,
        priceMax,
        services,
        reviews,
        availability,
      ];
}
