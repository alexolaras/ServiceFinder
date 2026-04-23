import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../constants/app_constants.dart';

/// Utility helpers for Google Maps operations.
class MapHelper {
  const MapHelper._();

  /// Default camera position — Chișinău, Moldova.
  static const CameraPosition defaultCamera = CameraPosition(
    target: LatLng(AppConstants.defaultLatitude, AppConstants.defaultLongitude),
    zoom: AppConstants.defaultMapZoom,
  );

  /// Creates a [BitmapDescriptor] from an asset path.
  static Future<BitmapDescriptor> markerIconFromAsset(String assetPath) {
    return BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(48, 48)),
      assetPath,
    );
  }

  /// Builds a camera position centred on the given coordinates.
  static CameraPosition cameraFor({
    required double lat,
    required double lng,
    double zoom = AppConstants.defaultMapZoom,
  }) {
    return CameraPosition(target: LatLng(lat, lng), zoom: zoom);
  }

  /// Computes the [LatLngBounds] enclosing the given points.
  ///
  /// Returns null if the list is empty. For a single point, returns a
  /// degenerate bounds where southwest == northeast.
  static LatLngBounds? boundsFor(List<LatLng> points) {
    if (points.isEmpty) return null;

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final p in points.skip(1)) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  /// Great-circle distance between two points, in kilometres.
  static double haversineKm(LatLng a, LatLng b) {
    const earthRadiusKm = 6371.0088;
    final lat1 = _toRad(a.latitude);
    final lat2 = _toRad(b.latitude);
    final dLat = _toRad(b.latitude - a.latitude);
    final dLng = _toRad(b.longitude - a.longitude);

    final sinLat = math.sin(dLat / 2);
    final sinLng = math.sin(dLng / 2);
    final h = sinLat * sinLat + math.cos(lat1) * math.cos(lat2) * sinLng * sinLng;
    return 2 * earthRadiusKm * math.asin(math.min(1.0, math.sqrt(h)));
  }

  static double _toRad(double deg) => deg * math.pi / 180.0;
}
