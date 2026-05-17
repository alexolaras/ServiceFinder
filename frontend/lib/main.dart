import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/di/injection_container.dart';
import 'core/notifications/push_notification_service.dart';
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

      await AppConfig.load();

      try {
        await Firebase.initializeApp();
        FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      } catch (e, st) {
        AppLogger.error(e, st, 'FirebaseInit');
      }

      await initDependencies();
      runApp(const App());
    },
    (error, stackTrace) {
      AppLogger.error(error, stackTrace, 'UncaughtZoneError');
    },
  );
}
