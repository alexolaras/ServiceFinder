import 'package:equatable/equatable.dart';

/// Domain entity representing a service category.
class CategoryEntity extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String? iconUrl;

  // Extended fields from Figma design
  final String? emoji;
  final int? colorValue;
  final int providerCount;

  const CategoryEntity({
    required this.id,
    required this.name,
    this.description,
    this.iconUrl,
    this.emoji,
    this.colorValue,
    this.providerCount = 0,
  });

  @override
  List<Object?> get props =>
      [id, name, description, iconUrl, emoji, colorValue, providerCount];
}
