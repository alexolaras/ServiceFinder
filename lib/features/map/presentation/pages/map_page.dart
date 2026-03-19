import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/utils/helpers/map_helper.dart';
import '../../../../core/widgets/sf_avatar.dart';
import '../../../../core/widgets/sf_gradient_button.dart';
import '../../../../core/widgets/sf_rating_row.dart';
import '../../../../core/widgets/sf_search_bar.dart';
import '../../../providers/domain/entities/provider_entity.dart';
import '../bloc/map_bloc.dart';
import '../bloc/map_event.dart';
import '../bloc/map_state.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  GoogleMapController? _mapController;
  ProviderEntity? _selectedProvider;

  @override
  void initState() {
    super.initState();
    context.read<MapBloc>().add(const MapLoadRequested());
  }

  Set<Marker> _buildMarkers(MapLoaded state) {
    return state.providers.map((provider) {
      return Marker(
        markerId: MarkerId(provider.id),
        position: LatLng(provider.latitude, provider.longitude),
        onTap: () => setState(() => _selectedProvider = provider),
        infoWindow: InfoWindow(
          title: provider.name,
          snippet: provider.isAvailable ? 'Available' : 'Busy',
        ),
      );
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: BlocBuilder<MapBloc, MapState>(
        builder: (context, state) {
          if (state is MapLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.amber),
            );
          }
          if (state is MapError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.message, style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<MapBloc>().add(const MapLoadRequested()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (state is MapLoaded) {
            return Stack(
              children: [
                // Map
                GoogleMap(
                  initialCameraPosition: MapHelper.cameraFor(
                    lat: state.userLocation.latitude,
                    lng: state.userLocation.longitude,
                  ),
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  markers: _buildMarkers(state),
                  onMapCreated: (controller) => _mapController = controller,
                  onTap: (_) =>
                      setState(() => _selectedProvider = null),
                ),

                // Floating search bar
                Positioned(
                  top: MediaQuery.of(context).padding.top + AppSpacing.lg,
                  left: AppSpacing.xxl,
                  right: AppSpacing.xxl,
                  child: SfSearchBar(
                    hint: 'Search providers...',
                    hasBlurBackground: true,
                    onFilterTap: () {},
                  ),
                ),

                // List toggle FAB
                Positioned(
                  bottom: _selectedProvider != null ? 200 : AppSpacing.xxl,
                  right: AppSpacing.xxl,
                  child: GestureDetector(
                    onTap: () {},
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.amber,
                        shape: BoxShape.circle,
                        boxShadow: AppShadows.elevated,
                      ),
                      child: const Icon(Icons.list_rounded,
                          color: AppColors.white),
                    ),
                  ),
                ),

                // Bottom peek card
                if (_selectedProvider != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: _ProviderPeekCard(
                      provider: _selectedProvider!,
                      onClose: () =>
                          setState(() => _selectedProvider = null),
                    ),
                  ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}

class _ProviderPeekCard extends StatelessWidget {
  final ProviderEntity provider;
  final VoidCallback onClose;

  const _ProviderPeekCard({required this.provider, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.xxl,
        right: AppSpacing.xxl,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).padding.bottom + AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        boxShadow: AppShadows.elevated,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.disabled,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          Row(
            children: [
              SfAvatar(
                imageUrl: provider.avatarUrl,
                size: 56,
                showAvailability: true,
                isAvailable: provider.isAvailable,
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(provider.name, style: AppTextStyles.titleMedium),
                    if (provider.specialty != null)
                      Text(provider.specialty!, style: AppTextStyles.bodySmall),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        SfRatingRow(rating: provider.rating),
                        const SizedBox(width: AppSpacing.md),
                        if (provider.distanceKm != null)
                          Text(
                            '${provider.distanceKm!.toStringAsFixed(1)} km',
                            style: AppTextStyles.bodySmall,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SfGradientButton(
            text: 'View Profile',
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
