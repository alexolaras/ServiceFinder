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

/// Global text search. Switches the map into "global" fetch mode.
class MapSearchSubmitted extends MapEvent {
  final String query;

  const MapSearchSubmitted(this.query);

  @override
  List<Object?> get props => [query];
}

/// Pass null to clear the category filter.
class MapCategoryChanged extends MapEvent {
  final String? categoryId;

  const MapCategoryChanged(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class MapRadiusChanged extends MapEvent {
  final double radiusKm;

  const MapRadiusChanged(this.radiusKm);

  @override
  List<Object?> get props => [radiusKm];
}

class MapClearFilters extends MapEvent {
  const MapClearFilters();
}

/// Received when a provider's location is updated via the LocationHub.
class MapProviderLocationUpdated extends MapEvent {
  final String providerId;
  final double latitude;
  final double longitude;

  const MapProviderLocationUpdated({
    required this.providerId,
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [providerId, latitude, longitude];
}

/// Triggered by a provider user to broadcast their current location.
class MapSendProviderLocation extends MapEvent {
  final double latitude;
  final double longitude;

  const MapSendProviderLocation({
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [latitude, longitude];
}

/// Connects to the LocationHub for real-time provider location tracking.
class MapLocationHubConnected extends MapEvent {
  const MapLocationHubConnected();
}

/// Disconnects from the LocationHub.
class MapLocationHubDisconnected extends MapEvent {
  const MapLocationHubDisconnected();
}

/// Updates the set of geohash tile groups the connection is subscribed to.
/// Driven by the map page on camera idle. The bloc diffs against the current
/// set and issues only the deltas to keep server load proportional to
/// viewers-in-tile.
class MapTilesChanged extends MapEvent {
  final Set<String> tiles;

  const MapTilesChanged(this.tiles);

  @override
  List<Object?> get props => [tiles];
}
