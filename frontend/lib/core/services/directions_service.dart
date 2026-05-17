import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../config/app_config.dart';
import '../utils/logger.dart';

class RouteResult {
  final List<LatLng> polyline;
  final int durationSeconds;
  final int distanceMeters;

  const RouteResult({
    required this.polyline,
    required this.durationSeconds,
    required this.distanceMeters,
  });
}

class DirectionsService {
  static const _geocodeUrl = 'https://maps.googleapis.com/maps/api/geocode/json';
  static const _routesUrl =
      'https://routes.googleapis.com/directions/v2:computeRoutes';
  static const _routeFieldMask =
      'routes.duration,routes.distanceMeters,routes.polyline.encodedPolyline';

  final Dio _dio;
  final String _geocodingKey;
  final String _routesKey;

  DirectionsService({Dio? dio, String? geocodingKey, String? routesKey})
      : _dio = dio ?? Dio(),
        _geocodingKey = geocodingKey ?? AppConfig.geocodingApiKey,
        _routesKey = routesKey ?? AppConfig.routesApiKey;

  Future<LatLng?> geocodeAddress(String address) async {
    if (_geocodingKey.isEmpty || address.trim().isEmpty) return null;
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        _geocodeUrl,
        queryParameters: {'address': address, 'key': _geocodingKey},
      );
      final results = (response.data?['results'] as List?) ?? const [];
      if (results.isEmpty) return null;
      final loc = results.first['geometry']['location'];
      return LatLng(
        (loc['lat'] as num).toDouble(),
        (loc['lng'] as num).toDouble(),
      );
    } catch (e, st) {
      AppLogger.error(e, st, 'DirectionsService.geocode');
      return null;
    }
  }

  Future<RouteResult?> fetchRoute({
    required LatLng origin,
    required LatLng destination,
    String travelMode = 'DRIVE',
  }) async {
    if (_routesKey.isEmpty) return null;
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        _routesUrl,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'X-Goog-Api-Key': _routesKey,
            'X-Goog-FieldMask': _routeFieldMask,
          },
        ),
        data: {
          'origin': {
            'location': {
              'latLng': {
                'latitude': origin.latitude,
                'longitude': origin.longitude,
              },
            },
          },
          'destination': {
            'location': {
              'latLng': {
                'latitude': destination.latitude,
                'longitude': destination.longitude,
              },
            },
          },
          'travelMode': travelMode,
          'routingPreference': 'TRAFFIC_AWARE',
          'polylineEncoding': 'ENCODED_POLYLINE',
        },
      );

      final routes = (response.data?['routes'] as List?) ?? const [];
      if (routes.isEmpty) return null;

      final route = routes.first as Map<String, dynamic>;
      final encoded = route['polyline']?['encodedPolyline'] as String?;
      final durationStr = route['duration'] as String?;
      final meters = (route['distanceMeters'] as num?)?.toInt();
      if (encoded == null || durationStr == null || meters == null) return null;

      // Routes API returns duration as "362s" (protobuf Duration string).
      final secs = int.tryParse(durationStr.replaceAll('s', ''));
      if (secs == null) return null;

      return RouteResult(
        polyline: _decodePolyline(encoded),
        durationSeconds: secs,
        distanceMeters: meters,
      );
    } catch (e, st) {
      AppLogger.error(e, st, 'DirectionsService.fetchRoute');
      return null;
    }
  }

  // Google's encoded polyline algorithm format.
  // https://developers.google.com/maps/documentation/utilities/polylinealgorithm
  static List<LatLng> _decodePolyline(String encoded) {
    final points = <LatLng>[];
    int index = 0;
    int lat = 0;
    int lng = 0;

    while (index < encoded.length) {
      int b;
      int shift = 0;
      int result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      final dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      final dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      points.add(LatLng(lat / 1e5, lng / 1e5));
    }
    return points;
  }
}
