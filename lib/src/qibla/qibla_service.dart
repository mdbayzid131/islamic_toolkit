import '../utils/coordinates.dart';
import '../utils/location_helper.dart';
import 'qibla_calculator.dart';
import 'qibla_compass.dart';

/// High-level facade for Qibla direction and compass operations.
class QiblaService {
  /// Helper used to fetch device coordinates when location is not provided.
  final LocationHelper locationHelper;

  const QiblaService({this.locationHelper = const LocationHelper()});

  /// Returns the static Qibla bearing (0°–360°) for [coordinates].
  double getBearing(GeoCoordinates coordinates) {
    return QiblaCalculator.calculateBearing(coordinates);
  }

  /// Returns the distance to the Kaaba in kilometers for [coordinates].
  double getDistanceToKaabaKm(GeoCoordinates coordinates) {
    return QiblaCalculator.distanceToKaabaKm(coordinates);
  }

  /// Fetches the device's current GPS location and returns its Qibla bearing.
  Future<double> getCurrentBearing() async {
    final coords = await locationHelper.getCurrentCoordinates();
    return QiblaCalculator.calculateBearing(coords);
  }

  /// Returns a live stream of [QiblaDirection] readings for [coordinates].
  Stream<QiblaDirection> compassStream(
    GeoCoordinates coordinates, {
    double smoothingFactor = 0.2,
  }) {
    return QiblaCompass.stream(coordinates, smoothingFactor: smoothingFactor);
  }
}
