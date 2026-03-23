import 'package:flutter_bloc/flutter_bloc.dart';

import 'logger.dart';

/// Routes uncaught BLoC/Cubit errors through [AppLogger].
///
/// Without this observer, exceptions thrown inside event handlers
/// are silently swallowed by flutter_bloc.
class AppBlocObserver extends BlocObserver {
  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    AppLogger.error(error, stackTrace, 'Bloc:${bloc.runtimeType}');
    super.onError(bloc, error, stackTrace);
  }
}
