import '../prayer_times/prayer_models.dart';

/// Built-in and customizable localization strings and numeral formatting
/// for all `islamic_toolkit` modules (Prayer Times, Qibla, and Hijri).
class IslamicLocale {
  /// Language identifier code (e.g. `'en'`, `'bn'`, `'ar'`).
  final String languageCode;

  /// Whether to convert ASCII digits (`0-9`) to locale numerals (e.g. `০-৯`, `٠-٩`).
  final bool useLocalizedDigits;

  /// Localized display names for [PrayerType].
  final Map<PrayerType, String> prayerNames;

  /// Label for Imsak (Sehri end).
  final String imsakLabel;

  /// Label for Ishraq (Duha start).
  final String ishraqLabel;

  /// Label for Islamic midnight.
  final String midnightLabel;

  /// Label for Tahajjud (last third of the night).
  final String tahajjudLabel;

  /// Header text shown above the next prayer in [NextPrayerBanner].
  final String nextPrayerHeader;

  /// Badge text shown on the upcoming prayer row in [PrayerTimesListView].
  final String nextBadge;

  /// Message shown if all prayers for the day have passed and tomorrow isn't provided.
  final String allPassedLabel;

  /// Label prefix when the next prayer is tomorrow's Fajr.
  final String tomorrowLabel;

  /// AM suffix for 12-hour clock formatting.
  final String amLabel;

  /// PM suffix for 12-hour clock formatting.
  final String pmLabel;

  /// Label for Qibla direction badge.
  final String qiblaLabel;

  /// Label shown when the device is aligned with Qibla.
  final String alignedLabel;

  /// Label for device heading readout.
  final String headingLabel;

  /// Label suffix for distance to the Kaaba (e.g., `'km to Kaaba'`).
  final String distanceToKaabaLabel;

  /// Message shown when compass sensor hardware is unavailable.
  final String sensorUnavailableLabel;

  /// Message shown while waiting for compass sensor data.
  final String calibratingLabel;

  /// Hint shown when magnetic interference is detected.
  final String calibrationHintLabel;

  /// Label shown for static (non-live) compass previews.
  final String staticDirectionLabel;

  /// 8 cardinal/intercardinal labels starting from North clockwise:
  /// `[N, NE, E, SE, S, SW, W, NW]`.
  final List<String> cardinalDirections;

  /// 12 Hijri month names from Muharram (index 0) to Dhul-Hijjah (index 11).
  final List<String> hijriMonths;

  /// Suffix appended to Hijri years (e.g. `'AH'`, `'হিজরি'`, `'هـ'`).
  final String hijriYearSuffix;

  /// Digit characters for `0`..`9` when [useLocalizedDigits] is true.
  final List<String> digits;

  const IslamicLocale({
    required this.languageCode,
    this.useLocalizedDigits = false,
    required this.prayerNames,
    required this.imsakLabel,
    required this.ishraqLabel,
    required this.midnightLabel,
    required this.tahajjudLabel,
    required this.nextPrayerHeader,
    required this.nextBadge,
    required this.allPassedLabel,
    required this.tomorrowLabel,
    required this.amLabel,
    required this.pmLabel,
    required this.qiblaLabel,
    required this.alignedLabel,
    required this.headingLabel,
    required this.distanceToKaabaLabel,
    required this.sensorUnavailableLabel,
    required this.calibratingLabel,
    required this.calibrationHintLabel,
    required this.staticDirectionLabel,
    required this.cardinalDirections,
    required this.hijriMonths,
    required this.hijriYearSuffix,
    this.digits = const ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'],
  });

  /// Default English localization.
  static const IslamicLocale english = IslamicLocale(
    languageCode: 'en',
    useLocalizedDigits: false,
    prayerNames: {
      PrayerType.fajr: 'Fajr',
      PrayerType.sunrise: 'Sunrise',
      PrayerType.dhuhr: 'Dhuhr',
      PrayerType.asr: 'Asr',
      PrayerType.maghrib: 'Maghrib',
      PrayerType.isha: 'Isha',
    },
    imsakLabel: 'Imsak',
    ishraqLabel: 'Ishraq',
    midnightLabel: 'Midnight',
    tahajjudLabel: 'Tahajjud',
    nextPrayerHeader: 'NEXT PRAYER',
    nextBadge: 'Next',
    allPassedLabel: 'All prayers for today have passed.',
    tomorrowLabel: 'Tomorrow',
    amLabel: 'AM',
    pmLabel: 'PM',
    qiblaLabel: 'Qibla',
    alignedLabel: 'Aligned with Qibla',
    headingLabel: 'Heading',
    distanceToKaabaLabel: 'km to Kaaba',
    sensorUnavailableLabel: 'Compass sensor unavailable on this device',
    calibratingLabel: 'Move device in a figure-8 to calibrate compass',
    calibrationHintLabel: 'Magnetic interference detected — wave in figure-8',
    staticDirectionLabel: 'Static Qibla direction',
    cardinalDirections: ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'],
    hijriMonths: [
      'Muharram',
      'Safar',
      "Rabi' al-Awwal",
      "Rabi' al-Thani",
      'Jumada al-Awwal',
      'Jumada al-Thani',
      'Rajab',
      "Sha'ban",
      'Ramadan',
      'Shawwal',
      "Dhu al-Qi'dah",
      'Dhu al-Hijjah',
    ],
    hijriYearSuffix: 'AH',
  );

