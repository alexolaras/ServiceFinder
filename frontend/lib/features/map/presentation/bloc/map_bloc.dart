import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/logger.dart';
import '../../../providers/domain/entities/provider_entity.dart';
import '../../../providers/domain/entities/provider_filter_entity.dart';
import '../../../providers/domain/usecases/get_providers_usecase.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/entities/map_filter_entity.dart';
import '../../domain/repositories/location_repository.dart';
import '../../domain/usecases/get_current_location_usecase.dart';
import '../../domain/usecases/get_providers_on_map_usecase.dart';
import '../../domain/usecases/send_provider_location_usecase.dart';
import '../../domain/usecases/subscribe_provider_locations_usecase.dart';
import 'map_event.dart';
import 'map_state.dart';

class MapBloc extends Bloc<MapEvent, MapState> {
  final GetCurrentLocationUseCase _getCurrentLocationUseCase;
  final GetProvidersOnMapUseCase _getProvidersOnMapUseCase;
  final GetProvidersUseCase _getProvidersUseCase;
  final SendProviderLocationUseCase _sendProviderLocationUseCase;
  final SubscribeProviderLocationsUseCase _subscribeProviderLocationsUseCase;
  final LocationRepository _locationRepository;

  StreamSubscription? _locationSubscription;
  Set<String> _subscribedTiles = const {};

  MapBloc({
    required GetCurrentLocationUseCase getCurrentLocationUseCase,
    required GetProvidersOnMapUseCase getProvidersOnMapUseCase,
    required GetProvidersUseCase getProvidersUseCase,
    required SendProviderLocationUseCase sendProviderLocationUseCase,
    required SubscribeProviderLocationsUseCase subscribeProviderLocationsUseCase,
    required LocationRepository locationRepository,
  })  : _getCurrentLocationUseCase = getCurrentLocationUseCase,
        _getProvidersOnMapUseCase = getProvidersOnMapUseCase,
        _getProvidersUseCase = getProvidersUseCase,
        _sendProviderLocationUseCase = sendProviderLocationUseCase,
        _subscribeProviderLocationsUseCase = subscribeProviderLocationsUseCase,
        _locationRepository = locationRepository,
        super(const MapInitial()) {
    on<MapLoadRequested>(_onLoad);
    on<MapRefreshProviders>(_onRefresh);
    on<MapSearchSubmitted>(_onSearchSubmitted);
    on<MapCategoryChanged>(_onCategoryChanged);
    on<MapRadiusChanged>(_onRadiusChanged);
    on<MapClearFilters>(_onClearFilters);
    on<MapLocationHubConnected>(_onLocationHubConnected);
    on<MapLocationHubDisconnected>(_onLocationHubDisconnected);
    on<MapProviderLocationUpdated>(_onProviderLocationUpdated);
    on<MapSendProviderLocation>(_onSendProviderLocation);
    on<MapTilesChanged>(_onTilesChanged);
  }

  Future<void> _onLoad(
    MapLoadRequested event,
    Emitter<MapState> emit,
  ) async {
    emit(const MapLoading());

    final locationResult = await _getCurrentLocationUseCase(const NoParams());

    await locationResult.fold(
      (failure) async => emit(MapError(message: failure.message)),
      (location) async {
        final filter = MapFilterEntity(
          categoryId: event.categoryId,
          radiusKm: AppConstants.nearbyRadiusKm,
        );
        await _fetchAndEmit(
          location: location,
          fetchCenter: LatLng(location.latitude, location.longitude),
          filter: filter,
          emit: emit,
        );
      },
    );
  }

  Future<void> _onRefresh(
    MapRefreshProviders event,
    Emitter<MapState> emit,
  ) async {
    if (state is! MapLoaded) return;
    final current = state as MapLoaded;
    final newCenter = LatLng(event.latitude, event.longitude);
    final newFilter = current.filter.copyWith(
      radiusKm: event.radiusKm,
      categoryId: event.categoryId,
    );
    await _fetchAndEmit(
      location: current.userLocation,
      fetchCenter: newCenter,
      filter: newFilter,
      emit: emit,
    );
  }

  Future<void> _onSearchSubmitted(
    MapSearchSubmitted event,
    Emitter<MapState> emit,
  ) async {
    if (state is! MapLoaded) return;
    final current = state as MapLoaded;
    final trimmed = event.query.trim();
    final newFilter = current.filter.copyWith(
      searchQuery: trimmed.isEmpty ? null : trimmed,
    );
    await _fetchAndEmit(
      location: current.userLocation,
      fetchCenter: current.fetchCenter,
      filter: newFilter,
      emit: emit,
    );
  }

  Future<void> _onCategoryChanged(
    MapCategoryChanged event,
    Emitter<MapState> emit,
  ) async {
    if (state is! MapLoaded) return;
    final current = state as MapLoaded;
    final newFilter = current.filter.copyWith(categoryId: event.categoryId);
    await _fetchAndEmit(
      location: current.userLocation,
      fetchCenter: current.fetchCenter,
      filter: newFilter,
      emit: emit,
    );
  }

