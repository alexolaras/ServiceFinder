import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/auth/auth_event_bus.dart';
import 'core/config/routes/app_router.dart';
import 'core/config/routes/route_names.dart';
import 'core/config/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/di/injection_container.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/bookings/presentation/bloc/active_booking_tracking_cubit.dart';
import 'features/bookings/presentation/bloc/booking_bloc.dart';
import 'features/map/presentation/bloc/map_bloc.dart';
import 'features/providers/presentation/bloc/provider_filter_cubit.dart';
import 'features/providers/presentation/bloc/provider_list_bloc.dart';
import 'features/profile/presentation/bloc/profile_bloc.dart';
import 'features/service_categories/presentation/bloc/category_bloc.dart';

/// Root application widget.
class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AuthBloc _authBloc;
  late final StreamSubscription<AuthBusEvent> _authBusSub;
  StreamSubscription<Uri>? _deepLinkSub;

  @override
  void initState() {
    super.initState();
    _authBloc = sl<AuthBloc>()..add(const AuthCheckCachedUser());
    _authBusSub = AuthEventBus.stream.listen((event) {
      if (event == AuthBusEvent.forceLogout) {
        _authBloc.add(const AuthLogoutRequested());
      }
    });
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    final appLinks = AppLinks();
    final initialUri = await appLinks.getInitialLink();
    if (initialUri != null) _handleDeepLink(initialUri);
    _deepLinkSub = appLinks.uriLinkStream.listen(_handleDeepLink);
  }

  void _handleDeepLink(Uri uri) {
    if (uri.scheme == 'servicefinder' && uri.host == 'reset') {
      final token = uri.queryParameters['token'] ?? '';
      AppRouter.router.goNamed(
        RouteNames.resetPassword,
        queryParameters: {'token': token},
      );
    }
  }

  @override
  void dispose() {
    _deepLinkSub?.cancel();
    _authBusSub.cancel();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider(create: (_) => sl<CategoryBloc>()),
        BlocProvider(create: (_) => sl<ProviderListBloc>()),
        BlocProvider(create: (_) => sl<ProviderFilterCubit>()),
        BlocProvider(create: (_) => sl<MapBloc>()),
        BlocProvider(create: (_) => sl<BookingBloc>()),
        BlocProvider(
          create: (_) =>
              sl<ActiveBookingTrackingCubit>()..load(),
        ),
        BlocProvider(create: (_) => sl<ProfileBloc>()),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthUnauthenticated) {
            AppRouter.router.go('/login');
          }
        },
        child: MaterialApp.router(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          routerConfig: AppRouter.router,
        ),
      ),
    );
  }
}
