import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../khatma/domain/day.dart';
import '../khatma/domain/reminder_plan.dart';
import '../khatma/services/reminder_scheduler.dart';
import 'prayer_service.dart';

class AdhanScheduleService {
  AdhanScheduleService({
    required this.preferences,
    required this.prayerService,
    required this.reminderScheduler,
  });

  final SharedPreferences preferences;
  final PrayerService prayerService;
  final ReminderScheduler reminderScheduler;

  static const int notificationIdBase = 72000;
  static const int daysAhead = 7;

  static const List<String> _prayerKeys = [
    'fajr',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
  ];

  Future<void> refresh(AppLocalizations l) async {
    const supportedAudioKeys = ['ali_mulla', 'abdul_majid_surehi', 'nasser_al_qatami'];
    final savedAudioKey = preferences.getString('adhan.muadhin');
    final audioKey = supportedAudioKeys.contains(savedAudioKey)
        ? savedAudioKey!
        : 'ali_mulla';
    if (!(preferences.getBool('adhan.enabled') ?? false)) {
      await reminderScheduler.replaceAdhan(const [], audioKey: audioKey);
      return;
    }

    final latitude = preferences.getDouble('prayer.lastLatitude');
    final longitude = preferences.getDouble('prayer.lastLongitude');

    if (latitude == null ||
        longitude == null ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      await reminderScheduler.replaceAdhan(const [], audioKey: audioKey);
      return;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final notices = <ReminderNotice>[];

    final labels = [
      l.adhanFajr,
      l.adhanDhuhr,
      l.adhanAsr,
      l.adhanMaghrib,
      l.adhanIsha,
    ];

    for (var dayOffset = 0; dayOffset < daysAhead; dayOffset++) {
      final date = today.add(Duration(days: dayOffset));
      final schedule = prayerService.calculatePrayerTimes(
        latitude: latitude,
        longitude: longitude,
        date: date,
      );

      final times = [
        schedule.fajr,
        schedule.dhuhr,
        schedule.asr,
        schedule.maghrib,
        schedule.isha,
      ];

      for (var prayerIndex = 0; prayerIndex < _prayerKeys.length; prayerIndex++) {
        final key = _prayerKeys[prayerIndex];
        if (!(preferences.getBool('adhan.enabled.$key') ?? true)) continue;

        final at = times[prayerIndex];
        if (!at.isAfter(now)) continue;

        final id = notificationIdBase + dayOffset * 5 + prayerIndex;
        notices.add((
          plan: PlannedReminder(
            id: id,
            at: at,
            day: Day.of(date),
          ),
          title: l.adhanTitle,
          body: labels[prayerIndex],
          payload: 'adhan:$key',
        ));
      }
    }

    final playFullAudio = preferences.getString('adhan.mode') == 'full';
    await reminderScheduler.replaceAdhan(notices, playFullAudio: playFullAudio, audioKey: audioKey);
  }
}


