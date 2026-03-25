import 'package:flutter_bloc/flutter_bloc.dart';

import 'logger.dart';

class AppBlocObserver extends BlocObserver {
  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    AppLogger.error(error, stackTrace, 'Bloc:${bloc.runtimeType}');
    super.onError(bloc, error, stackTrace);
  }
}
