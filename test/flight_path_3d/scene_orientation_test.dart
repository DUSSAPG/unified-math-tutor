// MI-INT-02F D-3 regression: the 3D scene must not be mirrored.
//
// These tests use the real scene transforms: SceneFlightRenderer's world
// root, segment placement, aircraft holder and camera, composed by
// flutter_scene's own Node.globalTransform and projected by its own
// Camera.worldToScreen. Only fs.Scene (which needs a GPU) is not built.
//
// Screen convention: logical pixels, origin top-left, y down. A compass
// bearing seen from above runs clockwise, so its on-screen angle
// atan2(dx, -dy) must increase with the bearing.
import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'package:flutter_scene/scene.dart' as fs;
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_model.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_math.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_layout.dart';
import 'package:unified_math_tutor/features/flight_path_3d/scene_axes.dart';
import 'package:unified_math_tutor/features/flight_path_3d/scene_flight_renderer.dart';
import 'package:vector_math/vector_math.dart' as vm;

const portrait = Size(412, 420); // Pixel 6a scene area, portrait
const landscape = Size(560, 380);

/// A layout point at [bearing], [km] from the start, at path height.
WorldPoint at(double bearing, double km,
        {double height = FlightSceneConfig.pathHeight}) =>
    FlightSceneConfig.scale.toWorld(FlightPathMath.unitDirection(bearing) * km,
        height: height);

/// Engine-space position of a layout point, through a real world root.
vm.Vector3 throughRoot(fs.Node root, WorldPoint p) {
  final n = fs.Node()..position = vm.Vector3(p.x, p.y, p.z);
  root.add(n);
  final out = n.globalTransform.getTranslation();
  root.remove(n);
  return out;
}

/// Clockwise screen angle in degrees, 0 = straight up.
double screenAngle(Offset from, Offset to) {
  final d = to - from;
  final a = math.atan2(d.dx, -d.dy) * 180 / math.pi;
  return (a + 360) % 360;
}

double clockwiseGap(double from, double to) => (to - from + 360) % 360;

