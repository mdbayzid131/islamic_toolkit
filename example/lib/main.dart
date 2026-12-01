// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:islamic_toolkit/islamic_toolkit.dart';

void main() {
  runApp(const IslamicToolkitExampleApp());
}

class IslamicToolkitExampleApp extends StatefulWidget {
  const IslamicToolkitExampleApp({super.key});

  @override
  State<IslamicToolkitExampleApp> createState() =>
      _IslamicToolkitExampleAppState();
}

class _IslamicToolkitExampleAppState extends State<IslamicToolkitExampleApp> {
  bool _darkGoldTheme = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = _darkGoldTheme
        ? ColorScheme.fromSeed(
            seedColor: const Color(0xFFD97706),
            brightness: Brightness.dark,
          )
        : ColorScheme.fromSeed(
            seedColor: const Color(0xFF0F766E),
            brightness: Brightness.light,
          );

    return MaterialApp(
      title: 'Islamic Toolkit Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: colorScheme, useMaterial3: true),
      home: HomeScreen(
        darkGoldTheme: _darkGoldTheme,
        onToggleTheme: () => setState(() => _darkGoldTheme = !_darkGoldTheme),
      ),
    );
  }
}

class _CityPreset {
  final String name;
  final GeoCoordinates coordinates;
  final CalculationMethod method;
  final Duration timeZoneOffset;

  const _CityPreset({
    required this.name,
    required this.coordinates,
    required this.method,
    required this.timeZoneOffset,
  });
}

class HomeScreen extends StatefulWidget {
  final bool darkGoldTheme;
  final VoidCallback onToggleTheme;

