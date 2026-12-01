import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../utils/coordinates.dart';
import '../../utils/islamic_locale.dart';
import '../qibla_calculator.dart';
import '../qibla_compass.dart';

/// Visual styling and behavior options for [QiblaCompassView].
@immutable
class QiblaCompassTheme {
  /// Diameter of the circular compass dial.
  final double size;

  /// Background color of the compass dial.
  final Color? dialColor;

  /// Outer ring and degree tick color.
  final Color? ringColor;

  /// Color of cardinal labels (N, E, S, W) and degree numbers.
  final Color? labelColor;

  /// Color of the Qibla needle when not yet aligned.
  final Color? needleColor;

  /// Accent color used when the device is aligned with Qibla.
  final Color? alignedColor;

  /// Whether to show the numeric Qibla bearing & heading below the compass.
  final bool showInfo;

  /// Whether to show the distance to the Kaaba in kilometers.
  final bool showDistance;

  /// Tolerance in degrees for considering the device aligned with Qibla.
  final double alignmentToleranceDegrees;

  /// Trigger subtle haptic feedback when the user aligns with Qibla.
  final bool hapticFeedbackOnAlign;

  /// Localization used for Qibla labels, cardinals, and numerals.
  final IslamicLocale locale;

  const QiblaCompassTheme({
    this.size = 250,
    this.dialColor,
    this.ringColor,
    this.labelColor,
    this.needleColor,
    this.alignedColor,
    this.showInfo = true,
    this.showDistance = true,
    this.alignmentToleranceDegrees = 3.0,
    this.hapticFeedbackOnAlign = true,
    this.locale = IslamicLocale.english,
  });

  /// Returns a copy of this theme with selected properties overridden.
  QiblaCompassTheme copyWith({
    double? size,
    Color? dialColor,
    Color? ringColor,
    Color? labelColor,
    Color? needleColor,
    Color? alignedColor,
    bool? showInfo,
    bool? showDistance,
    double? alignmentToleranceDegrees,
    bool? hapticFeedbackOnAlign,
    IslamicLocale? locale,
  }) {
    return QiblaCompassTheme(
      size: size ?? this.size,
      dialColor: dialColor ?? this.dialColor,
      ringColor: ringColor ?? this.ringColor,
      labelColor: labelColor ?? this.labelColor,
      needleColor: needleColor ?? this.needleColor,
      alignedColor: alignedColor ?? this.alignedColor,
      showInfo: showInfo ?? this.showInfo,
      showDistance: showDistance ?? this.showDistance,
      alignmentToleranceDegrees:
          alignmentToleranceDegrees ?? this.alignmentToleranceDegrees,
      hapticFeedbackOnAlign:
          hapticFeedbackOnAlign ?? this.hapticFeedbackOnAlign,
      locale: locale ?? this.locale,
    );
  }
}

/// Ready-to-use, customizable Qibla compass widget with shortest-path smooth
/// rotation, cardinal dial, magnetic calibration hint, and custom builder hooks.
class QiblaCompassView extends StatefulWidget {
  /// Geographic coordinates used to compute Qibla direction and distance.
  final GeoCoordinates coordinates;

  /// Styling, localization, and behavior configuration.
  final QiblaCompassTheme theme;

  /// Low-pass smoothing factor passed to [QiblaCompass.stream].
  final double smoothingFactor;

  /// Optional fixed direction for previews, testing, or sensorless devices.
  final QiblaDirection? staticDirection;

  /// Optional custom needle widget rendered on top of the dial.
  final Widget Function(BuildContext context, QiblaDirection direction)?
  needleBuilder;

  /// Optional custom widget replacing the entire compass dial.
  final Widget Function(BuildContext context, QiblaDirection direction)?
  dialBuilder;

  /// Optional custom widget shown while waiting for the first sensor reading.
  final WidgetBuilder? loadingBuilder;