void main() {
  final scenes = {
    'portrait': (portrait, SceneFlightRenderer.camera(portrait.aspectRatio)),
    'landscape': (landscape, SceneFlightRenderer.camera(landscape.aspectRatio)),
  };

  Offset screen(fs.Camera cam, Size size, fs.Node root, WorldPoint p) =>
      cam.worldToScreen(throughRoot(root, p), size)!;

  for (final MapEntry(key: name, value: (size, cam)) in scenes.entries) {
    group('$name view', () {
      final root = SceneFlightRenderer.createWorldRoot();
      final origin = screen(cam, size, root, at(0, 0));
      Offset bearingPoint(double b) => screen(cam, size, root, at(b, 150));

      test('bearings 000-315 by 45 run clockwise on screen', () {
        final angles = [
          for (var b = 0.0; b < 360; b += 45)
            screenAngle(origin, bearingPoint(b)),
        ];
        for (var i = 0; i < angles.length; i++) {
          final gap = clockwiseGap(angles[i], angles[(i + 1) % angles.length]);
          expect(gap, inExclusiveRange(0, 180),
              reason: 'bearing ${i * 45} -> ${(i + 1) % 8 * 45} must turn '
                  'clockwise (angles $angles)');
        }
        // Eight clockwise steps make exactly one clockwise turn.
        var total = 0.0;
        for (var i = 0; i < angles.length; i++) {
          total += clockwiseGap(angles[i], angles[(i + 1) % angles.length]);
        }
        expect(total, closeTo(360, 1e-6));
      });

      test('north is away from the viewer and east is right of north', () {
        final n = bearingPoint(0), e = bearingPoint(90);
        final s = bearingPoint(180), w = bearingPoint(270);
        expect(n.dy, lessThan(origin.dy), reason: 'north is up the screen');
        expect(s.dy, greaterThan(origin.dy), reason: 'south is down');
        expect(e.dx, greaterThan(w.dx), reason: 'east is right of west');
        // East is clockwise from north: cross product of the two screen
        // vectors (y down) is positive.
        final vn = n - origin, ve = e - origin;
        expect(vn.dx * ve.dy - vn.dy * ve.dx, greaterThan(0));
        // Exact quadrants for this camera (viewer south-south-east).
        expect((n.dx > origin.dx, n.dy < origin.dy), (true, true),
            reason: 'north upper-right');
        expect((e.dx > origin.dx, e.dy > origin.dy), (true, true),
            reason: 'east lower-right');
        expect((s.dx < origin.dx, s.dy > origin.dy), (true, true),
            reason: 'south lower-left');
        expect((w.dx < origin.dx, w.dy < origin.dy), (true, true),
            reason: 'west upper-left');
      });

      test('intermediate bearings sit between their cardinals', () {
        final a = {
          for (var b = 0.0; b < 360; b += 45)
            b: screenAngle(origin, bearingPoint(b)),
        };
        for (final mid in const [45.0, 135.0, 225.0, 315.0]) {
          final before = a[mid - 45]!, after = a[(mid + 45) % 360]!;
          expect(clockwiseGap(before, a[mid]!),
              lessThan(clockwiseGap(before, after)),
              reason: '${mid.toInt()} lies clockwise between its neighbours');
        }
      });

      test('compass ticks: red north tick first, then E, S, W clockwise', () {
        final ticks = FlightSceneLayout.cardinalTicks();
        final angles = [
          for (final t in ticks)
            screenAngle(screen(cam, size, root, t.a),
                screen(cam, size, root, t.b)),
        ];
        for (var i = 0; i < 4; i++) {
          expect(clockwiseGap(angles[i], angles[(i + 1) % 4]),
              inExclusiveRange(0, 180));
        }
        final north = screen(cam, size, root, ticks[0].b);
        expect(north.dy, lessThan(origin.dy));
      });
    });
  }

  group('the previous mapping is caught (R2 mirror)', () {
    test('layout drawn directly, R2 camera: bearings run counter-clockwise',
        () {
      // Exactly what vc5 did: no world root, eye at the raw layout point.
      final cam = fs.PerspectiveCamera(
        fovRadiansY: 45 * math.pi / 180,
        position: SceneFlightRenderer.cameraEye(portrait.aspectRatio),
        target: vm.Vector3.zero(),
      );
      Offset p(WorldPoint w) =>
          cam.worldToScreen(vm.Vector3(w.x, w.y, w.z), portrait)!;
      final o = p(at(0, 0));
      final n = screenAngle(o, p(at(0, 150)));
      final e = screenAngle(o, p(at(90, 150)));
      expect(clockwiseGap(n, e), greaterThan(180),
          reason: 'the R2 scene turns anticlockwise from N to E');
    });
  });

  group('scene transforms', () {
    test('the world root is the Z mirror and nothing else', () {
      final m = SceneFlightRenderer.createWorldRoot().localTransform;
      expect(m.determinant(), closeTo(-1, 1e-12));
      final v = m.transform3(vm.Vector3(1, 2, 3));
      expect((v.x, v.y, v.z), (1.0, 2.0, -3.0));
      expect(SceneAxes.toEngine(vm.Vector3(1, 2, 3)), v);
      expect(SceneAxes.pointToEngine(const WorldPoint(1, 2, 3)), v);
    });

    test('camera eye is south of the start in layout space', () {
      for (final aspect in [portrait.aspectRatio, landscape.aspectRatio]) {
        final eye = SceneFlightRenderer.cameraEye(aspect);
        expect(eye.z, greaterThan(0), reason: 'layout +Z is south');
        expect(eye.y, greaterThan(0));
        final cam = SceneFlightRenderer.camera(aspect);
        expect(cam.position, SceneAxes.toEngine(eye));
      }
    });

    test('a dash cuboid placed by placeSegment spans a to b on screen', () {
      final root = SceneFlightRenderer.createWorldRoot();
      final cam = SceneFlightRenderer.camera(portrait.aspectRatio);
      for (var b = 0.0; b < 360; b += 45) {
        final seg = SceneSegment(at(b, 20), at(b, 140), .07);
        final n = fs.Node();
        root.add(n);
        SceneFlightRenderer.placeSegment(n, seg);
        // Unit cuboid ends are local z = -0.5 and +0.5.
        final g = n.globalTransform;
        final lo = g.transform3(vm.Vector3(0, 0, -.5));
        final hi = g.transform3(vm.Vector3(0, 0, .5));
        final ea = cam.worldToScreen(throughRoot(root, seg.a), portrait)!;
        final eb = cam.worldToScreen(throughRoot(root, seg.b), portrait)!;
        expect((cam.worldToScreen(lo, portrait)! - ea).distance,
            lessThan(1e-3), reason: 'bearing $b start');
        expect((cam.worldToScreen(hi, portrait)! - eb).distance,
            lessThan(1e-3), reason: 'bearing $b end');
        root.remove(n);
      }
    });

    test('aircraft nose points along the path on screen at every heading', () {
      final cam = SceneFlightRenderer.camera(portrait.aspectRatio);
      for (var b = 0.0; b < 360; b += 45) {
        final m = FlightPathLabModel()..setHeading(b);
        final layout = FlightSceneLayout.of(m);
        final root = SceneFlightRenderer.createWorldRoot();
        final holder = fs.Node()
          ..position = vm.Vector3(
              layout.aircraft.x, layout.aircraft.y, layout.aircraft.z)
          ..rotation = vm.Quaternion.axisAngle(
              vm.Vector3(0, 1, 0), layout.aircraftYawRadians);
        final model = fs.Node(localTransform: SceneFlightRenderer.modelTransform());
        root.add(holder);
        holder.add(model);
        // The trainer GLB and the placeholder both nose along model -Z.
        final g = model.globalTransform;
        final tail = cam.worldToScreen(g.transform3(vm.Vector3(0, 0, 4)), portrait)!;
        final nose = cam.worldToScreen(g.transform3(vm.Vector3(0, 0, -4)), portrait)!;
        final start = cam.worldToScreen(throughRoot(root, layout.start), portrait)!;
        final end =
            cam.worldToScreen(throughRoot(root, layout.predictedEnd), portrait)!;
        final gap = (screenAngle(tail, nose) - screenAngle(start, end)).abs();
        expect(math.min(gap, 360 - gap), lessThan(2),
            reason: 'heading $b: nose follows the path');
        // Raw glTF is right-handed like the layout, so the model is not
        // mirrored: holder and model carry no reflection of their own.
        expect(holder.localTransform.determinant(), greaterThan(0));
        expect(model.localTransform.determinant(), greaterThan(0));
      }
    });

    test('every mission target lands where the matching heading points', () {
      final root = SceneFlightRenderer.createWorldRoot();
      final cam = SceneFlightRenderer.camera(portrait.aspectRatio);
      final m = FlightPathLabModel();
      for (var i = 0; i < flightTargets.length; i++) {
        final t = m.target;
        final layout = FlightSceneLayout.of(m);
        // Pins and the start pad are on the ground (height 0).
        final o = cam.worldToScreen(throughRoot(root, layout.start), portrait)!;
        final pin = cam.worldToScreen(throughRoot(root, layout.target), portrait)!;
        final dir = cam.worldToScreen(
            throughRoot(root, at(t.bearingDegrees, t.distanceKm, height: 0)),
            portrait)!;
        final gap = (screenAngle(o, pin) - screenAngle(o, dir)).abs();
        expect(math.min(gap, 360 - gap), lessThan(2),
            reason: 'target ${t.bearingDegrees} on its bearing');
        // Solve the mission: heading and speed from the target itself.
        m
          ..setHeading(t.bearingDegrees)
          ..testFlight();
        final solved = FlightSceneLayout.of(m, flightFraction: 1);
        final land =
            cam.worldToScreen(throughRoot(root, solved.predictedEnd), portrait)!;
        final landGap = (screenAngle(o, land) - screenAngle(o, pin)).abs();
        expect(math.min(landGap, 360 - landGap), lessThan(2),
            reason: 'flying ${t.bearingDegrees} heads for the pin');
        m.nextScenario();
      }
    });

    test('restart and re-entry rebuild the same orientation', () {
      final a = SceneFlightRenderer.camera(portrait.aspectRatio);
      final b = SceneFlightRenderer.camera(portrait.aspectRatio);
      expect(a.getViewMatrix(), b.getViewMatrix());
      expect(SceneFlightRenderer.createWorldRoot().localTransform,
          SceneFlightRenderer.createWorldRoot().localTransform);
      // Restart returns the sliders to 090 / 100 km/h: the same scene as a
      // fresh entry, facing east.
      final fresh = FlightSceneLayout.of(FlightPathLabModel());
      final m = FlightPathLabModel()..setHeading(225);
      m
        ..testFlight()
        ..restart();
      final after = FlightSceneLayout.of(m, flightFraction: 1);
      expect(after.aircraftYawRadians, fresh.aircraftYawRadians);
      expect((after.aircraft.x, after.aircraft.z),
          (fresh.aircraft.x, fresh.aircraft.z));
      expect((after.predictedEnd.x, after.predictedEnd.z),
          (fresh.predictedEnd.x, fresh.predictedEnd.z));
      expect(after.showLanding, isFalse);
    });
  });
}
