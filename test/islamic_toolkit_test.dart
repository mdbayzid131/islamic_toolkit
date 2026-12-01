// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_toolkit/islamic_toolkit.dart';

void main() {
  const dhaka = GeoCoordinates(23.8103, 90.4125);
  const london = GeoCoordinates(51.5074, -0.1278);

  group('QiblaCalculator', () {
    test('calculates accurate Qibla bearing for Dhaka', () {
      final bearing = IslamicToolkit.qibla.getBearing(dhaka);
      expect(bearing, closeTo(277.6, 0.5));
    });

    test('calculates accurate Qibla bearing for London', () {
      final bearing = IslamicToolkit.qibla.getBearing(london);
      expect(bearing, closeTo(119.0, 0.5));
    });

    test('calculates distance to Kaaba from Dhaka', () {
      final distance = IslamicToolkit.qibla.getDistanceToKaabaKm(dhaka);
      expect(distance, closeTo(5170, 30));
    });

    test('calculates compass offset properly across 0/360 wrap-around', () {
      expect(
        QiblaCalculator.calculateOffset(qiblaBearing: 10, heading: 350),
        20,
      );
      expect(
        QiblaCalculator.calculateOffset(qiblaBearing: 277.5, heading: 90),
        187.5,
      );
    });
  });

  group('QiblaCompass math', () {
    test('computes flat heading correctly for cardinal directions', () {
      expect(
        QiblaCompass.computeTiltCompensatedHeading(
          mx: 0,
          my: 30,
          mz: -40,
          ax: 0,
          ay: 0,
          az: 9.81,
        ),
        closeTo(0.0, 0.1),
      );

      expect(
        QiblaCompass.computeTiltCompensatedHeading(
          mx: -30,
          my: 0,
          mz: -40,
          ax: 0,
          ay: 0,
          az: 9.81,
        ),
        closeTo(90.0, 0.1),
      );
    });
  });

  group('PrayerTimesCalculator & Service', () {
    test('calculates chronological prayer & Sunnah times for Dhaka', () {
      final times = IslamicToolkit.prayerTimes.calculate(
        coordinates: dhaka,
        date: DateTime(2026, 11, 30),
        method: CalculationMethod.bangladesh,
        timeZoneOffset: const Duration(hours: 6),
      );

      expect(times.imsak.isBefore(times.fajr), isTrue);
      expect(times.fajr.isBefore(times.sunrise), isTrue);
      expect(times.sunrise.isBefore(times.ishraq), isTrue);
      expect(times.ishraq.isBefore(times.dhuhr), isTrue);
      expect(times.dhuhr.isBefore(times.asr), isTrue);
      expect(times.asr.isBefore(times.maghrib), isTrue);
      expect(times.maghrib.isBefore(times.isha), isTrue);
      expect(times.isha.isBefore(times.midnight), isTrue);
      expect(times.midnight.isBefore(times.lastThirdOfNight), isTrue);
    });

    test('Hanafi Asr is later than Shafi Asr', () {
      final date = DateTime(2026, 11, 30);
      final shafi = IslamicToolkit.prayerTimes.calculate(
        coordinates: dhaka,
        date: date,
        method: CalculationMethod.muslimWorldLeague,
        madhab: AsrMadhab.shafi,
        timeZoneOffset: const Duration(hours: 6),
      );
      final hanafi = IslamicToolkit.prayerTimes.calculate(
        coordinates: dhaka,
        date: date,
        method: CalculationMethod.muslimWorldLeague,
        madhab: AsrMadhab.hanafi,
        timeZoneOffset: const Duration(hours: 6),
      );

      expect(hanafi.asr.isAfter(shafi.asr), isTrue);
    });

    test('Umm al-Qura sets Isha exactly 90 minutes after Maghrib', () {
      final times = IslamicToolkit.prayerTimes.calculate(
        coordinates: GeoCoordinates.kaaba,
        date: DateTime(2026, 11, 30),
        method: CalculationMethod.ummAlQura,
        timeZoneOffset: const Duration(hours: 3),
      );

      expect(times.isha.difference(times.maghrib).inMinutes, 90);
    });

    test('calculateMonth generates all days in month', () {
      final novTimes = IslamicToolkit.prayerTimes.calculateMonth(
        coordinates: dhaka,
        year: 2026,
        month: 11,
        method: CalculationMethod.bangladesh,
        timeZoneOffset: const Duration(hours: 6),
      );

      expect(novTimes.length, 30);
      expect(novTimes.first.date, DateTime(2026, 11, 1));
      expect(novTimes.last.date, DateTime(2026, 11, 30));
    });
  });

  group('HijriDate & IslamicLocale', () {
    test('converts Gregorian to Hijri and back consistently', () {
      final gregorian = DateTime(2026, 11, 30);
      final hijri = IslamicToolkit.hijri.fromGregorian(gregorian);

      expect(hijri, const HijriDate(1448, 6, 19));
      expect(hijri.toDateTime(), gregorian);

      final adjusted = IslamicToolkit.hijri.fromGregorian(
        gregorian,
        adjustmentDays: 1,
      );
      expect(adjusted, const HijriDate(1448, 6, 20));
    });

    test('formats Hijri date and digits in Bangla and Arabic', () {
      const hijri = HijriDate(1448, 9, 14);
      expect(hijri.isRamadan, isTrue);
      expect(hijri.isWhiteDay, isTrue);
      expect(hijri.format(IslamicLocale.bangla), '১৪ রমজান ১৪৪৮ হিজরি');
      expect(hijri.format(IslamicLocale.arabic), '١٤ رمضان ١٤٤٨ هـ');
    });
  });

  group('Customizable UI Widgets', () {
    testWidgets('QiblaCompassView renders localized static direction', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: QiblaCompassView(
              coordinates: dhaka,
              staticDirection: QiblaDirection(
                qiblaBearing: 277.6,
                heading: 0,
                offset: 277.6,
                distanceKm: 5170,
              ),
              theme: QiblaCompassTheme(size: 220, locale: IslamicLocale.bangla),
            ),
          ),
        ),
      );

      expect(find.textContaining('২৭৭.৬°'), findsOneWidget);
      expect(find.textContaining('৫১৭০'), findsOneWidget);
    });

    testWidgets(
      'NextPrayerBanner & PrayerTimesListView support Bangla locale and tomorrow Fajr',
      (tester) async {
        final times = IslamicToolkit.prayerTimes.calculate(
          coordinates: dhaka,
          date: DateTime(2026, 11, 30),
          method: CalculationMethod.bangladesh,
          timeZoneOffset: const Duration(hours: 6),
        );
        final tomorrowTimes = IslamicToolkit.prayerTimes.calculate(
          coordinates: dhaka,
          date: DateTime(2026, 12, 1),
          method: CalculationMethod.bangladesh,
          timeZoneOffset: const Duration(hours: 6),
        );

        final afterIsha = times.isha.add(const Duration(minutes: 30));
        const banglaTheme = PrayerTimesTheme(
          showImsak: true,
          showIshraq: true,
          showTahajjud: true,
          locale: IslamicLocale.bangla,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ListView(
                children: [
                  NextPrayerBanner(
                    prayerTimes: times,
                    tomorrowPrayerTimes: tomorrowTimes,
                    hijriDate: const HijriDate(1448, 6, 19),
                    locationLabel: 'Dhaka',
                    theme: banglaTheme,
                    nowProvider: () => afterIsha,
                  ),
                  PrayerTimesListView(
                    prayerTimes: times,
                    theme: banglaTheme,
                    referenceTime: afterIsha,
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('১৯ জমাদিউস সানি ১৪৪৮ হিজরি'), findsOneWidget);
        expect(find.text('ফজর (আগামীকাল)'), findsOneWidget);
        expect(find.text('তাহাজ্জুদ'), findsOneWidget);
        expect(find.text('ইশরাক'), findsOneWidget);
      },
    );
  });
}
