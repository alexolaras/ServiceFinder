import 'dart:convert';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/storage/secure_storage.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheUser(UserModel user);
  Future<UserModel> getCachedUser();
  Future<void> cacheTokens({
    required String accessToken,
    required String refreshToken,
  });
  Future<void> clearAuthData();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final LocalStorage _localStorage;
  final SecureStorage _secureStorage;

  AuthLocalDataSourceImpl({
    required LocalStorage localStorage,
    required SecureStorage secureStorage,
  })  : _localStorage = localStorage,
        _secureStorage = secureStorage;

  @override
  Future<void> cacheUser(UserModel user) async {
    await _localStorage.setString(
      AppConstants.cachedUserKey,
      json.encode(user.toJson()),
    );
  }

  @override
  Future<UserModel> getCachedUser() async {
    final jsonString = _localStorage.getString(AppConstants.cachedUserKey);
    if (jsonString == null) {
      throw const CacheException(message: 'No cached user found');
    }
    return UserModel.fromJson(
      json.decode(jsonString) as Map<String, dynamic>,
    );
  }

  @override
  Future<void> cacheTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _secureStorage.saveAccessToken(accessToken),
      _secureStorage.saveRefreshToken(refreshToken),
    ]);
  }

  @override
  Future<void> clearAuthData() async {
    await Future.wait([
      _localStorage.remove(AppConstants.cachedUserKey),
      _secureStorage.clearAll(),
    ]);
  }
}
