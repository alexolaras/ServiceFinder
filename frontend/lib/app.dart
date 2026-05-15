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
import 'core/notifications/push_notification_service.dart';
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
  late final PushNotificationService _pushService;
  StreamSubscription<Uri>? _deepLinkSub;
  bool _pushRegistered = false;

  @override
  void initState() {
    super.initState();
    _authBloc = sl<AuthBloc>()..add(const AuthCheckCachedUser());
    _authBusSub = AuthEventBus.stream.listen((event) {
      if (event == AuthBusEvent.forceLogout) {
        _authBloc.add(const AuthLogoutRequested());
      }
    });
    _pushService = sl<PushNotificationService>();
    _pushService.onNotificationTap = _handleNotificationTap;
    _pushService.init();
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

  void _handleNotificationTap(Map<String, String> data) {
    final type = data['type'];
    switch (type) {
      case 'message':
        final conversationId = data['conversation_id'];
        if (conversationId != null && conversationId.isNotEmpty) {
          AppRouter.router.pushNamed(
            RouteNames.chat,
            pathParameters: {'conversationId': conversationId},
          );
        }
        break;
      case 'booking_created':
      case 'booking_cancelled_by_customer':
        AppRouter.router.goNamed(RouteNames.manageBookings);
        break;
      case 'booking_confirmed':
      case 'booking_cancelled_by_provider':
      case 'booking_in_progress':
      case 'booking_completed':
      case 'booking_reminder':
        AppRouter.router.goNamed(RouteNames.bookingList);
        break;
      case 'review_created':
        AppRouter.router.goNamed(RouteNames.profile);
        break;
    }
  }

  Future<void> _handleAuthStateChange(AuthState state) async {
    if (state is AuthAuthenticated && !_pushRegistered) {
      _pushRegistered = true;
      await _pushService.registerWithBackend();
    } else if (state is AuthUnauthenticated && _pushRegistered) {
      _pushRegistered = false;
      await _pushService.unregisterFromBackend();
    }
  }

  @override
  void dispose() {
    _deepLinkSub?.cancel();
    _authBusSub.cancel();
    _pushService.dispose();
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
          _handleAuthStateChange(state);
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
