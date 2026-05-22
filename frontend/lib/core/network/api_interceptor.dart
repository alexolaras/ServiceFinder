import 'package:dio/dio.dart';
import 'dart:ui';
import '../auth/auth_event_bus.dart';
import '../config/app_config.dart';
import '../constants/api_endpoints.dart';
import '../localization/locale_cubit.dart';
import '../storage/secure_storage.dart';
import '../utils/logger.dart';

/// Dio interceptor that attaches auth headers and handles token refresh.
class ApiInterceptor extends Interceptor {
  final SecureStorage _secureStorage;
  final LocaleCubit _localeCubit;

  ApiInterceptor({
    required SecureStorage secureStorage,
    required LocaleCubit localeCubit,
  }) : _secureStorage = secureStorage,
       _localeCubit = localeCubit;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final token = await _secureStorage.getAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      final locale = _localeCubit.state ?? PlatformDispatcher.instance.locale;
      options.headers['Accept-Language'] = locale.languageCode;
    } catch (e, st) {
      AppLogger.error(e, st, 'ApiInterceptor:onRequest');
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // If the server says the authenticated user no longer exists (e.g. DB
    // was recreated), treat it the same as an expired token — force logout.
    if (err.response?.statusCode == 404 &&
        err.requestOptions.path == ApiEndpoints.profile) {
      await _clearTokens();
      AuthEventBus.emit(AuthBusEvent.forceLogout);
      return handler.next(err);
    }

    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    if (err.requestOptions.path == ApiEndpoints.refreshToken) {
      await _clearTokens();
      AuthEventBus.emit(AuthBusEvent.forceLogout);
      return handler.next(err);
    }

    // Logout returning 401 means the token was already invalid — just pass
    // through without emitting another forceLogout (that would cause a loop).
    if (err.requestOptions.path == ApiEndpoints.logout) {
      return handler.next(err);
    }

    final refreshToken = await _secureStorage.getRefreshToken();
    final accessToken = await _secureStorage.getAccessToken();
    if (refreshToken == null || accessToken == null) {
      await _clearTokens();
      AuthEventBus.emit(AuthBusEvent.forceLogout);
      return handler.next(err);
    }

    try {
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: AppConfig.baseUrl,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      final response = await refreshDio.post(
        ApiEndpoints.refreshToken,
        data: {'access_token': accessToken, 'refresh_token': refreshToken},
      );

      final newAccessToken = response.data['access_token'] as String;
      final newRefreshToken = response.data['refresh_token'] as String;

      await _secureStorage.saveAccessToken(newAccessToken);
      await _secureStorage.saveRefreshToken(newRefreshToken);

      // Retry the original request with the new access token.
      final options = err.requestOptions;
      options.headers['Authorization'] = 'Bearer $newAccessToken';

      final retryResponse = await refreshDio.fetch(options);
      return handler.resolve(retryResponse);
    } on DioException {
      await _clearTokens();
      AuthEventBus.emit(AuthBusEvent.forceLogout);
      return handler.next(err);
    } catch (e, st) {
      // PlatformException from secure storage or unexpected errors.
      AppLogger.error(e, st, 'ApiInterceptor:tokenRefresh');
      await _clearTokens();
      AuthEventBus.emit(AuthBusEvent.forceLogout);
      return handler.next(err);
    }
  }

  Future<void> _clearTokens() async {
    await _secureStorage.deleteAccessToken();
    await _secureStorage.deleteRefreshToken();
  }
}
