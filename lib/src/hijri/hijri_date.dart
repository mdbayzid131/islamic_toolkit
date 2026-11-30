import '../utils/islamic_locale.dart';

/// Represents a date in the Islamic Hijri lunar calendar with bidirectional
/// Gregorian conversion, moon-sighting offset, and localization helpers.
class HijriDate implements Comparable<HijriDate> {
  /// Hijri year (e.g., 1448).
  final int year;

  /// Hijri month (`1` = Muharram, `9` = Ramadan, `12` = Dhu al-Hijjah).
  final int month;

  /// Day of the Hijri month (`1`–`30`).
  final int day;

  const HijriDate(this.year, this.month, this.day)
    : assert(month >= 1 && month <= 12, 'Hijri month must be 1..12.'),
      assert(day >= 1 && day <= 30, 'Hijri day must be 1..30.');

  /// Converts a Gregorian [date] to a [HijriDate].
  ///
  /// [adjustmentDays] shifts the Gregorian date before conversion (typically
  /// `-2` to `+2`) to account for regional moon sighting differences.
  factory HijriDate.fromDateTime(DateTime date, {int adjustmentDays = 0}) {
    final adjusted = DateTime(
      date.year,
      date.month,
      date.day,
    ).add(Duration(days: adjustmentDays));
    final jdn = _gregorianToJdn(adjusted.year, adjusted.month, adjusted.day);
    return _jdnToHijri(jdn);
  }

  /// Returns today's [HijriDate] with optional [adjustmentDays].
  factory HijriDate.now({int adjustmentDays = 0}) {
    return HijriDate.fromDateTime(
      DateTime.now(),
      adjustmentDays: adjustmentDays,
    );
  }

  /// Converts this [HijriDate] back to a Gregorian [DateTime].
  DateTime toDateTime({int adjustmentDays = 0}) {
    final jdn = _hijriToJdn(year, month, day);
    final dt = _jdnToGregorian(jdn);
    return adjustmentDays == 0
        ? dt
        : dt.subtract(Duration(days: adjustmentDays));
  }

  /// True during the blessed month of Ramadan (month 9).
  bool get isRamadan => month == 9;

  /// True on the Sunnah "White Days" (Ayyam al-Bid: 13th, 14th, 15th).
  bool get isWhiteDay => day >= 13 && day <= 15;

  /// True on Eid al-Fitr (1st Shawwal) or Eid al-Adha (10th Dhu al-Hijjah).
  bool get isEid => (month == 10 && day == 1) || (month == 12 && day == 10);

  /// Formats this date using [locale] (e.g., `19 Jumada al-Thani 1448 AH`
  /// or `১৯ জমাদিউস সানি ১৪৪৮ হিজরি`).
  String format([IslamicLocale locale = IslamicLocale.english]) {
    final dayStr = locale.localizeDigits(day.toString());
    final monthStr = locale.hijriMonthName(month);
    final yearStr = locale.localizeDigits(year.toString());
    return '$dayStr $monthStr $yearStr ${locale.hijriYearSuffix}';
  }

  /// Returns the number of days in this Hijri month (29 or 30) in the tabular calendar.
  int get lengthOfMonth {
    final isLeapYear = ((11 * year + 14) % 30) < 11;
    if (month == 12 && isLeapYear) return 30;
    return month.isOdd ? 30 : 29;
  }

  static int _gregorianToJdn(int year, int month, int day) {
    final a = (14 - month) ~/ 12;
    final y = year + 4800 - a;
    final m = month + 12 * a - 3;
    return day +
        (153 * m + 2) ~/ 5 +
        365 * y +
        y ~/ 4 -
        y ~/ 100 +
        y ~/ 400 -
        32045;
  }

  static DateTime _jdnToGregorian(int jdn) {
    final a = jdn + 32044;
    final b = (4 * a + 3) ~/ 146097;
    final c = a - (146097 * b) ~/ 4;
    final d = (4 * c + 3) ~/ 1461;
    final e = c - (1461 * d) ~/ 4;
    final m = (5 * e + 2) ~/ 153;

    final day = e - (153 * m + 2) ~/ 5 + 1;
    final month = m + 3 - 12 * (m ~/ 10);
    final year = 100 * b + d - 4800 + (m ~/ 10);
    return DateTime(year, month, day);
  }

  static HijriDate _jdnToHijri(int jdn) {
    var l = jdn - 1948440 + 10632;
    final n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    final j =
        ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
        (l ~/ 5670) * ((43 * l) ~/ 15238);
    l =
        l -
        ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) +
        29;
    final month = (24 * l) ~/ 709;
    final day = l - (709 * month) ~/ 24;
    final year = 30 * n + j - 30;
    return HijriDate(year, month, day);
  }

  static int _hijriToJdn(int year, int month, int day) {
    return ((11 * year + 3) ~/ 30) +
        354 * year +
        30 * month -
        ((month - 1) ~/ 2) +
        day +
        1948440 -
        385;
  }

  @override
  int compareTo(HijriDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HijriDate &&
          runtimeType == other.runtimeType &&
          year == other.year &&
          month == other.month &&
          day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => 'HijriDate($year-$month-$day)';
}
