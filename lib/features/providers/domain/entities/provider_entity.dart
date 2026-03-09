import 'package:equatable/equatable.dart';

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
  });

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
      ];
}
