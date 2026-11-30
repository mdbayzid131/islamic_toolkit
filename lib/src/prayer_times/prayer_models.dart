/// Enumeration of daily Islamic prayers and sunrise.
enum PrayerType { fajr, sunrise, dhuhr, asr, maghrib, isha }

/// Juristic school (Madhab) used to calculate Asr prayer time.
enum AsrMadhab {
  /// Standard (Shafi'i, Maliki, Hanbali): shadow factor = 1.
  shafi(1),

  /// Hanafi: shadow factor = 2.
  hanafi(2);

  /// Shadow length multiplier for Asr calculation.
  final int shadowFactor;

  const AsrMadhab(this.shadowFactor);
}

/// Rule used to adjust Fajr and Isha at high latitudes when twilight persists.
enum HighLatitudeRule {
  /// Night is divided in half; Fajr/Isha cannot pass the midpoint of night.
  middleOfTheNight,

  /// Fajr/Isha portion is 1/7th of the night duration.
  seventhOfTheNight,

  /// Portion of night is `angle / 60` of total night duration.
  twilightAngle,
}

/// Standard prayer time calculation methods used worldwide.
enum CalculationMethod {
  /// Islamic Foundation Bangladesh (Fajr: 18°, Isha: 18°).
  bangladesh,

  /// University of Islamic Sciences, Karachi (Fajr: 18°, Isha: 18°).
  karachi,

  /// Muslim World League (Fajr: 18°, Isha: 17°).
  muslimWorldLeague,

  /// Islamic Society of North America (Fajr: 15°, Isha: 15°).
  isna,

  /// Egyptian General Authority of Survey (Fajr: 19.5°, Isha: 17.5°).
  egypt,

  /// Umm al-Qura University, Makkah (Fajr: 18.5°, Isha: 90 min after Maghrib).
  ummAlQura,

  /// Dubai (Fajr: 18.2°, Isha: 18.2°).
  dubai,

  /// Majlis Ugama Islam Singapura (Fajr: 20°, Isha: 18°).
  singapore,

  /// Institute of Geophysics, University of Tehran (Fajr: 17.7°, Isha: 14°).
  tehran,

  /// Custom user-defined parameters.
  custom,
}

/// Configuration parameters for calculating daily prayer times.
class CalculationParameters {
  /// Sun depression angle for Fajr in degrees.
  final double fajrAngle;

  /// Sun depression angle for Isha in degrees (ignored if [ishaIntervalMinutes] is set).
  final double ishaAngle;

  /// Fixed minutes after Maghrib for Isha (e.g., 90 for Umm al-Qura).
  final int? ishaIntervalMinutes;

  /// Sun depression angle for Maghrib in degrees (defaults to 0.833° sunset).
  final double? maghribAngle;

  /// Juristic method for Asr calculation.
  final AsrMadhab madhab;

  /// Fallback rule for high-latitude regions.
  final HighLatitudeRule highLatitudeRule;

  /// Optional manual adjustments in minutes per prayer.
  final Map<PrayerType, int> adjustments;

  const CalculationParameters({
    required this.fajrAngle,
    required this.ishaAngle,
    this.ishaIntervalMinutes,
    this.maghribAngle,
    this.madhab = AsrMadhab.shafi,
    this.highLatitudeRule = HighLatitudeRule.middleOfTheNight,
    this.adjustments = const {},
  });

  /// Creates [CalculationParameters] from a preset [CalculationMethod].
  factory CalculationParameters.fromMethod(
    CalculationMethod method, {
    AsrMadhab? madhab,
    HighLatitudeRule highLatitudeRule = HighLatitudeRule.middleOfTheNight,
    Map<PrayerType, int> adjustments = const {},
  }) {
    switch (method) {
      case CalculationMethod.bangladesh:
        return CalculationParameters(
          fajrAngle: 18.0,
          ishaAngle: 18.0,
          madhab: madhab ?? AsrMadhab.hanafi,
          highLatitudeRule: highLatitudeRule,
          adjustments: adjustments,
        );
      case CalculationMethod.karachi:
        return CalculationParameters(
          fajrAngle: 18.0,
          ishaAngle: 18.0,
          madhab: madhab ?? AsrMadhab.hanafi,
          highLatitudeRule: highLatitudeRule,
          adjustments: adjustments,
        );
      case CalculationMethod.muslimWorldLeague:
        return CalculationParameters(
          fajrAngle: 18.0,
          ishaAngle: 17.0,
          madhab: madhab ?? AsrMadhab.shafi,
          highLatitudeRule: highLatitudeRule,
          adjustments: adjustments,
        );
      case CalculationMethod.isna:
        return CalculationParameters(
          fajrAngle: 15.0,
          ishaAngle: 15.0,
          madhab: madhab ?? AsrMadhab.shafi,
          highLatitudeRule: highLatitudeRule,
          adjustments: adjustments,
        );
      case CalculationMethod.egypt:
        return CalculationParameters(
          fajrAngle: 19.5,
          ishaAngle: 17.5,
          madhab: madhab ?? AsrMadhab.shafi,
          highLatitudeRule: highLatitudeRule,
          adjustments: adjustments,
        );
      case CalculationMethod.ummAlQura:
        return CalculationParameters(
          fajrAngle: 18.5,
          ishaAngle: 0.0,
          ishaIntervalMinutes: 90,
          madhab: madhab ?? AsrMadhab.shafi,
          highLatitudeRule: highLatitudeRule,
          adjustments: adjustments,
        );
      case CalculationMethod.dubai:
        return CalculationParameters(
          fajrAngle: 18.2,
          ishaAngle: 18.2,
          madhab: madhab ?? AsrMadhab.shafi,
          highLatitudeRule: highLatitudeRule,
          adjustments: adjustments,
        );
      case CalculationMethod.singapore:
        return CalculationParameters(
          fajrAngle: 20.0,
          ishaAngle: 18.0,
          madhab: madhab ?? AsrMadhab.shafi,
          highLatitudeRule: highLatitudeRule,
          adjustments: adjustments,
        );
      case CalculationMethod.tehran:
        return CalculationParameters(
          fajrAngle: 17.7,
          ishaAngle: 14.0,
          maghribAngle: 4.5,
          madhab: madhab ?? AsrMadhab.shafi,
          highLatitudeRule: highLatitudeRule,
          adjustments: adjustments,
        );
      case CalculationMethod.custom:
        return CalculationParameters(
          fajrAngle: 18.0,
          ishaAngle: 17.0,
          madhab: madhab ?? AsrMadhab.shafi,
          highLatitudeRule: highLatitudeRule,
          adjustments: adjustments,
        );
    }
  }

