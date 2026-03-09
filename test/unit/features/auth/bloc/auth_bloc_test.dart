import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servicefinder/core/error/failures.dart';
import 'package:servicefinder/core/usecases/usecase.dart';
import 'package:servicefinder/features/auth/domain/entities/user_entity.dart';
import 'package:servicefinder/features/auth/domain/usecases/get_cached_user_usecase.dart';
import 'package:servicefinder/features/auth/domain/usecases/login_usecase.dart';
import 'package:servicefinder/features/auth/domain/usecases/logout_usecase.dart';
import 'package:servicefinder/features/auth/domain/usecases/register_usecase.dart';
import 'package:servicefinder/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:servicefinder/features/auth/presentation/bloc/auth_event.dart';
import 'package:servicefinder/features/auth/presentation/bloc/auth_state.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}

class MockRegisterUseCase extends Mock implements RegisterUseCase {}

class MockLogoutUseCase extends Mock implements LogoutUseCase {}

class MockGetCachedUserUseCase extends Mock implements GetCachedUserUseCase {}

void main() {
  late MockLoginUseCase mockLogin;
  late MockRegisterUseCase mockRegister;
  late MockLogoutUseCase mockLogout;
  late MockGetCachedUserUseCase mockGetCachedUser;
  late AuthBloc bloc;

  setUp(() {
    mockLogin = MockLoginUseCase();
    mockRegister = MockRegisterUseCase();
    mockLogout = MockLogoutUseCase();
    mockGetCachedUser = MockGetCachedUserUseCase();
    bloc = AuthBloc(
      loginUseCase: mockLogin,
      registerUseCase: mockRegister,
      logoutUseCase: mockLogout,
      getCachedUserUseCase: mockGetCachedUser,
    );
  });

  setUpAll(() {
    registerFallbackValue(const LoginParams(email: '', password: ''));
    registerFallbackValue(
        const RegisterParams(name: '', email: '', password: ''));
    registerFallbackValue(const NoParams());
  });

  tearDown(() => bloc.close());

  const tUser = UserEntity(id: '1', name: 'Test', email: 'test@test.com');

  group('AuthLoginRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [Loading, Authenticated] on success',
      build: () {
        when(() => mockLogin(any()))
            .thenAnswer((_) async => const Right(tUser));
        return bloc;
      },
      act: (b) => b.add(const AuthLoginRequested(
        email: 'test@test.com',
        password: 'password',
      )),
      expect: () => [
        const AuthLoading(),
        const AuthAuthenticated(user: tUser),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [Loading, Error] on failure',
      build: () {
        when(() => mockLogin(any())).thenAnswer(
          (_) async => const Left(ServerFailure(message: 'Invalid')),
        );
        return bloc;
      },
      act: (b) => b.add(const AuthLoginRequested(
        email: 'test@test.com',
        password: 'wrong',
      )),
      expect: () => [
        const AuthLoading(),
        const AuthError(message: 'Invalid'),
      ],
    );
  });
}
