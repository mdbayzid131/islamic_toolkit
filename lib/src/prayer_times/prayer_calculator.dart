import 'dart:math' as math;

import '../utils/coordinates.dart';
import 'prayer_models.dart';

/// Offline astronomical calculator for daily Islamic prayer times.
class PrayerTimesCalculator {
  const PrayerTimesCalculator._();

  static const double _degToRad = math.pi / 180.0;
  static const double _radToDeg = 180.0 / math.pi;

  /// Standard solar depression angle at sunrise/sunset (refraction + solar radius).
  static const double _sunriseAngle = 0.833;

  /// Calculates [PrayerTimes] for the given [coordinates] and [date].
  ///
  /// If [timeZoneOffset] is omitted, `date.timeZoneOffset` (or local offset)
  /// is used.
  static PrayerTimes calculate({
    required GeoCoordinates coordinates,
    DateTime? date,
    CalculationParameters? parameters,
    Duration? timeZoneOffset,
  }) {
    final targetDate = date ?? DateTime.now();
    final params =
        parameters ??
        CalculationParameters.fromMethod(CalculationMethod.muslimWorldLeague);
    final tzOffset = timeZoneOffset ?? targetDate.timeZoneOffset;
    final tzHours = tzOffset.inMinutes / 60.0;

    final baseDate = DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
    );
    final jd =
        _julianDate(targetDate.year, targetDate.month, targetDate.day) -
        coordinates.longitude / (15.0 * 24.0);

    // Initial seed times (in fractional hours of local day)
    var fajrH = 5.0;
    var sunriseH = 6.0;
    var dhuhrH = 12.0;
    var asrH = 15.0;
    var sunsetH = 18.0;
    var maghribH = 18.0;
    var ishaH = 19.0;

    // Two-pass refinement for sub-minute astronomical accuracy
    for (var pass = 0; pass < 2; pass++) {
      dhuhrH = _computeMidDay(
        jd + _dayFraction(dhuhrH, tzHours),
        coordinates.longitude,
        tzHours,
      );

      sunriseH = _sunAngleTime(
        jd + _dayFraction(sunriseH, tzHours),
        coordinates: coordinates,
        tzHours: tzHours,
        angle: _sunriseAngle,
        isMorning: true,
      );

      sunsetH = _sunAngleTime(
        jd + _dayFraction(sunsetH, tzHours),
        coordinates: coordinates,
        tzHours: tzHours,
        angle: _sunriseAngle,
        isMorning: false,
      );

      fajrH = _sunAngleTime(
        jd + _dayFraction(fajrH, tzHours),
        coordinates: coordinates,
        tzHours: tzHours,
        angle: params.fajrAngle,
        isMorning: true,
      );

      asrH = _computeAsrTime(
        jd + _dayFraction(asrH, tzHours),
        coordinates: coordinates,
        tzHours: tzHours,
        shadowFactor: params.madhab.shadowFactor,
      );

      maghribH = params.maghribAngle == null
          ? sunsetH
          : _sunAngleTime(
              jd + _dayFraction(maghribH, tzHours),
              coordinates: coordinates,
              tzHours: tzHours,
              angle: params.maghribAngle!,
              isMorning: false,
            );

      if (params.ishaIntervalMinutes != null) {
        ishaH = maghribH + params.ishaIntervalMinutes! / 60.0;
      } else {
        ishaH = _sunAngleTime(
          jd + _dayFraction(ishaH, tzHours),
          coordinates: coordinates,
          tzHours: tzHours,
          angle: params.ishaAngle,
          isMorning: false,
        );
      }
    }

    // Apply high-latitude fallback if twilight angles fail to converge
    final nightDuration = _fixHour(sunriseH - sunsetH + 24.0);
    final fajrPortion = _nightPortion(params, params.fajrAngle, nightDuration);
    if (fajrH.isNaN || _timeDiff(fajrH, sunriseH) > fajrPortion) {
      fajrH = sunriseH - fajrPortion;
    }
    if (params.ishaIntervalMinutes == null) {
      final ishaPortion = _nightPortion(
        params,
        params.ishaAngle,
        nightDuration,
      );
      if (ishaH.isNaN || _timeDiff(sunsetH, ishaH) > ishaPortion) {
        ishaH = sunsetH + ishaPortion;
      }
    }

    DateTime toDateTime(double hours, [PrayerType? prayer]) {
      final adjMinutes = prayer != null ? (params.adjustments[prayer] ?? 0) : 0;
      final totalMinutes = (hours * 60.0).round() + adjMinutes;
      return baseDate.add(Duration(minutes: totalMinutes));
    }

    final fajrDt = toDateTime(fajrH, PrayerType.fajr);
    final sunriseDt = toDateTime(sunriseH, PrayerType.sunrise);
    final dhuhrDt = toDateTime(dhuhrH, PrayerType.dhuhr);
    final asrDt = toDateTime(asrH, PrayerType.asr);
    final maghribDt = toDateTime(maghribH, PrayerType.maghrib);
    final ishaDt = toDateTime(ishaH, PrayerType.isha);
    final imsakDt = fajrDt.subtract(const Duration(minutes: 10));
    final ishraqDt = sunriseDt.add(const Duration(minutes: 15));
    final midnightDt = toDateTime(sunsetH + nightDuration / 2.0);
    final lastThirdDt = toDateTime(sunsetH + (nightDuration * 2.0 / 3.0));

