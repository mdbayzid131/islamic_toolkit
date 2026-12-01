import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../hijri/hijri_date.dart';
import '../../utils/islamic_locale.dart';
import '../prayer_models.dart';

/// Visual styling, localization, and formatting options for
/// [PrayerTimesListView] and [NextPrayerBanner].
@immutable
class PrayerTimesTheme {
  /// Background color of regular prayer rows.
  final Color? cardColor;

  /// Background color of the next/highlighted prayer row.
  final Color? activeCardColor;

  /// Border color of regular prayer rows.
  final Color? borderColor;

  /// Border color of the highlighted prayer row.
  final Color? activeBorderColor;

  /// Background color for [NextPrayerBanner].
  final Color? bannerBackgroundColor;

  /// Foreground text color inside [NextPrayerBanner].
  final Color? bannerForegroundColor;

  /// Corner radius for cards and banner.
  final double borderRadius;

  /// Whether to use 24-hour (`17:15`) instead of 12-hour (`5:15 PM`) format.
  final bool use24HourFormat;

  /// Whether to include Imsak (Sehri end) in [PrayerTimesListView].
  final bool showImsak;

  /// Whether to include Sunrise in [PrayerTimesListView].
  final bool showSunrise;

  /// Whether to include Ishraq (Duha start) in [PrayerTimesListView].
  final bool showIshraq;

  /// Whether to include Tahajjud (last third of night) in [PrayerTimesListView].
  final bool showTahajjud;

  /// Full localization configuration (labels, digits, Hijri months, etc.).
  final IslamicLocale locale;

  /// Optional custom prayer name overrides on top of [locale].
  final Map<PrayerType, String>? prayerNames;

  /// Optional custom label override for Imsak on top of [locale].
  final String? imsakLabel;

  const PrayerTimesTheme({
    this.cardColor,
    this.activeCardColor,
    this.borderColor,
    this.activeBorderColor,
    this.bannerBackgroundColor,
    this.bannerForegroundColor,
    this.borderRadius = 16,
    this.use24HourFormat = false,
    this.showImsak = false,
    this.showSunrise = true,
    this.showIshraq = false,
    this.showTahajjud = false,
    this.locale = IslamicLocale.english,
    this.prayerNames,
    this.imsakLabel,
  });

  /// Resolves the display label for [type], prioritizing [prayerNames] then [locale].
  String labelFor(PrayerType type) {
    final custom = prayerNames?[type];
    if (custom != null) return custom;
    return locale.prayerName(type);
  }

  /// Resolves the display label for Imsak.
  String get resolvedImsakLabel => imsakLabel ?? locale.imsakLabel;

  /// Formats a [DateTime] according to [use24HourFormat] and [locale] numerals.
  String formatTime(DateTime dt) {
    final minute = dt.minute.toString().padLeft(2, '0');
    if (use24HourFormat) {
      final hour = dt.hour.toString().padLeft(2, '0');
      return locale.localizeDigits('$hour:$minute');
    }
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final period = dt.hour >= 12 ? locale.pmLabel : locale.amLabel;
    return locale.localizeDigits('$hour12:$minute $period');
  }

  /// Returns a copy of this theme with selected fields overridden.
  PrayerTimesTheme copyWith({
    Color? cardColor,
    Color? activeCardColor,
    Color? borderColor,
    Color? activeBorderColor,
    Color? bannerBackgroundColor,
    Color? bannerForegroundColor,
    double? borderRadius,
    bool? use24HourFormat,
    bool? showImsak,
    bool? showSunrise,
    bool? showIshraq,
    bool? showTahajjud,
    IslamicLocale? locale,
    Map<PrayerType, String>? prayerNames,
    String? imsakLabel,
  }) {
    return PrayerTimesTheme(
      cardColor: cardColor ?? this.cardColor,
      activeCardColor: activeCardColor ?? this.activeCardColor,
      borderColor: borderColor ?? this.borderColor,
      activeBorderColor: activeBorderColor ?? this.activeBorderColor,
      bannerBackgroundColor:
          bannerBackgroundColor ?? this.bannerBackgroundColor,
      bannerForegroundColor:
          bannerForegroundColor ?? this.bannerForegroundColor,
      borderRadius: borderRadius ?? this.borderRadius,
      use24HourFormat: use24HourFormat ?? this.use24HourFormat,
      showImsak: showImsak ?? this.showImsak,
      showSunrise: showSunrise ?? this.showSunrise,
      showIshraq: showIshraq ?? this.showIshraq,
      showTahajjud: showTahajjud ?? this.showTahajjud,
      locale: locale ?? this.locale,
      prayerNames: prayerNames ?? this.prayerNames,
      imsakLabel: imsakLabel ?? this.imsakLabel,
    );
  }
}