  /// Optional custom widget shown when compass sensors emit an error.
  final Widget Function(BuildContext context, Object error)? errorBuilder;

  /// Called whenever the device enters or leaves Qibla alignment.
  final ValueChanged<bool>? onAlignmentChanged;

  const QiblaCompassView({
    super.key,
    required this.coordinates,
    this.theme = const QiblaCompassTheme(),
    this.smoothingFactor = 0.2,
    this.staticDirection,
    this.needleBuilder,
    this.dialBuilder,
    this.loadingBuilder,
    this.errorBuilder,
    this.onAlignmentChanged,
  });

  @override
  State<QiblaCompassView> createState() => _QiblaCompassViewState();
}

class _QiblaCompassViewState extends State<QiblaCompassView> {
  late Stream<QiblaDirection> _stream;
  bool _wasAligned = false;

  double? _lastDialDeg;
  double _cumulativeDialTurns = 0.0;

  double? _lastNeedleDeg;
  double _cumulativeNeedleTurns = 0.0;

  @override
  void initState() {
    super.initState();
    _stream = _createStream();
  }

  @override
  void didUpdateWidget(covariant QiblaCompassView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.coordinates != widget.coordinates ||
        oldWidget.smoothingFactor != widget.smoothingFactor) {
      _wasAligned = false;
      _lastDialDeg = null;
      _lastNeedleDeg = null;
      _cumulativeDialTurns = 0.0;
      _cumulativeNeedleTurns = 0.0;
      _stream = _createStream();
    }
  }

  Stream<QiblaDirection> _createStream() {
    return QiblaCompass.stream(
      widget.coordinates,
      smoothingFactor: widget.smoothingFactor,
    );
  }

  double _nextTurns({
    required double targetDegrees,
    required double? previousDegrees,
    required double currentTurns,
    required void Function(double deg, double turns) save,
  }) {
    if (previousDegrees == null) {
      final turns = targetDegrees / 360.0;
      save(targetDegrees, turns);
      return turns;
    }
    final deltaDeg =
        ((targetDegrees - previousDegrees + 540.0) % 360.0) - 180.0;
    final turns = currentTurns + (deltaDeg / 360.0);
    save(targetDegrees, turns);
    return turns;
  }

  void _handleAlignment(bool isAligned) {
    if (isAligned == _wasAligned) return;
    _wasAligned = isAligned;
    if (isAligned && widget.theme.hapticFeedbackOnAlign) {
      HapticFeedback.selectionClick();
    }
    if (widget.onAlignmentChanged != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onAlignmentChanged?.call(isAligned);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.staticDirection != null) {
      return _buildCompass(context, widget.staticDirection!, isLive: false);
    }

    return StreamBuilder<QiblaDirection>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          if (widget.errorBuilder != null) {
            return widget.errorBuilder!(context, snapshot.error!);
          }
          return _buildStaticFallback(
            context,
            statusMessage: widget.theme.locale.sensorUnavailableLabel,
          );
        }

        if (!snapshot.hasData) {
          if (widget.loadingBuilder != null) {
            return widget.loadingBuilder!(context);
          }
          return _buildStaticFallback(
            context,
            statusMessage: widget.theme.locale.calibratingLabel,
          );
        }

        return _buildCompass(context, snapshot.data!, isLive: true);
      },
    );
  }

  Widget _buildStaticFallback(
    BuildContext context, {
    required String statusMessage,
  }) {
    final bearing = QiblaCalculator.calculateBearing(widget.coordinates);
    final distance = QiblaCalculator.distanceToKaabaKm(widget.coordinates);
    final fallback = QiblaDirection(
      qiblaBearing: bearing,
      heading: 0,
      offset: bearing,
      distanceKm: distance,
    );
    return _buildCompass(
      context,
      fallback,
      isLive: false,
      statusMessage: statusMessage,
    );
  }

  Widget _buildCompass(
    BuildContext context,
    QiblaDirection direction, {
    required bool isLive,
    String? statusMessage,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final t = widget.theme;
    final locale = t.locale;

    final alignedColor = t.alignedColor ?? const Color(0xFF16A34A);
    final needleColor = t.needleColor ?? colorScheme.primary;
    final dialColor = t.dialColor ?? colorScheme.surface;
    final ringColor = t.ringColor ?? colorScheme.outlineVariant;
    final labelColor = t.labelColor ?? colorScheme.onSurface;

    final isAligned =
        isLive &&
        direction.isAligned(toleranceDegrees: t.alignmentToleranceDegrees);
    if (isLive) {
      _handleAlignment(isAligned);
    }

    final activeColor = isAligned ? alignedColor : needleColor;

    final dialTurns = isLive
        ? _nextTurns(
            targetDegrees: -direction.heading,
            previousDegrees: _lastDialDeg,
            currentTurns: _cumulativeDialTurns,
            save: (deg, turns) {
              _lastDialDeg = deg;
              _cumulativeDialTurns = turns;
            },
          )
        : 0.0;

    final needleTurns = isLive
        ? _nextTurns(
            targetDegrees: direction.offset,
            previousDegrees: _lastNeedleDeg,
            currentTurns: _cumulativeNeedleTurns,
            save: (deg, turns) {
              _lastNeedleDeg = deg;
              _cumulativeNeedleTurns = turns;
            },
          )
        : direction.offset / 360.0;

    final bearingText = locale.localizeDigits(
      direction.qiblaBearing.toStringAsFixed(1),
    );
    final headingText = locale.localizeDigits(
      direction.heading.toStringAsFixed(0),
    );
    final distanceText = locale.localizeDigits(
      direction.distanceKm.toStringAsFixed(0),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.dialBuilder != null)
          widget.dialBuilder!(context, direction)
        else
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: t.size,
            height: t.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dialColor,
              border: Border.all(
                color: isAligned ? alignedColor : ringColor,
                width: isAligned ? 4 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isAligned ? alignedColor : Colors.black).withValues(
                    alpha: isAligned ? 0.24 : 0.08,
                  ),
                  blurRadius: isAligned ? 26 : 16,
                  spreadRadius: isAligned ? 3 : 0,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedRotation(
                  turns: dialTurns,
                  duration: const Duration(milliseconds: 140),
                  curve: Curves.easeOut,
                  child: CustomPaint(
                    size: Size.square(t.size),
                    painter: _CompassDialPainter(
                      ringColor: ringColor,
                      labelColor: labelColor,
                      accentColor: activeColor,
                      northLabel: locale.cardinalDirections[0],
                      eastLabel: locale.cardinalDirections[2],
                      southLabel: locale.cardinalDirections[4],
                      westLabel: locale.cardinalDirections[6],
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: needleTurns,
                  duration: const Duration(milliseconds: 140),
                  curve: Curves.easeOut,
                  child: widget.needleBuilder != null
                      ? widget.needleBuilder!(context, direction)
                      : _DefaultQiblaNeedle(
                          size: t.size,
                          color: activeColor,
                          tailColor: ringColor,
                        ),
                ),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: activeColor,
                    border: Border.all(color: dialColor, width: 2.5),
                  ),
                ),
              ],
            ),
          ),
        if (t.showInfo) ...[
          const SizedBox(height: 18),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            decoration: BoxDecoration(
              color: activeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isAligned ? Icons.check_circle : Icons.explore,
                  size: 18,
                  color: activeColor,
                ),
                const SizedBox(width: 6),
                Text(
                  isAligned
                      ? locale.alignedLabel
                      : '${locale.qiblaLabel} $bearingText° ${locale.cardinalLabel(direction.qiblaBearing)}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: activeColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isLive
                ? '${locale.headingLabel}: $headingText°'
                : (statusMessage ?? locale.staticDirectionLabel),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ],
        if (t.showDistance) ...[
          const SizedBox(height: 4),
          Text(
            '$distanceText ${locale.distanceToKaabaLabel}',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ],
        if (isLive && direction.needsCalibration) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              locale.calibrationHintLabel,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Colors.amber.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DefaultQiblaNeedle extends StatelessWidget {
  final double size;
  final Color color;
  final Color tailColor;

  const _DefaultQiblaNeedle({
    required this.size,
    required this.color,
    required this.tailColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 0.72,
      height: size * 0.72,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.mosque, size: 16, color: Colors.white),
          ),
          Expanded(
            child: CustomPaint(
              size: const Size(24, double.infinity),
              painter: _NeedlePainter(color: color, isTip: true),
            ),
          ),
          Expanded(
            child: CustomPaint(
              size: const Size(24, double.infinity),
              painter: _NeedlePainter(
                color: tailColor.withValues(alpha: 0.45),
                isTip: false,
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _NeedlePainter extends CustomPainter {
  final Color color;
  final bool isTip;

  const _NeedlePainter({required this.color, required this.isTip});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final path = Path();
    if (isTip) {
      path
        ..moveTo(centerX, 0)
        ..lineTo(centerX - 7, size.height)
        ..lineTo(centerX + 7, size.height)
        ..close();
    } else {
      path
        ..moveTo(centerX - 5, 0)
        ..lineTo(centerX + 5, 0)
        ..lineTo(centerX, size.height)
        ..close();
    }

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _NeedlePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.isTip != isTip;
}

class _CompassDialPainter extends CustomPainter {
  final Color ringColor;
  final Color labelColor;
  final Color accentColor;
  final String northLabel;
  final String eastLabel;
  final String southLabel;
  final String westLabel;

  const _CompassDialPainter({
    required this.ringColor,
    required this.labelColor,
    required this.accentColor,
    required this.northLabel,
    required this.eastLabel,
    required this.southLabel,
    required this.westLabel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    canvas.drawCircle(
      center,
      radius * 0.56,
      Paint()
        ..color = ringColor.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final minorPaint = Paint()
      ..color = ringColor
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final majorPaint = Paint()
      ..color = labelColor.withValues(alpha: 0.75)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    for (var deg = 0; deg < 360; deg += 5) {
      final isMajor = deg % 30 == 0;
      final isMedium = deg % 15 == 0;
      final tickLength = isMajor ? 12.0 : (isMedium ? 8.0 : 5.0);

      final rad = (deg - 90) * math.pi / 180.0;
      final outer = Offset(
        center.dx + (radius - 10) * math.cos(rad),
        center.dy + (radius - 10) * math.sin(rad),
      );
      final inner = Offset(
        center.dx + (radius - 10 - tickLength) * math.cos(rad),
        center.dy + (radius - 10 - tickLength) * math.sin(rad),
      );

      canvas.drawLine(inner, outer, isMajor ? majorPaint : minorPaint);
    }

    final cardinals = {
      0: northLabel,
      90: eastLabel,
      180: southLabel,
      270: westLabel,
    };
    for (final entry in cardinals.entries) {
      final rad = (entry.key - 90) * math.pi / 180.0;
      final textOffset = Offset(
        center.dx + (radius - 34) * math.cos(rad),
        center.dy + (radius - 34) * math.sin(rad),
      );

      final painter = TextPainter(
        text: TextSpan(
          text: entry.value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: entry.key == 0 ? accentColor : labelColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      painter.paint(
        canvas,
        Offset(
          textOffset.dx - painter.width / 2,
          textOffset.dy - painter.height / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CompassDialPainter oldDelegate) {
    return oldDelegate.ringColor != ringColor ||
        oldDelegate.labelColor != labelColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.northLabel != northLabel ||
        oldDelegate.eastLabel != eastLabel ||
        oldDelegate.southLabel != southLabel ||
        oldDelegate.westLabel != westLabel;
  }
}
