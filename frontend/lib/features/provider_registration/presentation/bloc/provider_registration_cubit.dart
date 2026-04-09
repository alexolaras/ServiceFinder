import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../auth/data/datasources/auth_local_datasource.dart';
import '../../../auth/data/models/user_model.dart';
import '../../domain/entities/create_provider_params.dart';
import '../../domain/entities/my_provider_entity.dart';
import '../../domain/usecases/create_provider_usecase.dart';

// ── State ──

abstract class ProviderRegistrationState extends Equatable {
  const ProviderRegistrationState();

  @override
  List<Object?> get props => [];
}

class ProviderRegistrationInitial extends ProviderRegistrationState {}

class ProviderRegistrationLoading extends ProviderRegistrationState {}

class ProviderRegistrationSuccess extends ProviderRegistrationState {
  final MyProviderEntity provider;

  const ProviderRegistrationSuccess({required this.provider});

  @override
  List<Object?> get props => [provider];
}

class ProviderRegistrationError extends ProviderRegistrationState {
  final String message;
  final Map<String, List<String>>? validationErrors;

  const ProviderRegistrationError({
    required this.message,
    this.validationErrors,
  });

  @override
  List<Object?> get props => [message, validationErrors];
}

// ── Cubit ──

class ProviderRegistrationCubit extends Cubit<ProviderRegistrationState> {
  final CreateProviderUseCase _createProviderUseCase;
  final SecureStorage _secureStorage;
  final AuthLocalDataSource _authLocalDataSource;

  ProviderRegistrationCubit({
    required CreateProviderUseCase createProviderUseCase,
    required SecureStorage secureStorage,
    required AuthLocalDataSource authLocalDataSource,
  })  : _createProviderUseCase = createProviderUseCase,
        _secureStorage = secureStorage,
        _authLocalDataSource = authLocalDataSource,
        super(ProviderRegistrationInitial());

  Future<void> submit(CreateProviderParams params) async {
    emit(ProviderRegistrationLoading());
    final result = await _createProviderUseCase(params);
    await result.fold(
      (failure) async {
        emit(ProviderRegistrationError(
          message: failure.message,
          validationErrors:
              failure is ServerFailure ? failure.validationErrors : null,
        ));
      },
      (data) async {
        // Save new tokens
        await _secureStorage.saveAccessToken(data.accessToken);
        await _secureStorage.saveRefreshToken(data.refreshToken);

        // Update cached user with new role
        try {
          final cachedUser = await _authLocalDataSource.getCachedUser();
          final updatedUser = UserModel(
            id: cachedUser.id,
            name: cachedUser.name,
            email: cachedUser.email,
            phone: cachedUser.phone,
            avatarUrl: cachedUser.avatarUrl,
            role: 'Provider',
          );
          await _authLocalDataSource.cacheUser(updatedUser);
        } catch (_) {
          // Cache update is best-effort; the AuthCheckCachedUser will refresh
        }

        emit(ProviderRegistrationSuccess(provider: data.provider));
      },
    );
  }
}
