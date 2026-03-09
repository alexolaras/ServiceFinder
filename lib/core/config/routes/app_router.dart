import 'package:go_router/go_router.dart';
import 'route_names.dart';
import '../../../features/auth/presentation/pages/login_page.dart';
import '../../../features/auth/presentation/pages/register_page.dart';
import '../../../features/bookings/presentation/pages/booking_form_page.dart';
import '../../../features/bookings/presentation/pages/booking_list_page.dart';
import '../../../features/map/presentation/pages/map_page.dart';
import '../../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../../features/profile/presentation/pages/user_profile_page.dart';
import '../../../features/providers/presentation/pages/provider_detail_page.dart';
import '../../../features/providers/presentation/pages/provider_list_page.dart';
import '../../../features/service_categories/presentation/pages/category_selection_page.dart';

/// Application router configuration using GoRouter.
class AppRouter {
  const AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/', // TODO: restore to '/login' once backend is ready
    routes: [
      // ── Auth ──
      GoRoute(
        path: '/login',
        name: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        name: RouteNames.register,
        builder: (context, state) => const RegisterPage(),
      ),

      // ── Home / Category selection ──
      GoRoute(
        path: '/',
        name: RouteNames.categorySelection,
        builder: (context, state) => const CategorySelectionPage(),
        routes: [
          // Nested: providers list for a selected category
          GoRoute(
            path: 'providers',
            name: RouteNames.providerList,
            builder: (context, state) {
              final categoryId = state.uri.queryParameters['categoryId'] ?? '';
              return ProviderListPage(categoryId: categoryId);
            },
            routes: [
              GoRoute(
                path: ':providerId',
                name: RouteNames.providerDetail,
                builder: (context, state) {
                  final providerId = state.pathParameters['providerId'] ?? '';
                  return ProviderDetailPage(providerId: providerId);
                },
              ),
            ],
          ),

          // Nested: map view
          GoRoute(
            path: 'map',
            name: RouteNames.map,
            builder: (context, state) => const MapPage(),
          ),
        ],
      ),

      // ── Bookings ──
      GoRoute(
        path: '/bookings',
        name: RouteNames.bookingList,
        builder: (context, state) => const BookingListPage(),
      ),
      GoRoute(
        path: '/bookings/new',
        name: RouteNames.bookingForm,
        builder: (context, state) {
          final providerId = state.uri.queryParameters['providerId'] ?? '';
          return BookingFormPage(providerId: providerId);
        },
      ),

      // ── Profile ──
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
  );
}
