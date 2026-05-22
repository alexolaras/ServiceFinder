import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/auth/auth_event_bus.dart';
import 'core/config/routes/app_router.dart';
import 'core/config/routes/route_names.dart';
import 'core/config/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/di/injection_container.dart';
import 'core/localization/locale_cubit.dart';
import 'core/notifications/push_notification_service.dart';
import 'l10n/generated/app_localizations.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/bookings/data/datasources/booking_signalr_service.dart';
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

class _AppState extends State<App> with WidgetsBindingObserver {
  late final AuthBloc _authBloc;
  late final LocaleCubit _localeCubit;
  late final StreamSubscription<AuthBusEvent> _authBusSub;
  late final StreamSubscription<AuthState> _authStateSub;
  late final PushNotificationService _pushService;
  late final BookingSignalRService _bookingSignalR;
  StreamSubscription<Uri>? _deepLinkSub;
  bool _pushRegistered = false;
  bool _signalRConnected = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _authBloc = sl<AuthBloc>();
    _localeCubit = sl<LocaleCubit>()..bootstrap();
    _authStateSub = _authBloc.stream.listen(_handleAuthStateChange);
    _authBloc.add(const AuthCheckCachedUser());
    _authBusSub = AuthEventBus.stream.listen((event) {
      if (event == AuthBusEvent.forceLogout) {
        _authBloc.add(const AuthLogoutRequested());
      }
    });
    _pushService = sl<PushNotificationService>();
    _pushService.onNotificationTap = _handleNotificationTap;
    _bookingSignalR = sl<BookingSignalRService>();
    _initDeepLinks();
    // Init push service before reacting to auth state, so registerWithBackend
    // runs after FCM listeners and notification channel are ready.
    _pushService.init().whenComplete(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleAuthStateChange(_authBloc.state);
      });
    });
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
    if (state is AuthAuthenticated) {
      if (!_pushRegistered) {
        _pushRegistered = true;
        await _pushService.registerWithBackend();
      }
      if (!_signalRConnected) {
        _signalRConnected = true;
        await _bookingSignalR.connect();
      }
    } else if (state is AuthUnauthenticated) {
      if (_pushRegistered) {
        _pushRegistered = false;
        await _pushService.unregisterFromBackend();
      }
      if (_signalRConnected) {
        _signalRConnected = false;
        await _bookingSignalR.disconnect();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _signalRConnected &&
        !_bookingSignalR.isConnected) {
      _bookingSignalR.connect();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _deepLinkSub?.cancel();
    _authBusSub.cancel();
    _authStateSub.cancel();
    _pushService.dispose();
    _bookingSignalR.dispose();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider.value(value: _localeCubit),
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
        child: BlocBuilder<LocaleCubit, Locale?>(
          builder: (context, locale) => MaterialApp.router(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            routerConfig: AppRouter.router,
            locale: locale,
            supportedLocales: LocaleCubit.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            localeResolutionCallback: (deviceLocale, supported) {
              if (locale != null) return locale;
              for (final s in supported) {
                if (s.languageCode == deviceLocale?.languageCode) return s;
              }
              return LocaleCubit.fallbackLocale;
            },
          ),
        ),
      ),
    );
  }
}
