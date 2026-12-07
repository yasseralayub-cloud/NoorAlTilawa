
import 'package:adhan/adhan.dart' as adhan;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart' as geo;

/// بيانات مواقيت الصلاة لموقع وتاريخ محددين.
class PrayerSchedule {
  final adhan.Coordinates coordinates;
  final DateTime date;

  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
final DateTime isha;
final DateTime midnight;
final DateTime lastThirdStart;

  const PrayerSchedule({
  required this.coordinates,
  required this.date,
  required this.fajr,
  required this.sunrise,
  required this.dhuhr,
  required this.asr,
  required this.maghrib,
  required this.isha,
  required this.midnight,
  required this.lastThirdStart,
});

  DateTime timeFor(adhan.Prayer prayer) {
    switch (prayer) {
      case adhan.Prayer.fajr:
        return fajr;
      case adhan.Prayer.sunrise:
        return sunrise;
      case adhan.Prayer.dhuhr:
        return dhuhr;
      case adhan.Prayer.asr:
        return asr;
      case adhan.Prayer.maghrib:
        return maghrib;
      case adhan.Prayer.isha:
        return isha;
      case adhan.Prayer.none:
        throw ArgumentError('لا توجد صلاة بهذا الاسم');
    }
  }
}

class PrayerLocationInfo {
  final String city;
  final String region;
  final String country;

  const PrayerLocationInfo({
    required this.city,
    required this.region,
    required this.country,
  });

  String get displayName {
    return [city, region, country]
        .where((part) => part.trim().isNotEmpty)
        .toSet()
        .join('، ');
  }
}

class PrayerService {
  /// الحصول على الموقع الحالي بعد التحقق من أذونات الموقع.
  Future<Position> getCurrentPosition() async {
    final serviceEnabled =
        await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception('خدمة الموقع غير مفعلة. يرجى تفعيل GPS.');
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('لم يتم السماح للتطبيق بالوصول إلى الموقع.');
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'إذن الموقع مرفوض نهائياً. يرجى تفعيله من إعدادات التطبيق.',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }
  /// حساب مواقيت الصلاة باستخدام إحداثيات الموقع.
  ///
  /// الطريقة الافتراضية: رابطة العالم الإسلامي.
  /// يمكن تغييرها إلى أم القرى أو غيرها.
  /// يمكن اختيار الشافعي أو الحنفي لحساب العصر.
  PrayerSchedule calculatePrayerTimes({
    required double latitude,
    required double longitude,
    DateTime? date,
    adhan.CalculationMethod method =
        adhan.CalculationMethod.umm_al_qura,
    adhan.Madhab madhab = adhan.Madhab.shafi,
  }) {
    final coordinates = adhan.Coordinates(
      latitude,
      longitude,
      validate: true,
    );

    final calculationDate = date ?? DateTime.now();
final parameters = method.getParameters()
  ..madhab = madhab;
    final prayerTimes = adhan.PrayerTimes(
  coordinates,
  adhan.DateComponents(
    calculationDate.year,
    calculationDate.month,
    calculationDate.day,
  ),
  parameters,
);

final nextDay = calculationDate.add(const Duration(days: 1));

final nextPrayerTimes = adhan.PrayerTimes(
  coordinates,
  adhan.DateComponents(
    nextDay.year,
    nextDay.month,
    nextDay.day,
  ),
  parameters,
);

final nightDuration =
    nextPrayerTimes.fajr.difference(prayerTimes.maghrib);

final midnight = prayerTimes.maghrib.add(
  Duration(milliseconds: nightDuration.inMilliseconds ~/ 2),
);

final lastThirdStart = prayerTimes.maghrib.add(
  Duration(milliseconds: (nightDuration.inMilliseconds * 2) ~/ 3),
);

    return PrayerSchedule(
      coordinates: coordinates,
      date: calculationDate,
      fajr: prayerTimes.fajr,
      sunrise: prayerTimes.sunrise,
      dhuhr: prayerTimes.dhuhr,
      asr: prayerTimes.asr,
      maghrib: prayerTimes.maghrib,
      isha: prayerTimes.isha,
      midnight: midnight,
      lastThirdStart: lastThirdStart,
    );
  }

  /// الحصول على الموقع ثم حساب المواقيت مباشرة.

  Future<PrayerLocationInfo?> getLocationInfo({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final places = await geo.Geocoding().placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (places.isEmpty) return null;

      final place = places.first;

      String firstAvailable(List<String?> values) {
        for (final value in values) {
          if (value != null && value.trim().isNotEmpty) {
            return value.trim();
          }
        }
        return '';
      }

      return PrayerLocationInfo(
        city: firstAvailable([
          place.locality,
          place.subLocality,
          place.subAdministrativeArea,
        ]),
        region: firstAvailable([
          place.administrativeArea,
          place.subAdministrativeArea,
        ]),
        country: place.country?.trim() ?? '',
      );
    } catch (_) {
      return null;
    }
  }
}
