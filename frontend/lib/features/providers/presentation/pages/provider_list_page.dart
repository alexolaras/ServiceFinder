import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/routes/route_names.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/widgets/sf_chip.dart';
import '../../../../core/widgets/sf_empty_state.dart';
import '../../../../core/widgets/sf_search_bar.dart';
import '../bloc/provider_filter_cubit.dart';
import '../bloc/provider_filter_state.dart';
import '../bloc/provider_list_bloc.dart';
import '../bloc/provider_list_event.dart';
import '../bloc/provider_list_state.dart';
import 'widgets/filter_bottom_sheet.dart';
import 'widgets/provider_card.dart';

class ProviderListPage extends StatefulWidget {
  final String categoryId;
  final String? searchQuery;

  const ProviderListPage({
    super.key,
    required this.categoryId,
    this.searchQuery,
  });

  @override
  State<ProviderListPage> createState() => _ProviderListPageState();
}

class _ProviderListPageState extends State<ProviderListPage> {
  int _activeFilterIndex = 0;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchQuery);
    _fetchProviders();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchProviders() {
    final filter = context.read<ProviderFilterCubit>().state.filter.copyWith(
          categoryId: widget.categoryId.isEmpty ? null : widget.categoryId,
          searchQuery: widget.searchQuery,
        );
    context
        .read<ProviderListBloc>()
        .add(ProvidersFetchRequested(filter: filter));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: BlocListener<ProviderFilterCubit, ProviderFilterState>(
        listener: (context, filterState) => _fetchProviders(),
        child: CustomScrollView(
          slivers: [
            // ── Sticky Header ──
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + AppSpacing.lg,
                  left: AppSpacing.xxl,
                  right: AppSpacing.xxl,
                  bottom: AppSpacing.lg,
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
                    // Back + title row
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.pop(),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: AppColors.offWhite,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_back,
                                size: 20, color: AppColors.navy),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Service Providers',
                                  style: AppTextStyles.headlineSmall),
                              BlocBuilder<ProviderListBloc, ProviderListState>(
                                builder: (context, state) {
                                  final count = state is ProviderListLoaded
                                      ? state.providers.length
                                      : 0;
                                  return Text(
                                    '$count providers',
                                    style: AppTextStyles.bodySmall,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Search bar
                    SfSearchBar(
                      controller: _searchController,
                      hint: 'Search providers...',
                      onSubmitted: (query) {
                        final trimmed = query.trim();
                        context.read<ProviderFilterCubit>().updateSearchQuery(
                              trimmed.isEmpty ? null : trimmed,
                            );
                      },
                    ),

                    const SizedBox(height: AppSpacing.md),

                    // Filter chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final (i, label) in [
                            'Nearest',
                            'Top Rated',
                            'Price',
                            'More Filters'
                          ].indexed)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: SfChip(
                                label: label,
                                isActive: _activeFilterIndex == i,
                                icon: i == 3 ? Icons.tune_rounded : null,
                                onTap: () {
                                  if (i == 3) {
                                    _showFilterSheet(context);
                                  } else {
                                    setState(
                                        () => _activeFilterIndex = i);
                                  }
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.lg)),

            // ── Provider List ──
            BlocBuilder<ProviderListBloc, ProviderListState>(
              builder: (context, state) {
                if (state is ProviderListLoading) {
                  return const SliverFillRemaining(
                    child: Center(
                      child:
                          CircularProgressIndicator(color: AppColors.amber),
                    ),
                  );
                }
                if (state is ProviderListError) {
                  return SliverFillRemaining(
                    child: SfEmptyState(
                      icon: Icons.error_outline,
                      title: 'Something went wrong',
                      description: state.message,
                      actionText: 'Retry',
                      onAction: _fetchProviders,
                    ),
                  );
                }
                if (state is ProviderListLoaded) {
                  if (state.providers.isEmpty) {
                    return const SliverFillRemaining(
                      child: SfEmptyState(
                        icon: Icons.search_off,
                        title: 'No providers found',
                        description: 'Try adjusting your filters.',
                      ),
                    );
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xxl),
                    sliver: SliverList.separated(
                      itemCount: state.providers.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final provider = state.providers[index];
                        return ProviderCard(
                          provider: provider,
                          onTap: () => context.goNamed(
                            RouteNames.providerDetail,
                            pathParameters: {'providerId': provider.id},
                          ),
                          onBook: () => context.goNamed(
                            RouteNames.bookingForm,
                            queryParameters: {'providerId': provider.id},
                            extra: {
                              'providerName': provider.name,
                              'providerRating': provider.rating,
                              'availability': provider.availability,
                              'services': provider.services,
                            },
                          ),
                        )
                            .animate()
                            .fadeIn(
                              delay: Duration(milliseconds: index * 80),
                              duration: 400.ms,
                            )
                            .slideY(
                              begin: 0.05,
                              delay: Duration(milliseconds: index * 80),
                              duration: 400.ms,
                            );
                      },
                    ),
                  );
                }
                return const SliverToBoxAdapter(child: SizedBox.shrink());
              },
            ),

            const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.xxxl)),
          ],
        ),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: context.read<ProviderFilterCubit>(),
        child: const FilterBottomSheet(),
      ),
    ).then((reset) {
      if (reset == true && mounted) {
        context.read<ProviderFilterCubit>().resetFilters();
      }
    });
  }
}
