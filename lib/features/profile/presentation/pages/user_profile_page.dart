import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/routes/route_names.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/widgets/sf_avatar.dart';
import '../../../../core/widgets/sf_card.dart';
import '../../../../core/widgets/sf_stat_column.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';

class UserProfilePage extends StatelessWidget {
  const UserProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Gradient Header ──
            Container(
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
                    'Alex',
                    style: AppTextStyles.titleLarge
                        .copyWith(color: AppColors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'alex@example.com',
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.white.withValues(alpha: 0.7)),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Stats row
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xxl),
                    child: Row(
                      children: [
                        _GlassStatCard(
                          icon: Icons.calendar_today,
                          value: '12',
                          label: 'Bookings',
                        ),
                        const SizedBox(width: AppSpacing.md),
                        _GlassStatCard(
                          icon: Icons.favorite,
                          value: '5',
                          label: 'Favorites',
                        ),
                        const SizedBox(width: AppSpacing.md),
                        _GlassStatCard(
                          icon: Icons.star,
                          value: '8',
                          label: 'Reviews',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // ── Settings List ──
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              child: SfCard(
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
                      iconColor: const Color(0xFF6C63FF),
                      label: 'Notifications',
                      onTap: () {},
                    ),
                    _SettingsItem(
                      icon: Icons.payment_outlined,
                      iconColor: AppColors.emerald,
                      label: 'Payment Methods',
                      onTap: () {},
                    ),
                    _SettingsItem(
                      icon: Icons.help_outline,
                      iconColor: const Color(0xFF3B82F6),
                      label: 'Help & Support',
                      onTap: () {},
                      showDivider: false,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Quick Actions ──
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              child: Row(
                children: [
                  Expanded(
                    child: SfCard(
                      onTap: () => context.goNamed(RouteNames.bookingList),
                      child: Column(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.amber.withValues(alpha: 0.1),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.md),
                            ),
                            child: const Icon(Icons.calendar_today,
                                color: AppColors.amber, size: 22),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text('My Bookings',
                              style: AppTextStyles.titleSmall),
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
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color:
                                  AppColors.emerald.withValues(alpha: 0.1),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.md),
                            ),
                            child: const Icon(Icons.favorite,
                                color: AppColors.emerald, size: 22),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text('Favorites',
                              style: AppTextStyles.titleSmall),
                        ],
                      ),
                    ),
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
                      'Sign Out',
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
      ),
    );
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
              borderRadius: BorderRadius.circular(AppRadius.md),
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
