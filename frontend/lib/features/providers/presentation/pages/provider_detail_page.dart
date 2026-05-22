import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/utils/helpers/location_helper.dart';
import '../../../../core/config/routes/route_names.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/localization/date_formatter.dart';
import '../../../../core/widgets/sf_avatar.dart';
import '../../../../core/widgets/sf_card.dart';
import '../../../../core/widgets/sf_gradient_button.dart';
import '../../../../core/widgets/sf_rating_row.dart';
import '../../../../core/widgets/sf_section_header.dart';
import '../../../../core/widgets/sf_stat_column.dart';
import '../../../../core/widgets/sf_sticky_bottom_bar.dart';
import '../../../../core/error/failure_localizer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/provider_entity.dart';
import '../../domain/entities/review_entity.dart';
import '../../../messages/presentation/bloc/conversations_bloc.dart';
import '../../../messages/presentation/bloc/conversations_event.dart';
import '../../../messages/presentation/bloc/conversations_state.dart';
import '../../../reviews/presentation/bloc/create_review_cubit.dart';
import '../../../reviews/presentation/widgets/review_form_sheet.dart';
import '../bloc/provider_detail_cubit.dart';
import '../bloc/provider_detail_state.dart';

class ProviderDetailPage extends StatefulWidget {
  final String providerId;

  const ProviderDetailPage({super.key, required this.providerId});

  @override
  State<ProviderDetailPage> createState() => _ProviderDetailPageState();
}

class _ProviderDetailPageState extends State<ProviderDetailPage> {
  @override
  void initState() {
    super.initState();
    _loadProvider();
  }

