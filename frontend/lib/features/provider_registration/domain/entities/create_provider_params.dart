import 'package:equatable/equatable.dart';

class CreateProviderParams extends Equatable {
  final String name;
  final String categoryId;
  final double latitude;
  final double longitude;
  final String? description;
  final String? phone;
  final String? bio;
  final String? specialty;

  const CreateProviderParams({
    required this.name,
    required this.categoryId,
    required this.latitude,
    required this.longitude,
    this.description,
    this.phone,
    this.bio,
    this.specialty,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'category_id': categoryId,
        'latitude': latitude,
        'longitude': longitude,
        if (description != null) 'description': description,
        if (phone != null) 'phone': phone,
        if (bio != null) 'bio': bio,
        if (specialty != null) 'specialty': specialty,
      };

  @override
  List<Object?> get props => [
        name,
        categoryId,
        latitude,
        longitude,
        description,
        phone,
        bio,
        specialty,
      ];
}
