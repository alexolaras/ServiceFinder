import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/dio_exception_handler.dart';
import '../models/token_model.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<({UserModel user, TokenModel tokens})> login({
    required String email,
    required String password,
  });

  Future<({UserModel user, TokenModel tokens})> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> logout();

  Future<void> forgotPassword({required String email});

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient _apiClient;

  AuthRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  @override
  Future<({UserModel user, TokenModel tokens})> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      );

      return (
        user: UserModel.fromJson(response.data['user'] as Map<String, dynamic>),
        tokens:
            TokenModel.fromJson(response.data['tokens'] as Map<String, dynamic>),
      );
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<({UserModel user, TokenModel tokens})> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.register,
        data: {'name': name, 'email': email, 'password': password},
      );

      return (
        user: UserModel.fromJson(response.data['user'] as Map<String, dynamic>),
        tokens:
            TokenModel.fromJson(response.data['tokens'] as Map<String, dynamic>),
      );
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _apiClient.dio.post(ApiEndpoints.logout);
    } catch (e, st) {
      handleDioException(e, st);
    }
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    try {
      await _apiClient.dio.post(
        ApiEndpoints.forgotPassword,
        data: {'email': email},
      );
    } catch (e, st) {
      handleDioException(e, st);
    }
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      await _apiClient.dio.post(
        ApiEndpoints.resetPassword,
        data: {'token': token, 'new_password': newPassword},
      );
    } catch (e, st) {
      handleDioException(e, st);
    }
  }
}
