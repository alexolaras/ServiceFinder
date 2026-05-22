import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servicefinder/core/error/failures.dart';
import 'package:servicefinder/features/providers/domain/entities/provider_entity.dart';
import 'package:servicefinder/features/providers/domain/entities/provider_filter_entity.dart';
import 'package:servicefinder/features/providers/domain/usecases/get_nearby_providers_usecase.dart';
import 'package:servicefinder/features/providers/domain/usecases/get_providers_usecase.dart';
import 'package:servicefinder/features/providers/presentation/bloc/provider_list_bloc.dart';
import 'package:servicefinder/features/providers/presentation/bloc/provider_list_event.dart';
import 'package:servicefinder/features/providers/presentation/bloc/provider_list_state.dart';

class MockGetProvidersUseCase extends Mock implements GetProvidersUseCase {}

class MockGetNearbyProvidersUseCase extends Mock
    implements GetNearbyProvidersUseCase {}

void main() {
  late MockGetProvidersUseCase mockGetProvidersUseCase;
  late MockGetNearbyProvidersUseCase mockGetNearbyProvidersUseCase;
  late ProviderListBloc bloc;

  setUp(() {
    mockGetProvidersUseCase = MockGetProvidersUseCase();
    mockGetNearbyProvidersUseCase = MockGetNearbyProvidersUseCase();
    bloc = ProviderListBloc(
      getProvidersUseCase: mockGetProvidersUseCase,
      getNearbyProvidersUseCase: mockGetNearbyProvidersUseCase,
    );
  });

  setUpAll(() {
    registerFallbackValue(const ProviderFilterEntity());
    registerFallbackValue(const NearbyParams(
      latitude: 0,
      longitude: 0,
      radiusKm: 10,
    ));
  });

  tearDown(() => bloc.close());

  const tFilter = ProviderFilterEntity(categoryId: '1');
  final tProviders = [
    const ProviderEntity(
      id: '1',
      name: 'Test Provider',
      categoryId: '1',
      latitude: 0,
      longitude: 0,
    ),
  ];

  group('ProvidersFetchRequested', () {
    blocTest<ProviderListBloc, ProviderListState>(
      'emits [Loading, Loaded] when fetch succeeds',
      build: () {
        when(() => mockGetProvidersUseCase(any()))
            .thenAnswer((_) async => Right(tProviders));
        return bloc;
      },
      act: (bloc) =>
          bloc.add(const ProvidersFetchRequested(filter: tFilter)),
      expect: () => [
        const ProviderListLoading(),
        ProviderListLoaded(providers: tProviders),
      ],
    );

    blocTest<ProviderListBloc, ProviderListState>(
      'emits [Loading, Error] when fetch fails',
      build: () {
        when(() => mockGetProvidersUseCase(any())).thenAnswer(
          (_) async => const Left(ServerFailure(message: 'error')),
        );
        return bloc;
      },
      act: (bloc) =>
          bloc.add(const ProvidersFetchRequested(filter: tFilter)),
      expect: () => [
        const ProviderListLoading(),
        const ProviderListError(failure: ServerFailure(message: 'error')),
      ],
    );
  });
}
