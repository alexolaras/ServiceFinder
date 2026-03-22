import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/routes/route_names.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/mock_data/mock_providers.dart';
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
    final provider =
        MockProviders.all.where((p) => p.id == providerId).firstOrNull;

    if (provider == null) {
      return const Scaffold(
        body: Center(child: Text('Provider not found')),
      );
    }

    final todayIndex = DateTime.now().weekday - 1; // Mon=0 … Sun=6
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // ── Hero Section ──
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: AppColors.navy,
                automaticallyImplyLeading: false,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Cover image
                      if (provider.coverImageUrl != null)
                        Image.network(
                          provider.coverImageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: const Color(0xFF1A3D63),
                            child: const Icon(Icons.image,
                                size: 64, color: Colors.white24),
                          ),
                        )
                      else
                        Container(
                          color: const Color(0xFF1A3D63),
                          child: const Icon(Icons.image,
                              size: 64, color: Colors.white24),
                        ),
                      // Gradient overlay: transparent → black/50
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Color(0x80000000),
                            ],
                          ),
                        ),
                      ),
                      // Back button
                      Positioned(
                        top: MediaQuery.of(context).padding.top + 8,
                        left: 16,
                        child: GestureDetector(
                          onTap: () => context.pop(),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(alpha: 0.9),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.arrow_back_ios_new_rounded,
                                color: AppColors.navy, size: 18),
                          ),
                        ),
                      ),
                      // Avatar + name at bottom of hero
                      Positioned(
                        bottom: 16,
                        left: AppSpacing.xxl,
                        right: AppSpacing.xxl,
                        child: Row(
                          children: [
                            SfAvatar(
                              size: 80,
                              imageUrl: provider.avatarUrl,
                              showBorder: true,
                              showAvailability: true,
                              isAvailable: provider.isAvailable,
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          provider.name,
                                          style: AppTextStyles.titleLarge
                                              .copyWith(
                                                  color: AppColors.white),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (provider.verified) ...[
                                        const SizedBox(width: 6),
                                        const Icon(Icons.check_circle,
                                            color: AppColors.emerald,
                                            size: 18),
                                      ],
                                    ],
                                  ),
                                  if (provider.specialty != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      provider.specialty!,
                                      style: AppTextStyles.bodyMedium
                                          .copyWith(color: Colors.white70),
                                    ),
                                  ],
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
                  padding:
                      const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    boxShadow: AppShadows.card,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SfStatColumn(
                          icon: Icons.star_rounded,
                          value: provider.rating.toStringAsFixed(1),
                          label: '${provider.reviewCount} reviews',
                        ),
                      ),
                      Container(
                          width: 1, height: 48, color: Colors.grey.shade200),
                      Expanded(
                        child: SfStatColumn(
                          icon: Icons.location_on,
                          value: provider.distanceKm != null
                              ? '${provider.distanceKm!.toStringAsFixed(1)} km'
                              : '—',
                          label: 'Distance',
                        ),
                      ),
                      Container(
                          width: 1, height: 48, color: Colors.grey.shade200),
                      Expanded(
                        child: SfStatColumn(
                          icon: Icons.attach_money,
                          value: provider.priceRangeDisplay,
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
                        provider.bio ??
                            provider.description ??
                            'No description available.',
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
              if (provider.services.isNotEmpty) ...[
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
                          horizontal: AppSpacing.xxl,
                          vertical: AppSpacing.sm),
                      itemCount: provider.services.length,
                      itemBuilder: (_, index) {
                        final service = provider.services[index];
                        return Container(
                          width: 180,
                          margin:
                              const EdgeInsets.only(right: AppSpacing.md),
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
                              Text(service.name,
                                  style: AppTextStyles.titleSmall,
                                  overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Text(
                                'from \$${service.basePrice.toStringAsFixed(0)}',
                                style: AppTextStyles.monoSmall.copyWith(
                                  color: AppColors.amber,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],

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
                      for (var i = 0; i < days.length; i++)
                        _AvailabilityRow(
                          day: days[i],
                          isToday: i == todayIndex,
                          times: provider.availability[days[i]] ?? const [],
                        ),
                    ],
                  ),
                ),
              ),

              // ── Reviews Section ──
              if (provider.reviews.isNotEmpty) ...[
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
                    itemCount: provider.reviews.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (_, index) {
                      final review = provider.reviews[index];
                      return SfCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                SfAvatar(
                                    size: 40,
                                    imageUrl: review.userAvatar),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(review.userName,
                                          style:
                                              AppTextStyles.titleSmall),
                                      SfRatingRow(
                                          rating: review.rating),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${review.date.day}/${review.date.month}/${review.date.year}',
                                  style: AppTextStyles.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              review.comment,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],

              // Bottom padding for sticky bar
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),

          // ── Sticky Bottom Bar ──
          Positioned(
            left: 0,
            right: 0,
            bottom: 16,
            child: SfStickyBottomBar(
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Starting from',
                          style: AppTextStyles.bodySmall),
                      Text(
                        provider.priceMin != null
                            ? '\$${provider.priceMin!.toStringAsFixed(0)}'
                            : r'$—',
                        style: AppTextStyles.monoLarge,
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: SfGradientButton(
                      text: 'Book Now',
                      onPressed: () => context.goNamed(
                        RouteNames.bookingForm,
                        queryParameters: {'providerId': providerId},
                        extra: {
                          'providerName': provider.name,
                          'providerRating': provider.rating,
                        },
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

class _AvailabilityRow extends StatelessWidget {
  final String day;
  final bool isToday;
  final List<String> times;

  const _AvailabilityRow({
    required this.day,
    required this.isToday,
    required this.times,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: isToday
          ? BoxDecoration(
              color: AppColors.amber.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.amber, width: 1.5),
            )
          : null,
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(
              day,
              style: AppTextStyles.titleSmall.copyWith(
                color: isToday ? AppColors.amber : AppColors.textPrimary,
              ),
            ),
          ),
          if (isToday) ...[
            const SizedBox(width: 6),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.amber,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                'Today',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.white,
                  fontSize: 10,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ] else
            const SizedBox(width: AppSpacing.md),
          if (times.isEmpty)
            Text('Unavailable',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textSecondary))
          else
            Expanded(
              child: Wrap(
                spacing: 8,
                children: times
                    .map((time) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius:
                                BorderRadius.circular(AppRadius.full),
                            border: Border.all(
                              color: isToday
                                  ? AppColors.amber.withValues(alpha: 0.4)
                                  : AppColors.border,
                            ),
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
    );
  }
}