  /// Built-in Bangla localization with Bangla numerals.
  static const IslamicLocale bangla = IslamicLocale(
    languageCode: 'bn',
    useLocalizedDigits: true,
    prayerNames: {
      PrayerType.fajr: 'ফজর',
      PrayerType.sunrise: 'সূর্যোদয়',
      PrayerType.dhuhr: 'যোহর',
      PrayerType.asr: 'আসর',
      PrayerType.maghrib: 'মাগরিব',
      PrayerType.isha: 'ইশা',
    },
    imsakLabel: 'সাহরি শেষ',
    ishraqLabel: 'ইশরাক',
    midnightLabel: 'মধ্যরাত',
    tahajjudLabel: 'তাহাজ্জুদ',
    nextPrayerHeader: 'পরবর্তী ওয়াক্ত',
    nextBadge: 'পরবর্তী',
    allPassedLabel: 'আজকের সব ওয়াক্ত শেষ হয়েছে।',
    tomorrowLabel: 'আগামীকাল',
    amLabel: 'AM',
    pmLabel: 'PM',
    qiblaLabel: 'কিবলা',
    alignedLabel: 'কিবলা বরাবর সঠিক দিকে আছেন',
    headingLabel: 'দিক',
    distanceToKaabaLabel: 'কিমি দূরে কাবা শরীফ',
    sensorUnavailableLabel: 'এই ডিভাইসে কম্পাস সেন্সর নেই',
    calibratingLabel: 'কম্পাস ক্যালিব্রেট করতে ফোনটি ৮-আকৃতিতে ঘোরান',
    calibrationHintLabel: 'চৌম্বকীয় বাধা পাওয়া গেছে — ফোনটি ৮-আকৃতিতে ঘোরান',
    staticDirectionLabel: 'নির্ধারিত কিবলা দিক',
    cardinalDirections: [
      'উঃ',
      'উঃ-পূঃ',
      'পূঃ',
      'দঃ-পূঃ',
      'দঃ',
      'দঃ-পঃ',
      'পঃ',
      'উঃ-পঃ',
    ],
    hijriMonths: [
      'মুহাররম',
      'সফর',
      'রবিউল আউয়াল',
      'রবিউস সানি',
      'জমাদিউল আউয়াল',
      'জমাদিউস সানি',
      'রজব',
      'শাবান',
      'রমজান',
      'শাওয়াল',
      'জিলকদ',
      'জিলহজ',
    ],
    hijriYearSuffix: 'হিজরি',
    digits: ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'],
  );

  /// Built-in Arabic localization with Eastern Arabic numerals.
  static const IslamicLocale arabic = IslamicLocale(
    languageCode: 'ar',
    useLocalizedDigits: true,
    prayerNames: {
      PrayerType.fajr: 'الفجر',
      PrayerType.sunrise: 'الشروق',
      PrayerType.dhuhr: 'الظهر',
      PrayerType.asr: 'العصر',
      PrayerType.maghrib: 'المغرب',
      PrayerType.isha: 'العشاء',
    },
    imsakLabel: 'الإمساك',
    ishraqLabel: 'الإشراق',
    midnightLabel: 'منتصف الليل',
    tahajjudLabel: 'التهجد',
    nextPrayerHeader: 'الصلاة القادمة',
    nextBadge: 'التالية',
    allPassedLabel: 'انتهت جميع صلوات اليوم.',
    tomorrowLabel: 'غداً',
    amLabel: 'ص',
    pmLabel: 'م',
    qiblaLabel: 'القبلة',
    alignedLabel: 'أنت متجه نحو القبلة',
    headingLabel: 'الاتجاه',
    distanceToKaabaLabel: 'كم إلى الكعبة',
    sensorUnavailableLabel: 'مستشعر البوصلة غير متوفر على هذا الجهاز',
    calibratingLabel: 'حرك الهاتف على شكل 8 لمعايرة البوصلة',
    calibrationHintLabel: 'تداخل مغناطيسي — حرك الهاتف على شكل 8',
    staticDirectionLabel: 'اتجاه القبلة الثابت',
    cardinalDirections: ['ش', 'ش ق', 'ق', 'ج ق', 'ج', 'ج غ', 'غ', 'ش غ'],
    hijriMonths: [
      'محرم',
      'صفر',
      'ربيع الأول',
      'ربيع الآخر',
      'جمادى الأولى',
      'جمادى الآخرة',
      'رجب',
      'شعبان',
      'رمضان',
      'شوال',
      'ذو القعدة',
      'ذو الحجة',
    ],
    hijriYearSuffix: 'هـ',
    digits: ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'],
  );

