import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Minimal logging utility gated on debug/dev mode.
///
/// In release builds, all methods are no-ops.
/// Wire Crashlytics / Sentry here when ready for production observability.
abstract final class AppLogger {
  /// Logs an error with optional [stackTrace] and [tag].
  ///
  /// In production, this is where you would forward to Crashlytics / Sentry:
  ///   FirebaseCrashlytics.instance.recordError(error, stackTrace);
  static void error(Object error, StackTrace? stackTrace, [String? tag]) {
    if (!kDebugMode) return;

    developer.log(
      error.toString(),
      name: tag ?? 'AppError',
      error: error,
      stackTrace: stackTrace,
      level: 1000, // severe
    );
  }

  /// Logs a non-fatal warning in debug mode.
  static void warning(String message, [String? tag]) {
    if (!kDebugMode) return;

    developer.log(
      message,
      name: tag ?? 'AppWarning',
      level: 900, // warning
    );
  }
}
