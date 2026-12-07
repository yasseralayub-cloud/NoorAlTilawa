import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/prayer/domain/qibla_math.dart';

void main() {
  group('bearingTo (published qibla bearings, tolerance 0.5 deg)', () {
    test('London', () {
      expect(QiblaMath.bearingTo(51.5074, -0.1278), closeTo(118.99, 0.5));
    });
    test('New York', () {
      expect(QiblaMath.bearingTo(40.7128, -74.0060), closeTo(58.48, 0.5));
    });
    test('Jakarta', () {
      expect(QiblaMath.bearingTo(-6.2088, 106.8456), closeTo(295.15, 0.5));
    });
    test('Sydney', () {
      expect(QiblaMath.bearingTo(-33.8688, 151.2093), closeTo(277.5, 0.5));
    });
  });

  test('distance Riyadh to Kaaba is roughly 790 km', () {
    expect(QiblaMath.distanceKm(24.7136, 46.6753), closeTo(790, 15));
  });

  test('isAtKaaba', () {
    expect(QiblaMath.isAtKaaba(21.4225, 39.8262), isTrue);
    expect(QiblaMath.isAtKaaba(24.7136, 46.6753), isFalse);
  });

  group('signedDelta', () {
    test('wraps across north', () {
      expect(QiblaMath.signedDelta(350, 10), closeTo(20, 1e-9));
      expect(QiblaMath.signedDelta(10, 350), closeTo(-20, 1e-9));
    });
    test('same angle is zero', () {
      expect(QiblaMath.signedDelta(123, 123), 0);
    });
    test('opposite is 180', () {
      expect(QiblaMath.signedDelta(0, 180), closeTo(180, 1e-9));
    });
  });

  test('normalize360 handles negatives and overflow', () {
    expect(QiblaMath.normalize360(-10), closeTo(350, 1e-9));
    expect(QiblaMath.normalize360(725), closeTo(5, 1e-9));
    expect(QiblaMath.normalize360(360), closeTo(0, 1e-9));
  });
}
