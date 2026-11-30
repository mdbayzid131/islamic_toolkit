import 'package:geolocator/geolocator.dart';

import 'coordinates.dart';

/// Exception thrown when device location cannot be retrieved.
class LocationException implements Exception {
  /// Human-readable error message.
  final String message;

  const LocationException(this.message);

  @override
  String toString() => 'LocationException: $message';
}

/// Helper for retrieving the device's current [GeoCoordinates] using Geolocator.
class LocationHelper {
  const LocationHelper();

  /// Checks permissions, requests access if needed, and returns current coordinates.
  ///
  /// Throws a [LocationException] if location services are disabled or permission
  /// is denied.
  Future<GeoCoordinates> getCurrentCoordinates({
    LocationAccuracy accuracy = LocationAccuracy.high,
  }) async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationException(
        'Location services are disabled. Please enable GPS/location.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationException('Location permission was denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        'Location permission is permanently denied. Enable it from app settings.',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(accuracy: accuracy),
    );

    return GeoCoordinates(position.latitude, position.longitude);
  }
}
