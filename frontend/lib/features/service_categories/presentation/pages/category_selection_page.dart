import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/config/routes/route_names.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/widgets/sf_search_bar.dart';
import '../../../../core/widgets/sf_section_header.dart';
import '../../../../core/widgets/sf_card.dart';
import '../../../../core/widgets/sf_avatar.dart';
import '../../../../core/widgets/sf_empty_state.dart';
import '../../../../core/widgets/sf_rating_row.dart';
import '../../../../core/error/failure_localizer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/category_bloc.dart';
import '../bloc/category_event.dart';
import '../bloc/category_state.dart';
import '../../../map/domain/usecases/get_current_location_usecase.dart';
import '../../../providers/presentation/bloc/provider_list_bloc.dart';
import '../../../providers/presentation/bloc/provider_list_event.dart';
import '../../../providers/presentation/bloc/provider_list_state.dart';
import 'widgets/category_card.dart';

class CategorySelectionPage extends StatefulWidget {
  const CategorySelectionPage({super.key});

  @override
  State<CategorySelectionPage> createState() => _CategorySelectionPageState();
}

class _CategorySelectionPageState extends State<CategorySelectionPage> {
  static const _defaultRadiusKm = 10.0;

  double? _latitude;
  double? _longitude;
  bool _locationResolved = false;
  bool _locationFailed = false;

  @override
  void initState() {
    super.initState();
    context.read<CategoryBloc>().add(const CategoriesFetchRequested());
    _fetchLocationAndLoadProviders();
  }

