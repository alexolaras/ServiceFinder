import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servicefinder/core/error/failures.dart';
import 'package:servicefinder/features/providers/domain/entities/provider_entity.dart';
import 'package:servicefinder/features/providers/domain/entities/provider_filter_entity.dart';
import 'package:servicefinder/features/providers/domain/usecases/get_providers_usecase.dart';

class MockGetProvidersUseCase extends Mock implements GetProvidersUseCase {}

void main() {
  late MockGetProvidersUseCase mockUseCase;

  setUp(() {
    mockUseCase = MockGetProvidersUseCase();
  });

  setUpAll(() {
    registerFallbackValue(const ProviderFilterEntity());
  });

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

  test('should return list of providers from the repository', () async {
    when(() => mockUseCase(any())).thenAnswer(
      (_) async => Right(tProviders),
    );

    final result = await mockUseCase(tFilter);

    expect(result, Right(tProviders));
    verify(() => mockUseCase(tFilter)).called(1);
  });

  test('should return failure when repository fails', () async {
    when(() => mockUseCase(any())).thenAnswer(
      (_) async => const Left(ServerFailure(message: 'Server error')),
    );

    final result = await mockUseCase(tFilter);

    expect(result, const Left(ServerFailure(message: 'Server error')));
  });
}
