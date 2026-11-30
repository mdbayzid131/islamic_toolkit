import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../utils/coordinates.dart';
import 'qibla_calculator.dart';

/// Represents a live Qibla compass reading.
class QiblaDirection {
  /// The Qibla bearing clockwise from North in degrees (0°–360°).
  final double qiblaBearing;

  /// The device's current heading clockwise from North in degrees (0°–360°).
  final double heading;

  /// Clockwise angle in degrees (0°–360°) from the top of the device to Qibla.
  ///
  /// Rotate a North-up needle by `offset * pi / 180` radians to point to Qibla.
  final double offset;

  /// Distance from the given coordinates to the Kaaba in kilometers.
  final double distanceKm;

  /// Ambient magnetic field strength in microtesla (µT), if measured.
  final double? magneticFieldStrength;

  /// True when strong magnetic interference or weak field suggests calibration.
  final bool needsCalibration;

  const QiblaDirection({
    required this.qiblaBearing,
    required this.heading,
    required this.offset,
    required this.distanceKm,
    this.magneticFieldStrength,
    this.needsCalibration = false,
  });

  /// Offset in radians, convenient for [Transform.rotate].
  double get offsetRadians => offset * math.pi / 180.0;

  /// Returns true when the device is aligned within [toleranceDegrees] of Qibla.
  bool isAligned({double toleranceDegrees = 3.0}) {
    final shortest = offset > 180.0 ? 360.0 - offset : offset;
    return shortest <= toleranceDegrees;
  }
}

/// Provides live Qibla compass streams using device magnetometer and accelerometer.
class QiblaCompass {
  const QiblaCompass._();

  /// Streams tilt-compensated [QiblaDirection] updates for [coordinates].
  ///
  /// [smoothingFactor] controls low-pass filtering (0.0 to 1.0, default 0.2).
  /// Lower values give smoother needle movement; higher values react faster.
  static Stream<QiblaDirection> stream(
    GeoCoordinates coordinates, {
    double smoothingFactor = 0.2,
    Duration samplingPeriod = SensorInterval.uiInterval,
  }) {
    final qiblaBearing = QiblaCalculator.calculateBearing(coordinates);
    final distanceKm = QiblaCalculator.distanceToKaabaKm(coordinates);

    // Default flat gravity vector until the accelerometer emits a reading.
    double ax = 0.0;
    double ay = 0.0;
    double az = 9.81;
    double? smoothedHeading;

    late StreamController<QiblaDirection> controller;
    StreamSubscription<AccelerometerEvent>? accelSub;
    StreamSubscription<MagnetometerEvent>? magSub;

    controller = StreamController<QiblaDirection>(
      onListen: () {
        accelSub = accelerometerEventStream(samplingPeriod: samplingPeriod)
            .listen(
              (event) {
                ax = event.x;
                ay = event.y;
                az = event.z;
              },
              onError: (_) {
                // Keep default flat gravity vector if accelerometer is unavailable.
              },
            );

        magSub = magnetometerEventStream(samplingPeriod: samplingPeriod)
            .listen((mag) {
              final rawHeading = computeTiltCompensatedHeading(
                mx: mag.x,
                my: mag.y,
                mz: mag.z,
                ax: ax,
                ay: ay,
                az: az,
              );
              if (rawHeading == null) return;

              smoothedHeading = _smoothAngle(
                previous: smoothedHeading,
                current: rawHeading,
                alpha: smoothingFactor.clamp(0.05, 1.0),
              );

              final heading = smoothedHeading!;
              final offset = QiblaCalculator.calculateOffset(
                qiblaBearing: qiblaBearing,
                heading: heading,
              );
              final magnitude = math.sqrt(
                mag.x * mag.x + mag.y * mag.y + mag.z * mag.z,
              );
              final needsCalibration = magnitude < 15.0 || magnitude > 120.0;

              controller.add(
                QiblaDirection(
                  qiblaBearing: qiblaBearing,
                  heading: heading,
                  offset: offset,
                  distanceKm: distanceKm,
                  magneticFieldStrength: magnitude,
                  needsCalibration: needsCalibration,
                ),
              );
            }, onError: controller.addError);
      },
      onCancel: () async {
        await accelSub?.cancel();
        await magSub?.cancel();
      },
    );

    return controller.stream;
  }

  /// Computes tilt-compensated compass heading in degrees (0°–360°) clockwise
  /// from Magnetic North using accelerometer (`ax, ay, az`) and magnetometer
  /// (`mx, my, mz`) vectors. Returns `null` if vectors are degenerate.
  static double? computeTiltCompensatedHeading({
    required double mx,
    required double my,
    required double mz,
    required double ax,
    required double ay,
    required double az,
  }) {
    final normA = math.sqrt(ax * ax + ay * ay + az * az);
    if (normA < 1e-6) return null;

    final gx = ax / normA;
    final gy = ay / normA;
    final gz = az / normA;

    // East vector = M x G
    final ex = my * gz - mz * gy;
    final ey = mz * gx - mx * gz;
    final ez = mx * gy - my * gx;

    final normE = math.sqrt(ex * ex + ey * ey + ez * ez);
    if (normE < 1e-6) return null;

    final invE = 1.0 / normE;
    final enx = ex * invE;
    final eny = ey * invE;
    final enz = ez * invE;

    // North vector = G x East_normalized
    final ny = gz * enx - gx * enz;

    final azimuthRad = math.atan2(eny, ny);
    final azimuthDeg = azimuthRad * 180.0 / math.pi;
    return (azimuthDeg + 360.0) % 360.0;
  }

  static double _smoothAngle({
    required double? previous,
    required double current,
    required double alpha,
  }) {
    if (previous == null) return current;
    // Shortest signed angular difference in [-180, 180]
    final delta = ((current - previous + 540.0) % 360.0) - 180.0;
    return (previous + alpha * delta + 360.0) % 360.0;
  }
}

/// A ready-to-use builder widget that listens to [QiblaCompass.stream]
/// and passes the live [QiblaDirection] snapshot to [builder].
class QiblaCompassBuilder extends StatefulWidget {
  /// User location coordinates used to compute the Qibla bearing.
  final GeoCoordinates coordinates;

  /// Low-pass filter factor between 0.05 and 1.0.
  final double smoothingFactor;

  /// Builder invoked with the current [AsyncSnapshot<QiblaDirection>].
  final Widget Function(
    BuildContext context,
    AsyncSnapshot<QiblaDirection> snapshot,
  )
  builder;

  const QiblaCompassBuilder({
    super.key,
    required this.coordinates,
    required this.builder,
    this.smoothingFactor = 0.2,
  });

  @override
  State<QiblaCompassBuilder> createState() => _QiblaCompassBuilderState();
}

class _QiblaCompassBuilderState extends State<QiblaCompassBuilder> {
  late Stream<QiblaDirection> _stream;

  @override
  void initState() {
    super.initState();
    _stream = QiblaCompass.stream(
      widget.coordinates,
      smoothingFactor: widget.smoothingFactor,
    );
  }

  @override
  void didUpdateWidget(covariant QiblaCompassBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.coordinates != widget.coordinates ||
        oldWidget.smoothingFactor != widget.smoothingFactor) {
      _stream = QiblaCompass.stream(
        widget.coordinates,
        smoothingFactor: widget.smoothingFactor,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QiblaDirection>(
      stream: _stream,
      builder: widget.builder,
    );
  }
}
