import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Utility helpers for Google Maps operations.
class MapHelper {
  const MapHelper._();

  /// Default camera position (can be set to user's region).
  static const CameraPosition defaultCamera = CameraPosition(
    target: LatLng(0, 0),
    zoom: 14,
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
    double zoom = 14,
  }) {
    return CameraPosition(target: LatLng(lat, lng), zoom: zoom);
  }
}
