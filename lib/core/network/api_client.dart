import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../constants/app_constants.dart';
import 'api_interceptor.dart';

/// Configures and provides the singleton [Dio] HTTP client.
class ApiClient {
  final Dio dio;

  ApiClient({required ApiInterceptor interceptor})
      : dio = Dio(
          BaseOptions(
            baseUrl: AppConfig.baseUrl,
            connectTimeout: AppConstants.connectionTimeout,
            receiveTimeout: AppConstants.receiveTimeout,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        ) {
    dio.interceptors.addAll([
      interceptor,
      if (AppConfig.isDevelopment)
        LogInterceptor(
          requestBody: true,
          responseBody: true,
        ),
    ]);
  }
}
