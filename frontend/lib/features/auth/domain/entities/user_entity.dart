import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String role;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatarUrl,
    this.role = 'Customer',
  });

  bool get isProvider => role == 'Provider';

  @override
  List<Object?> get props => [id, name, email, phone, avatarUrl, role];
}
