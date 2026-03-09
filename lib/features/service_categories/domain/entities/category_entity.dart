import 'package:equatable/equatable.dart';

/// Domain entity representing a service category.
class CategoryEntity extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String? iconUrl;

  const CategoryEntity({
    required this.id,
    required this.name,
    this.description,
    this.iconUrl,
  });

  @override
  List<Object?> get props => [id, name, description, iconUrl];
}
