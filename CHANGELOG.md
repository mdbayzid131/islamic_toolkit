## 0.1.5

* Updated the installation example to use the current package version.

## 0.1.4

* Resolved static analysis `material.dart` deprecation lints for Flutter 3.47+ while preserving backward compatibility across older Flutter versions.

## 0.1.3

* Reordered screenshots: Qibla Compass is now the first (thumbnail) image in pub.dev search results.

## 0.1.2

* Added `screenshots` metadata in `pubspec.yaml` so pub.dev shows package thumbnail images in search results and on the package page.

## 0.1.1

* Fixed `PrayerTimesListView` active `Next` highlight to automatically refresh when a prayer time passes (staying in sync with `NextPrayerBanner`).
* Added package screenshots and demo GIF in `README.md`.

## 0.1.0

* Added offline astronomical Prayer Times calculator (`Bangladesh`, `Karachi`, `MWL`, `ISNA`, `Egypt`, `Umm al-Qura`, `Dubai`, `Singapore`, `Tehran`, `Custom`) with Hanafi/Shafi'i Asr support, `imsak`, `ishraq`, `midnight`, `lastThirdOfNight` (Tahajjud), and monthly schedule generation (`calculateMonth` / `calculateRange`).
* Added Qibla bearing & Kaaba distance calculator plus tilt-compensated, smoothed live compass stream (`QiblaCompass`) with magnetic interference calibration detection.
* Added Hijri calendar converter (`HijriDate`, `HijriService`) with moon-sighting day adjustment and Ramadan / White Days / Eid helpers.
* Added built-in `IslamicLocale` presets (`english`, `bangla`, `arabic`) with localized numerals.
* Added customizable UI widgets (`QiblaCompassView`, `NextPrayerBanner`, `PrayerTimesListView`) with theme classes and custom builder hooks.
