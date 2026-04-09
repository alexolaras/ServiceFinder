import 'package:equatable/equatable.dart';

class UpdateProviderParams extends Equatable {
  final String? name;
  final String? description;
  final String? phone;
  final String? bio;
  final String? specialty;

  const UpdateProviderParams({
    this.name,
    this.description,
    this.phone,
    this.bio,
    this.specialty,
  });

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (description != null) 'description': description,
        if (phone != null) 'phone': phone,
        if (bio != null) 'bio': bio,
        if (specialty != null) 'specialty': specialty,
      };

  @override
  List<Object?> get props => [name, description, phone, bio, specialty];
}