  /// Returns a copy of these parameters with selected fields overridden.
  CalculationParameters copyWith({
    double? fajrAngle,
    double? ishaAngle,
    int? ishaIntervalMinutes,
    double? maghribAngle,
    AsrMadhab? madhab,
    HighLatitudeRule? highLatitudeRule,
    Map<PrayerType, int>? adjustments,
  }) {
    return CalculationParameters(
      fajrAngle: fajrAngle ?? this.fajrAngle,
      ishaAngle: ishaAngle ?? this.ishaAngle,
      ishaIntervalMinutes: ishaIntervalMinutes ?? this.ishaIntervalMinutes,
      maghribAngle: maghribAngle ?? this.maghribAngle,
      madhab: madhab ?? this.madhab,
      highLatitudeRule: highLatitudeRule ?? this.highLatitudeRule,
      adjustments: adjustments ?? this.adjustments,
    );
  }
}

/// Calculated daily Islamic prayer times for a specific date and location.
class PrayerTimes {
  /// The calendar date (midnight) for which these times apply.
  final DateTime date;

  /// Fajr (dawn) time.
  final DateTime fajr;

  /// Sunrise (Shuruq) time.
  final DateTime sunrise;

  /// Dhuhr (noon) time.
  final DateTime dhuhr;

  /// Asr (afternoon) time.
  final DateTime asr;

  /// Maghrib (sunset) time.
  final DateTime maghrib;

  /// Isha (night) time.
  final DateTime isha;

  /// Recommended Sehri end / Imsak time (10 minutes before Fajr).
  final DateTime imsak;

  /// Ishraq / Duha start time (15 minutes after sunrise).
  final DateTime ishraq;

  /// Islamic midnight (midpoint between Maghrib and Fajr of the next day).
  final DateTime midnight;

  /// Start of the last third of the night (recommended time for Tahajjud).
  final DateTime lastThirdOfNight;

  const PrayerTimes({
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.imsak,
    required this.ishraq,
    required this.midnight,
    required this.lastThirdOfNight,
  });

  /// Returns the [DateTime] for a given [PrayerType].
  DateTime timeForPrayer(PrayerType prayer) {
    switch (prayer) {
      case PrayerType.fajr:
        return fajr;
      case PrayerType.sunrise:
        return sunrise;
      case PrayerType.dhuhr:
        return dhuhr;
      case PrayerType.asr:
        return asr;
      case PrayerType.maghrib:
        return maghrib;
      case PrayerType.isha:
        return isha;
    }
  }

  /// Returns the currently active [PrayerType] at [referenceTime] (defaults to now),
  /// or `null` if before Fajr.
  PrayerType? currentPrayer([DateTime? referenceTime]) {
    final now = referenceTime ?? DateTime.now();
    if (!now.isBefore(isha)) return PrayerType.isha;
    if (!now.isBefore(maghrib)) return PrayerType.maghrib;
    if (!now.isBefore(asr)) return PrayerType.asr;
    if (!now.isBefore(dhuhr)) return PrayerType.dhuhr;
    if (!now.isBefore(sunrise)) return PrayerType.sunrise;
    if (!now.isBefore(fajr)) return PrayerType.fajr;
    return null;
  }

  /// Returns the next upcoming [PrayerType] after [referenceTime] (defaults to now),
  /// or `null` if all prayers for this date have passed (i.e. after Isha).
  PrayerType? nextPrayer([DateTime? referenceTime]) {
    final now = referenceTime ?? DateTime.now();
    if (now.isBefore(fajr)) return PrayerType.fajr;
    if (now.isBefore(sunrise)) return PrayerType.sunrise;
    if (now.isBefore(dhuhr)) return PrayerType.dhuhr;
    if (now.isBefore(asr)) return PrayerType.asr;
    if (now.isBefore(maghrib)) return PrayerType.maghrib;
    if (now.isBefore(isha)) return PrayerType.isha;
    return null;
  }

  /// Returns the remaining duration until [nextPrayer], or `null` if after Isha.
  Duration? timeUntilNextPrayer([DateTime? referenceTime]) {
    final now = referenceTime ?? DateTime.now();
    final next = nextPrayer(now);
    if (next == null) return null;
    return timeForPrayer(next).difference(now);
  }

  /// Converts the six main prayer times into a map keyed by [PrayerType].
  Map<PrayerType, DateTime> toMap() => {
    PrayerType.fajr: fajr,
    PrayerType.sunrise: sunrise,
    PrayerType.dhuhr: dhuhr,
    PrayerType.asr: asr,
    PrayerType.maghrib: maghrib,
    PrayerType.isha: isha,
  };
}
