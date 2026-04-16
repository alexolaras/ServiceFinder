import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/routes/route_names.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/sf_avatar.dart';
import '../../../../core/widgets/sf_card.dart';
import '../../../../core/widgets/sf_stat_column.dart';
import '../../../../core/widgets/sf_empty_state.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../provider_registration/presentation/bloc/my_provider_cubit.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  late final MyProviderCubit _myProviderCubit;

  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(const ProfileFetchRequested());
    _myProviderCubit = sl<MyProviderCubit>()..fetch();
  }

  @override
  void dispose() {
    _myProviderCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated && state.user.isProvider) {
          _myProviderCubit.fetch();
        }
      },
      child: BlocProvider.value(
      value: _myProviderCubit,
      child: Scaffold(
      backgroundColor: AppColors.offWhite,
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, profileState) {
          if (profileState is ProfileError) {
            return SfEmptyState(
              icon: Icons.error_outline,
              title: 'Could not load profile',
              description: profileState.message,
              actionText: 'Retry',
              onAction: () => context
                  .read<ProfileBloc>()
                  .add(const ProfileFetchRequested()),
            );
          }
          return SingleChildScrollView(
        child: Column(
          children: [
            // ── Gradient Header ──
            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                final name = state is AuthAuthenticated ? state.user.name : '';
                final email =
                    state is AuthAuthenticated ? state.user.email : '';
                return Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + AppSpacing.xxl,
                bottom: AppSpacing.xxxl,
              ),
              decoration: const BoxDecoration(
                gradient: AppColors.navyGradient,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(AppRadius.xl),
                ),
              ),
              child: Column(
                children: [
                  // Avatar with gear
                  Stack(
                    children: [
                      const SfAvatar(
                        size: 88,
                        showBorder: true,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () =>
                              context.goNamed(RouteNames.editProfile),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.amber,
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: AppColors.white, width: 2),
                            ),
                            child: const Icon(Icons.settings,
                                color: AppColors.white, size: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    name,
                    style: AppTextStyles.titleLarge
                        .copyWith(color: AppColors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.white.withValues(alpha: 0.7)),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Stats row
                  BlocBuilder<ProfileBloc, ProfileState>(
                    builder: (context, profileState) {
                      final bookings = profileState is ProfileLoaded
                          ? '${profileState.profile.totalBookings}'
                          : '--';
                      final saved = profileState is ProfileLoaded
                          ? '${profileState.profile.providersSaved}'
                          : '--';
                      final reviews = profileState is ProfileLoaded
                          ? '${profileState.profile.reviewsGiven}'
                          : '--';
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxl),
                        child: Row(
                          children: [
                            _GlassStatCard(
                              icon: Icons.calendar_today,
                              value: bookings,
                              label: 'Bookings',
                            ),
                            const SizedBox(width: AppSpacing.md),
                            _GlassStatCard(
                              icon: Icons.favorite,
                              value: saved,
                              label: 'Favorites',
                            ),
                            const SizedBox(width: AppSpacing.md),
                            _GlassStatCard(
                              icon: Icons.chat_bubble_outline_rounded,
                              value: reviews,
                              label: 'Reviews',
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
              },
            ),
            const SizedBox(height: AppSpacing.xxl),

            // ── Settings List ──
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Settings', style: AppTextStyles.headlineSmall),
                  const SizedBox(height: AppSpacing.lg),
                  SfCard(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        _SettingsItem(
                          icon: Icons.person_outline,
                          iconColor: AppColors.amber,
                          label: 'Edit Profile',
                          onTap: () =>
                              context.goNamed(RouteNames.editProfile),
                        ),
                        _SettingsItem(
                          icon: Icons.notifications_outlined,
                          iconColor: AppColors.amber,
                          label: 'Notifications',
                          onTap: () {},
                        ),
                        _SettingsItem(
                          icon: Icons.payment_outlined,
                          iconColor: AppColors.amber,
                          label: 'Payment Methods',
                          onTap: () {},
                        ),
                        _SettingsItem(
                          icon: Icons.help_outline,
                          iconColor: AppColors.amber,
                          label: 'Help & Support',
                          onTap: () {},
                          showDivider: false,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Provider Section ──
            BlocBuilder<MyProviderCubit, MyProviderState>(
              builder: (context, providerState) {
                if (providerState is MyProviderLoaded) {
                  if (providerState.isProvider) {
                    // Provider Dashboard
                    final provider = providerState.provider!;
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xxl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Provider Dashboard',
                              style: AppTextStyles.headlineSmall),
                          const SizedBox(height: AppSpacing.lg),
                          SfCard(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: AppColors.emerald
                                            .withValues(alpha: 0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                          Icons.verified,
                                          color: AppColors.emerald,
                                          size: 24),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(provider.name,
                                              style:
                                                  AppTextStyles.titleMedium),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${provider.rating.toStringAsFixed(1)} rating  •  ${provider.reviewCount} reviews',
                                            style: AppTextStyles.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                Divider(height: 1, color: AppColors.border),
                                _SettingsItem(
                                  icon: Icons.edit_outlined,
                                  iconColor: AppColors.amber,
                                  label: 'Edit Provider Profile',
                                  onTap: () async {
                                    final updated =
                                        await context.pushNamed<bool>(
                                      RouteNames.editProviderProfile,
                                      extra: provider,
                                    );
                                    if (updated == true && mounted) {
                                      _myProviderCubit.fetch();
                                    }
                                  },
                                ),
                                _SettingsItem(
                                  icon: Icons.build_outlined,
                                  iconColor: AppColors.amber,
                                  label: 'Manage Services',
                                  onTap: () async {
                                    final updated =
                                        await context.pushNamed<bool>(
                                      RouteNames.manageServices,
                                      extra: provider,
                                    );
                                    if (updated == true && mounted) {
                                      _myProviderCubit.fetch();
                                    }
                                  },
                                ),
                                _SettingsItem(
                                  icon: Icons.schedule_outlined,
                                  iconColor: AppColors.amber,
                                  label: 'Manage Availability',
                                  onTap: () async {
                                    final updated =
                                        await context.pushNamed<bool>(
                                      RouteNames.manageAvailability,
                                      extra: provider,
                                    );
                                    if (updated == true && mounted) {
                                      _myProviderCubit.fetch();
                                    }
                                  },
                                ),
                                _SettingsItem(
                                  icon: Icons.event_note_outlined,
                                  iconColor: AppColors.amber,
                                  label: 'Manage Bookings',
                                  onTap: () {
                                    context.pushNamed(
                                        RouteNames.manageBookings);
                                  },
                                  showDivider: false,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                        ],
                      ),
                    );
                  } else {
                    // CTA: Become a Provider
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xxl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SfCard(
                            onTap: () {
                              context.goNamed(RouteNames.becomeProvider);
                            },
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: const BoxDecoration(
                                    gradient: AppColors.amberGradient,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.storefront,
                                      color: AppColors.white, size: 24),
                                ),
                                const SizedBox(width: AppSpacing.lg),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Become a Service Provider',
                                          style:
                                              AppTextStyles.titleSmall),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Offer your services and earn money',
                                        style: AppTextStyles.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right,
                                    color: AppColors.textSecondary,
                                    size: 20),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                        ],
                      ),
                    );
                  }
                }
                return const SizedBox.shrink();
              },
            ),

            // ── Quick Actions ──
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Quick Actions', style: AppTextStyles.headlineSmall),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: SfCard(
                          onTap: () =>
                              context.goNamed(RouteNames.bookingList),
                          child: Column(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.amber.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.calendar_today,
                                    color: AppColors.amber, size: 24),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text('My Bookings',
                                  style: AppTextStyles.titleSmall),
                              const SizedBox(height: 2),
                              Text('View all bookings',
                                  style: AppTextStyles.labelSmall.copyWith(
                                      color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: SfCard(
                          onTap: () {},
                          child: Column(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.emerald
                                      .withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.favorite,
                                    color: AppColors.emerald, size: 24),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text('Favorites',
                                  style: AppTextStyles.titleSmall),
                              const SizedBox(height: 2),
                              Text('Saved providers',
                                  style: AppTextStyles.labelSmall.copyWith(
                                      color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Logout ──
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              child: SfCard(
                onTap: () {
                  context.read<AuthBloc>().add(const AuthLogoutRequested());
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.logout, color: AppColors.coral, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Log Out',
                      style: AppTextStyles.titleSmall
                          .copyWith(color: AppColors.coral),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Footer
            Text(
              'ServiceFinder v1.0.0',
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: AppSpacing.xxxl),
          ],
        ),
          );
        },
      ),
    ),  // Scaffold
    ),  // BlocProvider.value
    );  // BlocListener
  }
}

class _GlassStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _GlassStatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.15),
              ),
            ),
            child: SfStatColumn(
              icon: icon,
              value: value,
              label: label,
              iconColor: AppColors.amber,
              isGlass: true,
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;
  final bool showDivider;

  const _SettingsItem({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          title: Text(label, style: AppTextStyles.titleSmall),
          trailing: const Icon(Icons.chevron_right,
              color: AppColors.textSecondary, size: 20),
        ),
        if (showDivider)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(height: 1, color: AppColors.border),
          ),
      ],
    );
  }
}
