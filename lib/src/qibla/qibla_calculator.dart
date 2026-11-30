import 'dart:math' as math;

import '../utils/coordinates.dart';

/// Pure mathematical calculations for Qibla direction and distance to the Kaaba.
class QiblaCalculator {
  const QiblaCalculator._();

  static const double _earthRadiusKm = 6371.0;

  /// Calculates the Qibla bearing in degrees clockwise from True North (0°–360°)
  /// from the given [coordinates] toward the Kaaba in Makkah.
  static double calculateBearing(GeoCoordinates coordinates) {
    if (coordinates == GeoCoordinates.kaaba) {
      return 0.0;
    }

    final lat1 = coordinates.latitudeRad;
    final lon1 = coordinates.longitudeRad;
    final lat2 = GeoCoordinates.kaaba.latitudeRad;
    final lon2 = GeoCoordinates.kaaba.longitudeRad;

    final dLon = lon2 - lon1;

    final y = math.sin(dLon) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);

    final bearingRad = math.atan2(y, x);
    final bearingDeg = bearingRad * 180.0 / math.pi;
    return (bearingDeg + 360.0) % 360.0;
  }

  /// Calculates the great-circle distance in kilometers from [coordinates]
  /// to the Kaaba using the Haversine formula.
  static double distanceToKaabaKm(GeoCoordinates coordinates) {
    final lat1 = coordinates.latitudeRad;
    final lon1 = coordinates.longitudeRad;
    final lat2 = GeoCoordinates.kaaba.latitudeRad;
    final lon2 = GeoCoordinates.kaaba.longitudeRad;

    final dLat = lat2 - lat1;
    final dLon = lon2 - lon1;

    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(dLon / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return _earthRadiusKm * c;
  }

  /// Calculates the clockwise angular offset (0°–360°) from the device's
  /// current [heading] to the [qiblaBearing].
  static double calculateOffset({
    required double qiblaBearing,
    required double heading,
  }) {
    return (qiblaBearing - heading + 360.0) % 360.0;
  }
}