/// Live-updating banner showing the next upcoming prayer, Hijri date badge,
/// and `HH:MM:SS` countdown.
class NextPrayerBanner extends StatefulWidget {
  /// Calculated prayer times for the target day.
  final PrayerTimes prayerTimes;

  /// Optional next day's prayer times so after Isha it counts down to tomorrow's Fajr.
  final PrayerTimes? tomorrowPrayerTimes;

  /// Optional Hijri date displayed as a pill inside the banner.
  final HijriDate? hijriDate;

  /// Optional location subtitle shown above the next prayer title.
  final String? locationLabel;

  /// Visual, localization, and formatting options.
  final PrayerTimesTheme theme;

  /// Optional custom clock provider (useful for testing).
  final DateTime Function()? nowProvider;

  /// Optional custom content builder overriding the default banner layout.
  final Widget Function(
    BuildContext context,
    PrayerType? nextPrayer,
    Duration? remaining,
  )?
  builder;

  const NextPrayerBanner({
    super.key,
    required this.prayerTimes,
    this.tomorrowPrayerTimes,
    this.hijriDate,
    this.locationLabel,
    this.theme = const PrayerTimesTheme(),
    this.nowProvider,
    this.builder,
  });

  @override
  State<NextPrayerBanner> createState() => _NextPrayerBannerState();
}

class _NextPrayerBannerState extends State<NextPrayerBanner> {
  Timer? _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = _currentNow();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = _currentNow());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  DateTime _currentNow() => widget.nowProvider?.call() ?? DateTime.now();

  String _formatDuration(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 86400);
    final h = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return widget.theme.locale.localizeDigits('$h:$m:$s');
  }

  @override
  Widget build(BuildContext context) {
    final locale = widget.theme.locale;
    var next = widget.prayerTimes.nextPrayer(_now);
    var remaining = widget.prayerTimes.timeUntilNextPrayer(_now);
    var nextTime = next != null ? widget.prayerTimes.timeForPrayer(next) : null;
    var isTomorrowFajr = false;

    if (next == null && widget.tomorrowPrayerTimes != null) {
      next = PrayerType.fajr;
      nextTime = widget.tomorrowPrayerTimes!.fajr;
      remaining = nextTime.difference(_now);
      isTomorrowFajr = true;
    }

    if (widget.builder != null) {
      return widget.builder!(context, next, remaining);
    }

    final colorScheme = Theme.of(context).colorScheme;
    final bg = widget.theme.bannerBackgroundColor ?? colorScheme.primary;
    final fg = widget.theme.bannerForegroundColor ?? colorScheme.onPrimary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [bg, Color.lerp(bg, Colors.black, 0.18) ?? bg],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(widget.theme.borderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.locationLabel != null || widget.hijriDate != null) ...[
            Row(
              children: [
                if (widget.locationLabel != null)
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 15,
                          color: fg.withValues(alpha: 0.85),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            widget.locationLabel!,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: fg.withValues(alpha: 0.92)),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (widget.hijriDate != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: fg.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.hijriDate!.format(locale),
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: fg, fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          if (next != null && remaining != null && nextTime != null) ...[
            Text(
              locale.nextPrayerHeader,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: fg.withValues(alpha: 0.8),
                letterSpacing: 1.0,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isTomorrowFajr
                            ? '${widget.theme.labelFor(next)} (${locale.tomorrowLabel})'
                            : widget.theme.labelFor(next),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(color: fg, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        widget.theme.formatTime(nextTime),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: fg.withValues(alpha: 0.9)),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: fg.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '-${_formatDuration(remaining)}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.bold,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ] else
            Text(
              locale.allPassedLabel,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: fg, fontWeight: FontWeight.w600),
            ),
        ],
      ),
    );
  }
}

/// Customizable list widget displaying daily prayer times with icons and active highlight.
class PrayerTimesListView extends StatefulWidget {
  /// Calculated prayer times to display.
  final PrayerTimes prayerTimes;

  /// Styling, localization, and formatting configuration.
  final PrayerTimesTheme theme;

  /// Reference time used to determine the highlighted next prayer.
  ///
  /// When `null`, the widget uses [DateTime.now] and automatically updates the
  /// active highlight as each prayer time passes.
  final DateTime? referenceTime;

  /// Whether this list scrolls independently (`false` by default for embedding).
  final bool shrinkWrap;

