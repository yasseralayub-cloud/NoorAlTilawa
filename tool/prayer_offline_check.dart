import '../lib/features/prayer/prayer_service.dart';

void main() {
  final service = PrayerService();

  final schedule = service.calculatePrayerTimes(
    latitude: 21.4225,
    longitude: 39.8262,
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

  print('اختبار حساب مواقيت الصلاة دون إنترنت');
  print('------------------------------');

  for (final prayer in prayers) {
    print(
      '${prayer.$1}: '
      '${prayer.$2.hour.toString().padLeft(2, '0')}:'
      '${prayer.$2.minute.toString().padLeft(2, '0')}',
    );
  }

  for (var i = 1; i < prayers.length; i++) {
    if (!prayers[i - 1].$2.isBefore(prayers[i].$2)) {
      throw StateError('ترتيب مواقيت الصلاة غير صحيح');
    }
  }

  print('------------------------------');
  print('نجح اختبار الحساب والترتيب');
}