import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_nearby_providers_usecase.dart';
import '../../domain/usecases/get_providers_usecase.dart';
import 'provider_list_event.dart';
import 'provider_list_state.dart';

class ProviderListBloc extends Bloc<ProviderListEvent, ProviderListState> {
  final GetProvidersUseCase _getProvidersUseCase;
  final GetNearbyProvidersUseCase _getNearbyProvidersUseCase;

  ProviderListBloc({
    required GetProvidersUseCase getProvidersUseCase,
    required GetNearbyProvidersUseCase getNearbyProvidersUseCase,
  })  : _getProvidersUseCase = getProvidersUseCase,
        _getNearbyProvidersUseCase = getNearbyProvidersUseCase,
        super(const ProviderListInitial()) {
    on<ProvidersFetchRequested>(_onFetch);
    on<NearbyProvidersFetchRequested>(_onFetchNearby);
  }

  Future<void> _onFetch(
    ProvidersFetchRequested event,
    Emitter<ProviderListState> emit,
  ) async {
    emit(const ProviderListLoading());
    final result = await _getProvidersUseCase(event.filter);
    result.fold(
      (failure) => emit(ProviderListError(message: failure.message)),
      (providers) => emit(ProviderListLoaded(providers: providers)),
    );
  }

  Future<void> _onFetchNearby(
    NearbyProvidersFetchRequested event,
    Emitter<ProviderListState> emit,
  ) async {
    emit(const ProviderListLoading());
    final result = await _getNearbyProvidersUseCase(
      NearbyParams(
        latitude: event.latitude,
        longitude: event.longitude,
        radiusKm: event.radiusKm,
        categoryId: event.categoryId,
      ),
    );
    result.fold(
      (failure) => emit(ProviderListError(message: failure.message)),
      (providers) => emit(ProviderListLoaded(providers: providers)),
    );
  }
}
