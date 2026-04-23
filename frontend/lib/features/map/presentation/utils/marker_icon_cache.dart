import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../providers/domain/entities/provider_entity.dart';
import 'provider_marker_painter.dart';

/// Caches rendered [BitmapDescriptor]s for provider markers, keyed by the
/// visual state that affects their appearance. Avoids re-painting every marker
/// on every state emission.
class MarkerIconCache {
  final Map<String, BitmapDescriptor> _cache = {};

  Future<BitmapDescriptor> iconFor(
    ProviderEntity provider, {
    bool isSelected = false,
    bool isTracked = false,
  }) async {
    final key =
        '${provider.id}|$isSelected|$isTracked|${provider.isAvailable}|${provider.avatarUrl ?? ''}';
    final cached = _cache[key];
    if (cached != null) return cached;

    final icon = await ProviderMarkerPainter.paint(
      avatarUrl: provider.avatarUrl,
      name: provider.name,
      isAvailable: provider.isAvailable,
      isSelected: isSelected,
      isTracked: isTracked,
    );
    _cache[key] = icon;
    return icon;
  }

  void clear() => _cache.clear();
}
