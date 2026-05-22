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
import 'package:servicefinder/features/auth/domain/usecases/forgot_password_usecase.dart';
import 'package:servicefinder/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:servicefinder/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:servicefinder/features/auth/presentation/bloc/auth_event.dart';
import 'package:servicefinder/features/auth/presentation/bloc/auth_state.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}

class MockRegisterUseCase extends Mock implements RegisterUseCase {}

class MockLogoutUseCase extends Mock implements LogoutUseCase {}

class MockGetCachedUserUseCase extends Mock implements GetCachedUserUseCase {}

class MockForgotPasswordUseCase extends Mock implements ForgotPasswordUseCase {}

class MockResetPasswordUseCase extends Mock implements ResetPasswordUseCase {}

void main() {
  late MockLoginUseCase mockLogin;
  late MockRegisterUseCase mockRegister;
  late MockLogoutUseCase mockLogout;
  late MockGetCachedUserUseCase mockGetCachedUser;
  late MockForgotPasswordUseCase mockForgotPassword;
  late MockResetPasswordUseCase mockResetPassword;
  late AuthBloc bloc;

  setUp(() {
    mockLogin = MockLoginUseCase();
    mockRegister = MockRegisterUseCase();
    mockLogout = MockLogoutUseCase();
    mockGetCachedUser = MockGetCachedUserUseCase();
    mockForgotPassword = MockForgotPasswordUseCase();
    mockResetPassword = MockResetPasswordUseCase();
    bloc = AuthBloc(
      loginUseCase: mockLogin,
      registerUseCase: mockRegister,
      logoutUseCase: mockLogout,
      getCachedUserUseCase: mockGetCachedUser,
      forgotPasswordUseCase: mockForgotPassword,
      resetPasswordUseCase: mockResetPassword,
    );
  });

  setUpAll(() {
    registerFallbackValue(const LoginParams(email: '', password: ''));
    registerFallbackValue(
        const RegisterParams(name: '', email: '', password: ''));
    registerFallbackValue(const NoParams());
    registerFallbackValue(const ForgotPasswordParams(email: ''));
    registerFallbackValue(
        const ResetPasswordParams(token: '', newPassword: ''));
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
        const AuthError(failure: ServerFailure(message: 'Invalid')),
      ],
    );
  });

  group('AuthForgotPasswordRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [Loading, ForgotPasswordEmailSent] on success',
      build: () {
        when(() => mockForgotPassword(any()))
            .thenAnswer((_) async => Right<Failure, void>(null));
        return bloc;
      },
      act: (b) => b.add(
        const AuthForgotPasswordRequested(email: 'user@test.com'),
      ),
      expect: () => [
        const AuthLoading(),
        const AuthForgotPasswordEmailSent(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [Loading, Error] on failure',
      build: () {
        when(() => mockForgotPassword(any())).thenAnswer(
          (_) async =>
              const Left(ServerFailure(message: 'Something went wrong')),
        );
        return bloc;
      },
      act: (b) => b.add(
        const AuthForgotPasswordRequested(email: 'user@test.com'),
      ),
      expect: () => [
        const AuthLoading(),
        const AuthError(failure: ServerFailure(message: 'Something went wrong')),
      ],
    );
  });

  group('AuthResetPasswordRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [Loading, PasswordResetSuccess] on success',
      build: () {
        when(() => mockResetPassword(any()))
            .thenAnswer((_) async => Right<Failure, void>(null));
        return bloc;
      },
      act: (b) => b.add(
        const AuthResetPasswordRequested(
          token: 'valid-token-abc',
          newPassword: 'newPass123',
        ),
      ),
      expect: () => [
        const AuthLoading(),
        const AuthPasswordResetSuccess(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [Loading, Error] on failure',
      build: () {
        when(() => mockResetPassword(any())).thenAnswer(
          (_) async =>
              const Left(ServerFailure(message: 'Invalid or expired reset link.')),
        );
        return bloc;
      },
      act: (b) => b.add(
        const AuthResetPasswordRequested(
          token: 'bad-token',
          newPassword: 'newPass123',
        ),
      ),
      expect: () => [
        const AuthLoading(),
        const AuthError(
            failure: ServerFailure(message: 'Invalid or expired reset link.')),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [Loading, Error] with validation errors on 422 response',
      build: () {
        when(() => mockResetPassword(any())).thenAnswer(
          (_) async => const Left(
            ServerFailure(
              message: 'Validation failed',
              statusCode: 422,
              validationErrors: {
                'NewPassword': ['Password must be at least 6 characters.'],
              },
            ),
          ),
        );
        return bloc;
      },
      act: (b) => b.add(
        const AuthResetPasswordRequested(
          token: 'valid-token',
          newPassword: 'ab',
        ),
      ),
      expect: () => [
        const AuthLoading(),
        const AuthError(
          failure: ServerFailure(
            message: 'Validation failed',
            statusCode: 422,
            validationErrors: {
              'NewPassword': ['Password must be at least 6 characters.'],
            },
          ),
          validationErrors: {
            'NewPassword': ['Password must be at least 6 characters.'],
          },
        ),
      ],
    );
  });
}
