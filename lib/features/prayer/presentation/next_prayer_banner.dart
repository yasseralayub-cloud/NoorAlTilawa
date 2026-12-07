
import 'dart:async';

import 'package:adhan/adhan.dart' as adhan;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/settings/settings_controller.dart';
import '../prayer_providers.dart';

class NextPrayerBanner extends ConsumerStatefulWidget {
  const NextPrayerBanner({super.key});

  @override
  ConsumerState<NextPrayerBanner> createState() =>
      _NextPrayerBannerState();
}

class _NextPrayerBannerState extends ConsumerState<NextPrayerBanner> {
  Timer? _timer;
  DateTime _now = DateTime.now();
  DateTime _lastDate = DateTime.now();
  bool _locationFailed = false;

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;

      final currentDate = DateTime.now();

      setState(() {
        _now = currentDate;
      });

      if (currentDate.year != _lastDate.year ||
          currentDate.month != _lastDate.month ||
          currentDate.day != _lastDate.day) {
        _lastDate = currentDate;
        ref.invalidate(cachedPrayerScheduleProvider);
      }
    });

    unawaited(_refreshLocationCache());
  }

  Future<void> _refreshLocationCache() async {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      final position = await ref.read(prayerLocationProvider.future);

      await prefs.setDouble(
        'prayer.lastLatitude',
        position.latitude,
      );

      await prefs.setDouble(
        'prayer.lastLongitude',
        position.longitude,
      );

      if (!mounted) return;

      setState(() {
        _locationFailed = false;
      });

      ref.invalidate(cachedPrayerScheduleProvider);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _locationFailed = true;
      });
    }
  }

  void _retryLocation() {
    setState(() {
      _locationFailed = false;
    });

    ref.invalidate(prayerLocationProvider);
    unawaited(_refreshLocationCache());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _prayerName(BuildContext context, adhan.Prayer prayer) {
    final isArabic =
        Localizations.localeOf(context).languageCode == 'ar';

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

  Widget _locationPlaceholder(
    BuildContext context,
    bool isArabic,
    ThemeData theme,
  ) {
    final colors = theme.colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: _retryLocation,
      child: Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Row(
          children: [
            Icon(
              _locationFailed
                  ? Icons.location_off_outlined
                  : Icons.location_searching,
              color: colors.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _locationFailed
                    ? (isArabic
                        ? 'تعذر تحديد الموقع — اضغط لإعادة المحاولة'
                        : 'Location unavailable — tap to retry')
                    : (isArabic
                        ? 'يتم تحديد موقعك لأول مرة...'
                        : 'Detecting your location for the first time...'),
                style: theme.textTheme.bodyMedium,
              ),
            ),
            const Icon(Icons.refresh),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final schedule = ref.watch(cachedPrayerScheduleProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isArabic =
        Localizations.localeOf(context).languageCode == 'ar';

    if (schedule == null) {
      return _locationPlaceholder(context, isArabic, theme);
    }

    const prayers = [
      adhan.Prayer.fajr,
      adhan.Prayer.dhuhr,
      adhan.Prayer.asr,
      adhan.Prayer.maghrib,
      adhan.Prayer.isha,
    ];

    DateTime? next;
    adhan.Prayer? nextPrayer;

    for (final prayer in prayers) {
      final time = schedule.timeFor(prayer);

      if (time.isAfter(_now)) {
        next = time;
        nextPrayer = prayer;
        break;
      }
    }

    next ??= ref.read(prayerServiceProvider).calculatePrayerTimes(
      latitude: schedule.coordinates.latitude,
      longitude: schedule.coordinates.longitude,
      date: _now.add(const Duration(days: 1)),
    ).fajr;

    nextPrayer ??= adhan.Prayer.fajr;

    final remaining = next.difference(_now);
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes.remainder(60);

    final remainingText = isArabic
        ? 'متبقي $hours ساعة و$minutes دقيقة'
        : '$hours hours and $minutes minutes left';

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push('/prayer-times'),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.mosque_outlined,
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isArabic ? 'الصلاة القادمة' : 'Next Prayer',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _prayerName(context, nextPrayer),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      remainingText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatTime(context, next),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 13,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
