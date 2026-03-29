import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/logger.dart';
import '../../../providers/domain/entities/provider_entity.dart';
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
  final SendProviderLocationUseCase _sendProviderLocationUseCase;
  final SubscribeProviderLocationsUseCase _subscribeProviderLocationsUseCase;
  final LocationRepository _locationRepository;

  StreamSubscription? _locationSubscription;

  MapBloc({
    required GetCurrentLocationUseCase getCurrentLocationUseCase,
    required GetProvidersOnMapUseCase getProvidersOnMapUseCase,
    required SendProviderLocationUseCase sendProviderLocationUseCase,
    required SubscribeProviderLocationsUseCase subscribeProviderLocationsUseCase,
    required LocationRepository locationRepository,
  })  : _getCurrentLocationUseCase = getCurrentLocationUseCase,
        _getProvidersOnMapUseCase = getProvidersOnMapUseCase,
        _sendProviderLocationUseCase = sendProviderLocationUseCase,
        _subscribeProviderLocationsUseCase = subscribeProviderLocationsUseCase,
        _locationRepository = locationRepository,
        super(const MapInitial()) {
    on<MapLoadRequested>(_onLoad);
    on<MapRefreshProviders>(_onRefresh);
    on<MapLocationHubConnected>(_onLocationHubConnected);
    on<MapLocationHubDisconnected>(_onLocationHubDisconnected);
    on<MapProviderLocationUpdated>(_onProviderLocationUpdated);
    on<MapSendProviderLocation>(_onSendProviderLocation);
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
        final providersResult = await _getProvidersOnMapUseCase(
          MapAreaParams(
            latitude: location.latitude,
            longitude: location.longitude,
            radiusKm: AppConstants.nearbyRadiusKm,
            categoryId: event.categoryId,
          ),
        );

        providersResult.fold(
          (failure) => emit(MapError(message: failure.message)),
          (providers) => emit(MapLoaded(
            userLocation: location,
            providers: providers,
          )),
        );
      },
    );
  }

  Future<void> _onRefresh(
    MapRefreshProviders event,
    Emitter<MapState> emit,
  ) async {
    final result = await _getProvidersOnMapUseCase(
      MapAreaParams(
        latitude: event.latitude,
        longitude: event.longitude,
        radiusKm: event.radiusKm,
        categoryId: event.categoryId,
      ),
    );

    result.fold(
      (failure) => emit(MapError(message: failure.message)),
      (providers) {
        if (state is MapLoaded) {
          final currentState = state as MapLoaded;
          emit(currentState.copyWith(providers: providers));
        }
      },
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
    await _locationRepository.disconnectFromLocationHub();
  }

  void _onProviderLocationUpdated(
    MapProviderLocationUpdated event,
    Emitter<MapState> emit,
  ) {
    if (state is! MapLoaded) return;
    final current = state as MapLoaded;

    final updatedProviders = current.providers.map((provider) {
      if (provider.id == event.providerId) {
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
