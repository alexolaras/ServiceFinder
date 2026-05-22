import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_cluster_manager_2/google_maps_cluster_manager_2.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'
    hide Cluster, ClusterManager;
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/config/routes/route_names.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/helpers/map_helper.dart';
import '../../../../core/widgets/sf_chip.dart';
import '../../../../core/widgets/sf_search_bar.dart';
import '../../../../core/error/failure_localizer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../bookings/presentation/bloc/active_booking_tracking_cubit.dart';
import '../../../bookings/presentation/bloc/active_booking_tracking_state.dart';
import '../../../providers/domain/entities/provider_entity.dart';
import '../../../providers/presentation/pages/widgets/provider_card.dart';
import '../../../service_categories/domain/entities/category_entity.dart';
import '../../../service_categories/presentation/bloc/category_bloc.dart';
import '../../../service_categories/presentation/bloc/category_state.dart';
import '../bloc/map_bloc.dart';
import '../bloc/map_event.dart';
import '../bloc/map_state.dart';
import '../utils/geohash.dart' as sf_geo;
import '../utils/marker_icon_cache.dart';
import '../utils/provider_cluster_item.dart';
import '../utils/provider_marker_painter.dart';

class MapPage extends StatefulWidget {
  final String? initialProviderId;
  final ProviderEntity? initialProvider;

