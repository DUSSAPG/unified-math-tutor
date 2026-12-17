import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_model.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_math.dart';

/// Flight Path Lab 3D prototype: pure mathematics. Expected values are
/// derived by hand (exact surds or exact integers), not by calling the
/// implementation.
void main() {
  const eps = 1e-9;
  final r2 = math.sqrt(2);

  group('bearings', () {
    test('normalize wraps into [0, 360)', () {
      expect(FlightPathMath.normalizeBearing(0), 0);
      expect(FlightPathMath.normalizeBearing(360), 0);
      expect(FlightPathMath.normalizeBearing(720), 0);
      expect(FlightPathMath.normalizeBearing(-90), 270);
      expect(FlightPathMath.normalizeBearing(450), 90);
      expect(FlightPathMath.normalizeBearing(-0.0), 0);
      expect(FlightPathMath.normalizeBearing(-1e-20), 0,
          reason: 'a value that rounds to 360 is 000, never 360');
    });

    test('three-figure bearings', () {
      expect(FlightPathMath.threeFigureBearing(0), '000');
      expect(FlightPathMath.threeFigureBearing(5), '005');
      expect(FlightPathMath.threeFigureBearing(90), '090');
      expect(FlightPathMath.threeFigureBearing(180), '180');
      expect(FlightPathMath.threeFigureBearing(270), '270');
      expect(FlightPathMath.threeFigureBearing(360), '000');
      expect(FlightPathMath.threeFigureBearing(359.6), '000');
      expect(FlightPathMath.threeFigureBearing(-45), '315');
    });

    test('angular difference is the smaller angle', () {
      expect(FlightPathMath.angularDifference(350, 10), 20);
      expect(FlightPathMath.angularDifference(10, 350), 20);
      expect(FlightPathMath.angularDifference(0, 180), 180);
      expect(FlightPathMath.angularDifference(90, 90), 0);
    });

    test('bearing between two points; none for the same point', () {
      expect(FlightPathMath.bearingBetween(EastNorth.zero, const EastNorth(0, 5)), 0);
      expect(FlightPathMath.bearingBetween(EastNorth.zero, const EastNorth(5, 0)), 90);
      expect(FlightPathMath.bearingBetween(EastNorth.zero, const EastNorth(0, -5)), 180);
      expect(FlightPathMath.bearingBetween(EastNorth.zero, const EastNorth(-5, 0)), 270);
      expect(FlightPathMath.bearingBetween(EastNorth.zero, const EastNorth(3, 3)),
          closeTo(45, eps));
      expect(FlightPathMath.bearingBetween(const EastNorth(2, 2), const EastNorth(2, 2)),
          isNull);
    });
  });

  group('distance = speed × time', () {
    test('exact products', () {
      expect(FlightPathMath.distanceKm(speedKmh: 100, timeHours: 2), 200);
      expect(FlightPathMath.distanceKm(speedKmh: 150, timeHours: 2), 300);
      expect(FlightPathMath.distanceKm(speedKmh: 300, timeHours: 2), 600);
      expect(FlightPathMath.distanceKm(speedKmh: 90, timeHours: 0.5), 45);
    });

    test('zero speed or zero time gives zero distance', () {
      expect(FlightPathMath.distanceKm(speedKmh: 0, timeHours: 2), 0);
      expect(FlightPathMath.distanceKm(speedKmh: 120, timeHours: 0), 0);
      final p = FlightPathMath.predict(bearingDegrees: 45, speedKmh: 0, timeHours: 2);
      expect(p.distanceKm, 0);
      expect(p.displacement.lengthKm, 0);
      expect(p.destination, p.start);
      expect(p.bearingDegrees, 45, reason: 'the bearing is still the chosen one');
    });

    test('invalid parameters are rejected', () {
      for (final bad in [double.nan, double.infinity, double.negativeInfinity, -1.0]) {
        expect(() => FlightPathMath.distanceKm(speedKmh: bad, timeHours: 2),
            throwsArgumentError, reason: 'speed $bad');
        expect(() => FlightPathMath.distanceKm(speedKmh: 100, timeHours: bad),
            throwsArgumentError, reason: 'time $bad');
      }
      expect(() => FlightPathMath.normalizeBearing(double.nan), throwsArgumentError);
      expect(() => FlightPathMath.displacement(bearingDegrees: 90, distanceKm: -5),
          throwsArgumentError);
      expect(() => FlightPathMath.missDistanceKm(
          const EastNorth(double.nan, 0), EastNorth.zero), throwsArgumentError);
    });
  });

  group('East/North displacement', () {
    test('boundary bearings 000, 090, 180, 270 are exact', () {
      void exact(double b, double e, double n) {
        final d = FlightPathMath.displacement(bearingDegrees: b, distanceKm: 200);
        expect(d.eastKm, e, reason: '$b east');
        expect(d.northKm, n, reason: '$b north');
      }

      exact(0, 0, 200);
      exact(90, 200, 0);
      exact(180, 0, -200);
      exact(270, -200, 0);
      exact(360, 0, 200);
    });

    test('diagonal bearings use sin for east and cos for north', () {
      final d = FlightPathMath.displacement(bearingDegrees: 45, distanceKm: 300);
      expect(d.eastKm, closeTo(150 * r2, eps)); // 300 sin 45 = 150 root 2
      expect(d.northKm, closeTo(150 * r2, eps));
      final d2 = FlightPathMath.displacement(bearingDegrees: 135, distanceKm: 220);
      expect(d2.eastKm, closeTo(110 * r2, eps));
      expect(d2.northKm, closeTo(-110 * r2, eps));
      final d3 = FlightPathMath.displacement(bearingDegrees: 30, distanceKm: 100);
      expect(d3.eastKm, closeTo(50, eps)); // sin 30 = 1/2
      expect(d3.northKm, closeTo(50 * math.sqrt(3), eps)); // cos 30 = root3/2
    });

    test('displacement length always equals the distance', () {
      for (var b = 0.0; b < 360; b += 5) {
        final d = FlightPathMath.displacement(bearingDegrees: b, distanceKm: 250);
        expect(d.lengthKm, closeTo(250, 1e-9), reason: 'bearing $b');
      }
    });
  });

  group('destination and miss distance', () {
    test('destination = start + displacement', () {
      final dest = FlightPathMath.destination(
          start: const EastNorth(10, -20), bearingDegrees: 90, distanceKm: 200);
      expect(dest, const EastNorth(210, -20));
    });

    test('horizontal miss distance is the straight-line gap', () {
      expect(FlightPathMath.missDistanceKm(const EastNorth(3, 4), EastNorth.zero), 5);
      expect(FlightPathMath.missDistanceKm(const EastNorth(200, 0), const EastNorth(200, 0)), 0);
      // 090 at 100 km/h for 2 h (200 km east) against a 045 / 300 km target:
      // target = (150 root2, 150 root2); gap^2 = (200 - 150 root2)^2 + (150 root2)^2
      //        = 40000 - 60000 root2 + 45000 + 45000 = 130000 - 60000 root2.
      final p = FlightPathMath.predict(bearingDegrees: 90, speedKmh: 100, timeHours: 2);
      final target = FlightPathMath.destination(
          start: EastNorth.zero, bearingDegrees: 45, distanceKm: 300);
      expect(FlightPathMath.missDistanceKm(p.destination, target),
          closeTo(math.sqrt(130000 - 60000 * r2), 1e-9));
    });

    test('positionAt is clamped and linear', () {
      final p = FlightPathMath.predict(bearingDegrees: 180, speedKmh: 125, timeHours: 2);
      expect(p.positionAt(0), EastNorth.zero);
      expect(p.positionAt(0.5), const EastNorth(0, -125));
      expect(p.positionAt(1), const EastNorth(0, -250));
      expect(p.positionAt(1.7), p.destination);
      expect(p.positionAt(-3), p.start);
      expect(() => p.positionAt(double.nan), throwsArgumentError);
    });
  });

  group('world-unit conversion', () {
    const s = WorldScale(unitsPerKm: 0.02);

    test('east -> +x, north -> -z, round trip', () {
      final w = s.toWorld(const EastNorth(200, 100), height: 0.5);
      expect(w.x, closeTo(4, eps));
      expect(w.y, 0.5);
      expect(w.z, closeTo(-2, eps));
      final back = s.fromWorld(w);
      expect(back.eastKm, closeTo(200, eps));
      expect(back.northKm, closeTo(100, eps));
    });

    test('the largest lab flight spans 12 units', () {
      final p = FlightPathMath.predict(bearingDegrees: 0, speedKmh: 300, timeHours: 2);
      expect(s.toWorld(p.destination).z, closeTo(-12, eps));
    });

    test('invalid scale is rejected', () {
      expect(() => const WorldScale(unitsPerKm: 0).toWorld(EastNorth.zero),
          throwsArgumentError);
      expect(() => const WorldScale(unitsPerKm: -1).toWorld(EastNorth.zero),
          throwsArgumentError);
    });

    test('model yaw follows the Cockpit Math rule (yaw = -bearing)', () {
      expect(WorldScale.yawRadians(0), 0);
      expect(WorldScale.yawRadians(90), closeTo(-math.pi / 2, eps));
      expect(WorldScale.yawRadians(450), closeTo(-math.pi / 2, eps));
    });
  });

  group('dashed trajectory', () {
    test('dashes are deterministic and inside the path', () {
      final a = dashFractions(lengthKm: 200);
      expect(a, dashFractions(lengthKm: 200));
      expect(a.length, 10); // 200 / (12 + 8)
      expect(a.first, (0.0, 12 / 200));
      for (final (s, e) in a) {
        expect(s, inInclusiveRange(0, 1));
        expect(e, inInclusiveRange(s, 1));
      }
    });

    test('dash count is bounded and zero length draws nothing', () {
      expect(dashFractions(lengthKm: 0), isEmpty);
      expect(dashFractions(lengthKm: 600).length, 30);
      expect(dashFractions(lengthKm: 100000).length, 64);
    });

    test('a different speed changes the dashes predictably', () {
      final slow = dashFractions(lengthKm: 100 * 2);
      final fast = dashFractions(lengthKm: 150 * 2);
      expect(fast.length, greaterThan(slow.length));
      expect(fast.length, 15);
    });
  });

  group('lab model (no rendering)', () {
    test('slider limits: values are clamped and snapped', () {
      final m = FlightPathLabModel();
      m.setHeading(362);
      expect(m.heading, 355);
      m.setHeading(-10);
      expect(m.heading, 0);
      m.setHeading(92.4);
      expect(m.heading, 90);
      m.setSpeed(20);
      expect(m.speed, 50);
      m.setSpeed(1000);
      expect(m.speed, 300);
      m.setSpeed(104);
      expect(m.speed, 105);
      m.setSpeed(101);
      expect(m.speed, 100);
      expect(() => m.setSpeed(double.nan), throwsArgumentError);
    });

    test('the first scenario is hit exactly at 090 and 100 km/h', () {
      final m = FlightPathLabModel();
      final r = m.testFlight();
      expect(r.prediction.distanceKm, 200);
      expect(r.missKm, 0);
      expect(r.band, FlightResultBand.onTarget);
    });

    test('result bands use the existing lab thresholds', () {
      final m = FlightPathLabModel()..setSpeed(110); // 220 km east, 20 km long
      expect(m.testFlight().band, FlightResultBand.nearMiss);
      m.setSpeed(150); // 300 km: 100 km long
      expect(m.testFlight().band, FlightResultBand.tryAgain);
    });

    test('restart clears the result and resets the sliders', () {
      final m = FlightPathLabModel()
        ..setHeading(180)
        ..setSpeed(250)
        ..testFlight();
      m.restart();
      expect(m.result, isNull);
      expect((m.heading, m.speed), (90, 100));
    });

    test('changing a slider clears a stale result', () {
      final m = FlightPathLabModel()..testFlight();
      m.setHeading(95);
      expect(m.result, isNull);
    });

    test('every scenario is reachable on the slider grid', () {
      for (final t in flightTargets) {
        final m = FlightPathLabModel()
          ..scenarioIndex = flightTargets.indexOf(t)
          ..setHeading(t.bearingDegrees)
          ..setSpeed(t.distanceKm / FlightPathLabModel.timeHours);
        expect(m.testFlight().missKm, closeTo(0, 1e-9), reason: '$t');
      }
    });

    test('explanations differ by level; the mathematics does not', () {
      final lines = {
        for (final l in FlightLearningLevel.values)
          l: explain(FlightPathLabModel(level: l)..setHeading(45)..setSpeed(150)),
      };
      for (final l in lines.values) {
        expect(l.first, 'Distance = speed × time = 150 km/h × 2 h = 300 km.');
      }
      expect(lines[FlightLearningLevel.explorer]![1],
          'The plane flies north-east for 300 km.');
      expect(lines[FlightLearningLevel.navigator]![1],
          'Bearing 045° is measured clockwise from north. '
          'The plane moves 212.1 km east and 212.1 km north.');
      expect(lines[FlightLearningLevel.pilot]![1],
          'East = 300 × sin 045° = 212.1 km. North = 300 × cos 045° = 212.1 km.');
    });

    test('a result explanation states the miss and the speed needed', () {
      final m = FlightPathLabModel()..setSpeed(200);
      m.testFlight(); // 400 km east vs 200 km target
      final l = explain(m);
      expect(l, contains('Target: 090°, 200 km. You landed 200 km from it.'));
      expect(l.last, 'To fly 200 km in 2 h you need 200 ÷ 2 = 100 km/h.');
    });
  });

  test('the mathematics and model import no Flutter or rendering code', () {
    for (final f in [
      'lib/features/flight_path_3d/flight_path_math.dart',
      'lib/features/flight_path_3d/flight_path_lab_model.dart',
    ]) {
      final imports = RegExp(r"^import '([^']+)'", multiLine: true)
          .allMatches(File(f).readAsStringSync())
          .map((m) => m[1]!)
          .toList();
      for (final i in imports) {
        expect(i.startsWith('dart:math') || !i.contains(':'), isTrue,
            reason: '$f imports $i');
      }
    }
  });
}
