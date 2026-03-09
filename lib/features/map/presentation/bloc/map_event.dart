import 'package:equatable/equatable.dart';

sealed class MapEvent extends Equatable {
  const MapEvent();

  @override
  List<Object?> get props => [];
}

class MapLoadRequested extends MapEvent {
  final String? categoryId;

  const MapLoadRequested({this.categoryId});

  @override
  List<Object?> get props => [categoryId];
}

class MapRefreshProviders extends MapEvent {
  final double latitude;
  final double longitude;
  final double radiusKm;
  final String? categoryId;

  const MapRefreshProviders({
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
    this.categoryId,
  });

  @override
  List<Object?> get props => [latitude, longitude, radiusKm, categoryId];
}