  const MapPage({
    super.key,
    this.initialProviderId,
    this.initialProvider,
  });

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> with WidgetsBindingObserver {
  GoogleMapController? _mapController;
  final Completer<GoogleMapController> _mapReady =
      Completer<GoogleMapController>();
  ProviderEntity? _selectedProvider;
  late final MapBloc _mapBloc;
  final MarkerIconCache _iconCache = MarkerIconCache();
  final TextEditingController _searchController = TextEditingController();
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  ScrollController? _sheetListController;

  static const double _sheetMin = 0.07;
  static const double _sheetMid = 0.42;
  static const double _sheetMax = 0.9;

  Set<Marker> _markers = {};
  MapLoaded? _lastLoaded;
  Set<String> _trackedProviderIds = const {};
  double _sheetSize = _sheetMin;
  String? _pendingFocusId;
  bool _pendingFocusRefreshAttempted = false;

  // Clustering
  late final ClusterManager<ProviderClusterItem> _clusterManager;
  List<ProviderClusterItem> _clusterItems = [];
  final Map<int, BitmapDescriptor> _clusterIconCache = {};

  static const double _searchHereThresholdKm = 2.0;
  LatLng? _cameraTarget;
  bool _showSearchHere = false;
  double? _radiusDraft;
  Timer? _searchHereDebounce;
  Timer? _tileDebounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _mapBloc = context.read<MapBloc>();
    _clusterManager = ClusterManager<ProviderClusterItem>(
      const [],
      _updateMarkersOnMap,
      markerBuilder: _buildMarker,
      stopClusteringZoom: 13.0,
    );
    _pendingFocusId = widget.initialProviderId;
    _mapBloc.add(const MapLoadRequested());
    _mapBloc.add(const MapLocationHubConnected());
    _sheetController.addListener(_onSheetSizeChanged);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _mapBloc.add(const MapLocationHubDisconnected());
    } else if (state == AppLifecycleState.resumed) {
      _mapBloc.add(const MapLocationHubConnected());
      _refreshTileSubscriptions();
    }
  }

  @override
  void didUpdateWidget(MapPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newId = widget.initialProviderId;
    if (newId != null && newId != oldWidget.initialProviderId) {
      _pendingFocusId = newId;
      _pendingFocusRefreshAttempted = false;
      final loaded = _lastLoaded;
      if (loaded != null) _consumePendingFocus(loaded);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _mapBloc.add(const MapLocationHubDisconnected());
    _mapController?.dispose();
    _searchController.dispose();
    _sheetController.removeListener(_onSheetSizeChanged);
    _sheetController.dispose();
    _searchHereDebounce?.cancel();
    _tileDebounce?.cancel();
    super.dispose();
  }

  void _onSheetSizeChanged() {
    if (!_sheetController.isAttached) return;
    final size = _sheetController.size;
    if ((size - _sheetSize).abs() > 0.005) {
      setState(() => _sheetSize = size);
    }
  }

  void _updateMarkersOnMap(Set<Marker> markers) {
    if (!mounted) return;
    setState(() => _markers = markers);
  }

  Future<Marker> _buildMarker(Cluster<ProviderClusterItem> cluster) async {
    if (!cluster.isMultiple) {
      final provider = cluster.items.first.provider;
      final icon = await _iconCache.iconFor(
        provider,
        isSelected: _selectedProvider?.id == provider.id,
        isTracked: _trackedProviderIds.contains(provider.id),
      );
      return Marker(
        markerId: MarkerId(provider.id),
        position: cluster.location,
        icon: icon,
        onTap: () => _onMarkerTap(provider),
      );
    }

    final icon = await _getClusterIcon(cluster.count);
    return Marker(
      markerId: MarkerId(cluster.getId()),
      position: cluster.location,
      icon: icon,
      onTap: () => _onClusterTap(cluster),
    );
  }

  Future<BitmapDescriptor> _getClusterIcon(int count) async {
    final cached = _clusterIconCache[count];
    if (cached != null) return cached;
    final icon = await ProviderMarkerPainter.paintCluster(count);
    _clusterIconCache[count] = icon;
    return icon;
  }

  void _onClusterTap(Cluster<ProviderClusterItem> cluster) async {
    final controller = _mapController;
    if (controller == null) return;
    final positions = cluster.items.map((i) => i.location).toList();
    final bounds = MapHelper.boundsFor(positions);
    if (bounds == null) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          cluster.location,
          AppConstants.defaultMapZoom,
        ),
      );
      return;
    }
    await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80));
  }

  Future<void> _onBlocStateChanged(MapState state) async {
    if (state is! MapLoaded) return;
    final previous = _lastLoaded;
    _lastLoaded = state;

    if (previous == null || previous.fetchCenter != state.fetchCenter) {
      if (_showSearchHere) setState(() => _showSearchHere = false);
    }

    final query = state.filter.searchQuery ?? '';
    if (_searchController.text != query) {
      _searchController.text = query;
    }

    // Update cluster items; the cluster manager repaints markers automatically.
    _clusterItems = state.providers.map(ProviderClusterItem.new).toList();
    _clusterManager.setItems(_clusterItems);

    if (previous == null) {
      _checkLocationPermission();
    }

    // Deep-link focus: select the requested provider (or trigger a refresh
    // around it if the current result set doesn't include it). When this owns
    // the camera/sheet, skip the regular fit/follow logic below.
    if (await _consumePendingFocus(state)) return;

    if (previous == null) {
      await _fitInitialBounds(state);
      return;
    }

    // Follow the selected provider if its position changed via SignalR.
    final sel = _selectedProvider;
    if (sel != null) {
      final updated = _findById(state.providers, sel.id);
      if (updated != null &&
          (updated.latitude != sel.latitude ||
              updated.longitude != sel.longitude)) {
        setState(() => _selectedProvider = updated);
        _mapController?.animateCamera(
          CameraUpdate.newLatLng(LatLng(updated.latitude, updated.longitude)),
        );
      }
    }

    // Auto-follow a moving tracked provider when nothing is explicitly selected.
    if (_selectedProvider == null && _trackedProviderIds.isNotEmpty) {
      for (final trackedId in _trackedProviderIds) {
        final prev = _findById(previous.providers, trackedId);
        final curr = _findById(state.providers, trackedId);
        if (curr != null &&
            prev != null &&
            (curr.latitude != prev.latitude ||
                curr.longitude != prev.longitude)) {
          _mapController?.animateCamera(
            CameraUpdate.newLatLng(LatLng(curr.latitude, curr.longitude)),
          );
          break;
        }
      }
    }

    final prevIds = previous.providers.map((p) => p.id).toSet();
    final currIds = state.providers.map((p) => p.id).toSet();
    final providerSetChanged =
        prevIds.length != currIds.length || !prevIds.containsAll(currIds);
    if (providerSetChanged && state.providers.isNotEmpty) {
      await _fitToProviders(state.providers);
    }
  }

  Future<bool> _consumePendingFocus(MapLoaded state) async {
    final id = _pendingFocusId;
    if (id == null) return false;

    final target = _findById(state.providers, id);
    if (target != null) {
      _pendingFocusId = null;
      _pendingFocusRefreshAttempted = false;
      await _onMarkerTap(target);
      return true;
    }


    final hint = widget.initialProvider;
    if (!_pendingFocusRefreshAttempted && hint != null && hint.id == id) {
      _pendingFocusRefreshAttempted = true;
      _mapBloc.add(MapRefreshProviders(
        latitude: hint.latitude,
        longitude: hint.longitude,
        radiusKm: state.filter.radiusKm,
        categoryId: null,
      ));
      return true;
    }

    // No way to resolve — drop the request so we don't loop.
    _pendingFocusId = null;
    return false;
  }

  ProviderEntity? _findById(List<ProviderEntity> list, String id) {
    for (final p in list) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> _onMarkerTap(ProviderEntity provider) async {
    setState(() => _selectedProvider = provider);
    _clusterManager.setItems(_clusterItems);
    if (_sheetController.isAttached && _sheetController.size > _sheetMin + 0.02) {
      await _sheetController.animateTo(
        _sheetMin,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
    _scrollSheetToProvider(provider);
    await _animateToProvider(provider);
  }

  Future<void> _onMapTap() async {
    if (_selectedProvider == null) return;
    setState(() => _selectedProvider = null);
    _clusterManager.setItems(_clusterItems);
  }

  Future<void> _fitInitialBounds(MapLoaded state) async {
    final controller = await _mapReady.future;
    if (!mounted) return;

    final userPoint = LatLng(
      state.userLocation.latitude,
      state.userLocation.longitude,
    );
    final points = <LatLng>[
      userPoint,
      ...state.providers.map((p) => LatLng(p.latitude, p.longitude)),
    ];

    if (points.length == 1) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(userPoint, AppConstants.defaultMapZoom),
      );
      return;
    }

    final bounds = MapHelper.boundsFor(points);
    if (bounds == null) return;
    await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80));
  }

  Future<void> _fitToProviders(List<ProviderEntity> providers) async {
    final controller = _mapController;
    if (controller == null || providers.isEmpty) return;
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
    if (bounds == null) return;
    await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80));
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    if (!_mapReady.isCompleted) _mapReady.complete(controller);
    _clusterManager.setMapId(controller.mapId);
  }

  Future<void> _animateToProvider(ProviderEntity provider) async {
    final controller = _mapController;
    if (controller == null) return;
    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(provider.latitude, provider.longitude),
        AppConstants.defaultMapZoom,
      ),
    );
  }

  void _scrollSheetToProvider(ProviderEntity provider) {
    final loaded = _lastLoaded;
    final controller = _sheetListController;
    if (loaded == null || controller == null || !controller.hasClients) {
      return;
    }
    final index = loaded.providers.indexWhere((p) => p.id == provider.id);
    if (index < 0) return;
    // Rough item extent: 160 card + 12 separator.
    const itemExtent = 172.0;
    final target = (index * itemExtent).clamp(
      0.0,
      controller.position.maxScrollExtent,
    );
    controller.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _onSearchSubmitted(String query) {
    final trimmed = query.trim();
    _mapBloc.add(MapSearchSubmitted(trimmed));
  }

  void _onClearSearch() {
    _searchController.clear();
    _mapBloc.add(const MapSearchSubmitted(''));
  }

  void _onCategoryTap(String? categoryId) {
    _mapBloc.add(MapCategoryChanged(categoryId));
  }

  void _onCameraMove(CameraPosition position) {
    _cameraTarget = position.target;
    _clusterManager.onCameraMove(position);
  }

  void _onCameraIdle() {
    _clusterManager.updateMap();
    _searchHereDebounce?.cancel();
    _searchHereDebounce = Timer(
      const Duration(milliseconds: 500),
      _evaluateSearchHere,
    );
    _tileDebounce?.cancel();
    _tileDebounce = Timer(
      const Duration(milliseconds: 300),
      _refreshTileSubscriptions,
    );
  }

  Future<void> _refreshTileSubscriptions() async {
    final controller = _mapController;
    if (controller == null) return;
    try {
      final bounds = await controller.getVisibleRegion();
      final tiles = sf_geo.Geohash.coveringTiles(
        northLat: bounds.northeast.latitude,
        southLat: bounds.southwest.latitude,
        eastLng: bounds.northeast.longitude,
        westLng: bounds.southwest.longitude,
      );
      _mapBloc.add(MapTilesChanged(tiles));
    } catch (_) {
      // getVisibleRegion can fail right after creation; the next camera idle
      // tick will retry.
    }
  }

  void _evaluateSearchHere() {
    final loaded = _lastLoaded;
    final target = _cameraTarget;
    if (loaded == null || target == null) return;
    if (loaded.filter.isGlobalSearch) {
      if (_showSearchHere) setState(() => _showSearchHere = false);
      return;
    }
    final distanceKm = MapHelper.haversineKm(loaded.fetchCenter, target);
    final shouldShow = distanceKm > _searchHereThresholdKm;
    if (shouldShow != _showSearchHere) {
      setState(() => _showSearchHere = shouldShow);
    }
  }

  void _onSearchThisArea() {
    final loaded = _lastLoaded;
    final target = _cameraTarget;
    if (loaded == null || target == null) return;
    _mapBloc.add(
      MapRefreshProviders(
        latitude: target.latitude,
        longitude: target.longitude,
        radiusKm: loaded.filter.radiusKm,
        categoryId: loaded.filter.categoryId,
      ),
    );
  }

  void _onRadiusDrag(double km) {
    setState(() => _radiusDraft = km);
  }

  void _onRadiusCommit(double km) {
    setState(() => _radiusDraft = null);
    _mapBloc.add(MapRadiusChanged(km));
  }

  Future<void> _checkLocationPermission() async {
    final permission = await Geolocator.checkPermission();
    if (!mounted) return;
    if (permission == LocationPermission.deniedForever) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.map_location_denied),
          action: SnackBarAction(
            label: l10n.map_open_settings,
            onPressed: Geolocator.openAppSettings,
          ),
          duration: const Duration(seconds: 15),
        ),
      );
    }
  }

  Future<void> _onDirections(ProviderEntity provider) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${provider.latitude},${provider.longitude}'
      '&travelmode=driving',
    );
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.map_could_not_open)));
    }
  }

  void _onProviderCardTap(ProviderEntity provider) {
    final previous = _selectedProvider;
    setState(() => _selectedProvider = provider);
    if (previous?.id != provider.id) {
      _clusterManager.setItems(_clusterItems);
    }
    _animateToProvider(provider);
    context.goNamed(
      RouteNames.providerDetail,
      pathParameters: {'providerId': provider.id},
    );
  }

  void _onBook(ProviderEntity provider) {
    context.goNamed(
      RouteNames.bookingForm,
      queryParameters: {'providerId': provider.id},
      extra: <String, Object?>{
        'providerName': provider.name,
        'providerRating': provider.rating,
        'availability': provider.availability,
        'services': provider.services,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: MultiBlocListener(
        listeners: [
          BlocListener<MapBloc, MapState>(
            listenWhen: (_, curr) => curr is MapLoaded,
            listener: (_, state) => _onBlocStateChanged(state),
          ),
          BlocListener<ActiveBookingTrackingCubit, ActiveBookingTrackingState>(
            listener: (_, trackState) {
              setState(
                () => _trackedProviderIds = trackState.trackedProviderIds,
              );
              // Repaint markers so tracked providers get the distinct style.
              _clusterManager.setItems(_clusterItems);
            },
          ),
        ],
        child: BlocBuilder<MapBloc, MapState>(
          builder: (context, state) {
            if (state is MapLoading || state is MapInitial) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.amber),
              );
            }
            if (state is MapError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.failure.localizedMessage(l10n), style: AppTextStyles.bodyMedium),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<MapBloc>().add(const MapLoadRequested()),
                      child: Text(l10n.map_retry),
                    ),
                  ],
                ),
              );
            }
            if (state is MapLoaded) {
              final displayRadiusKm = _radiusDraft ?? state.filter.radiusKm;
              return Stack(
                children: [
                  GoogleMap(
                    initialCameraPosition: MapHelper.cameraFor(
                      lat: state.userLocation.latitude,
                      lng: state.userLocation.longitude,
                    ),
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    zoomControlsEnabled: true,
                    markers: _markers,
                    circles: state.filter.isGlobalSearch
                        ? const <Circle>{}
                        : {
                            Circle(
                              circleId: const CircleId('search_radius'),
                              center: state.fetchCenter,
                              radius: displayRadiusKm * 1000,
                              strokeWidth: 2,
                              strokeColor: AppColors.amber.withValues(
                                alpha: 0.9,
                              ),
                              fillColor: AppColors.amber.withValues(
                                alpha: 0.10,
                              ),
                            ),
                          },
                    onMapCreated: _onMapCreated,
                    onTap: (_) => _onMapTap(),
                    onCameraMove: _onCameraMove,
                    onCameraIdle: _onCameraIdle,
                    // Bottom padding so "my location" button sits above the
                    // peek of the draggable sheet.
                    padding: EdgeInsets.only(
                      bottom:
                          MediaQuery.of(context).size.height * _sheetMin + 8,
                    ),
                  ),

                  // ── Floating Search + Category chips + Radius ─
                  _SearchAndFilters(
                    searchController: _searchController,
                    filterCategoryId: state.filter.categoryId,
                    radiusKm: displayRadiusKm,
                    showRadius: !state.filter.isGlobalSearch,
                    onSubmitted: _onSearchSubmitted,
                    onClear: _onClearSearch,
                    onCategoryTap: _onCategoryTap,
                    onRadiusChanged: _onRadiusDrag,
                    onRadiusCommitted: _onRadiusCommit,
                  ),

                  // ── "Search this area" pill ───────────────────
                  _SearchHereBanner(
                    visible: _showSearchHere,
                    onTap: _onSearchThisArea,
                  ),

                  // ── Selected provider preview (floats above sheet peek) ──
                  if (_selectedProvider != null &&
                      _sheetSize <= _sheetMin + 0.02)
                    _SelectedProviderPreview(
                      provider: _selectedProvider!,
                      bottomOffset:
                          MediaQuery.of(context).size.height * _sheetMin +
                          AppSpacing.md,
                      onTap: () => _onProviderCardTap(_selectedProvider!),
                      onBook: () => _onBook(_selectedProvider!),
                      onDirections: () => _onDirections(_selectedProvider!),
                      onClose: () {
                        setState(() => _selectedProvider = null);
                        _clusterManager.setItems(_clusterItems);
                      },
                    ),

                  // ── Draggable Provider Sheet ──────────────────
                  DraggableScrollableSheet(
                    controller: _sheetController,
                    initialChildSize: _sheetMin,
                    minChildSize: _sheetMin,
                    maxChildSize: _sheetMax,
                    snap: true,
                    snapSizes: const [_sheetMin, _sheetMid, _sheetMax],
                    builder: (context, scrollController) {
                      _sheetListController = scrollController;
                      return _ProviderSheet(
                        providers: state.providers,
                        selectedId: _selectedProvider?.id,
                        innerScrollController: scrollController,
                        sheetController: _sheetController,
                        snapSizes: const [_sheetMin, _sheetMid, _sheetMax],
                        onProviderTap: _onProviderCardTap,
                        onBook: _onBook,
                        onDirections: _onDirections,
                      );
                    },
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

// ── Search + Category Chips (overlay) ────────────────────────────────────────

class _SearchAndFilters extends StatelessWidget {
  final TextEditingController searchController;
  final String? filterCategoryId;
  final double radiusKm;
  final bool showRadius;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final ValueChanged<String?> onCategoryTap;
  final ValueChanged<double> onRadiusChanged;
  final ValueChanged<double> onRadiusCommitted;

  const _SearchAndFilters({
    required this.searchController,
    required this.filterCategoryId,
    required this.radiusKm,
    required this.showRadius,
    required this.onSubmitted,
    required this.onClear,
    required this.onCategoryTap,
    required this.onRadiusChanged,
    required this.onRadiusCommitted,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + AppSpacing.lg,
      left: AppSpacing.xxl,
      right: AppSpacing.xxl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(AppRadius.full),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: SfSearchBar(
              controller: searchController,
              hint: AppLocalizations.of(context).map_search_hint,
              onSubmitted: onSubmitted,
              onClear: onClear,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _CategoryChipRow(selectedId: filterCategoryId, onTap: onCategoryTap),
          if (showRadius) ...[
            const SizedBox(height: AppSpacing.sm),
            _RadiusSlider(
              radiusKm: radiusKm,
              onChanged: onRadiusChanged,
              onChangeEnd: onRadiusCommitted,
            ),
          ],
        ],
      ),
    );
  }
}

/// Log-scale slider for the search radius (0.5 – 50 km).
class _RadiusSlider extends StatelessWidget {
  static const double _minKm = 0.5;
  static const double _maxKm = 50.0;

  final double radiusKm;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  const _RadiusSlider({
    required this.radiusKm,
    required this.onChanged,
    required this.onChangeEnd,
  });

  double _kmToSlider(double km) {
    final clamped = km.clamp(_minKm, _maxKm);
    final lnMin = math.log(_minKm);
    final lnMax = math.log(_maxKm);
    return (math.log(clamped) - lnMin) / (lnMax - lnMin);
  }

  double _sliderToKm(double v) {
    final lnMin = math.log(_minKm);
    final lnMax = math.log(_maxKm);
    return math.exp(lnMin + v * (lnMax - lnMin));
  }

  String _fmt(double km) {
    if (km < 1) return '${(km * 1000).round()} m';
    if (km < 10) return '${km.toStringAsFixed(1)} km';
    return '${km.round()} km';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(AppRadius.full),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.radar_rounded,
            size: 18,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppColors.amber,
                thumbColor: AppColors.amber,
                overlayColor: AppColors.amber.withValues(alpha: 0.2),
                trackHeight: 3,
              ),
              child: Slider(
                value: _kmToSlider(radiusKm),
                onChanged: (v) => onChanged(_sliderToKm(v)),
                onChangeEnd: (v) => onChangeEnd(_sliderToKm(v)),
              ),
            ),
          ),
          SizedBox(
            width: 52,
            child: Text(
              _fmt(radiusKm),
              textAlign: TextAlign.end,
              style: AppTextStyles.labelSmall,
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated "Search this area" pill shown when the camera drifts away from the
/// coordinate that seeded the current result set.
class _SearchHereBanner extends StatelessWidget {
  final bool visible;
  final VoidCallback onTap;

  const _SearchHereBanner({required this.visible, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: MediaQuery.of(context).size.height * 0.14 + AppSpacing.md,
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: AnimatedSlide(
            offset: visible ? Offset.zero : const Offset(0, 0.4),
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  onTap: onTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.amber,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.20),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.refresh_rounded,
                          size: 18,
                          color: AppColors.white,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          AppLocalizations.of(context).map_search_this_area,
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryChipRow extends StatelessWidget {
  final String? selectedId;
  final ValueChanged<String?> onTap;

  const _CategoryChipRow({required this.selectedId, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, state) {
        if (state is! CategoryLoaded || state.categories.isEmpty) {
          return const SizedBox.shrink();
        }
        final categories = state.categories;
        return SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(vertical: 2),
            itemCount: categories.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              if (index == 0) {
                return SfChip(
                  label: AppLocalizations.of(context).map_chip_all,
                  isActive: selectedId == null,
                  onTap: () => onTap(null),
                );
              }
              final CategoryEntity cat = categories[index - 1];
              return SfChip(
                label: cat.name,
                isActive: selectedId == cat.id,
                onTap: () => onTap(selectedId == cat.id ? null : cat.id),
              );
            },
          ),
        );
      },
    );
  }
}

// ── Draggable Provider Sheet ─────────────────────────────────────────────────

class _ProviderSheet extends StatelessWidget {
  final List<ProviderEntity> providers;
  final String? selectedId;
  final ScrollController innerScrollController;
  final DraggableScrollableController sheetController;
  final List<double> snapSizes;
  final ValueChanged<ProviderEntity> onProviderTap;
  final ValueChanged<ProviderEntity> onBook;
  final ValueChanged<ProviderEntity> onDirections;

  const _ProviderSheet({
    required this.providers,
    required this.selectedId,
    required this.innerScrollController,
    required this.sheetController,
    required this.snapSizes,
    required this.onProviderTap,
    required this.onBook,
    required this.onDirections,
  });

  void _handleDragUpdate(BuildContext context, DragUpdateDetails details) {
    if (!sheetController.isAttached) return;
    final screenHeight = MediaQuery.of(context).size.height;
    if (screenHeight <= 0) return;
    final delta = -details.primaryDelta! / screenHeight;
    final next = (sheetController.size + delta).clamp(
      snapSizes.first,
      snapSizes.last,
    );
    sheetController.jumpTo(next);
  }

  void _handleDragEnd(BuildContext context, DragEndDetails details) {
    if (!sheetController.isAttached) return;
    final screenHeight = MediaQuery.of(context).size.height;
    final velocity = details.primaryVelocity ?? 0;
    final projected = sheetController.size - (velocity / screenHeight) * 0.15;
    var target = snapSizes.first;
    var bestDistance = double.infinity;
    for (final s in snapSizes) {
      final d = (s - projected).abs();
      if (d < bestDistance) {
        bestDistance = d;
        target = s;
      }
    }
    sheetController.animateTo(
      target,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragUpdate: (d) => _handleDragUpdate(context, d),
            onVerticalDragEnd: (d) => _handleDragEnd(context, d),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 6),
                  child: Container(
                    width: 48,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.disabled.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxl,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Text(
                        AppLocalizations.of(context).map_providers_count(providers.length),
                        style: AppTextStyles.titleSmall,
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.list_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: providers.isEmpty
                ? _EmptyResults(scrollController: innerScrollController)
                : CustomScrollView(
                    controller: innerScrollController,
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.xxl,
                          AppSpacing.sm,
                          AppSpacing.xxl,
                          AppSpacing.xxxl,
                        ),
                        sliver: SliverList.separated(
                          itemCount: providers.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final p = providers[index];
                            final isSelected = p.id == selectedId;
                            return DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.lg,
                                ),
                                border: isSelected
                                    ? Border.all(
                                        color: AppColors.amber,
                                        width: 2,
                                      )
                                    : null,
                              ),
                              child: ProviderCard(
                                provider: p,
                                onTap: () => onProviderTap(p),
                                onBook: () => onBook(p),
                                onDirections: () => onDirections(p),
                              ),
                            );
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
}

class _EmptyResults extends StatelessWidget {
  final ScrollController scrollController;
  const _EmptyResults({required this.scrollController});

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: scrollController,
      children: [
        const SizedBox(height: AppSpacing.xxxl),
        Center(
          child: Text(
            AppLocalizations.of(context).map_no_results,
            style: AppTextStyles.bodyMedium,
          ),
        ),
      ],
    );
  }
}

class _SelectedProviderPreview extends StatelessWidget {
  final ProviderEntity provider;
  final double bottomOffset;
  final VoidCallback onTap;
  final VoidCallback onBook;
  final VoidCallback onDirections;
  final VoidCallback onClose;

  const _SelectedProviderPreview({
    required this.provider,
    required this.bottomOffset,
    required this.onTap,
    required this.onBook,
    required this.onDirections,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: AppSpacing.xxl,
      right: AppSpacing.xxl,
      bottom: bottomOffset,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ProviderCard(
            provider: provider,
            onTap: onTap,
            onBook: onBook,
            onDirections: onDirections,
          ),
          Positioned(
            top: -8,
            right: -8,
            child: Material(
              color: AppColors.white,
              shape: const CircleBorder(),
              elevation: 3,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onClose,
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
