import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/entities/map_filter_entity.dart';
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
  final MapFilterEntity filter;

  /// The coordinate around which the current set of [providers] was fetched.
  /// Drives the radius-circle overlay and "Search this area" distance check.
  final LatLng fetchCenter;

  const MapLoaded({
    required this.userLocation,
    required this.providers,
    required this.filter,
    required this.fetchCenter,
  });

  MapLoaded copyWith({
    LocationEntity? userLocation,
    List<ProviderEntity>? providers,
    MapFilterEntity? filter,
    LatLng? fetchCenter,
  }) {
    return MapLoaded(
      userLocation: userLocation ?? this.userLocation,
      providers: providers ?? this.providers,
      filter: filter ?? this.filter,
      fetchCenter: fetchCenter ?? this.fetchCenter,
    );
  }

  @override
  List<Object?> get props => [userLocation, providers, filter, fetchCenter];
}

class MapError extends MapState {
  final Failure failure;

  const MapError({required this.failure});

  @override
  List<Object?> get props => [failure];
}
