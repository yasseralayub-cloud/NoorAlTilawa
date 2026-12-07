
import 'dart:async';

import 'package:adhan/adhan.dart' as adhan;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../prayer_providers.dart';

class PrayerTimesScreen extends ConsumerStatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  ConsumerState<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends ConsumerState<PrayerTimesScreen> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _prayerName(BuildContext context, adhan.Prayer prayer) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return switch (prayer) {
      adhan.Prayer.fajr => isArabic ? 'الفجر' : 'Fajr',
      adhan.Prayer.dhuhr => isArabic ? 'الظهر' : 'Dhuhr',
      adhan.Prayer.asr => isArabic ? 'العصر' : 'Asr',
      adhan.Prayer.maghrib => isArabic ? 'المغرب' : 'Maghrib',
      adhan.Prayer.isha => isArabic ? 'العشاء' : 'Isha',
      _ => '',
    };
  }

  String _formatTime(BuildContext context, DateTime time) {
    return MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(time),
    );
  }

  String _remainingText(Duration remaining, bool isArabic) {
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes.remainder(60);

    if (isArabic) {
      return 'متبقي $hours ساعة و$minutes دقيقة';
    }

    return '$hours hours and $minutes minutes left';
  }

  @override
  Widget build(BuildContext context) {
    final result = ref.watch(prayerScheduleProvider);
    final locationInfo = ref.watch(prayerLocationInfoProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final localizations = MaterialLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'مواقيت الصلاة' : 'Prayer Times'),
        actions: [
          IconButton(
            tooltip: isArabic ? 'تحديث الموقع' : 'Refresh location',
            onPressed: () {
              ref.invalidate(prayerLocationProvider);
            },
            icon: const Icon(Icons.my_location_outlined),
          ),
        ],
      ),
      body: result.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_off_outlined,
                  size: 48,
                  color: colors.error,
                ),
                const SizedBox(height: 16),
                Text(
                  isArabic
                      ? 'تعذر تحديد موقعك'
                      : 'Unable to determine your location',
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                
                Text(
                  isArabic
                      ? 'تأكد من تفعيل خدمة الموقع ومنح التطبيق الإذن بالوصول إليه.'
                      : 'Make sure location services are enabled and the app has location permission.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () {
                    ref.invalidate(prayerLocationProvider);
                  },
                  icon: const Icon(Icons.refresh),
                  label: Text(isArabic ? 'إعادة المحاولة' : 'Try again'),
                ),
              ],
            ),
          ),
        ),
        data: (schedule) {
          const prayers = [
            adhan.Prayer.fajr,
            adhan.Prayer.dhuhr,
            adhan.Prayer.asr,
            adhan.Prayer.maghrib,
            adhan.Prayer.isha,
          ];

         

          adhan.Prayer? nextPrayer;
          DateTime? nextTime;

          for (final prayer in prayers) {
            final time = schedule.timeFor(prayer);
            if (time.isAfter(_now)) {
              nextPrayer = prayer;
              nextTime = time;
              break;
            }
          }

          if (nextTime == null) {
            final tomorrow = ref
                .read(prayerServiceProvider)
                .calculatePrayerTimes(
                  latitude: schedule.coordinates.latitude,
                  longitude: schedule.coordinates.longitude,
                  date: _now.add(const Duration(days: 1)),
                );

            nextPrayer = adhan.Prayer.fajr;
            nextTime = tomorrow.fajr;
          }

          final remaining = nextTime.difference(_now);

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(prayerLocationProvider);
              await ref.read(prayerLocationProvider.future);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.mosque_outlined,
                        size: 38,
                        color: colors.onPrimaryContainer,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isArabic ? 'الصلاة القادمة' : 'Next Prayer',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _prayerName(context, nextPrayer ?? adhan.Prayer.fajr),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _formatTime(context, nextTime),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _remainingText(remaining, isArabic),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isArabic ? 'مواقيت اليوم' : "Today's Prayer Times",
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      _PrayerTimeRow(
                        name: isArabic ? 'الفجر' : 'Fajr',
                        time: _formatTime(context, schedule.fajr),
                        icon: Icons.nightlight_outlined,
                        highlighted: nextPrayer == adhan.Prayer.fajr &&
                            nextTime == schedule.fajr,
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      _PrayerTimeRow(
                        name: isArabic ? 'الشروق' : 'Sunrise',
                        time: _formatTime(context, schedule.sunrise),
                        icon: Icons.wb_twilight_outlined,
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      _PrayerTimeRow(
                        name: isArabic ? 'الظهر' : 'Dhuhr',
                        time: _formatTime(context, schedule.dhuhr),
                        icon: Icons.wb_sunny_outlined,
                        highlighted: nextPrayer == adhan.Prayer.dhuhr,
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      _PrayerTimeRow(
                        name: isArabic ? 'العصر' : 'Asr',
                        time: _formatTime(context, schedule.asr),
                        icon: Icons.sunny,
                        highlighted: nextPrayer == adhan.Prayer.asr,
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      _PrayerTimeRow(
                        name: isArabic ? 'المغرب' : 'Maghrib',
                        time: _formatTime(context, schedule.maghrib),
                        icon: Icons.wb_twilight,
                        highlighted: nextPrayer == adhan.Prayer.maghrib,
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      _PrayerTimeRow(
                        name: isArabic ? 'العشاء' : 'Isha',
                        time: _formatTime(context, schedule.isha),
                        icon: Icons.nights_stay_outlined,
                        highlighted: nextPrayer == adhan.Prayer.isha,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isArabic ? 'أوقات الليل' : 'Night Times',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _PrayerTimeRow(
                        name: isArabic ? 'منتصف الليل الشرعي' : 'Islamic Midnight',
                        time: _formatTime(context, schedule.midnight),
                        icon: Icons.dark_mode_outlined,
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      _PrayerTimeRow(
                        name: isArabic ? 'بداية الثلث الأخير' : 'Last Third Begins',
                        time: _formatTime(context, schedule.lastThirdStart),
                        icon: Icons.bedtime_outlined,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              color: colors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              isArabic ? 'التاريخ والوقت المحلي' : 'Local Date and Time',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          localizations.formatMediumDate(_now),
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatTime(context, _now),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                           Icon(
                             Icons.location_on_outlined,
                             color: colors.primary,
                             size: 20,
                           ),
                           const SizedBox(width: 10),
                           Text(
                             isArabic ? 'الموقع الحالي' : 'Current Location',
                             style: theme.textTheme.titleSmall,
                           ),
                         ],
                       ),
                       
const SizedBox(height: 8),
locationInfo.when(
  data: (info) {
    final locationName = info?.displayName ?? '';

    return Text(
      locationName.isNotEmpty
          ? locationName
          : (isArabic
              ? 'تعذر تحديد اسم المدينة'
              : 'City name unavailable'),
      style: theme.textTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
  },
  loading: () => Text(
    isArabic ? 'جارٍ تحديد المدينة...' : 'Getting city name...',
    style: theme.textTheme.bodyMedium,
  ),
  error: (_, _) => Text(
    isArabic ? 'تعذر تحديد اسم المدينة' : 'City name unavailable',
    style: theme.textTheme.bodyMedium,
  ),
),
const SizedBox(height: 8),
Text(
  isArabic
      ? 'يتم تحديد موقعك عبر GPS، وقد يحتاج جلب اسم المدينة والمنطقة والدولة إلى اتصال بالإنترنت.'
      : 'Your location is detected using GPS. An internet connection may be needed to retrieve the city, region, and country name.',
  style: theme.textTheme.bodySmall?.copyWith(
    color: colors.onSurfaceVariant,
  ),
),
                      ],
        
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  isArabic
                      ? 'تُحسب المواقيت محليًا على الجهاز وفق طريقة أم القرى.'
                      : 'Prayer times are calculated on this device using the Umm al-Qura method.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PrayerTimeRow extends StatelessWidget {
  const _PrayerTimeRow({
    required this.name,
    required this.time,
    required this.icon,
    this.highlighted = false,
  });

  final String name;
  final String time;
  final IconData icon;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      color: highlighted ? colors.primaryContainer.withValues(alpha: 0.45) : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        children: [
          Icon(
            icon,
            color: highlighted ? colors.primary : colors.onSurfaceVariant,
            size: 22,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              name,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: highlighted ? FontWeight.bold : FontWeight.normal,
                color: highlighted ? colors.primary : null,
              ),
            ),
          ),
          Text(
            time,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: highlighted ? colors.primary : null,
            ),
          ),
        ],
      ),
    );
  }
}
