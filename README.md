# Islamic Toolkit

[![pub package](https://img.shields.io/pub/v/islamic_toolkit.svg)](https://pub.dev/packages/islamic_toolkit)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![Flutter](https://img.shields.io/badge/platform-Flutter-02569B.svg)](https://flutter.dev)

A production-ready, modular Islamic Flutter package combining **Offline Prayer Times**, **Qibla Compass**, **Hijri Calendar**, **Built-in Multi-Language Support (`English`, `Bangla`, `Arabic`)**, and **Customizable Drop-in UI Widgets** in a single dependency.

> **Note for iOS Simulator & Desktop:** Magnetometer/compass hardware sensors are not available on iOS Simulators or desktop machines. `QiblaCompassView` automatically falls back to a static Qibla direction view on sensorless environments—use a physical Android/iOS device to test live compass rotation.

---

## Features

- **All-in-One & Modular:** Import everything via `islamic_toolkit.dart` or import only `qibla.dart`, `prayer_times.dart`, or `hijri.dart`.
- **Qibla Direction & Live Compass:**
  - Great-circle bearing (`0°–360°`) and Haversine distance (km) to the Holy Kaaba.
  - Tilt-compensated magnetometer + accelerometer sensor fusion (`QiblaCompass.stream`).
  - Shortest-path smooth rotation (eliminates `0°/360°` needle spin glitches) and magnetic interference calibration detection (`needsCalibration`).
  - Ready-made `QiblaCompassView` with `QiblaCompassTheme`, haptic alignment feedback, and `needleBuilder` / `dialBuilder` overrides.
- **Offline Astronomical Prayer Times:**
  - 100% offline calculation (no API key or internet required).
  - Supports **Islamic Foundation Bangladesh**, **Karachi**, **Muslim World League (MWL)**, **ISNA**, **Egypt**, **Umm al-Qura**, **Dubai**, **Singapore**, **Tehran**, and **Custom** parameters.
  - Supports **Hanafi** & **Shafi'i** Asr shadow rules and **High-Latitude** adjustments.
  - Includes **Imsak (Sehri end)**, **Ishraq**, **Midnight**, **Tahajjud (Last 1/3 of night)**, plus **`calculateMonth()`** and **`calculateRange()`** for Ramadan/monthly timetables.
  - Ready-made `NextPrayerBanner` (live `HH:MM:SS` countdown + tomorrow's Fajr rollover) and `PrayerTimesListView`.
- **Hijri Lunar Calendar:**
  - Bidirectional Gregorian ↔ Hijri conversion (`HijriDate.fromDateTime`, `toDateTime`).
  - Regional moon-sighting offset (`adjustmentDays: -2..+2`), plus `isRamadan`, `isWhiteDay`, and `isEid` helpers.
- **Built-in Localization (`IslamicLocale`):**
  - Ready presets for **English**, **Bangla (বাংলা + `০-৯` digits)**, and **Arabic (العربية + `٠-٩` digits)** across all widgets and dates.

---

## Screenshots & Demo

| Prayer Times (Light / EN) | Prayer Times (Dark Gold / বাংলা) | Qibla Compass | Monthly & Hijri Schedule |
| :---: | :---: | :---: | :---: |
| ![Prayer Times](https://raw.githubusercontent.com/mdbayzid131/islamic_toolkit/main/screenshots/prayer_times.png) | ![Prayer Times Bangla Dark](https://raw.githubusercontent.com/mdbayzid131/islamic_toolkit/main/screenshots/prayer_times_bn_dark.png) | ![Qibla Compass](https://raw.githubusercontent.com/mdbayzid131/islamic_toolkit/main/screenshots/qibla.png) | ![Monthly Schedule](https://raw.githubusercontent.com/mdbayzid131/islamic_toolkit/main/screenshots/schedule.png) |

### Interactive Demo

![Islamic Toolkit Demo](https://raw.githubusercontent.com/mdbayzid131/islamic_toolkit/main/screenshots/demo.gif)

---

## Getting Started

Add `islamic_toolkit` to your `pubspec.yaml`:

```yaml
dependencies:
  islamic_toolkit: ^0.1.1
```

Or install via CLI:

```bash
flutter pub add islamic_toolkit
```

---

## Platform Setup (GPS Location)

If you use `IslamicToolkit.location.getCurrentCoordinates()` (or `getCurrentBearing()` / `getCurrentPrayerTimes()`), configure location permissions for each target platform:

### Android
Add the following permissions inside `android/app/src/main/AndroidManifest.xml` above `<application>`:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

### iOS
Add the location usage description inside `ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs location access to calculate accurate prayer times and Qibla direction.</string>
```

---

## Usage

### 1. Drop-in Customizable UI Widgets

```dart
import 'package:flutter/material.dart';
import 'package:islamic_toolkit/islamic_toolkit.dart';

const dhaka = GeoCoordinates(23.8103, 90.4125);
final now = DateTime.now();

final todayTimes = IslamicToolkit.prayerTimes.calculate(
  coordinates: dhaka,
  date: now,
  method: CalculationMethod.bangladesh,
  madhab: AsrMadhab.hanafi,
);

final hijriToday = IslamicToolkit.hijri.fromGregorian(now);

// Switch between IslamicLocale.english, IslamicLocale.bangla, IslamicLocale.arabic
const theme = PrayerTimesTheme(
  locale: IslamicLocale.bangla,
  showImsak: true,
  showIshraq: true,
  showTahajjud: true,
);

Column(
  children: [
    NextPrayerBanner(
      prayerTimes: todayTimes,
      hijriDate: hijriToday,
      locationLabel: 'Dhaka, Bangladesh',
      theme: theme,
    ),
    const SizedBox(height: 16),
    PrayerTimesListView(
      prayerTimes: todayTimes,
      theme: theme,
    ),
  ],
);
```

### 2. Live Qibla Compass Widget

```dart
QiblaCompassView(
  coordinates: dhaka,
  theme: const QiblaCompassTheme(
    size: 260,
    locale: IslamicLocale.english,
    needleColor: Color(0xFF0F766E),
    alignedColor: Color(0xFF16A34A),
    hapticFeedbackOnAlign: true,
  ),
  onAlignmentChanged: (aligned) {
    debugPrint('Aligned with Qibla: $aligned');
  },
);
```

### 3. Headless Logic Only (Bring Your Own UI)

```dart
// Qibla bearing & distance
final bearing = IslamicToolkit.qibla.getBearing(dhaka); // ~277.6°
final distanceKm = IslamicToolkit.qibla.getDistanceToKaabaKm(dhaka); // ~5170 km

// Live Qibla stream
IslamicToolkit.qibla.compassStream(dhaka).listen((QiblaDirection direction) {
  print('Qibla: ${direction.qiblaBearing}°, Offset: ${direction.offset}°');
});

// Monthly / Ramadan timetable
final monthSchedule = IslamicToolkit.prayerTimes.calculateMonth(
  coordinates: dhaka,
  year: 2026,
  month: 11,
  method: CalculationMethod.bangladesh,
);

// Hijri date with moon-sighting adjustment
final hijri = IslamicToolkit.hijri.today(adjustmentDays: 0);
print(hijri.format(IslamicLocale.english));
```

### 4. Modular Imports

If you only need a single feature in your file:

```dart
import 'package:islamic_toolkit/qibla.dart';
import 'package:islamic_toolkit/prayer_times.dart';
import 'package:islamic_toolkit/hijri.dart';
```

---

## Supported Calculation Methods

| Method | Fajr Angle | Isha Angle / Interval | Common Region |
|---|---|---|---|
| `CalculationMethod.bangladesh` | 18.0° | 18.0° | Bangladesh (Islamic Foundation) |
| `CalculationMethod.karachi` | 18.0° | 18.0° | Pakistan, India, South Asia |
| `CalculationMethod.muslimWorldLeague` | 18.0° | 17.0° | Europe, Far East, Global |
| `CalculationMethod.ummAlQura` | 18.5° | 90 min after Maghrib | Saudi Arabia |
| `CalculationMethod.isna` | 15.0° | 15.0° | North America |
| `CalculationMethod.egypt` | 19.5° | 17.5° | Egypt, Africa |
| `CalculationMethod.dubai` | 18.2° | 18.2° | UAE |
| `CalculationMethod.singapore` | 20.0° | 18.0° | Singapore, Malaysia, Indonesia |
| `CalculationMethod.tehran` | 17.7° | 14.0° (Maghrib 4.5°) | Iran |
| `CalculationMethod.custom` | Custom | Custom | User-defined |

---

## Contributing & Issues

Contributions, bug reports, and feature requests are welcome on [GitHub](https://github.com/mdbayzid131/islamic_toolkit) and [GitHub Issues](https://github.com/mdbayzid131/islamic_toolkit/issues).
