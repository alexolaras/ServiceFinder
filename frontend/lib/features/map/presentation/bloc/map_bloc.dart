import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_current_location_usecase.dart';
import '../../domain/usecases/get_providers_on_map_usecase.dart';
import 'map_event.dart';
import 'map_state.dart';

class MapBloc extends Bloc<MapEvent, MapState> {
  final GetCurrentLocationUseCase _getCurrentLocationUseCase;
  final GetProvidersOnMapUseCase _getProvidersOnMapUseCase;

  MapBloc({
    required GetCurrentLocationUseCase getCurrentLocationUseCase,
    required GetProvidersOnMapUseCase getProvidersOnMapUseCase,
  })  : _getCurrentLocationUseCase = getCurrentLocationUseCase,
        _getProvidersOnMapUseCase = getProvidersOnMapUseCase,
        super(const MapInitial()) {
    on<MapLoadRequested>(_onLoad);
    on<MapRefreshProviders>(_onRefresh);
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
          emit(MapLoaded(
            userLocation: currentState.userLocation,
            providers: providers,
          ));
        }
      },
    );
  }
}
