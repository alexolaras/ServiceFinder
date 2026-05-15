import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';


abstract final class AppLogger {
  static void error(Object error, StackTrace? stackTrace, [String? tag]) {
    if (!kDebugMode) return;

    developer.log(
      error.toString(),
      name: tag ?? 'AppError',
      error: error,
      stackTrace: stackTrace,
      level: 1000,
    );
  }

  static void warning(String message, [String? tag]) {
    if (!kDebugMode) return;

    developer.log(
      message,
      name: tag ?? 'AppWarning',
      level: 900,
    );
  }

  static void info(String message, [String? tag]) {
    if (!kDebugMode) return;

    developer.log(
      message,
      name: tag ?? 'AppInfo',
      level: 800,
    );
  }
}
