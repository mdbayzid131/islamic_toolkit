import 'hijri_date.dart';

/// High-level facade for Hijri calendar conversions and month generation.
class HijriService {
  const HijriService();

  /// Returns today's [HijriDate] with optional moon-sighting [adjustmentDays].
  HijriDate today({int adjustmentDays = 0}) {
    return HijriDate.now(adjustmentDays: adjustmentDays);
  }

  /// Converts a Gregorian [date] into a [HijriDate].
  HijriDate fromGregorian(DateTime date, {int adjustmentDays = 0}) {
    return HijriDate.fromDateTime(date, adjustmentDays: adjustmentDays);
  }

  /// Converts a [hijriDate] back to a Gregorian [DateTime].
  DateTime toGregorian(HijriDate hijriDate, {int adjustmentDays = 0}) {
    return hijriDate.toDateTime(adjustmentDays: adjustmentDays);
  }

  /// Generates all days in the specified Hijri [year] and [month].
  List<HijriDate> getMonthDays(int year, int month) {
    final first = HijriDate(year, month, 1);
    final count = first.lengthOfMonth;
    return [for (var d = 1; d <= count; d++) HijriDate(year, month, d)];
  }
}
