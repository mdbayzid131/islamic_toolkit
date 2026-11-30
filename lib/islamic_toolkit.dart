/// All-in-one Islamic Flutter toolkit providing Qibla direction,
/// live compass streaming, offline prayer times, Hijri calendar, and
/// customizable localized UI widgets.
library;

export 'hijri.dart';
export 'prayer_times.dart';
export 'qibla.dart';
export 'src/utils/coordinates.dart';
export 'src/utils/islamic_locale.dart';
export 'src/utils/location_helper.dart';

import 'src/hijri/hijri_service.dart';
import 'src/prayer_times/prayer_service.dart';
import 'src/qibla/qibla_service.dart';
import 'src/utils/location_helper.dart';

/// Unified entry point for [IslamicToolkit] modules.
class IslamicToolkit {
  const IslamicToolkit._();

  /// Access Qibla bearing calculations, Kaaba distance, and live compass streams.
  static const QiblaService qibla = QiblaService();

  /// Access offline astronomical prayer time calculations and monthly schedules.
  static const PrayerTimesService prayerTimes = PrayerTimesService();

  /// Access Gregorian <-> Hijri date conversion and moon-sighting adjustments.
  static const HijriService hijri = HijriService();

  /// Access GPS location permission and coordinate helpers.
  static const LocationHelper location = LocationHelper();
}