  const HomeScreen({
    super.key,
    required this.darkGoldTheme,
    required this.onToggleTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<_CityPreset> _cities = [
    _CityPreset(
      name: 'Dhaka, Bangladesh',
      coordinates: GeoCoordinates(23.8103, 90.4125),
      method: CalculationMethod.bangladesh,
      timeZoneOffset: Duration(hours: 6),
    ),
    _CityPreset(
      name: 'Makkah, Saudi Arabia',
      coordinates: GeoCoordinates.kaaba,
      method: CalculationMethod.ummAlQura,
      timeZoneOffset: Duration(hours: 3),
    ),
    _CityPreset(
      name: 'London, UK',
      coordinates: GeoCoordinates(51.5074, -0.1278),
      method: CalculationMethod.muslimWorldLeague,
      timeZoneOffset: Duration.zero,
    ),
    _CityPreset(
      name: 'New York, USA',
      coordinates: GeoCoordinates(40.7128, -74.0060),
      method: CalculationMethod.isna,
      timeZoneOffset: Duration(hours: -5),
    ),
  ];

  int _tabIndex = 0;
  IslamicLocale _locale = IslamicLocale.english;
  int _hijriAdjustment = 0;

  GeoCoordinates _coordinates = _cities.first.coordinates;
  String _locationLabel = _cities.first.name;
  CalculationMethod _method = _cities.first.method;
  Duration? _timeZoneOffset = _cities.first.timeZoneOffset;
  AsrMadhab _madhab = AsrMadhab.hanafi;
  bool _loadingLocation = false;

  Future<void> _fetchGpsLocation() async {
    setState(() => _loadingLocation = true);
    try {
      final coords = await IslamicToolkit.location.getCurrentCoordinates();
      if (!mounted) return;
      setState(() {
        _coordinates = coords;
        _timeZoneOffset = null;
        _locationLabel =
            'GPS (${coords.latitude.toStringAsFixed(3)}, ${coords.longitude.toStringAsFixed(3)})';
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) {
        setState(() => _loadingLocation = false);
      }
    }
  }

  String _tabTitle(int index) {
    if (_locale.languageCode == 'bn') {
      return const ['নামাজ', 'কিবলা', 'মাসিক সূচি'][index];
    }
    if (_locale.languageCode == 'ar') {
      return const ['الصلاة', 'القبلة', 'التقويم'][index];
    }
    return const ['Prayer Times', 'Qibla', 'Schedule'][index];
  }

  String _localeBadge() {
    switch (_locale.languageCode) {
      case 'bn':
        return 'বাং';
      case 'ar':
        return 'ع';
      default:
        return 'EN';
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    final hijriToday = IslamicToolkit.hijri.fromGregorian(
      now,
      adjustmentDays: _hijriAdjustment,
    );

    final todayTimes = IslamicToolkit.prayerTimes.calculate(
      coordinates: _coordinates,
      date: now,
      method: _method,
      madhab: _madhab,
      timeZoneOffset: _timeZoneOffset,
    );
    final tomorrowTimes = IslamicToolkit.prayerTimes.calculate(
      coordinates: _coordinates,
      date: tomorrow,
      method: _method,
      madhab: _madhab,
      timeZoneOffset: _timeZoneOffset,
    );

    final prayerTheme = PrayerTimesTheme(
      showImsak: true,
      showIshraq: true,
      showTahajjud: true,
      locale: _locale,
      bannerBackgroundColor: widget.darkGoldTheme
          ? const Color(0xFF92400E)
          : const Color(0xFF0F766E),
      bannerForegroundColor: Colors.white,
    );

    final compassTheme = QiblaCompassTheme(
      size: 270,
      locale: _locale,
      needleColor: widget.darkGoldTheme
          ? const Color(0xFFF59E0B)
          : const Color(0xFF0F766E),
      alignedColor: const Color(0xFF16A34A),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Islamic Toolkit'),
        actions: [
          PopupMenuButton<_CityPreset>(
            tooltip: 'Switch City',
            icon: const Icon(Icons.public),
            onSelected: (city) {
              setState(() {
                _coordinates = city.coordinates;
                _locationLabel = city.name;
                _method = city.method;
                _timeZoneOffset = city.timeZoneOffset;
              });
            },
            itemBuilder: (context) => [
              for (final city in _cities)
                PopupMenuItem(value: city, child: Text(city.name)),
            ],
          ),
          PopupMenuButton<IslamicLocale>(
            tooltip: 'Language (EN / বাংলা / العربية)',
            onSelected: (loc) => setState(() => _locale = loc),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: IslamicLocale.english,
                child: Text('English'),
              ),
              PopupMenuItem(
                value: IslamicLocale.bangla,
                child: Text('বাংলা (Bangla)'),
              ),
              PopupMenuItem(
                value: IslamicLocale.arabic,
                child: Text('العربية (Arabic)'),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Chip(
                label: Text(
                  _localeBadge(),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Switch Theme',
            onPressed: widget.onToggleTheme,
            icon: Icon(
              widget.darkGoldTheme ? Icons.light_mode : Icons.dark_mode,
            ),
          ),
          IconButton(
            tooltip: 'Use GPS Location',
            onPressed: _loadingLocation ? null : _fetchGpsLocation,
            icon: _loadingLocation
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _buildPrayerTab(todayTimes, tomorrowTimes, hijriToday, prayerTheme),
          _buildQiblaTab(compassTheme),
          _buildMonthlyTab(now, prayerTheme),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.schedule),
            label: _tabTitle(0),
          ),
          NavigationDestination(
            icon: const Icon(Icons.explore),
            label: _tabTitle(1),
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month),
            label: _tabTitle(2),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerTab(
    PrayerTimes todayTimes,
    PrayerTimes tomorrowTimes,
    HijriDate hijriToday,
    PrayerTimesTheme prayerTheme,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        NextPrayerBanner(
          prayerTimes: todayTimes,
          tomorrowPrayerTimes: tomorrowTimes,
          hijriDate: hijriToday,
          locationLabel: _locationLabel,
          theme: prayerTheme,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<CalculationMethod>(
                initialValue: _method,
                decoration: const InputDecoration(
                  labelText: 'Method',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: const [
                  DropdownMenuItem(
                    value: CalculationMethod.bangladesh,
                    child: Text('Bangladesh'),
                  ),
                  DropdownMenuItem(
                    value: CalculationMethod.karachi,
                    child: Text('Karachi'),
                  ),
                  DropdownMenuItem(
                    value: CalculationMethod.muslimWorldLeague,
                    child: Text('MWL'),
                  ),
                  DropdownMenuItem(
                    value: CalculationMethod.ummAlQura,
                    child: Text('Umm al-Qura'),
                  ),
                  DropdownMenuItem(
                    value: CalculationMethod.isna,
                    child: Text('ISNA'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _method = value);
                },
              ),
            ),
            const SizedBox(width: 12),
            SegmentedButton<AsrMadhab>(
              segments: const [
                ButtonSegment(value: AsrMadhab.hanafi, label: Text('Hanafi')),
                ButtonSegment(value: AsrMadhab.shafi, label: Text('Shafi')),
              ],
              selected: {_madhab},
              onSelectionChanged: (set) => setState(() => _madhab = set.first),
            ),
          ],
        ),
        const SizedBox(height: 16),
        PrayerTimesListView(
          prayerTimes: todayTimes,
          theme: prayerTheme,
          onPrayerTap: (type, time) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${prayerTheme.labelFor(type)}: ${prayerTheme.formatTime(time)}',
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildQiblaTab(QiblaCompassTheme compassTheme) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Chip(
              avatar: const Icon(Icons.location_on, size: 16),
              label: Text(_locationLabel),
            ),
            const SizedBox(height: 24),
            QiblaCompassView(coordinates: _coordinates, theme: compassTheme),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyTab(DateTime now, PrayerTimesTheme prayerTheme) {
    final monthTimes = IslamicToolkit.prayerTimes.calculateMonth(
      coordinates: _coordinates,
      year: now.year,
      month: now.month,
      method: _method,
      madhab: _madhab,
      timeZoneOffset: _timeZoneOffset,
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '$_locationLabel (${_locale.localizeDigits('${now.month}/${now.year}')})',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Text('Hijri ±: '),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: _hijriAdjustment > -2
                    ? () => setState(() => _hijriAdjustment--)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text(
                _locale.localizeDigits('$_hijriAdjustment'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: _hijriAdjustment < 2
                    ? () => setState(() => _hijriAdjustment++)
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: monthTimes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 6),
            itemBuilder: (context, index) {
              final dayTimes = monthTimes[index];
              final isToday = dayTimes.date.day == now.day;
              final hijri = IslamicToolkit.hijri.fromGregorian(
                dayTimes.date,
                adjustmentDays: _hijriAdjustment,
              );
              final colorScheme = Theme.of(context).colorScheme;

              return Card(
                color: isToday ? colorScheme.primaryContainer : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isToday
                                  ? colorScheme.primary
                                  : colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _locale.localizeDigits('${dayTimes.date.day}'),
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: isToday
                                        ? colorScheme.onPrimary
                                        : colorScheme.onSurface,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              hijri.format(_locale),
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _ScheduleChip(
                            label: prayerTheme.resolvedImsakLabel,
                            value: prayerTheme.formatTime(dayTimes.imsak),
                          ),
                          _ScheduleChip(
                            label: prayerTheme.labelFor(PrayerType.fajr),
                            value: prayerTheme.formatTime(dayTimes.fajr),
                          ),
                          _ScheduleChip(
                            label: prayerTheme.labelFor(PrayerType.maghrib),
                            value: prayerTheme.formatTime(dayTimes.maghrib),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ScheduleChip extends StatelessWidget {
  final String label;
  final String value;

  const _ScheduleChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
