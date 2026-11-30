## 0.1.0

* Added offline astronomical Prayer Times calculator (`Bangladesh`, `Karachi`, `MWL`, `ISNA`, `Egypt`, `Umm al-Qura`, `Dubai`, `Singapore`, `Tehran`, `Custom`) with Hanafi/Shafi'i Asr support, `imsak`, `ishraq`, `midnight`, `lastThirdOfNight` (Tahajjud), and monthly schedule generation (`calculateMonth` / `calculateRange`).
* Added Qibla bearing & Kaaba distance calculator plus tilt-compensated, smoothed live compass stream (`QiblaCompass`) with magnetic interference calibration detection.
* Added Hijri calendar converter (`HijriDate`, `HijriService`) with moon-sighting day adjustment and Ramadan / White Days / Eid helpers.
* Added built-in `IslamicLocale` presets (`english`, `bangla`, `arabic`) with localized numerals.
* Added customizable UI widgets (`QiblaCompassView`, `NextPrayerBanner`, `PrayerTimesListView`) with theme classes and custom builder hooks.