  Future<void> _loadProvider() async {
    double? lat;
    double? lng;
    try {
      final position = await LocationHelper.getCurrentPosition();
      lat = position.latitude;
      lng = position.longitude;
    } catch (_) {
      // Location unavailable — fetch without distance
    }
    if (!mounted) return;
    context.read<ProviderDetailCubit>().fetchProvider(
          widget.providerId,
          latitude: lat,
          longitude: lng,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: BlocBuilder<ProviderDetailCubit, ProviderDetailState>(
        builder: (context, state) {
          if (state is ProviderDetailLoading || state is ProviderDetailInitial) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.amber),
            );
          }
          if (state is ProviderDetailError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: AppColors.coral),
                    const SizedBox(height: AppSpacing.lg),
                    Text(l10n.provider_list_error_title,
                        style: AppTextStyles.headlineSmall),
                    const SizedBox(height: AppSpacing.sm),
                    Text(state.failure.localizedMessage(l10n),
                        style: AppTextStyles.bodyMedium,
                        textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.xxl),
                    SfGradientButton(
                      text: l10n.common_retry,
                      fullWidth: false,
                      onPressed: () => _loadProvider(),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is ProviderDetailLoaded) {
            return _DetailContent(provider: state.provider);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Detail content
// ─────────────────────────────────────────────────────────

class _DetailContent extends StatelessWidget {
  final ProviderEntity provider;
  const _DetailContent({required this.provider});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              // ── Hero ──
              _HeroSection(provider: provider),

              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpacing.lg),

                      // ── Avatar + Name ──
                      _NameRow(provider: provider),
                      const SizedBox(height: AppSpacing.xxl),

                      if (!provider.isAvailable) ...[
                        _BusyBanner(),
                        const SizedBox(height: AppSpacing.lg),
                      ],

                      // ── Trust signals ──
                      _TrustBar(provider: provider),
                      const SizedBox(height: AppSpacing.xxxl),

                      // ── About ──
                      if ((provider.bio ?? provider.description) != null) ...[
                        SfSectionHeader(title: l10n.provider_detail_about),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          provider.bio ?? provider.description!,
                          style: AppTextStyles.bodyMedium
                              .copyWith(height: 1.6),
                        ),
                        const SizedBox(height: AppSpacing.xxxl),
                      ],

                      // ── Services ──
                      if (provider.services.isNotEmpty) ...[
                        SfSectionHeader(title: l10n.provider_detail_services),
                        const SizedBox(height: AppSpacing.md),
                        _ServicesList(services: provider.services),
                        const SizedBox(height: AppSpacing.xxxl),
                      ],

                      // ── Availability ──
                      if (provider.availability.isNotEmpty) ...[
                        SfSectionHeader(title: l10n.provider_detail_availability),
                        const SizedBox(height: AppSpacing.md),
                        _AvailabilitySection(
                            availability: provider.availability),
                        const SizedBox(height: AppSpacing.xxxl),
                      ],

                      // ── Reviews ──
                      SfSectionHeader(
                        title: l10n.provider_detail_reviews,
                        actionText: provider.reviews.length > 3
                            ? l10n.common_see_all
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (provider.reviews.isNotEmpty)
                        ...provider.reviews
                            .take(3)
                            .map((r) => _ReviewCard(review: r))
                      else
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: Text(
                            l10n.provider_detail_no_reviews,
                            style: AppTextStyles.bodyMedium,
                          ),
                        ),
                      _WriteReviewButton(provider: provider),
                      const SizedBox(height: AppSpacing.lg),

                      const SizedBox(height: AppSpacing.xxxl),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── Sticky bottom bar ──
        _BottomBar(provider: provider),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
// Hero section
// ─────────────────────────────────────────────────────────

class _HeroSection extends StatelessWidget {
  final ProviderEntity provider;
  const _HeroSection({required this.provider});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: AppColors.navy,
      leading: GestureDetector(
        onTap: () => context.pop(),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back, color: AppColors.white, size: 20),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (provider.coverImageUrl != null &&
                provider.coverImageUrl!.isNotEmpty)
              CachedNetworkImage(
                imageUrl: provider.coverImageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, __) =>
                    Container(color: AppColors.navy),
                errorWidget: (_, __, ___) =>
                    Container(color: AppColors.navy),
              )
            else
              Container(
                decoration: const BoxDecoration(gradient: AppColors.navyGradient),
              ),
            // Gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppColors.navy.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Name + avatar row
// ─────────────────────────────────────────────────────────

class _NameRow extends StatelessWidget {
  final ProviderEntity provider;
  const _NameRow({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SfAvatar(
          imageUrl: provider.avatarUrl,
          size: 72,
          showBorder: true,
          showAvailability: true,
          isAvailable: provider.isAvailable,
          showVerified: provider.verified,
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(provider.name, style: AppTextStyles.titleLarge),
              if (provider.specialty != null) ...[
                const SizedBox(height: 2),
                Text(provider.specialty!, style: AppTextStyles.bodyMedium),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
// Busy banner — shown when provider is currently on another job
// ─────────────────────────────────────────────────────────

class _BusyBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.amber.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.work_outline_rounded,
              size: 18, color: AppColors.amber),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              l10n.provider_detail_busy_banner,
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Trust signals bar
// ─────────────────────────────────────────────────────────

class _TrustBar extends StatelessWidget {
  final ProviderEntity provider;
  const _TrustBar({required this.provider});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SfCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          SfStatColumn(
            icon: Icons.star_rounded,
            iconColor: AppColors.amber,
            value: provider.rating.toStringAsFixed(1),
            label: l10n.provider_detail_trust_reviews(provider.reviewCount),
          ),
          Container(
            width: 1,
            height: 40,
            color: AppColors.border,
          ),
          SfStatColumn(
            icon: Icons.location_on,
            iconColor: AppColors.coral,
            value: provider.distanceKm != null
                ? l10n.provider_detail_trust_distance_value(provider.distanceKm!.toStringAsFixed(1))
                : '—',
            label: l10n.provider_detail_trust_distance,
          ),
          Container(
            width: 1,
            height: 40,
            color: AppColors.border,
          ),
          SfStatColumn(
            icon: Icons.attach_money,
            iconColor: AppColors.emerald,
            value: provider.priceRangeDisplay,
            label: l10n.provider_detail_trust_price_range,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Services horizontal list
// ─────────────────────────────────────────────────────────

class _ServicesList extends StatelessWidget {
  final List services;
  const _ServicesList({required this.services});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: services.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          final service = services[index];
          return Container(
            width: 140,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppRadius.md),
              boxShadow: AppShadows.subtle,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  service.name,
                  style: AppTextStyles.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '\$${service.basePrice.toStringAsFixed(0)}',
                  style: AppTextStyles.monoMedium,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Availability section
// ─────────────────────────────────────────────────────────

class _AvailabilitySection extends StatelessWidget {
  final Map<String, List<String>> availability;
  const _AvailabilitySection({required this.availability});

  static const _dayOrder = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  String get _todayName {
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return names[DateTime.now().weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final sortedDays = _dayOrder.where(availability.containsKey).toList();

    return SfCard(
      child: Column(
        children: [
          for (int i = 0; i < sortedDays.length; i++) ...[
            _AvailabilityRow(
              day: sortedDays[i],
              times: availability[sortedDays[i]]!,
              isToday: sortedDays[i] == _todayName,
            ),
            if (i < sortedDays.length - 1)
              Divider(color: AppColors.border, height: AppSpacing.lg),
          ],
        ],
      ),
    );
  }
}

class _AvailabilityRow extends StatelessWidget {
  final String day;
  final List<String> times;
  final bool isToday;

  const _AvailabilityRow({
    required this.day,
    required this.times,
    required this.isToday,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            LocalizedDateFormatter.weekdayFromEnglishKey(l10n, day),
            style: isToday
                ? AppTextStyles.titleSmall.copyWith(color: AppColors.amber)
                : AppTextStyles.titleSmall,
          ),
        ),
        Expanded(
          child: Text(
            times.join(', '),
            style: AppTextStyles.bodyMedium,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
// Review card
// ─────────────────────────────────────────────────────────

class _ReviewCard extends StatelessWidget {
  final ReviewEntity review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: SfCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SfAvatar(imageUrl: review.userAvatar, size: 36),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(review.userName, style: AppTextStyles.titleSmall),
                      Text(
                        LocalizedDateFormatter.shortDate(l10n, review.date),
                        style: AppTextStyles.labelSmall,
                      ),
                    ],
                  ),
                ),
                SfRatingRow(rating: review.rating),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              review.comment,
              style: AppTextStyles.bodyMedium.copyWith(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Write review button
// ─────────────────────────────────────────────────────────

class _WriteReviewButton extends StatelessWidget {
  final ProviderEntity provider;
  const _WriteReviewButton({required this.provider});

  Future<void> _openReviewSheet(BuildContext context) async {
    final cubit = context.read<ProviderDetailCubit>();
    final review = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.offWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => BlocProvider(
        create: (_) => sl<CreateReviewCubit>(),
        child: ReviewFormSheet(
          providerId: provider.id,
          providerName: provider.name,
        ),
      ),
    );
    if (review != null && context.mounted) {
      cubit.fetchProvider(provider.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OutlinedButton.icon(
      onPressed: () => _openReviewSheet(context),
      icon: const Icon(Icons.rate_review_outlined, size: 18),
      label: Text(l10n.provider_detail_write_review),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.amber,
        side: const BorderSide(color: AppColors.amber),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxl,
          vertical: AppSpacing.md,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Bottom bar
// ─────────────────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  final ProviderEntity provider;
  const _BottomBar({required this.provider});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ConversationsBloc>(),
      child: _BottomBarContent(provider: provider),
    );
  }
}

class _BottomBarContent extends StatelessWidget {
  final ProviderEntity provider;
  const _BottomBarContent({required this.provider});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<ConversationsBloc, ConversationsState>(
      listener: (context, state) {
        if (state is ConversationCreated) {
          context.push('/messages/${state.conversation.id}',
              extra: state.conversation);
        } else if (state is ConversationsError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.failure.localizedMessage(l10n))),
          );
        }
      },
      child: SfStickyBottomBar(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.provider_detail_starting_from, style: AppTextStyles.labelSmall),
                  const SizedBox(height: 2),
                  Text(
                    provider.priceMin != null
                        ? '\$${provider.priceMin!.toStringAsFixed(0)}'
                        : provider.priceRangeDisplay,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.amber,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            BlocBuilder<ConversationsBloc, ConversationsState>(
              builder: (context, state) {
                final isLoading = state is ConversationsLoading;
                return Material(
                  color: AppColors.navy,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: isLoading
                        ? null
                        : () => context.read<ConversationsBloc>().add(
                              ConversationCreateRequested(
                                  providerId: provider.id),
                            ),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: isLoading
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(
                                color: AppColors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.chat_bubble_outline_rounded,
                              color: AppColors.white,
                              size: 22,
                            ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: SfGradientButton(
                text: l10n.provider_detail_book,
                icon: Icons.calendar_today_rounded,
                onPressed: () => context.goNamed(
                  RouteNames.bookingForm,
                  queryParameters: {'providerId': provider.id},
                  extra: {
                    'providerName': provider.name,
                    'providerRating': provider.rating,
                    'availability': provider.availability,
                    'services': provider.services,
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
