import 'package:equatable/equatable.dart';
import '../../../providers/domain/entities/service_entity.dart';

class MyProviderEntity extends Equatable {
  final String id;
  final String name;
  final String categoryId;
  final String? description;
  final String? phone;
  final String? bio;
  final String? specialty;
  final double latitude;
  final double longitude;
  final bool isAvailable;
  final bool verified;
  final double rating;
  final int reviewCount;
  final String? avatarUrl;
  final String? coverImageUrl;
  final List<ServiceEntity> services;
  final Map<String, List<String>> availability;

  const MyProviderEntity({
    required this.id,
    required this.name,
    required this.categoryId,
    this.description,
    this.phone,
    this.bio,
    this.specialty,
    required this.latitude,
    required this.longitude,
    this.isAvailable = true,
    this.verified = false,
    this.rating = 0,
    this.reviewCount = 0,
    this.avatarUrl,
    this.coverImageUrl,
    this.services = const [],
    this.availability = const {},
  });

  @override
  List<Object?> get props => [
        id,
        name,
        categoryId,
        description,
        phone,
        bio,
        specialty,
        latitude,
        longitude,
        isAvailable,
        verified,
        rating,
        reviewCount,
        avatarUrl,
        coverImageUrl,
        services,
        availability,
      ];
}
