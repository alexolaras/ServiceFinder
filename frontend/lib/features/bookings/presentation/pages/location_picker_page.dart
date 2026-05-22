import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/utils/helpers/map_helper.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/widgets/sf_gradient_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Result returned from [LocationPickerPage] when the user confirms a pick.
class LocationPickResult {
  final LatLng position;
  final String? address;

  const LocationPickResult({required this.position, this.address});
}

/// Full-screen map picker. The marker stays fixed at the screen center; the
/// user drags the map under it. On idle the centered coordinate is
/// reverse-geocoded into a human-readable address.
class LocationPickerPage extends StatefulWidget {
  final LatLng? initialPosition;
  final String? initialAddress;

  const LocationPickerPage({
    super.key,
    this.initialPosition,
    this.initialAddress,
  });

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  GoogleMapController? _mapController;
  LatLng? _currentTarget;
  String? _currentAddress;
  bool _resolvingAddress = false;
  Timer? _geocodeDebounce;
  int _geocodeSeq = 0;

  @override
  void initState() {
    super.initState();
    _currentTarget = widget.initialPosition;
    _currentAddress = widget.initialAddress;

    if (widget.initialPosition == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _centerOnGps());
    } else {
      _resolveAddress(widget.initialPosition!);
    }
  }

  @override
  void dispose() {
    _geocodeDebounce?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _centerOnGps() async {
    try {
      final perm = await Geolocator.checkPermission();
      LocationPermission p = perm;
      if (p == LocationPermission.denied) {
        p = await Geolocator.requestPermission();
      }
      if (p == LocationPermission.denied ||
          p == LocationPermission.deniedForever) {
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      final target = LatLng(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() => _currentTarget = target);
      await _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          MapHelper.cameraFor(lat: target.latitude, lng: target.longitude, zoom: 16),
        ),
      );
      _resolveAddress(target);
    } catch (e, st) {
      AppLogger.error(e, st, 'LocationPicker:gps');
    }
  }

  void _onCameraMove(CameraPosition pos) {
    _currentTarget = pos.target;
  }

  void _onCameraIdle() {
    final target = _currentTarget;
    if (target == null) return;
    _geocodeDebounce?.cancel();
    _geocodeDebounce = Timer(const Duration(milliseconds: 350), () {
      _resolveAddress(target);
    });
  }

  Future<void> _resolveAddress(LatLng target) async {
    final seq = ++_geocodeSeq;
    setState(() => _resolvingAddress = true);
    try {
      final placemarks = await placemarkFromCoordinates(
        target.latitude,
        target.longitude,
      );
      if (!mounted || seq != _geocodeSeq) return;
      final address = _formatPlacemark(placemarks.isNotEmpty ? placemarks.first : null);
      setState(() {
        _currentAddress = address;
        _resolvingAddress = false;
      });
    } catch (e, st) {
      AppLogger.error(e, st, 'LocationPicker:reverseGeocode');
      if (!mounted || seq != _geocodeSeq) return;
      setState(() {
        _currentAddress = null;
        _resolvingAddress = false;
      });
    }
  }

  String? _formatPlacemark(Placemark? p) {
    if (p == null) return null;
    final parts = <String>[
      [p.street, p.subThoroughfare].where(_notEmpty).join(' ').trim(),
      p.locality ?? '',
      p.administrativeArea ?? '',
      p.country ?? '',
    ].where(_notEmpty).toList();
    if (parts.isEmpty) return null;
    return parts.join(', ');
  }

  bool _notEmpty(String? s) => s != null && s.trim().isNotEmpty;

  void _confirm() {
    final target = _currentTarget;
    if (target == null) return;
    Navigator.of(context).pop(
      LocationPickResult(position: target, address: _currentAddress),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final initialCamera = widget.initialPosition != null
        ? MapHelper.cameraFor(
            lat: widget.initialPosition!.latitude,
            lng: widget.initialPosition!.longitude,
            zoom: 16,
          )
        : MapHelper.defaultCamera;

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: initialCamera,
            onMapCreated: (c) => _mapController = c,
            onCameraMove: _onCameraMove,
            onCameraIdle: _onCameraIdle,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            compassEnabled: false,
          ),

          // Centered pin overlay
          IgnorePointer(
            child: Center(
              child: Transform.translate(
                offset: const Offset(0, -22),
                child: const Icon(
                  Icons.location_pin,
                  size: 48,
                  color: AppColors.coral,
                ),
              ),
            ),
          ),

          // Top bar with back + address card
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  Row(
                    children: [
                      _CircleIconButton(
                        icon: Icons.arrow_back,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            boxShadow: AppShadows.subtle,
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.location_on,
                                  size: 18, color: AppColors.amber),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: _resolvingAddress
                                    ? Text(
                                        l10n.location_picker_finding_address,
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      )
                                    : Text(
                                        _currentAddress ??
                                            l10n.location_picker_drag_hint,
                                        style: AppTextStyles.bodySmall,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // My-location FAB
          Positioned(
            right: AppSpacing.lg,
            bottom: 150,
            child: _CircleIconButton(
              icon: Icons.my_location,
              onTap: _centerOnGps,
            ),
          ),

          // Bottom confirm card
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xxl,
                AppSpacing.lg,
                AppSpacing.xxl,
                MediaQuery.of(context).padding.bottom + AppSpacing.lg,
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.xl),
                ),
                boxShadow: AppShadows.elevated,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.location_picker_service_location, style: AppTextStyles.titleMedium),
                  const SizedBox(height: 4),
                  if (_currentTarget != null)
                    Text(
                      '${_currentTarget!.latitude.toStringAsFixed(5)}, '
                      '${_currentTarget!.longitude.toStringAsFixed(5)}',
                      style: AppTextStyles.monoSmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  SfGradientButton(
                    text: l10n.location_picker_use_location,
                    icon: Icons.check_rounded,
                    onPressed: _currentTarget == null ? null : _confirm,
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

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 22, color: AppColors.navy),
        ),
      ),
    );
  }
}
