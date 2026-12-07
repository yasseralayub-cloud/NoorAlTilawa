import 'dart:async';

import 'package:adhan/adhan.dart' as adhan;
import 'package:flutter/material.dart';

import '../prayer_service.dart';

class PrayerTimesCard extends StatefulWidget {
  const PrayerTimesCard({super.key});

  @override
  State<PrayerTimesCard> createState() => _PrayerTimesCardState();
}

class _PrayerTimesCardState extends State<PrayerTimesCard> {
  final PrayerService _service = PrayerService();

  Timer? _timer;
  PrayerSchedule? _schedule;
  double? _latitude;
  double? _longitude;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLocation();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _updateClock());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadLocation() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final position = await _service.getCurrentPosition();

      final schedule = _service.calculatePrayerTimes(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      if (!mounted) return;

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _schedule = schedule;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _updateClock() {
    if (!mounted || _latitude == null || _longitude == null) return;

    final now = DateTime.now();
    final current = _schedule;

    if (current == null ||
        current.date.year != now.year ||
        current.date.month != now.month ||
        current.date.day != now.day) {
      final updated = _service.calculatePrayerTimes(
        latitude: _latitude!,
        longitude: _longitude!,
        date: now,
      );

      setState(() => _schedule = updated);
    } else {
      setState(() {});
    }
  }

  String _name(BuildContext context, String ar, String en) {
    return Localizations.localeOf(context).languageCode == 'ar' ? ar : en;
  }

  String _formatTime(BuildContext context, DateTime time) {
    return MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(time));
  }

  DateTime? _nextPrayer() {
    final schedule = _schedule;
    if (schedule == null) return null;

    final now = DateTime.now();

    const prayers = [
      adhan.Prayer.fajr,
      adhan.Prayer.dhuhr,
      adhan.Prayer.asr,
      adhan.Prayer.maghrib,
      adhan.Prayer.isha,
    ];

    for (final prayer in prayers) {
      final time = schedule.timeFor(prayer);
      if (time.isAfter(now)) return time;
    }

    final tomorrow = now.add(const Duration(days: 1));

    return _service
        .calculatePrayerTimes(
          latitude: _latitude!,
          longitude: _longitude!,
          date: tomorrow,
        )
        .fajr;
  }

  String _nextPrayerName() {
    final schedule = _schedule;
    if (schedule == null) return '';

    final now = DateTime.now();

    const prayers = [
      (adhan.Prayer.fajr, 'الفجر', 'Fajr'),
      (adhan.Prayer.dhuhr, 'الظهر', 'Dhuhr'),
      (adhan.Prayer.asr, 'العصر', 'Asr'),
      (adhan.Prayer.maghrib, 'المغرب', 'Maghrib'),
      (adhan.Prayer.isha, 'العشاء', 'Isha'),
    ];

    for (final item in prayers) {
      if (schedule.timeFor(item.$1).isAfter(now)) {
        return _name(context, item.$2, item.$3);
      }
    }

    return _name(context, 'الفجر', 'Fajr');
  }

  String _remaining(Duration duration) {
    if (duration.isNegative) duration = Duration.zero;

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    return _name(
      context,
      'متبقي $hours ساعة و$minutes دقيقة',
      '$hours hours and $minutes minutes left',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    if (_loading) {
      return Card(
        elevation: 0,
        color: colors.surfaceContainerLow,
        child: const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_error != null || _schedule == null) {
      return Card(
        elevation: 0,
        color: colors.surfaceContainerLow,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isArabic ? 'مواقيت الصلاة' : 'Prayer Times',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Text(
                _error ??
                    (isArabic
                        ? 'تعذر تحديد موقعك'
                        : 'Could not determine your location'),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: OutlinedButton.icon(
                  onPressed: _loadLocation,
                  icon: const Icon(Icons.my_location),
                  label: Text(isArabic ? 'إعادة المحاولة' : 'Try again'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final schedule = _schedule!;
    final next = _nextPrayer()!;
    final now = DateTime.now();
    final remaining = next.difference(now);

    final prayerItems = [
      (
        _name(context, 'الفجر', 'Fajr'),
        schedule.fajr,
        Icons.nights_stay_outlined,
      ),
      (
        _name(context, 'الشروق', 'Sunrise'),
        schedule.sunrise,
        Icons.wb_twilight,
      ),
      (
        _name(context, 'الظهر', 'Dhuhr'),
        schedule.dhuhr,
        Icons.wb_sunny_outlined,
      ),
      (_name(context, 'العصر', 'Asr'), schedule.asr, Icons.sunny),
      (
        _name(context, 'المغرب', 'Maghrib'),
        schedule.maghrib,
        Icons.wb_twilight,
      ),
      (_name(context, 'العشاء', 'Isha'), schedule.isha, Icons.nightlight_round),
    ];

    return Card(
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.mosque_outlined, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _name(context, 'مواقيت الصلاة', 'Prayer Times'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: isArabic ? 'تحديث الموقع' : 'Refresh location',
                  onPressed: _loadLocation,
                  icon: const Icon(Icons.my_location),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _name(context, 'الصلاة القادمة', 'Next Prayer'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _nextPrayerName(),
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: colors.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        _formatTime(context, next),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _remaining(remaining),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 12,
              children: prayerItems.map((item) {
                final isNext = item.$1 == _nextPrayerName();

                return SizedBox(
                  width: (MediaQuery.sizeOf(context).width - 100) / 3,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isNext
                          ? colors.primary.withValues(alpha: 0.10)
                          : colors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isNext
                            ? colors.primary.withValues(alpha: 0.35)
                            : colors.outlineVariant,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          item.$3,
                          size: 19,
                          color: isNext
                              ? colors.primary
                              : colors.onSurfaceVariant,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item.$1,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatTime(context, item.$2),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

