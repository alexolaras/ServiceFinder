import 'package:equatable/equatable.dart';

/// Domain entity representing the user's profile.
class ProfileEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String? address;

  const ProfileEntity({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatarUrl,
    this.address,
  });

  @override
  List<Object?> get props => [id, name, email, phone, avatarUrl, address];
}
