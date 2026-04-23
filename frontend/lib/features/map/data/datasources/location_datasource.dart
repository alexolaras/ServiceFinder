import 'package:geolocator/geolocator.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../../domain/entities/location_entity.dart';

/// Wraps Geolocator calls behind an abstraction.
abstract class LocationDataSource {
  Future<LocationEntity> getCurrentLocation();
}

class LocationDataSourceImpl implements LocationDataSource {
  final LocalStorage _localStorage;

  LocationDataSourceImpl({required LocalStorage localStorage})
      : _localStorage = localStorage;

  @override
  Future<LocationEntity> getCurrentLocation() async {
    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return _fallbackLocation();
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return _fallbackLocation();
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return _fallbackLocation();
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      await _localStorage.setDouble(
        AppConstants.lastKnownLatKey,
        position.latitude,
      );
      await _localStorage.setDouble(
        AppConstants.lastKnownLngKey,
        position.longitude,
      );

      return LocationEntity(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on LocationException {
      rethrow;
    } catch (_) {
      return _fallbackLocation();
    }
  }

  LocationEntity _fallbackLocation() {
    final cachedLat = _localStorage.getDouble(AppConstants.lastKnownLatKey);
    final cachedLng = _localStorage.getDouble(AppConstants.lastKnownLngKey);
    if (cachedLat != null && cachedLng != null) {
      return LocationEntity(latitude: cachedLat, longitude: cachedLng);
    }
    return const LocationEntity(
      latitude: AppConstants.defaultLatitude,
      longitude: AppConstants.defaultLongitude,
    );
  }
}