    return PrayerTimes(
      date: baseDate,
      fajr: fajrDt,
      sunrise: sunriseDt,
      dhuhr: dhuhrDt,
      asr: asrDt,
      maghrib: maghribDt,
      isha: ishaDt,
      imsak: imsakDt,
      ishraq: ishraqDt,
      midnight: midnightDt,
      lastThirdOfNight: lastThirdDt,
    );
  }

  static double _dayFraction(double localHours, double tzHours) {
    return (localHours - tzHours) / 24.0;
  }

  static double _julianDate(int year, int month, int day) {
    var y = year;
    var m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100.0).floor();
    final b = 2 - a + (a / 4.0).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524.5;
  }

  static ({double declination, double equationOfTime}) _sunPosition(double jd) {
    final d = jd - 2451545.0;
    final g = _fixAngle(357.529 + 0.98560028 * d);
    final q = _fixAngle(280.459 + 0.98564736 * d);
    final l = _fixAngle(q + 1.915 * _sinDeg(g) + 0.020 * _sinDeg(2 * g));
    final e = 23.439 - 0.00000036 * d;

    final ra = _atan2Deg(_cosDeg(e) * _sinDeg(l), _cosDeg(l)) / 15.0;
    final eqt = _fixSignedHour(q / 15.0 - ra);
    final decl = _asinDeg(_sinDeg(e) * _sinDeg(l));

    return (declination: decl, equationOfTime: eqt);
  }

  static double _computeMidDay(double jd, double longitude, double tzHours) {
    final sun = _sunPosition(jd);
    return _fixHour(12.0 + tzHours - longitude / 15.0 - sun.equationOfTime);
  }

  static double _sunAngleTime(
    double jd, {
    required GeoCoordinates coordinates,
    required double tzHours,
    required double angle,
    required bool isMorning,
  }) {
    final sun = _sunPosition(jd);
    final noon = _fixHour(
      12.0 + tzHours - coordinates.longitude / 15.0 - sun.equationOfTime,
    );

    final numerator =
        -_sinDeg(angle) -
        _sinDeg(sun.declination) * _sinDeg(coordinates.latitude);
    final denominator =
        _cosDeg(sun.declination) * _cosDeg(coordinates.latitude);

    final cosT = numerator / denominator;
    if (cosT < -1.0 || cosT > 1.0) {
      return double.nan;
    }

    final t = _acosDeg(cosT) / 15.0;
    return noon + (isMorning ? -t : t);
  }

  static double _computeAsrTime(
    double jd, {
    required GeoCoordinates coordinates,
    required double tzHours,
    required int shadowFactor,
  }) {
    final sun = _sunPosition(jd);
    final noon = _fixHour(
      12.0 + tzHours - coordinates.longitude / 15.0 - sun.equationOfTime,
    );

    final angle = -_acotDeg(
      shadowFactor + _tanDeg((coordinates.latitude - sun.declination).abs()),
    );

    final numerator =
        -_sinDeg(angle) -
        _sinDeg(sun.declination) * _sinDeg(coordinates.latitude);
    final denominator =
        _cosDeg(sun.declination) * _cosDeg(coordinates.latitude);

    final cosT = numerator / denominator;
    if (cosT < -1.0 || cosT > 1.0) {
      return double.nan;
    }

    final t = _acosDeg(cosT) / 15.0;
    return noon + t;
  }

  static double _nightPortion(
    CalculationParameters params,
    double angle,
    double nightDuration,
  ) {
    switch (params.highLatitudeRule) {
      case HighLatitudeRule.middleOfTheNight:
        return nightDuration / 2.0;
      case HighLatitudeRule.seventhOfTheNight:
        return nightDuration / 7.0;
      case HighLatitudeRule.twilightAngle:
        return nightDuration * (angle / 60.0);
    }
  }

  static double _timeDiff(double t1, double t2) => _fixHour(t2 - t1);

  static double _fixAngle(double a) => (a % 360.0 + 360.0) % 360.0;
  static double _fixHour(double h) => (h % 24.0 + 24.0) % 24.0;
  static double _fixSignedHour(double h) =>
      ((h + 12.0) % 24.0 + 24.0) % 24.0 - 12.0;

  static double _sinDeg(double d) => math.sin(d * _degToRad);
  static double _cosDeg(double d) => math.cos(d * _degToRad);
  static double _tanDeg(double d) => math.tan(d * _degToRad);
  static double _asinDeg(double x) => math.asin(x) * _radToDeg;
  static double _acosDeg(double x) => math.acos(x) * _radToDeg;
  static double _atan2Deg(double y, double x) => math.atan2(y, x) * _radToDeg;
  static double _acotDeg(double x) => math.atan(1.0 / x) * _radToDeg;
}