  /// Converts ASCII digits `0`–`9` in [input] to this locale's numerals if enabled.
  String localizeDigits(String input) {
    if (!useLocalizedDigits) return input;
    final buffer = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final code = input.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        buffer.write(digits[code - 48]);
      } else {
        buffer.writeCharCode(code);
      }
    }
    return buffer.toString();
  }

  /// Resolves the localized label for [type].
  String prayerName(PrayerType type) =>
      prayerNames[type] ?? english.prayerNames[type]!;

  /// Resolves the localized cardinal direction (`N`, `NW`, etc.) for [degrees].
  String cardinalLabel(double degrees) {
    final index = ((degrees + 22.5) % 360) ~/ 45;
    return cardinalDirections[index.clamp(0, 7)];
  }

  /// Resolves the localized Hijri month name for 1-based [month] (`1..12`).
  String hijriMonthName(int month) =>
      hijriMonths[(month - 1).clamp(0, hijriMonths.length - 1)];

  /// Returns a copy of this locale with selected overrides.
  IslamicLocale copyWith({
    String? languageCode,
    bool? useLocalizedDigits,
    Map<PrayerType, String>? prayerNames,
    String? imsakLabel,
    String? ishraqLabel,
    String? midnightLabel,
    String? tahajjudLabel,
    String? nextPrayerHeader,
    String? nextBadge,
    String? allPassedLabel,
    String? tomorrowLabel,
    String? amLabel,
    String? pmLabel,
    String? qiblaLabel,
    String? alignedLabel,
    String? headingLabel,
    String? distanceToKaabaLabel,
    String? sensorUnavailableLabel,
    String? calibratingLabel,
    String? calibrationHintLabel,
    String? staticDirectionLabel,
    List<String>? cardinalDirections,
    List<String>? hijriMonths,
    String? hijriYearSuffix,
    List<String>? digits,
  }) {
    return IslamicLocale(
      languageCode: languageCode ?? this.languageCode,
      useLocalizedDigits: useLocalizedDigits ?? this.useLocalizedDigits,
      prayerNames: prayerNames ?? this.prayerNames,
      imsakLabel: imsakLabel ?? this.imsakLabel,
      ishraqLabel: ishraqLabel ?? this.ishraqLabel,
      midnightLabel: midnightLabel ?? this.midnightLabel,
      tahajjudLabel: tahajjudLabel ?? this.tahajjudLabel,
      nextPrayerHeader: nextPrayerHeader ?? this.nextPrayerHeader,
      nextBadge: nextBadge ?? this.nextBadge,
      allPassedLabel: allPassedLabel ?? this.allPassedLabel,
      tomorrowLabel: tomorrowLabel ?? this.tomorrowLabel,
      amLabel: amLabel ?? this.amLabel,
      pmLabel: pmLabel ?? this.pmLabel,
      qiblaLabel: qiblaLabel ?? this.qiblaLabel,
      alignedLabel: alignedLabel ?? this.alignedLabel,
      headingLabel: headingLabel ?? this.headingLabel,
      distanceToKaabaLabel: distanceToKaabaLabel ?? this.distanceToKaabaLabel,
      sensorUnavailableLabel:
          sensorUnavailableLabel ?? this.sensorUnavailableLabel,
      calibratingLabel: calibratingLabel ?? this.calibratingLabel,
      calibrationHintLabel: calibrationHintLabel ?? this.calibrationHintLabel,
      staticDirectionLabel: staticDirectionLabel ?? this.staticDirectionLabel,
      cardinalDirections: cardinalDirections ?? this.cardinalDirections,
      hijriMonths: hijriMonths ?? this.hijriMonths,
      hijriYearSuffix: hijriYearSuffix ?? this.hijriYearSuffix,
      digits: digits ?? this.digits,
    );
  }
}
