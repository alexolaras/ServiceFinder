import 'package:dio/dio.dart';

import '../error/exceptions.dart';
import '../utils/logger.dart';

/// Centralized Dio exception handler.
/// Every remote data source should call this in its catch block.
/// Return type is [Never] — this function always throws.
Never handleDioException(Object error, [StackTrace? stackTrace]) {
  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.badResponse:
        final response = error.response;
        final statusCode = response?.statusCode;
        final data = response?.data;

        String message = _fallbackMessageForStatus(statusCode);
        Map<String, List<String>>? validationErrors;

        if (data is Map<String, dynamic>) {
          // Parse RFC 7807 ProblemDetails
          if (data['detail'] is String) {
            message = data['detail'] as String;
          }

          // Parse field-level validation errors
          if (data['errors'] is Map<String, dynamic>) {
            final errorsMap = data['errors'] as Map<String, dynamic>;
            validationErrors = errorsMap.map(
              (key, value) => MapEntry(
                key,
                (value is List)
                    ? value.map((e) => e.toString()).toList()
                    : [value.toString()],
              ),
            );
          }
        }

        throw ServerException(
          message: message,
          statusCode: statusCode,
          validationErrors: validationErrors,
        );

      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        throw const NetworkException();

      case DioExceptionType.cancel:
        throw const ServerException(message: 'Request was cancelled.');

      case DioExceptionType.badCertificate:
        throw const ServerException(message: 'Secure connection failed.');

      case DioExceptionType.unknown:
        throw const NetworkException();
    }
  }

  // Non-DioException (e.g., JSON parse error, type cast error, null error)
  AppLogger.error(error, stackTrace, 'DioHandler:NonDioError');
  throw const ServerException(
    message: 'Something went wrong. Please try again.',
  );
}

String _fallbackMessageForStatus(int? statusCode) {
  if (statusCode == null) return 'An unexpected error occurred.';

  return switch (statusCode) {
    400 => 'Invalid request. Please check your input.',
    401 => 'Session expired. Please log in again.',
    403 => 'You do not have permission to perform this action.',
    404 => 'The requested resource was not found.',
    409 => 'This action conflicts with the current state.',
    422 => 'The provided data is invalid.',
    429 => 'Too many requests. Please try again later.',
    >= 500 => 'Server error. Please try again later.',
    _ => 'An unexpected error occurred.',
  };
}
