import 'package:equatable/equatable.dart';

/// Domain entity representing the user's profile.
class ProfileEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String? address;

  // Extended fields from Figma design
  final String? location;
  final int totalBookings;
  final int providersSaved;
  final int reviewsGiven;

  const ProfileEntity({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatarUrl,
    this.address,
    this.location,
    this.totalBookings = 0,
    this.providersSaved = 0,
    this.reviewsGiven = 0,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        avatarUrl,
        address,
        location,
        totalBookings,
        providersSaved,
        reviewsGiven,
      ];
}
