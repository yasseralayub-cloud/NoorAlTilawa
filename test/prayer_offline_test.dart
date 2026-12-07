import 'package:flutter_test/flutter_test.dart';
import '../lib/features/prayer/prayer_service.dart';

void main() {
  test('حساب مواقيت الصلاة دون إنترنت', () {
    final service = PrayerService();

    final schedule = service.calculatePrayerTimes(
      latitude: 26.5171,
      longitude: 43.6183,
      date: DateTime(2026, 11, 16),
    );

    final prayers = [
      ('الفجر', schedule.fajr),
      ('الشروق', schedule.sunrise),
      ('الظهر', schedule.dhuhr),
      ('العصر', schedule.asr),
      ('المغرب', schedule.maghrib),
      ('العشاء', schedule.isha),
    ];
print(
  'منتصف الليل : '
  '${schedule.midnight.hour.toString().padLeft(2, '0')}:'
  '${schedule.midnight.minute.toString().padLeft(2, '0')}',
);

print(
  'بداية الثلث الأخير: '
  '${schedule.lastThirdStart.hour.toString().padLeft(2, '0')}:'
  '${schedule.lastThirdStart.minute.toString().padLeft(2, '0')}',
);
    for (final prayer in prayers) {
      final time = prayer.$2;
      print(
        '${prayer.$1}: '
        '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}',
      );
    }

    for (var i = 1; i < prayers.length; i++) {
      expect(
        prayers[i - 1].$2.isBefore(prayers[i].$2),
        isTrue,
        reason: 'ترتيب المواقيت غير صحيح',
      );
    }
  });
}