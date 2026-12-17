import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_math_challenges.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_math.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_layout.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_model.dart';

/// MI-PRODUCT-01 Phase 4: deterministic grading of the two developer-only
/// flight mathematics challenges. No LLM, no network, no randomness.
void main() {
  group('parseLearnerNumber', () {
    test('reads digits, decimals and the allowed units only', () {
      const deg = {'°', 'deg', 'degrees'};
      expect(parseLearnerNumber('090', units: deg), 90);
      expect(parseLearnerNumber(' 90° ', units: deg), 90);
      expect(parseLearnerNumber('90 degrees', units: deg), 90);
      expect(parseLearnerNumber('5.0 km', units: {'km'}), 5);
      for (final bad in ['', 'east', '-90', '9e1', '3+2', '1,5', 'NaN',
          'Infinity', '12345', '5 km km', '0x5A']) {
        expect(parseLearnerNumber(bad, units: {'km', '°'}), isNull,
            reason: '"$bad" must be unreadable');
      }
    });
  });

  group('Challenge A: bearings', () {
    const c = BearingChallenge();

    test('is verified against the navigation engine', () {
      expect(c.verified, isTrue);
      expect(c.clockwiseTurnDegrees, 90);
      expect(c.prompt, contains('facing north (000°)'));
      expect(c.prompt, contains('bearing 090°'));
    });

    test('accepts 090 in every readable form', () {
      for (final a in ['090', '90', '90°', '090 degrees', '90.0']) {
        final o = c.grade(a);
        expect(o.verdict, ChallengeVerdict.correct, reason: a);
        expect(o.feedback, contains('east'));
      }
    });

    test('rejects other bearings with a clockwise hint, never the answer',
        () {
      for (final a in ['000', '180', '270', '089', '91', '45']) {
        final o = c.grade(a);
        expect(o.verdict, ChallengeVerdict.incorrect, reason: a);
        expect(o.feedback, contains('clockwise'));
        expect(o.feedback, isNot(contains('090')));
      }
      expect(c.grade('270').feedback, contains('anticlockwise'));
      expect(c.grade('360').verdict, ChallengeVerdict.incorrect);
    });

    test('unreadable input is not graded', () {
      expect(c.grade('east').verdict, ChallengeVerdict.unreadable);
      expect(c.grade('').verdict, ChallengeVerdict.unreadable);
    });

    test('the correct answer turns the aircraft and path east', () {
      final m = FlightPathLabModel()..setHeading(c.startBearing);
      final before = FlightSceneLayout.of(m);
      expect(before.aircraftYawRadians, 0); // nose north (-Z)
      m.setHeading(c.grade('090').value!);
      final after = FlightSceneLayout.of(m);
      expect(after.aircraftYawRadians, closeTo(-math.pi / 2, 1e-12));
      // Path runs due east: +x, no north (z) component.
      final p = m.prediction;
      expect(p.displacement.northKm, 0);
      expect(p.displacement.eastKm, greaterThan(0));
      final last = after.dashes.last.b;
      expect(last.x, greaterThan(0));
      expect(last.z, 0);
    });
  });

  group('Challenge B: route geometry', () {
    const c = RouteGeometryChallenge();

    test('verified answer is 5 km by the engine and by exact integers', () {
      expect(c.legs.turn, const EastNorth(3, 0));
      expect(c.legs.end, const EastNorth(3, 4));
      expect(c.engineDistanceKm, 5);
      expect(c.exactDistanceKm, 5);
      expect(c.verifiedAnswerKm, 5);
      expect(c.directBearing, closeTo(36.8699, 1e-4));
    });

    test('explains the 3-4-5 triangle', () {
      final text = c.explanation.join(' ');
      expect(text, contains('3² + 4² = 9 + 16 = 25'));
      expect(text, contains('√25 = 5 km'));
      expect(text, contains('3-4-5'));
    });

    test('grades 5 correct, 7 with the legs-sum hint, others incorrect', () {
      for (final a in ['5', '5 km', '5.0', '5.000']) {
        expect(c.grade(a).verdict, ChallengeVerdict.correct, reason: a);
      }
      final seven = c.grade('7');
      expect(seven.verdict, ChallengeVerdict.incorrect);
      expect(seven.feedback, contains('along both legs'));
      for (final a in ['4', '6', '5.01', '25', '1']) {
        expect(c.grade(a).verdict, ChallengeVerdict.incorrect, reason: a);
      }
      expect(c.grade('five').verdict, ChallengeVerdict.unreadable);
    });

    test('a non-Pythagorean route refuses to claim a verified answer', () {
      const odd = RouteGeometryChallenge(eastKm: 2, northKm: 3);
      expect(odd.exactDistanceKm, isNull);
      expect(() => odd.verifiedAnswerKm, throwsStateError);
      expect(FlightPathMath.missDistanceKm(EastNorth.zero, odd.legs.end),
          closeTo(math.sqrt(13), 1e-12));
    });

    test('other Pythagorean triples agree between engine and integers', () {
      for (final (e, n, d) in const [(6, 8, 10), (5, 12, 13), (8, 15, 17)]) {
        final r = RouteGeometryChallenge(eastKm: e, northKm: n);
        expect(r.verifiedAnswerKm, d);
      }
    });
  });
}
