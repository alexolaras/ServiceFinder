import 'package:equatable/equatable.dart';

/// Domain entity representing a service offered by a provider.
class ServiceEntity extends Equatable {
  final String id;
  final String name;
  final double basePrice;

  const ServiceEntity({
    required this.id,
    required this.name,
    required this.basePrice,
  });

  @override
  List<Object?> get props => [id, name, basePrice];
}
