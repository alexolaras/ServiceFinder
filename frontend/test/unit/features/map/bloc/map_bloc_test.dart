import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servicefinder/core/error/failures.dart';
import 'package:servicefinder/core/usecases/usecase.dart';
import 'package:servicefinder/features/map/domain/entities/location_entity.dart';
import 'package:servicefinder/features/map/domain/entities/map_filter_entity.dart';
import 'package:servicefinder/features/map/domain/repositories/location_repository.dart';
import 'package:servicefinder/features/map/domain/usecases/get_current_location_usecase.dart';
import 'package:servicefinder/features/map/domain/usecases/get_providers_on_map_usecase.dart';
import 'package:servicefinder/features/map/domain/usecases/send_provider_location_usecase.dart';
import 'package:servicefinder/features/map/domain/usecases/subscribe_provider_locations_usecase.dart';
import 'package:servicefinder/features/map/presentation/bloc/map_bloc.dart';
import 'package:servicefinder/features/map/presentation/bloc/map_event.dart';
import 'package:servicefinder/features/map/presentation/bloc/map_state.dart';
import 'package:servicefinder/features/providers/domain/entities/provider_entity.dart';
import 'package:servicefinder/features/providers/domain/entities/provider_filter_entity.dart';
import 'package:servicefinder/features/providers/domain/usecases/get_providers_usecase.dart';

class MockGetCurrentLocationUseCase extends Mock
    implements GetCurrentLocationUseCase {}

class MockGetProvidersOnMapUseCase extends Mock
    implements GetProvidersOnMapUseCase {}

class MockGetProvidersUseCase extends Mock implements GetProvidersUseCase {}

class MockSendProviderLocationUseCase extends Mock
    implements SendProviderLocationUseCase {}

class MockSubscribeProviderLocationsUseCase extends Mock
    implements SubscribeProviderLocationsUseCase {}

class MockLocationRepository extends Mock implements LocationRepository {}

void main() {
  late MockGetCurrentLocationUseCase mockGetCurrentLocation;
  late MockGetProvidersOnMapUseCase mockGetProvidersOnMap;
  late MockGetProvidersUseCase mockGetProviders;
  late MockSendProviderLocationUseCase mockSendProviderLocation;
  late MockSubscribeProviderLocationsUseCase mockSubscribeProviderLocations;
  late MockLocationRepository mockLocationRepository;

  setUp(() {
    mockGetCurrentLocation = MockGetCurrentLocationUseCase();
    mockGetProvidersOnMap = MockGetProvidersOnMapUseCase();
    mockGetProviders = MockGetProvidersUseCase();
    mockSendProviderLocation = MockSendProviderLocationUseCase();
    mockSubscribeProviderLocations = MockSubscribeProviderLocationsUseCase();
    mockLocationRepository = MockLocationRepository();

    when(() => mockLocationRepository.providerLocationUpdates)
        .thenAnswer((_) => const Stream.empty());
  });

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const ProviderFilterEntity());
    registerFallbackValue(
      const MapAreaParams(latitude: 0, longitude: 0, radiusKm: 10),
    );
  });

  MapBloc buildBloc() => MapBloc(
        getCurrentLocationUseCase: mockGetCurrentLocation,
        getProvidersOnMapUseCase: mockGetProvidersOnMap,
        getProvidersUseCase: mockGetProviders,
        sendProviderLocationUseCase: mockSendProviderLocation,
        subscribeProviderLocationsUseCase: mockSubscribeProviderLocations,
        locationRepository: mockLocationRepository,
      );

  const tLocation = LocationEntity(latitude: 47.0, longitude: 28.8);
  const tFetchCenter = LatLng(47.0, 28.8);
  const tFilter = MapFilterEntity(radiusKm: 10);

  final tProviders = [
    const ProviderEntity(
      id: 'p1',
      name: 'Alice Plumber',
      categoryId: 'c1',
      latitude: 47.01,
      longitude: 28.81,
    ),
  ];

  const tSeedState = MapLoaded(
    userLocation: tLocation,
    providers: [],
    filter: tFilter,
    fetchCenter: tFetchCenter,
  );

  group('MapSearchSubmitted', () {
    blocTest<MapBloc, MapState>(
      'emits MapLoaded with global-search results when query is non-empty',
      build: () {
        when(() => mockGetProviders(any()))
            .thenAnswer((_) async => Right(tProviders));
        return buildBloc();
      },
      seed: () => tSeedState,
      act: (bloc) => bloc.add(const MapSearchSubmitted('plumber')),
      expect: () => [
        isA<MapLoaded>().having(
          (s) => s.filter.searchQuery,
          'searchQuery',
          'plumber',
        ),
        // providers updated after fetch
      ],
      verify: (_) {
        verify(() => mockGetProviders(any())).called(1);
        verifyNever(() => mockGetProvidersOnMap(any()));
      },
    );

    blocTest<MapBloc, MapState>(
      'emits MapLoaded with radius results when query is cleared',
      build: () {
        when(() => mockGetProvidersOnMap(any()))
            .thenAnswer((_) async => Right(tProviders));
        return buildBloc();
      },
      seed: () => tSeedState.copyWith(
        filter: const MapFilterEntity(radiusKm: 10, searchQuery: 'plumber'),
      ),
      act: (bloc) => bloc.add(const MapSearchSubmitted('')),
      expect: () => [
        isA<MapLoaded>().having(
          (s) => s.filter.searchQuery,
          'searchQuery',
          null,
        ),
      ],
      verify: (_) {
        verify(() => mockGetProvidersOnMap(any())).called(1);
        verifyNever(() => mockGetProviders(any()));
      },
    );

    blocTest<MapBloc, MapState>(
      'emits MapError when provider fetch fails',
      build: () {
        when(() => mockGetProviders(any())).thenAnswer(
          (_) async => const Left(ServerFailure(message: 'Network error')),
        );
        return buildBloc();
      },
      seed: () => tSeedState,
      act: (bloc) => bloc.add(const MapSearchSubmitted('electrician')),
      expect: () => [isA<MapError>()],
    );

    blocTest<MapBloc, MapState>(
      'does nothing when state is not MapLoaded',
      build: buildBloc,
      act: (bloc) => bloc.add(const MapSearchSubmitted('plumber')),
      expect: () => [],
    );
  });
}