  /// Scroll physics applied to the list.
  final ScrollPhysics? physics;

  /// Optional callback when a prayer row is tapped.
  final void Function(PrayerType type, DateTime time)? onPrayerTap;

  /// Optional custom row builder for full control over each prayer item.
  final Widget Function(
    BuildContext context,
    PrayerType type,
    DateTime time,
    bool isNext,
  )?
  itemBuilder;

  const PrayerTimesListView({
    super.key,
    required this.prayerTimes,
    this.theme = const PrayerTimesTheme(),
    this.referenceTime,
    this.shrinkWrap = true,
    this.physics = const NeverScrollableScrollPhysics(),
    this.onPrayerTap,
    this.itemBuilder,
  });

  @override
  State<PrayerTimesListView> createState() => _PrayerTimesListViewState();
}

class _PrayerTimesListViewState extends State<PrayerTimesListView> {
  Timer? _nextPrayerTimer;

  @override
  void initState() {
    super.initState();
    _scheduleNextUpdate();
  }

  @override
  void didUpdateWidget(covariant PrayerTimesListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.prayerTimes != widget.prayerTimes ||
        oldWidget.referenceTime != widget.referenceTime) {
      _scheduleNextUpdate();
    }
  }

  @override
  void dispose() {
    _nextPrayerTimer?.cancel();
    super.dispose();
  }

  void _scheduleNextUpdate() {
    _nextPrayerTimer?.cancel();
    if (widget.referenceTime != null) return;

    final now = DateTime.now();
    final remaining = widget.prayerTimes.timeUntilNextPrayer(now);
    if (remaining == null) return;

    _nextPrayerTimer = Timer(remaining + const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {});
      _scheduleNextUpdate();
    });
  }

  static IconData _iconFor(PrayerType type) {
    switch (type) {
      case PrayerType.fajr:
        return Icons.wb_twilight;
      case PrayerType.sunrise:
        return Icons.wb_sunny_outlined;
      case PrayerType.dhuhr:
        return Icons.light_mode;
      case PrayerType.asr:
        return Icons.sunny_snowing;
      case PrayerType.maghrib:
        return Icons.nights_stay_outlined;
      case PrayerType.isha:
        return Icons.dark_mode;
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.referenceTime ?? DateTime.now();
    final next = widget.prayerTimes.nextPrayer(now);
    final colorScheme = Theme.of(context).colorScheme;
    final theme = widget.theme;
    final locale = theme.locale;

    final entries =
        <({PrayerType? type, String label, DateTime time, IconData icon})>[
          if (theme.showTahajjud)
            (
              type: null,
              label: locale.tahajjudLabel,
              time: widget.prayerTimes.lastThirdOfNight,
              icon: Icons.bedtime_outlined,
            ),
          if (theme.showImsak)
            (
              type: null,
              label: theme.resolvedImsakLabel,
              time: widget.prayerTimes.imsak,
              icon: Icons.hourglass_bottom,
            ),
          for (final entry in widget.prayerTimes.toMap().entries) ...[
            if (theme.showSunrise || entry.key != PrayerType.sunrise)
              (
                type: entry.key,
                label: theme.labelFor(entry.key),
                time: entry.value,
                icon: _iconFor(entry.key),
              ),
            if (entry.key == PrayerType.sunrise && theme.showIshraq)
              (
                type: null,
                label: locale.ishraqLabel,
                time: widget.prayerTimes.ishraq,
                icon: Icons.wb_sunny,
              ),
          ],
        ];

    return ListView.separated(
      shrinkWrap: widget.shrinkWrap,
      physics: widget.physics,
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = entries[index];
        final isNext = item.type != null && item.type == next;

        if (item.type != null && widget.itemBuilder != null) {
          return widget.itemBuilder!(context, item.type!, item.time, isNext);
        }

        final cardColor = isNext
            ? (theme.activeCardColor ?? colorScheme.primaryContainer)
            : (theme.cardColor ?? colorScheme.surface);
        final borderColor = isNext
            ? (theme.activeBorderColor ?? colorScheme.primary)
            : (theme.borderColor ?? colorScheme.outlineVariant);

        return Material(
          color: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(theme.borderRadius),
            side: BorderSide(color: borderColor, width: isNext ? 1.5 : 1),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(theme.borderRadius),
            onTap: item.type != null && widget.onPrayerTap != null
                ? () => widget.onPrayerTap!(item.type!, item.time)
                : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(
                    item.icon,
                    color: isNext
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      item.label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: isNext ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (isNext)
                    Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        locale.nextBadge,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  Text(
                    theme.formatTime(item.time),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
