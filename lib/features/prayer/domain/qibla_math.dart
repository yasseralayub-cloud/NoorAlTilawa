import 'dart:math' as math;

/// Pure qibla maths: no Flutter, no sensors, fully unit-testable.
class QiblaMath {
  const QiblaMath._();

  /// Coordinates of the Kaaba (Masjid al-Haram, Makkah).
  static const double kaabaLat = 21.422487;
  static const double kaabaLon = 39.826206;

  static const double _earthRadiusKm = 6371.0088;

  static double _rad(double d) => d * math.pi / 180.0;
  static double _deg(double r) => r * 180.0 / math.pi;

  /// Wraps any angle into [0, 360).
  static double normalize360(double degrees) {
    final r = degrees % 360.0;
    return r < 0 ? r + 360.0 : r;
  }

  /// Shortest signed rotation (degrees) that takes [from] to [to].
  /// Result is in (-180, 180]. Positive = clockwise.
  static double signedDelta(double from, double to) {
    var d = normalize360(to - from);
    if (d > 180.0) d -= 360.0;
    return d;
  }

  /// Initial great-circle bearing (degrees clockwise from TRUE north)
  /// from ([lat], [lon]) to the Kaaba.
  static double bearingTo(double lat, double lon) {
    final phi1 = _rad(lat);
    final phi2 = _rad(kaabaLat);
    final dLambda = _rad(kaabaLon - lon);
    final y = math.sin(dLambda) * math.cos(phi2);
    final x = math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(dLambda);
    return normalize360(_deg(math.atan2(y, x)));
  }

  /// Great-circle distance in kilometres (haversine).
  static double distanceKm(double lat, double lon) {
    final phi1 = _rad(lat);
    final phi2 = _rad(kaabaLat);
    final dPhi = phi2 - phi1;
    final dLambda = _rad(kaabaLon - lon);
    final a = math.pow(math.sin(dPhi / 2), 2) +
        math.cos(phi1) * math.cos(phi2) * math.pow(math.sin(dLambda / 2), 2);
    return 2 * _earthRadiusKm * math.asin(math.sqrt(a.toDouble()));
  }

  /// Within about half a kilometre of the Kaaba the bearing is meaningless.
  static bool isAtKaaba(double lat, double lon) => distanceKm(lat, lon) < 0.5;
}
