
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/settings/settings_controller.dart';
import 'prayer_service.dart';

final prayerServiceProvider = Provider<PrayerService>((ref) {
  return PrayerService();
});

final prayerLocationProvider = FutureProvider<Position>((ref) async {
  final service = ref.watch(prayerServiceProvider);
  return service.getCurrentPosition();
});

final prayerScheduleProvider = FutureProvider<PrayerSchedule>((ref) async {
  final service = ref.watch(prayerServiceProvider);
  final position = await ref.watch(prayerLocationProvider.future);
  final prefs = ref.read(sharedPreferencesProvider);

  await prefs.setDouble('prayer.lastLatitude', position.latitude);
  await prefs.setDouble('prayer.lastLongitude', position.longitude);

  return service.calculatePrayerTimes(
    latitude: position.latitude,
    longitude: position.longitude,
  );
});

final prayerLocationInfoProvider =
    FutureProvider<PrayerLocationInfo?>((ref) async {
  final service = ref.watch(prayerServiceProvider);
  final position = await ref.watch(prayerLocationProvider.future);

  return service.getLocationInfo(
    latitude: position.latitude,
    longitude: position.longitude,
  );
});
final cachedPrayerScheduleProvider = Provider<PrayerSchedule?>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);

  final latitude = prefs.getDouble('prayer.lastLatitude');
  final longitude = prefs.getDouble('prayer.lastLongitude');

  if (latitude == null ||
      longitude == null ||
      latitude < -90 ||
      latitude > 90 ||
      longitude < -180 ||
      longitude > 180) {
    return null;
  }

  final service = ref.watch(prayerServiceProvider);

  return service.calculatePrayerTimes(
    latitude: latitude,
    longitude: longitude,
  );
});