  Future<void> _onRadiusChanged(
    MapRadiusChanged event,
    Emitter<MapState> emit,
  ) async {
    if (state is! MapLoaded) return;
    final current = state as MapLoaded;
    final newFilter = current.filter.copyWith(radiusKm: event.radiusKm);
    await _fetchAndEmit(
      location: current.userLocation,
      fetchCenter: current.fetchCenter,
      filter: newFilter,
      emit: emit,
    );
  }

  Future<void> _onClearFilters(
    MapClearFilters event,
    Emitter<MapState> emit,
  ) async {
    if (state is! MapLoaded) return;
    final current = state as MapLoaded;
    const newFilter = MapFilterEntity(
      radiusKm: AppConstants.nearbyRadiusKm,
    );
    await _fetchAndEmit(
      location: current.userLocation,
      fetchCenter: LatLng(
        current.userLocation.latitude,
        current.userLocation.longitude,
      ),
      filter: newFilter,
      emit: emit,
    );
  }

  Future<void> _fetchAndEmit({
    required LocationEntity location,
    required LatLng fetchCenter,
    required MapFilterEntity filter,
    required Emitter<MapState> emit,
  }) async {
    if (filter.isGlobalSearch) {
      final providerFilter = ProviderFilterEntity(
        searchQuery: filter.searchQuery,
        categoryId: filter.categoryId,
        pageSize: 50,
      );
      final result = await _getProvidersUseCase(providerFilter);
      result.fold(
        (failure) => emit(MapError(message: failure.message)),
        (providers) => emit(MapLoaded(
          userLocation: location,
          providers: providers,
          filter: filter,
          fetchCenter: fetchCenter,
        )),
      );
      return;
    }

    final result = await _getProvidersOnMapUseCase(
      MapAreaParams(
        latitude: fetchCenter.latitude,
        longitude: fetchCenter.longitude,
        radiusKm: filter.radiusKm,
        categoryId: filter.categoryId,
      ),
    );
    result.fold(
      (failure) => emit(MapError(message: failure.message)),
      (providers) => emit(MapLoaded(
        userLocation: location,
        providers: providers,
        filter: filter,
        fetchCenter: fetchCenter,
      )),
    );
  }

  Future<void> _onLocationHubConnected(
    MapLocationHubConnected event,
    Emitter<MapState> emit,
  ) async {
    final result = await _locationRepository.connectToLocationHub();
    result.fold(
      (failure) => AppLogger.warning(
        'Failed to connect to LocationHub: ${failure.message}',
      ),
      (_) {
        _locationSubscription?.cancel();
        _locationSubscription =
            _subscribeProviderLocationsUseCase().listen((update) {
          add(MapProviderLocationUpdated(
            providerId: update.providerId,
            latitude: update.latitude,
            longitude: update.longitude,
          ));
        });
      },
    );
  }

  Future<void> _onLocationHubDisconnected(
    MapLocationHubDisconnected event,
    Emitter<MapState> emit,
  ) async {
    _locationSubscription?.cancel();
    _locationSubscription = null;
    for (final tile in _subscribedTiles) {
      await _locationRepository.leaveTileTracking(tile);
    }
    _subscribedTiles = const {};
    await _locationRepository.disconnectFromLocationHub();
  }

  Future<void> _onTilesChanged(
    MapTilesChanged event,
    Emitter<MapState> emit,
  ) async {
    final toJoin = event.tiles.difference(_subscribedTiles);
    final toLeave = _subscribedTiles.difference(event.tiles);
    for (final t in toLeave) {
      await _locationRepository.leaveTileTracking(t);
    }
    for (final t in toJoin) {
      await _locationRepository.joinTileTracking(t);
    }
    _subscribedTiles = event.tiles;
  }

  void _onProviderLocationUpdated(
    MapProviderLocationUpdated event,
    Emitter<MapState> emit,
  ) {
    if (state is! MapLoaded) return;
    final current = state as MapLoaded;

    var changed = false;
    final updatedProviders = current.providers.map((provider) {
      if (provider.id == event.providerId) {
        if (provider.latitude == event.latitude &&
            provider.longitude == event.longitude) {
          return provider;
        }
        changed = true;
        return ProviderEntity(
          id: provider.id,
          name: provider.name,
          categoryId: provider.categoryId,
          description: provider.description,
          avatarUrl: provider.avatarUrl,
          phone: provider.phone,
          latitude: event.latitude,
          longitude: event.longitude,
          rating: provider.rating,
          reviewCount: provider.reviewCount,
          isAvailable: provider.isAvailable,
          distanceKm: provider.distanceKm,
          coverImageUrl: provider.coverImageUrl,
          bio: provider.bio,
          verified: provider.verified,
          specialty: provider.specialty,
          priceMin: provider.priceMin,
          priceMax: provider.priceMax,
          services: provider.services,
          reviews: provider.reviews,
          availability: provider.availability,
        );
      }
      return provider;
    }).toList();

    if (!changed) return;
    emit(current.copyWith(providers: updatedProviders));
  }

  Future<void> _onSendProviderLocation(
    MapSendProviderLocation event,
    Emitter<MapState> emit,
  ) async {
    await _sendProviderLocationUseCase(
      ProviderLocationParams(
        latitude: event.latitude,
        longitude: event.longitude,
      ),
    );
  }

  @override
  Future<void> close() {
    _locationSubscription?.cancel();
    return super.close();
  }
}
