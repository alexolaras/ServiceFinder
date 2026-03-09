import 'package:equatable/equatable.dart';

/// Domain entity representing a user.
class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatarUrl;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatarUrl,
  });

  @override
  List<Object?> get props => [id, name, email, phone, avatarUrl];
}
