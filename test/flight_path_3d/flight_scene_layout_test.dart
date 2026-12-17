import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_model.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_layout.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_renderer.dart';

/// Scene content as data: no GPU needed. 0.02 world units per km.
void main() {
  const eps = 1e-9;

  test('before a Test Flight the aircraft waits at the start, facing the heading', () {
    final l = FlightSceneLayout.of(FlightPathLabModel(), flightFraction: .7);
    expect((l.aircraft.x, l.aircraft.z), (0.0, 0.0));
    expect(l.aircraft.y, FlightSceneConfig.pathHeight);
    expect(l.aircraftYawRadians, closeTo(-math.pi / 2, eps));
    expect(l.showLanding, isFalse);
  });

  test('dashed path: 090 at 100 km/h for 2 h runs 4 units east', () {
    final l = FlightSceneLayout.of(FlightPathLabModel());
    expect(l.dashes.length, 10);
    expect(l.dashes.first.a.x, 0);
    expect(l.dashes.last.b.x, lessThanOrEqualTo(4 + eps));
    for (final d in l.dashes) {
      expect(d.a.z, 0, reason: 'due east has no north component');
      expect(d.b.z, 0);
      expect(d.a.y, FlightSceneConfig.pathHeight);
    }
    expect((l.predictedEnd.x, l.predictedEnd.z), (4.0, 0.0));
    expect((l.target.x, l.target.z), (4.0, 0.0));
  });

  test('the dashes update predictably with bearing and speed', () {
    final m = FlightPathLabModel()..setHeading(180);
    var l = FlightSceneLayout.of(m);
    for (final d in l.dashes) {
      expect(d.a.x, 0);
      expect(d.b.z, greaterThanOrEqualTo(0), reason: 'south is +z');
    }
    expect(l.predictedEnd.z, closeTo(4, eps));
    m.setSpeed(300); // 600 km
    l = FlightSceneLayout.of(m);
    expect(l.dashes.length, 30);
    expect(l.predictedEnd.z, closeTo(12, eps));
    expect(FlightSceneLayout.of(m).dashes.map((d) => (d.a.z, d.b.z)),
        l.dashes.map((d) => (d.a.z, d.b.z)), reason: 'same input, same dashes');
  });

  test('a Test Flight moves the aircraft along the path and lands at the end', () {
    final m = FlightPathLabModel()..setHeading(45)..setSpeed(150);
    m.testFlight();
    final half = FlightSceneLayout.of(m, flightFraction: .5);
    expect(half.aircraft.x, closeTo(3 * math.sqrt(2) / 2, eps)); // 150 km sin45 * .02
    expect(half.aircraft.z, closeTo(-3 * math.sqrt(2) / 2, eps));
    expect(half.showLanding, isFalse);
    final end = FlightSceneLayout.of(m, flightFraction: 1);
    expect(end.aircraft.x, closeTo(end.predictedEnd.x, eps));
    expect(end.aircraft.z, closeTo(end.predictedEnd.z, eps));
    expect(end.showLanding, isTrue);
    final over = FlightSceneLayout.of(m, flightFraction: 1.4);
    expect(over.aircraft.x, closeTo(end.aircraft.x, eps), reason: 'clamped');
  });

  test('the dash pool is never exceeded', () {
    final m = FlightPathLabModel()..setSpeed(FlightPathLabModel.speedMax);
    expect(FlightSceneLayout.of(m).dashes.length,
        lessThanOrEqualTo(FlightSceneConfig.maxDashes));
  });

  test('compass ring is closed and north tick points to -z', () {
    final ring = FlightSceneLayout.compassRing();
    expect(ring.length, 36);
    expect(ring.last.b.x, closeTo(ring.first.a.x, 1e-9));
    expect(ring.last.b.z, closeTo(ring.first.a.z, 1e-9));
    for (final s in ring) {
      expect(math.sqrt(s.a.x * s.a.x + s.a.z * s.a.z),
          closeTo(FlightSceneConfig.compassRadius, 1e-9));
    }
    final ticks = FlightSceneLayout.cardinalTicks();
    expect(ticks[0].b.z, lessThan(0)); // north
    expect(ticks[1].b.x, greaterThan(0)); // east
    expect(ticks[2].b.z, greaterThan(0)); // south
    expect(ticks[3].b.x, lessThan(0)); // west
  });

  test('terrain is deterministic, has a river, and stays below the path', () {
    final a = FlightSceneLayout.terrain(), b = FlightSceneLayout.terrain();
    expect(a.length, 225);
    expect([for (final t in a) (t.kind, t.height)],
        [for (final t in b) (t.kind, t.height)]);
    expect(a.where((t) => t.kind == TerrainKind.river), isNotEmpty);
    expect(a.where((t) => t.kind == TerrainKind.hill), isNotEmpty);
    for (final t in a) {
      expect(t.height, greaterThan(0));
      expect(t.centre.y + t.height / 2, lessThan(FlightSceneConfig.pathHeight));
    }
  });

  test('perf probe statistics are exact on known samples', () {
    final s = FlightPerfProbe.stats([4000, 1000, 3000, 2000, 5000]);
    expect(s['n'], 5);
    expect(s['meanMs'], 3);
    expect(s['p50Ms'], 3);
    expect(s['maxMs'], 5);
    expect(FlightPerfProbe.stats([]), {'n': 0});
    final summary = FlightPerfProbe().summary();
    expect(summary['gpuExecutionTimeMeasured'], isFalse);
    expect(summary['memoryMeasured'], isFalse);
  });
}
