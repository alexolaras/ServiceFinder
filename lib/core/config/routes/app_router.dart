import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'route_names.dart';
import 'main_shell.dart';
import '../../../features/auth/presentation/pages/login_page.dart';
import '../../../features/bookings/presentation/pages/booking_form_page.dart';
import '../../../features/bookings/presentation/pages/booking_list_page.dart';
import '../../../features/map/presentation/pages/map_page.dart';
import '../../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../../features/profile/presentation/pages/user_profile_page.dart';
import '../../../features/providers/presentation/pages/provider_detail_page.dart';
import '../../../features/providers/presentation/pages/provider_list_page.dart';
import '../../../features/service_categories/presentation/pages/category_selection_page.dart';

class AppRouter {
  const AppRouter._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/login',
        name: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),

      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: RouteNames.home,
                builder: (context, state) => const CategorySelectionPage(),
                routes: [
                  GoRoute(
                    path: 'providers',
                    name: RouteNames.providerList,
                    builder: (context, state) {
                      final categoryId =
                          state.uri.queryParameters['categoryId'] ?? '';
                      return ProviderListPage(categoryId: categoryId);
                    },
                    routes: [
                      GoRoute(
                        path: ':providerId',
                        name: RouteNames.providerDetail,
                        builder: (context, state) {
                          final providerId =
                              state.pathParameters['providerId'] ?? '';
                          return ProviderDetailPage(providerId: providerId);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/map',
                name: RouteNames.map,
                builder: (context, state) => const MapPage(),
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bookings',
                name: RouteNames.bookingList,
                builder: (context, state) => const BookingListPage(),
                routes: [
                  GoRoute(
                    path: 'new',
                    name: RouteNames.bookingForm,
                    builder: (context, state) {
                      final providerId =
                          state.uri.queryParameters['providerId'] ?? '';
                      return BookingFormPage(providerId: providerId);
                    },
                  ),
                ],
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: RouteNames.profile,
                builder: (context, state) => const UserProfilePage(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    name: RouteNames.editProfile,
                    builder: (context, state) => const EditProfilePage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
