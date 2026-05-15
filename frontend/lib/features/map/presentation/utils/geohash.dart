/// Geohash encoder mirroring the backend implementation. Precision 5 yields
/// ~4.9km × 4.9km cells. Used to scope which tile groups the map page
/// subscribes to so server fanout stays bounded.
class Geohash {
  static const _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';

  static String encode(double latitude, double longitude, {int precision = 5}) {
    var latMin = -90.0, latMax = 90.0;
    var lonMin = -180.0, lonMax = 180.0;
    var bits = 0;
    var bit = 0;
    var even = true;
    final hash = StringBuffer();

    while (hash.length < precision) {
      if (even) {
        final mid = (lonMin + lonMax) / 2;
        if (longitude >= mid) {
          bits = (bits << 1) | 1;
          lonMin = mid;
        } else {
          bits <<= 1;
          lonMax = mid;
        }
      } else {
        final mid = (latMin + latMax) / 2;
        if (latitude >= mid) {
          bits = (bits << 1) | 1;
          latMin = mid;
        } else {
          bits <<= 1;
          latMax = mid;
        }
      }

      even = !even;
      if (++bit == 5) {
        hash.write(_base32[bits]);
        bits = 0;
        bit = 0;
      }
    }
    return hash.toString();
  }

  /// Returns the set of geohash-5 tiles intersecting the given lat/lng bounds.
  /// Iterates a coarse grid; caps results at 25 tiles to avoid runaway joins
  /// when the user zooms way out.
  static Set<String> coveringTiles({
    required double northLat,
    required double southLat,
    required double eastLng,
    required double westLng,
    int precision = 5,
  }) {
    // Geohash-5 cell is ~4.9km. Use 0.04° steps (~4.4km) so we don't miss cells
    // along edges, and clamp the iteration count.
    const step = 0.04;
    final tiles = <String>{};

    if (eastLng < westLng) {
      // Crossing the antimeridian; fall back to two ranges.
      tiles.addAll(coveringTiles(
        northLat: northLat,
        southLat: southLat,
        eastLng: 180,
        westLng: westLng,
        precision: precision,
      ));
      tiles.addAll(coveringTiles(
        northLat: northLat,
        southLat: southLat,
        eastLng: eastLng,
        westLng: -180,
        precision: precision,
      ));
      return tiles;
    }

    for (var lat = southLat; lat <= northLat + step; lat += step) {
      for (var lng = westLng; lng <= eastLng + step; lng += step) {
        tiles.add(encode(lat, lng, precision: precision));
        if (tiles.length >= 25) return tiles;
      }
    }
    return tiles;
  }
}