  Future<void> _fetchLocationAndLoadProviders() async {
    final result = await sl<GetCurrentLocationUseCase>().call(const NoParams());

    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() {
          _locationResolved = true;
          _locationFailed = true;
        });
      },
      (location) {
        _latitude = location.latitude;
        _longitude = location.longitude;
        setState(() {
          _locationResolved = true;
          _locationFailed = false;
        });
        _loadNearbyProviders();
      },
    );
  }

  void _loadNearbyProviders() {
    if (_latitude == null || _longitude == null) return;
    context.read<ProviderListBloc>().add(NearbyProvidersFetchRequested(
      latitude: _latitude!,
      longitude: _longitude!,
      radiusKm: _defaultRadiusKm,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locationLabel = !_locationResolved
        ? l10n.categories_locating
        : _locationFailed
            ? l10n.categories_location_unavailable
            : l10n.categories_your_location;
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: CustomScrollView(
        slivers: [
          // ── Header ──
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + AppSpacing.lg,
                left: AppSpacing.xxl,
                right: AppSpacing.xxl,
                bottom: AppSpacing.xxl,
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppRadius.xl),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: AppColors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        locationLabel,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.amber,
                          shape: BoxShape.circle,
                        ),
                      )
                          .animate(onPlay: (c) => c.repeat())
                          .scale(
                            begin: const Offset(1, 1),
                            end: const Offset(1.5, 1.5),
                            duration: 2.seconds,
                          )
                          .fadeOut(duration: 2.seconds),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Search bar
                  SfSearchBar(
                    hint: l10n.categories_search_hint,
                    onSubmitted: (query) {
                      final trimmed = query.trim();
                      if (trimmed.isEmpty) return;
                      context.goNamed(
                        RouteNames.providerList,
                        queryParameters: {'searchQuery': trimmed},
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // ── Categories Section ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxl, AppSpacing.xxl, AppSpacing.xxl, AppSpacing.lg),
              child: SfSectionHeader(
                title: l10n.categories_browse_title,
                actionText: l10n.common_see_all,
                onAction: () {},
              ),
            ),
          ),

          // Categories grid
          BlocBuilder<CategoryBloc, CategoryState>(
            builder: (context, state) {
              if (state is CategoryLoading) {
                return const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(color: AppColors.amber),
                    ),
                  ),
                );
              }
              if (state is CategoryLoaded) {
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxl),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.1,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final category = state.categories[index];
                        return CategoryCard(
                          category: category,
                          onTap: () => context.goNamed(
                            RouteNames.providerList,
                            queryParameters: {'categoryId': category.id},
                          ),
                        )
                            .animate()
                            .fadeIn(
                              delay: Duration(milliseconds: index * 80),
                              duration: 400.ms,
                            )
                            .slideY(
                              begin: 0.1,
                              delay: Duration(milliseconds: index * 80),
                              duration: 400.ms,
                            );
                      },
                      childCount: state.categories.length,
                    ),
                  ),
                );
              }
              if (state is CategoryError) {
                return SliverToBoxAdapter(
                  child: SfEmptyState(
                    icon: Icons.error_outline,
                    title: l10n.categories_load_error,
                    description: state.failure.localizedMessage(l10n),
                    actionText: l10n.common_retry,
                    onAction: () => context
                        .read<CategoryBloc>()
                        .add(const CategoriesFetchRequested()),
                  ),
                );
              }
              return const SliverToBoxAdapter(child: SizedBox.shrink());
            },
          ),

          // ── Nearby Providers Section ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxl, AppSpacing.xxl, AppSpacing.xxl, AppSpacing.lg),
              child: SfSectionHeader(
                title: l10n.categories_nearby_title,
                actionText: l10n.common_see_all,
                onAction: () {},
              ),
            ),
          ),

          // Nearby providers horizontal scroll
          SliverToBoxAdapter(
            child: SizedBox(
              height: 215,
              child: BlocBuilder<ProviderListBloc, ProviderListState>(
                builder: (context, state) {
                  if (state is ProviderListLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.amber),
                    );
                  }
                  if (state is ProviderListLoaded) {
                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xxl),
                      itemCount: state.providers.length,
                      itemBuilder: (context, index) {
                        final provider = state.providers[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            right: index < state.providers.length - 1
                                ? AppSpacing.md
                                : 0,
                          ),
                          child: SfCard(
                            onTap: () => context.goNamed(
                              RouteNames.providerDetail,
                              pathParameters: {'providerId': provider.id},
                            ),
                            child: SizedBox(
                              width: 280,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      SfAvatar(
                                        imageUrl: provider.avatarUrl,
                                        size: 56,
                                        showAvailability: true,
                                        isAvailable: provider.isAvailable,
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              provider.name,
                                              style:
                                                  AppTextStyles.titleMedium,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            if (provider.specialty != null)
                                              Text(
                                                provider.specialty!,
                                                style:
                                                    AppTextStyles.bodySmall,
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Row(
                                    children: [
                                      SfRatingRow(rating: provider.rating),
                                      const SizedBox(width: AppSpacing.md),
                                      if (provider.distanceKm != null) ...[
                                        const Icon(Icons.location_on,
                                            size: 14,
                                            color: AppColors.textSecondary),
                                        const SizedBox(width: 2),
                                        Text(
                                          '${provider.distanceKm!.toStringAsFixed(1)} km',
                                          style: AppTextStyles.bodySmall,
                                        ),
                                      ],
                                      const Spacer(),
                                      Text(
                                        provider.priceRangeDisplay,
                                        style: AppTextStyles.monoMedium,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          )
                              .animate()
                              .fadeIn(
                                delay: Duration(milliseconds: index * 100),
                                duration: 400.ms,
                              )
                              .slideX(
                                begin: 0.1,
                                delay: Duration(milliseconds: index * 100),
                                duration: 400.ms,
                              ),
                        );
                      },
                    );
                  }
                  if (state is ProviderListError) {
                    return SfEmptyState(
                      icon: Icons.error_outline,
                      title: l10n.categories_provider_load_error,
                      description: state.failure.localizedMessage(l10n),
                      actionText: l10n.common_retry,
                      onAction: () {
                        if (_latitude != null && _longitude != null) {
                          _loadNearbyProviders();
                        } else {
                          _fetchLocationAndLoadProviders();
                        }
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),

          // Bottom padding
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.xxxl),
          ),
        ],
      ),
    );
  }
}
