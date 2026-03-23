import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart';
import 'core/di/injection_container.dart';
import 'core/utils/app_bloc_observer.dart';
import 'core/utils/logger.dart';

Future<void> main() async {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (details) {
        AppLogger.error(
          details.exception,
          details.stack,
          'FlutterError',
        );
        if (kDebugMode) {
          FlutterError.presentError(details);
        }
      };

      if (kReleaseMode) {
        ErrorWidget.builder = (details) => const Material(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Something went wrong.\nPlease restart the app.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            );
      }

      Bloc.observer = AppBlocObserver();

      await initDependencies();
      runApp(const App());
    },
    (error, stackTrace) {
      AppLogger.error(error, stackTrace, 'UncaughtZoneError');
    },
  );
}
