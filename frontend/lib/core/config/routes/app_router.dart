import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../di/injection_container.dart';
import '../../../features/providers/presentation/bloc/provider_detail_cubit.dart';
import '../../../features/messages/presentation/bloc/conversations_bloc.dart';
import '../../../features/messages/presentation/bloc/chat_bloc.dart';
import 'route_names.dart';
import 'main_shell.dart';
import '../../../features/auth/presentation/pages/login_page.dart';
import '../../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../../features/auth/presentation/pages/reset_password_page.dart';
import '../../../features/bookings/domain/entities/booking_entity.dart';
import '../../../features/bookings/presentation/bloc/provider_booking_bloc.dart';
import '../../../features/bookings/presentation/pages/booking_details_page.dart';
import '../../../features/bookings/presentation/pages/booking_form_page.dart';
import '../../../features/bookings/presentation/pages/booking_list_page.dart';
import '../../../features/bookings/presentation/pages/provider_booking_list_page.dart';
import '../../../features/map/presentation/pages/map_page.dart';
import '../../../features/service_categories/presentation/bloc/category_bloc.dart';
import '../../../features/service_categories/presentation/bloc/category_event.dart';
import '../../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../../features/profile/presentation/pages/user_profile_page.dart';
import '../../../features/provider_registration/domain/entities/my_provider_entity.dart';
import '../../../features/provider_registration/presentation/bloc/provider_registration_cubit.dart';
import '../../../features/provider_registration/presentation/pages/become_provider_page.dart';
import '../../../features/provider_registration/presentation/pages/edit_provider_profile_page.dart';
import '../../../features/provider_registration/presentation/pages/manage_availability_page.dart';
import '../../../features/provider_registration/presentation/pages/manage_services_page.dart';
import '../../../features/providers/domain/entities/provider_entity.dart';
import '../../../features/providers/domain/entities/service_entity.dart';
import '../../../features/providers/presentation/pages/provider_detail_page.dart';
import '../../../features/messages/domain/entities/conversation_entity.dart';
import '../../../features/messages/presentation/pages/chat_page.dart';
import '../../../features/messages/presentation/pages/messages_page.dart';
import '../../../features/providers/presentation/pages/provider_list_page.dart';
import '../../../features/service_categories/presentation/pages/category_selection_page.dart';

class AppRouter {
  const AppRouter._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    // GoRouter also receives custom-scheme deep links as the initial route and
    // can't match them — app_links handles the actual navigation in App._handleDeepLink.
    onException: (context, state, router) {
      if (state.uri.scheme != 'servicefinder') {
        router.go('/login');
      }
    },
    routes: [
      GoRoute(
        path: '/login',
        name: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: RouteNames.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/reset-password',
        name: RouteNames.resetPassword,
        builder: (context, state) {
          final token = state.uri.queryParameters['token'] ?? '';
          return ResetPasswordPage(token: token);
        },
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
                      final searchQuery =
                          state.uri.queryParameters['searchQuery'];
                      return ProviderListPage(
                        categoryId: categoryId,
                        searchQuery: searchQuery,
                      );
                    },
                    routes: [
                      GoRoute(
                        path: ':providerId',
                        name: RouteNames.providerDetail,
                        builder: (context, state) {
                          final providerId =
                              state.pathParameters['providerId'] ?? '';
                          return BlocProvider(
                            create: (_) => sl<ProviderDetailCubit>(),
                            child: ProviderDetailPage(providerId: providerId),
                          );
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
                builder: (context, state) {
                  final providerId =
                      state.uri.queryParameters['providerId'];
                  final initialProvider = state.extra is ProviderEntity
                      ? state.extra as ProviderEntity
                      : null;
                  return BlocProvider(
                    create: (_) => sl<CategoryBloc>()
                      ..add(const CategoriesFetchRequested()),
                    child: MapPage(
                      initialProviderId: providerId,
                      initialProvider: initialProvider,
                    ),
                  );
                },
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/messages',
                name: RouteNames.messages,
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<ConversationsBloc>(),
                  child: const MessagesPage(),
                ),
                routes: [
                  GoRoute(
                    path: ':conversationId',
                    name: RouteNames.chat,
                    builder: (context, state) {
                      final conversationId =
                          state.pathParameters['conversationId'] ?? '';
                      final conversation = state.extra as ConversationEntity?;
                      return BlocProvider(
                        create: (_) => sl<ChatBloc>(),
                        child: ChatPage(
                          conversationId: conversationId,
                          conversation: conversation,
                        ),
                      );
                    },
                  ),
                ],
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
                      final extra = state.extra as Map<String, dynamic>?;
                      final availability =
                          (extra?['availability'] as Map<String, List<String>>?) ??
                          const <String, List<String>>{};
                      final services =
                          (extra?['services'] as List<ServiceEntity>?) ??
                          const <ServiceEntity>[];
                      return BookingFormPage(
                        key: ValueKey(providerId),
                        providerId: providerId,
                        providerName: extra?['providerName'] as String?,
                        providerRating:
                            (extra?['providerRating'] as num?)?.toDouble(),
                        availability: availability,
                        services: services,
                      );
                    },
                  ),
                  GoRoute(
                    path: ':id',
                    name: RouteNames.bookingDetail,
                    builder: (context, state) {
                      final id = state.pathParameters['id'] ?? '';
                      final initial = state.extra is BookingEntity
                          ? state.extra as BookingEntity
                          : null;
                      return BookingDetailsPage(
                        bookingId: id,
                        initialBooking: initial,
                      );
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
                  GoRoute(
                    path: 'become-provider',
                    name: RouteNames.becomeProvider,
                    builder: (context, state) => BlocProvider(
                      create: (_) => sl<ProviderRegistrationCubit>(),
                      child: const BecomeProviderPage(),
                    ),
                  ),
                  GoRoute(
                    path: 'edit-provider',
                    name: RouteNames.editProviderProfile,
                    builder: (context, state) {
                      final provider = state.extra as MyProviderEntity;
                      return EditProviderProfilePage(provider: provider);
                    },
                  ),
                  GoRoute(
                    path: 'manage-services',
                    name: RouteNames.manageServices,
                    builder: (context, state) {
                      final provider = state.extra as MyProviderEntity;
                      return ManageServicesPage(provider: provider);
                    },
                  ),
                  GoRoute(
                    path: 'manage-availability',
                    name: RouteNames.manageAvailability,
                    builder: (context, state) {
                      final provider = state.extra as MyProviderEntity;
                      return ManageAvailabilityPage(provider: provider);
                    },
                  ),
                  GoRoute(
                    path: 'manage-bookings',
                    name: RouteNames.manageBookings,
                    builder: (context, state) => BlocProvider(
                      create: (_) => sl<ProviderBookingBloc>(),
                      child: const ProviderBookingListPage(),
                    ),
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
