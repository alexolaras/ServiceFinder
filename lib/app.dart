import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/config/routes/app_router.dart';
import 'core/config/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/di/injection_container.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/bookings/presentation/bloc/booking_bloc.dart';
import 'features/map/presentation/bloc/map_bloc.dart';
import 'features/providers/presentation/bloc/provider_filter_cubit.dart';
import 'features/providers/presentation/bloc/provider_list_bloc.dart';
import 'features/service_categories/presentation/bloc/category_bloc.dart';

/// Root application widget.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<AuthBloc>()..add(const AuthLoginRequested(
            email: 'alex.olaras11@gmail.com',
            password: 'mock-password',
          )),
        ),
        BlocProvider(create: (_) => sl<CategoryBloc>()),
        BlocProvider(create: (_) => sl<ProviderListBloc>()),
        BlocProvider(create: (_) => sl<ProviderFilterCubit>()),
        BlocProvider(create: (_) => sl<MapBloc>()),
        BlocProvider(create: (_) => sl<BookingBloc>()),
      ],
      child: MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
