import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/utils/helpers/map_helper.dart';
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

class _MapPageState extends State<MapPage> with TickerProviderStateMixin {
  GoogleMapController? _mapController;
  ProviderEntity? _selectedProvider;
  late AnimationController _pulseController;
  late final MapBloc _mapBloc;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
    _mapBloc = context.read<MapBloc>();
    _mapBloc.add(const MapLoadRequested());
    _mapBloc.add(const MapLocationHubConnected());
  }

  @override
  void dispose() {
    _mapBloc.add(const MapLocationHubDisconnected());
    _pulseController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<Set<Marker>> _buildMarkers(MapLoaded state) async {
    final markers = <Marker>{};
    for (final provider in state.providers) {
      final isSelected = _selectedProvider?.id == provider.id;
      final icon = await _buildCircularMarker(
        avatarUrl: provider.avatarUrl,
        isAvailable: provider.isAvailable,
        isSelected: isSelected,
      );
      markers.add(Marker(
        markerId: MarkerId(provider.id),
        position: LatLng(provider.latitude, provider.longitude),
        icon: icon,
        onTap: () => setState(() => _selectedProvider = provider),
      ));
    }
    return markers;
  }

  Future<BitmapDescriptor> _buildCircularMarker({
    String? avatarUrl,
    required bool isAvailable,
    required bool isSelected,
  }) async {
    const double size = 96;
    const double borderWidth = 4;
    const double ringWidth = 3;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Draw ring for selected state
    if (isSelected) {
      final ringPaint = Paint()
        ..color = AppColors.amber.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringWidth * 2;
      canvas.drawCircle(
        const Offset(size / 2, size / 2),
        size / 2 - 2,
        ringPaint,
      );
    }

    // Draw border circle
    final borderPaint = Paint()
      ..color = isAvailable ? AppColors.amber : AppColors.textSecondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;
    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 2 - borderWidth / 2 - (isSelected ? ringWidth * 2 + 2 : 0),
      borderPaint,
    );

    // Draw background circle
    final bgPaint = Paint()
      ..color = AppColors.offWhite
      ..style = PaintingStyle.fill;
    final innerRadius =
        size / 2 - borderWidth - (isSelected ? ringWidth * 2 + 2 : 0);
    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      innerRadius,
      bgPaint,
    );

    // Try to draw image
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      try {
        final imageProvider = NetworkImage(avatarUrl);
        final stream = imageProvider.resolve(ImageConfiguration.empty);
        final imageCompleter = Completer<ui.Image?>();
        late ImageStreamListener listener;
        listener = ImageStreamListener(
          (info, _) {
            if (!imageCompleter.isCompleted) {
              imageCompleter.complete(info.image);
            }
          },
          onError: (e, _) {
            if (!imageCompleter.isCompleted) {
              imageCompleter.complete(null);
            }
          },
        );
        stream.addListener(listener);
        final image = await imageCompleter.future
            .timeout(const Duration(seconds: 3), onTimeout: () => null);
        stream.removeListener(listener);

        if (image != null) {
          final clipPath = Path()
            ..addOval(Rect.fromCircle(
              center: const Offset(size / 2, size / 2),
              radius: innerRadius - 1,
            ));
          canvas.save();
          canvas.clipPath(clipPath);
          final src = Rect.fromLTWH(
              0, 0, image.width.toDouble(), image.height.toDouble());
          final dst = Rect.fromCircle(
            center: const Offset(size / 2, size / 2),
            radius: innerRadius - 1,
          );
          canvas.drawImageRect(image, src, dst, Paint());
          canvas.restore();
        }
      } catch (_) {
        // fallback: draw initials
        _drawInitials(canvas, avatarUrl, size, innerRadius);
      }
    }

    // Availability dot
    const dotRadius = 8.0;
    final dotX = size / 2 + innerRadius * math.cos(math.pi / 4);
    final dotY = size / 2 + innerRadius * math.sin(math.pi / 4);
    canvas.drawCircle(
      Offset(dotX, dotY),
      dotRadius,
      Paint()..color = isAvailable ? AppColors.emerald : AppColors.textSecondary,
    );
    canvas.drawCircle(
      Offset(dotX, dotY),
      dotRadius,
      Paint()
        ..color = AppColors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final picture = recorder.endRecording();
    final img = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();
    return BitmapDescriptor.bytes(bytes);
  }

  void _drawInitials(
      Canvas canvas, String text, double size, double innerRadius) {
    final initial = text.isNotEmpty ? text[0].toUpperCase() : '?';
    final textPainter = TextPainter(
      text: TextSpan(
        text: initial,
        style: TextStyle(
          color: AppColors.navy,
          fontSize: innerRadius * 0.8,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        size / 2 - textPainter.width / 2,
        size / 2 - textPainter.height / 2,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: BlocListener<MapBloc, MapState>(
        listenWhen: (previous, current) {
          // Animate camera when the selected provider's location changes.
          if (_selectedProvider == null) return false;
          if (previous is! MapLoaded || current is! MapLoaded) return false;
          final prev = previous.providers
              .where((p) => p.id == _selectedProvider!.id)
              .firstOrNull;
          final curr = current.providers
              .where((p) => p.id == _selectedProvider!.id)
              .firstOrNull;
          if (prev == null || curr == null) return false;
          return prev.latitude != curr.latitude ||
              prev.longitude != curr.longitude;
        },
        listener: (context, state) {
          if (state is MapLoaded && _selectedProvider != null) {
            final updated = state.providers
                .where((p) => p.id == _selectedProvider!.id)
                .firstOrNull;
            if (updated != null) {
              setState(() => _selectedProvider = updated);
              _mapController?.animateCamera(
                CameraUpdate.newLatLng(
                  LatLng(updated.latitude, updated.longitude),
                ),
              );
            }
          }
        },
        child: BlocBuilder<MapBloc, MapState>(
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
                // ── Map ──────────────────────────────────────
                FutureBuilder<Set<Marker>>(
                  future: _buildMarkers(state),
                  builder: (context, snapshot) {
                    return GoogleMap(
                      initialCameraPosition: MapHelper.cameraFor(
                        lat: state.userLocation.latitude,
                        lng: state.userLocation.longitude,
                      ),
                      myLocationEnabled: false,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                      markers: snapshot.data ?? {},
                      onMapCreated: (controller) =>
                          _mapController = controller,
                      onTap: (_) =>
                          setState(() => _selectedProvider = null),
                    );
                  },
                ),

                // ── My Location Pulse ─────────────────────────
                _MyLocationPulse(controller: _pulseController),

                // ── Floating Search Bar ───────────────────────
                Positioned(
                  top: MediaQuery.of(context).padding.top + AppSpacing.lg,
                  left: AppSpacing.xxl,
                  right: AppSpacing.xxl,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.95),
                      borderRadius:
                          BorderRadius.circular(AppRadius.full),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: SfSearchBar(
                      hint: 'Search this area...',
                      onFilterTap: () {},
                    ),
                  ),
                ),

                // ── List Toggle FAB ───────────────────────────
                Positioned(
                  bottom: _selectedProvider != null ? 220 : AppSpacing.xxl,
                  right: AppSpacing.xxl,
                  child: GestureDetector(
                    onTap: () {},
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.amber,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.amber.withValues(alpha: 0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.list_rounded,
                          color: AppColors.white, size: 24),
                    ),
                  ),
                ),

                // ── Provider Peek Card ────────────────────────
                if (_selectedProvider != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: _ProviderPeekCard(
                      provider: _selectedProvider!,
                      onClose: () =>
                          setState(() => _selectedProvider = null),
                    )
                        .animate()
                        .slideY(
                          begin: 1,
                          end: 0,
                          duration: 300.ms,
                          curve: Curves.easeOutCubic,
                        ),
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

// ── My Location Pulsing Indicator ────────────────────────────────────────────

class _MyLocationPulse extends StatelessWidget {
  final AnimationController controller;

  const _MyLocationPulse({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      bottom: 0,
      child: IgnorePointer(
        child: Center(
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              final scale = 1.0 + controller.value;
              final opacity = (1.0 - controller.value).clamp(0.0, 1.0);
              return SizedBox(
                width: 48,
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Pulsing ring
                    Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: AppColors.navy.withValues(alpha: opacity * 0.3),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    // Navy dot
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: AppColors.navy,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.white,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.navy.withValues(alpha: 0.4),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ── Provider Peek Card ────────────────────────────────────────────────────────

class _ProviderPeekCard extends StatelessWidget {
  final ProviderEntity provider;
  final VoidCallback onClose;

  const _ProviderPeekCard({required this.provider, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xxl,
            AppSpacing.lg,
            AppSpacing.xxl,
            AppSpacing.xxl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.disabled.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar (80×80)
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: provider.isAvailable
                                ? AppColors.amber
                                : AppColors.textSecondary,
                            width: 3,
                          ),
                        ),
                        child: ClipOval(
                          child: provider.avatarUrl != null
                              ? Image.network(
                                  provider.avatarUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, e, _) =>
                                      _AvatarFallback(name: provider.name),
                                )
                              : _AvatarFallback(name: provider.name),
                        ),
                      ),
                      // Availability dot
                      Positioned(
                        bottom: 2,
                        right: 2,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: provider.isAvailable
                                ? AppColors.emerald
                                : AppColors.textSecondary,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.white, width: 2.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.lg),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(provider.name,
                            style: AppTextStyles.titleMedium),
                        if (provider.specialty != null) ...[
                          const SizedBox(height: 2),
                          Text(provider.specialty!,
                              style: AppTextStyles.bodySmall),
                        ],
                        const SizedBox(height: AppSpacing.sm),

                        // Rating + Distance row
                        Row(
                          children: [
                            const Icon(Icons.star_rounded,
                                color: AppColors.amber, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              provider.rating.toStringAsFixed(1),
                              style: AppTextStyles.titleSmall,
                            ),
                            Text(
                              ' (${provider.reviewCount})',
                              style: AppTextStyles.bodySmall,
                            ),
                            if (provider.distanceKm != null) ...[
                              const SizedBox(width: AppSpacing.md),
                              const Icon(Icons.location_on_rounded,
                                  color: AppColors.textSecondary,
                                  size: 14),
                              const SizedBox(width: 2),
                              Text(
                                '${provider.distanceKm!.toStringAsFixed(1)} km',
                                style: AppTextStyles.bodySmall,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // View Profile button
                        SizedBox(
                          width: double.infinity,
                          height: 40,
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.amber,
                              foregroundColor: AppColors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    AppRadius.full),
                              ),
                            ),
                            child: Text(
                              'View Profile',
                              style: AppTextStyles.labelLarge,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  final String name;
  const _AvatarFallback({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.amber.withValues(alpha: 0.15),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: AppTextStyles.titleMedium
              .copyWith(color: AppColors.amber),
        ),
      ),
    );
  }
}
