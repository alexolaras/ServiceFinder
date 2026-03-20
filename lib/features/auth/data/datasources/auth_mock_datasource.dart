import '../../../../core/mock_data/mock_user.dart';
import '../models/token_model.dart';
import '../models/user_model.dart';
import 'auth_remote_datasource.dart';

class AuthMockDataSource implements AuthRemoteDataSource {
  @override
  Future<({UserModel user, TokenModel tokens})> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return (
      user: MockUser.current,
      tokens: const TokenModel(
        accessToken: 'mock-access-token',
        refreshToken: 'mock-refresh-token',
      ),
    );
  }

  @override
  Future<({UserModel user, TokenModel tokens})> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return (
      user: MockUser.current,
      tokens: const TokenModel(
        accessToken: 'mock-access-token',
        refreshToken: 'mock-refresh-token',
      ),
    );
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 100));
  }
}
