import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/routes/route_names.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/widgets/sf_avatar.dart';
import '../../../../core/widgets/sf_card.dart';
import '../../../../core/widgets/sf_gradient_button.dart';
import '../../../../core/widgets/sf_rating_row.dart';
import '../../../../core/widgets/sf_section_header.dart';
import '../../../../core/widgets/sf_stat_column.dart';
import '../../../../core/widgets/sf_sticky_bottom_bar.dart';

/// Detail page for a single service provider.
class ProviderDetailPage extends StatelessWidget {
  final String providerId;

  const ProviderDetailPage({super.key, required this.providerId});

  @override
  Widget build(BuildContext context) {
    // TODO: Load provider detail via BLoC using providerId
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // ── Hero Section ──
              SliverAppBar(
                expandedHeight: 256,
                pinned: true,
                backgroundColor: AppColors.navy,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back,
                          color: AppColors.white),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Cover image placeholder
                      Container(
                        color: AppColors.navy.withValues(alpha: 0.8),
                        child: const Icon(Icons.image,
                            size: 60, color: Colors.white24),
                      ),
                      // Gradient overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              AppColors.navy.withValues(alpha: 0.8),
                            ],
                          ),
                        ),
                      ),
                      // Provider info overlay
                      Positioned(
                        bottom: 16,
                        left: AppSpacing.xxl,
                        right: AppSpacing.xxl,
                        child: Row(
                          children: [
                            const SfAvatar(
                              size: 80,
                              showBorder: true,
                              showAvailability: true,
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Provider Name',
                                        style: AppTextStyles.titleLarge
                                            .copyWith(color: AppColors.white),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(Icons.check_circle,
                                          color: AppColors.emerald, size: 18),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Specialty',
                                    style: AppTextStyles.bodyMedium
                                        .copyWith(color: Colors.white70),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Trust Signals Bar ──
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.all(AppSpacing.xxl),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    boxShadow: AppShadows.card,
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        child: SfStatColumn(
                          icon: Icons.star_rounded,
                          value: '4.8',
                          label: '124 reviews',
                        ),
                      ),
                      SizedBox(
                        height: 40,
                        child: VerticalDivider(width: 1),
                      ),
                      Expanded(
                        child: SfStatColumn(
                          icon: Icons.location_on,
                          value: '2.5 km',
                          label: 'Distance',
                        ),
                      ),
                      SizedBox(
                        height: 40,
                        child: VerticalDivider(width: 1),
                      ),
                      Expanded(
                        child: SfStatColumn(
                          icon: Icons.attach_money,
                          value: '\$\$',
                          label: 'Price Range',
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── About Section ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('About', style: AppTextStyles.headlineSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Provider bio and description will be loaded here. This section describes the provider\'s experience, specializations, and approach to their work.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Services Section ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: AppSpacing.xxl,
                    right: AppSpacing.xxl,
                    top: AppSpacing.xxl,
                  ),
                  child: SfSectionHeader(title: 'Services'),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 90,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xxl, vertical: AppSpacing.sm),
                    itemCount: 4,
                    itemBuilder: (_, index) => Container(
                      width: 180,
                      margin: const EdgeInsets.only(right: AppSpacing.md),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.offWhite,
                        borderRadius:
                            BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Service ${index + 1}',
                              style: AppTextStyles.titleSmall),
                          const SizedBox(height: 4),
                          Text(
                            'from \$${(index + 1) * 25}',
                            style: AppTextStyles.monoSmall.copyWith(
                              color: AppColors.amber,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ── Weekly Availability ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Availability',
                          style: AppTextStyles.headlineSmall),
                      const SizedBox(height: AppSpacing.lg),
                      for (final day in [
                        'Mon',
                        'Tue',
                        'Wed',
                        'Thu',
                        'Fri',
                        'Sat',
                        'Sun'
                      ])
                        Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 40,
                                child: Text(day,
                                    style: AppTextStyles.titleSmall),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Wrap(
                                  spacing: 8,
                                  children: ['09:00', '11:00', '14:00']
                                      .map((time) => Container(
                                            padding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.white,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      AppRadius.full),
                                              border: Border.all(
                                                  color: AppColors.border),
                                            ),
                                            child: Text(
                                              time,
                                              style: AppTextStyles.monoSmall,
                                            ),
                                          ))
                                      .toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // ── Reviews Section ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxl),
                  child: SfSectionHeader(
                    title: 'Reviews',
                    actionText: 'See All',
                    onAction: () {},
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                sliver: SliverList.separated(
                  itemCount: 3,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, index) => SfCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const SfAvatar(size: 40),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text('User ${index + 1}',
                                      style: AppTextStyles.titleSmall),
                                  const SfRatingRow(rating: 4.5),
                                ],
                              ),
                            ),
                            Text('2 days ago',
                                style: AppTextStyles.bodySmall),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Great service! Very professional and on time.',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom padding for sticky bar
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),

          // ── Sticky Bottom Bar ──
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SfStickyBottomBar(
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Starting from',
                          style: AppTextStyles.bodySmall),
                      Text('\$25', style: AppTextStyles.monoLarge),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: SfGradientButton(
                      text: 'Book Now',
                      onPressed: () => context.goNamed(
                        RouteNames.bookingForm,
                        queryParameters: {'providerId': providerId},
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
