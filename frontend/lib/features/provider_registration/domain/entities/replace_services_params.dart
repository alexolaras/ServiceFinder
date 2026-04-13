import 'package:equatable/equatable.dart';

class ServiceInput extends Equatable {
  final String name;
  final double basePrice;

  const ServiceInput({required this.name, required this.basePrice});

  Map<String, dynamic> toJson() => {
        'name': name,
        'base_price': basePrice,
      };

  @override
  List<Object?> get props => [name, basePrice];
}

class ReplaceServicesParams extends Equatable {
  final List<ServiceInput> services;

  const ReplaceServicesParams({required this.services});

  Map<String, dynamic> toJson() => {
        'services': services.map((s) => s.toJson()).toList(),
      };

  @override
  List<Object?> get props => [services];
}
