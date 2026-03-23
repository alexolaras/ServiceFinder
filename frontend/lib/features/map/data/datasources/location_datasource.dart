import 'package:geolocator/geolocator.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/location_entity.dart';

/// Wraps Geolocator calls behind an abstraction.
abstract class LocationDataSource {
  Future<LocationEntity> getCurrentLocation();
}

class LocationDataSourceImpl implements LocationDataSource {
  @override
  Future<LocationEntity> getCurrentLocation() async {
    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw const LocationException(
          message: 'Location services are disabled.',
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw const LocationException(
            message: 'Location permission denied.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw const LocationException(
          message:
              'Location permissions are permanently denied. '
              'Please enable them in settings.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LocationEntity(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on LocationException {
      rethrow;
    } catch (_) {
      throw const LocationException(
        message: 'Unable to determine your location. Please try again.',
      );
    }
  }
}
