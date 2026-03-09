import 'package:dio/dio.dart';
import '../storage/secure_storage.dart';

/// Dio interceptor that attaches auth headers and handles token refresh.
class ApiInterceptor extends Interceptor {
  final SecureStorage _secureStorage;

  ApiInterceptor({required SecureStorage secureStorage})
      : _secureStorage = secureStorage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // TODO: Handle 401 → token refresh logic
    handler.next(err);
  }
}
