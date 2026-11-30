import 'dart:math' as math;

/// Geographic coordinates represented by [latitude] and [longitude] in degrees.
class GeoCoordinates {
  /// Latitude in degrees, between -90.0 and 90.0.
  final double latitude;

  /// Longitude in degrees, between -180.0 and 180.0.
  final double longitude;

  /// Coordinates of the Holy Kaaba in Makkah, Saudi Arabia.
  static const GeoCoordinates kaaba = GeoCoordinates(21.422487, 39.826206);

  /// Creates [GeoCoordinates] and validates coordinate bounds.
  const GeoCoordinates(this.latitude, this.longitude)
    : assert(
        latitude >= -90.0 && latitude <= 90.0,
        'Latitude must be between -90 and 90 degrees.',
      ),
      assert(
        longitude >= -180.0 && longitude <= 180.0,
        'Longitude must be between -180 and 180 degrees.',
      );

  /// Latitude in radians.
  double get latitudeRad => latitude * math.pi / 180.0;

  /// Longitude in radians.
  double get longitudeRad => longitude * math.pi / 180.0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GeoCoordinates &&
          runtimeType == other.runtimeType &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => 'GeoCoordinates(lat: $latitude, lng: $longitude)';
}
