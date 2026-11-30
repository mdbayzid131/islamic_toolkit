import '../utils/coordinates.dart';
import '../utils/location_helper.dart';
import 'prayer_calculator.dart';
import 'prayer_models.dart';

/// High-level facade for calculating daily prayer times.
class PrayerTimesService {
  /// Helper used to fetch device coordinates when location is not provided.
  final LocationHelper locationHelper;

  const PrayerTimesService({this.locationHelper = const LocationHelper()});

  /// Calculates [PrayerTimes] for the given [coordinates].
  PrayerTimes calculate({
    required GeoCoordinates coordinates,
    DateTime? date,
    CalculationMethod method = CalculationMethod.muslimWorldLeague,
    AsrMadhab? madhab,
    HighLatitudeRule highLatitudeRule = HighLatitudeRule.middleOfTheNight,
    Map<PrayerType, int> adjustments = const {},
    CalculationParameters? customParameters,
    Duration? timeZoneOffset,
  }) {
    final params =
        customParameters ??
        CalculationParameters.fromMethod(
          method,
          madhab: madhab,
          highLatitudeRule: highLatitudeRule,
          adjustments: adjustments,
        );

    return PrayerTimesCalculator.calculate(
      coordinates: coordinates,
      date: date,
      parameters: params,
      timeZoneOffset: timeZoneOffset,
    );
  }

  /// Calculates [PrayerTimes] for every day in the given Gregorian [year] and [month].
  List<PrayerTimes> calculateMonth({
    required GeoCoordinates coordinates,
    required int year,
    required int month,
    CalculationMethod method = CalculationMethod.muslimWorldLeague,
    AsrMadhab? madhab,
    HighLatitudeRule highLatitudeRule = HighLatitudeRule.middleOfTheNight,
    Map<PrayerType, int> adjustments = const {},
    CalculationParameters? customParameters,
    Duration? timeZoneOffset,
  }) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    return calculateRange(
      coordinates: coordinates,
      startDate: DateTime(year, month, 1),
      days: daysInMonth,
      method: method,
      madhab: madhab,
      highLatitudeRule: highLatitudeRule,
      adjustments: adjustments,
      customParameters: customParameters,
      timeZoneOffset: timeZoneOffset,
    );
  }

  /// Calculates [PrayerTimes] for [days] consecutive days starting from [startDate].
  List<PrayerTimes> calculateRange({
    required GeoCoordinates coordinates,
    required DateTime startDate,
    required int days,
    CalculationMethod method = CalculationMethod.muslimWorldLeague,
    AsrMadhab? madhab,
    HighLatitudeRule highLatitudeRule = HighLatitudeRule.middleOfTheNight,
    Map<PrayerType, int> adjustments = const {},
    CalculationParameters? customParameters,
    Duration? timeZoneOffset,
  }) {
    return [
      for (var i = 0; i < days; i++)
        calculate(
          coordinates: coordinates,
          date: DateTime(startDate.year, startDate.month, startDate.day + i),
          method: method,
          madhab: madhab,
          highLatitudeRule: highLatitudeRule,
          adjustments: adjustments,
          customParameters: customParameters,
          timeZoneOffset: timeZoneOffset,
        ),
    ];
  }

  /// Fetches the device's current GPS coordinates and calculates today's [PrayerTimes].
  Future<PrayerTimes> getCurrentPrayerTimes({
    DateTime? date,
    CalculationMethod method = CalculationMethod.muslimWorldLeague,
    AsrMadhab? madhab,
    HighLatitudeRule highLatitudeRule = HighLatitudeRule.middleOfTheNight,
    Map<PrayerType, int> adjustments = const {},
    CalculationParameters? customParameters,
    Duration? timeZoneOffset,
  }) async {
    final coords = await locationHelper.getCurrentCoordinates();
    return calculate(
      coordinates: coords,
      date: date,
      method: method,
      madhab: madhab,
      highLatitudeRule: highLatitudeRule,
      adjustments: adjustments,
      customParameters: customParameters,
      timeZoneOffset: timeZoneOffset,
    );
  }
}
