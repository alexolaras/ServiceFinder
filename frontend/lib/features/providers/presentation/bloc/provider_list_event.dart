import 'package:equatable/equatable.dart';
import '../../domain/entities/provider_filter_entity.dart';

sealed class ProviderListEvent extends Equatable {
  const ProviderListEvent();

  @override
  List<Object?> get props => [];
}

class ProvidersFetchRequested extends ProviderListEvent {
  final ProviderFilterEntity filter;

  const ProvidersFetchRequested({required this.filter});

  @override
  List<Object?> get props => [filter];
}

class NearbyProvidersFetchRequested extends ProviderListEvent {
  final double latitude;
  final double longitude;
  final double radiusKm;
  final String? categoryId;

  const NearbyProvidersFetchRequested({
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
    this.categoryId,
  });

  @override
  List<Object?> get props => [latitude, longitude, radiusKm, categoryId];
}
