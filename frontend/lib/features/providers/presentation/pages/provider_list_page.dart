import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/config/routes/route_names.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/helpers/map_helper.dart';
import '../../../../core/widgets/sf_chip.dart';
import '../../../../core/widgets/sf_empty_state.dart';
import '../../../../core/widgets/sf_search_bar.dart';
import '../../../../core/error/failure_localizer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../map/presentation/utils/marker_icon_cache.dart';
import '../../domain/entities/provider_entity.dart';
import '../bloc/provider_filter_cubit.dart';
import '../bloc/provider_filter_state.dart';
import '../bloc/provider_list_bloc.dart';
import '../bloc/provider_list_event.dart';
import '../bloc/provider_list_state.dart';
import 'widgets/filter_bottom_sheet.dart';
import 'widgets/provider_card.dart';

enum _ViewMode { list, map }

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
  _ViewMode _viewMode = _ViewMode.list;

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
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: BlocListener<ProviderFilterCubit, ProviderFilterState>(
        listener: (context, filterState) => _fetchProviders(),
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: BlocBuilder<ProviderListBloc, ProviderListState>(
                builder: (context, state) {
                  if (state is ProviderListLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.amber),
                    );
                  }
                  if (state is ProviderListError) {
                    return SfEmptyState(
                      icon: Icons.error_outline,
                      title: l10n.provider_list_error_title,
                      description: state.failure.localizedMessage(l10n),
                      actionText: l10n.common_retry,
                      onAction: _fetchProviders,
                    );
                  }
                  if (state is ProviderListLoaded) {
                    if (state.providers.isEmpty) {
                      return SfEmptyState(
                        icon: Icons.search_off,
                        title: l10n.provider_list_empty_title,
                        description: l10n.provider_list_empty_desc,
                      );
                    }
                    return _viewMode == _ViewMode.list
                        ? _buildList(state.providers)
                        : _ProviderMapView(providers: state.providers);
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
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
                    Text(l10n.provider_list_title,
                        style: AppTextStyles.headlineSmall),
                    BlocBuilder<ProviderListBloc, ProviderListState>(
                      builder: (context, state) {
                        final count = state is ProviderListLoaded
                            ? state.providers.length
                            : 0;
                        return Text(
                          l10n.provider_list_count(count),
                          style: AppTextStyles.bodySmall,
                        );
                      },
                    ),
                  ],
                ),
              ),
              _ViewModeToggle(
                mode: _viewMode,
                onChanged: (mode) => setState(() => _viewMode = mode),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SfSearchBar(
            controller: _searchController,
            hint: l10n.provider_list_search_hint,
            onSubmitted: (query) {
              final trimmed = query.trim();
              context.read<ProviderFilterCubit>().updateSearchQuery(
                    trimmed.isEmpty ? null : trimmed,
                  );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (i, label) in [
                  l10n.provider_list_filter_nearest,
                  l10n.provider_list_filter_top_rated,
                  l10n.provider_list_filter_price,
                  l10n.provider_list_filter_more,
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
                          setState(() => _activeFilterIndex = i);
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<ProviderEntity> providers) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.lg,
        AppSpacing.xxl,
        AppSpacing.xxxl,
      ),
      itemCount: providers.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final provider = providers[index];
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
          onViewOnMap: () => context.goNamed(
            RouteNames.map,
            queryParameters: {'providerId': provider.id},
            extra: provider,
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

// ── View Mode Toggle ─────────────────────────────────────────────────────────

class _ViewModeToggle extends StatelessWidget {
  final _ViewMode mode;
  final ValueChanged<_ViewMode> onChanged;

  const _ViewModeToggle({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToggleButton(
            icon: Icons.view_list_rounded,
            isActive: mode == _ViewMode.list,
            onTap: () => onChanged(_ViewMode.list),
          ),
          _ToggleButton(
            icon: Icons.map_rounded,
            isActive: mode == _ViewMode.map,
            onTap: () => onChanged(_ViewMode.map),
          ),
        ],
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _ToggleButton({
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 32,
        height: 30,
        decoration: BoxDecoration(
          color: isActive ? AppColors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.full),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          size: 18,
          color: isActive ? AppColors.navy : AppColors.textSecondary,
        ),
      ),
    );
  }
}

// ── Inline Map View ──────────────────────────────────────────────────────────

class _ProviderMapView extends StatefulWidget {
  final List<ProviderEntity> providers;

  const _ProviderMapView({required this.providers});

  @override
  State<_ProviderMapView> createState() => _ProviderMapViewState();
}

class _ProviderMapViewState extends State<_ProviderMapView> {
  final MarkerIconCache _iconCache = MarkerIconCache();
  final Completer<GoogleMapController> _controllerCompleter =
      Completer<GoogleMapController>();
  GoogleMapController? _controller;
  Set<Marker> _markers = {};
  String? _providersKey;

  @override
  void initState() {
    super.initState();
    _rebuildMarkers();
  }

  @override
  void didUpdateWidget(covariant _ProviderMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_keyFor(widget.providers) != _providersKey) {
      _rebuildMarkers();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  String _keyFor(List<ProviderEntity> list) =>
      list.map((p) => '${p.id}:${p.isAvailable}:${p.avatarUrl ?? ""}').join('|');

  Future<void> _rebuildMarkers() async {
    final providers = widget.providers;
    _providersKey = _keyFor(providers);
    final next = <Marker>{};
    for (final p in providers) {
      final icon = await _iconCache.iconFor(p);
      next.add(
        Marker(
          markerId: MarkerId(p.id),
          position: LatLng(p.latitude, p.longitude),
          icon: icon,
          onTap: () => _onMarkerTap(p),
        ),
      );
    }
    if (!mounted) return;
    setState(() => _markers = next);

    final controller = await _controllerCompleter.future;
    if (!mounted) return;
    if (providers.length == 1) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(providers.first.latitude, providers.first.longitude),
          AppConstants.defaultMapZoom,
        ),
      );
      return;
    }
    final bounds = MapHelper.boundsFor(
      providers.map((p) => LatLng(p.latitude, p.longitude)).toList(),
    );
    if (bounds != null) {
      await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80));
    }
  }

  void _onMarkerTap(ProviderEntity provider) {
    context.goNamed(
      RouteNames.providerDetail,
      pathParameters: {'providerId': provider.id},
    );
  }

  @override
  Widget build(BuildContext context) {
    final initial = widget.providers.isNotEmpty
        ? MapHelper.cameraFor(
            lat: widget.providers.first.latitude,
            lng: widget.providers.first.longitude,
          )
        : MapHelper.defaultCamera;

    return GoogleMap(
      initialCameraPosition: initial,
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
      zoomControlsEnabled: true,
      markers: _markers,
      onMapCreated: (c) {
        _controller = c;
        if (!_controllerCompleter.isCompleted) {
          _controllerCompleter.complete(c);
        }
      },
    );
  }
}
