import 'package:equatable/equatable.dart';
import '../../domain/entities/location_entity.dart';
import '../../../providers/domain/entities/provider_entity.dart';

sealed class MapState extends Equatable {
  const MapState();

  @override
  List<Object?> get props => [];
}

class MapInitial extends MapState {
  const MapInitial();
}

class MapLoading extends MapState {
  const MapLoading();
}

class MapLoaded extends MapState {
  final LocationEntity userLocation;
  final List<ProviderEntity> providers;

  const MapLoaded({
    required this.userLocation,
    required this.providers,
  });

  MapLoaded copyWith({
    LocationEntity? userLocation,
    List<ProviderEntity>? providers,
  }) {
    return MapLoaded(
      userLocation: userLocation ?? this.userLocation,
      providers: providers ?? this.providers,
    );
  }

  @override
  List<Object?> get props => [userLocation, providers];
}

class MapError extends MapState {
  final String message;

  const MapError({required this.message});

  @override
  List<Object?> get props => [message];
}
