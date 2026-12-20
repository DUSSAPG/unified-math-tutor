// MI-INT-02H O-5: the blue start pad sat inside the raised start tile.
//
// It stays native scene geometry (the aircraft waiting above it must still
// hide it), lifted to rest just above the tile beneath the start. These
// tests pin terrain clearance, aircraft occlusion, projection alignment and
// depth separation (no Z-fighting) against the real layout, camera and
// trainer model bounds.
import 'dart:convert';
import 'dart:io' show File;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_scene/scene.dart' as fs;
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/features/flight_path_3d/compass_annotation.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_model.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_math.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_layout.dart';
import 'package:unified_math_tutor/features/flight_path_3d/scene_flight_renderer.dart';
import 'package:vector_math/vector_math.dart' as vm;

typedef R = SceneFlightRenderer;

const views = {
  'pixel 6a 02G': Size(411.4, 352.4),
  'portrait': Size(412, 420),
  'landscape': Size(560, 380),
};

WorldPoint get start => FlightSceneLayout.of(FlightPathLabModel()).start;

double get padBottom =>
    R.startMarkerPosition(start).y - R.startMarkerScale.y / 2;
double get padTop => R.startMarkerPosition(start).y + R.startMarkerScale.y / 2;

/// Engine-space point of a layout-space position, through the real root.
vm.Vector3 engine(double x, double y, double z) {
  final root = R.createWorldRoot();
  final n = fs.Node()..localTransform = vm.Matrix4.translationValues(x, y, z);
  root.add(n);
  return n.globalTransform.getTranslation();
}

/// Lowest model-space y of the trainer GLB, from its accessor bounds and
/// node translations (the file's nodes carry no rotation or scale).
double trainerMinY() {
  final b = File('assets/flight_path_3d/trainer.glb').readAsBytesSync();
  final bd = ByteData.sublistView(b);
  final n = bd.getUint32(12, Endian.little);
  final j = jsonDecode(utf8.decode(b.sublist(20, 20 + n))) as Map;
  final accessors = j['accessors'] as List, meshes = j['meshes'] as List;
  var minY = double.infinity;
  for (final node in (j['nodes'] as List).cast<Map>()) {
    expect(
        node.containsKey('rotation') ||
            node.containsKey('scale') ||
            node.containsKey('matrix'),
        isFalse,
        reason: 'bounds assume translation only');
    final mesh = node['mesh'];
    if (mesh == null) continue;
    final ty = ((node['translation'] as List?)?[1] as num?)?.toDouble() ?? 0;
    for (final p in (meshes[mesh as int]['primitives'] as List).cast<Map>()) {
      final a = accessors[(p['attributes'] as Map)['POSITION'] as int] as Map;
      final y = ((a['min'] as List)[1] as num).toDouble() + ty;
      if (y < minY) minY = y;
    }
  }
  return minY;
}

void main() {
  group('start marker (O-5)', () {
    test('root cause: the start tile is raised above the old pad top', () {
      expect(R.terrainTopAt(start), closeTo(.10, 1e-9));
      expect(.06, lessThan(R.terrainTopAt(start)),
          reason: 'old pad spanned y 0..0.06');
    });

    test('horizontal position, size and colour are unchanged', () {
      final p = R.startMarkerPosition(start);
      expect(p.x, start.x);
      expect(p.z, start.z);
      expect(R.startMarkerScale, vm.Vector3(.5, .06, .5));
      final src = File('lib/features/flight_path_3d/scene_flight_renderer.dart')
          .readAsStringSync();
      expect(
          src,
          contains(
              '_mesh(.12, .35, .9), vm.Vector3.zero(), startMarkerScale.clone())'));
      expect(src,
          contains('_start.position = startMarkerPosition(layout.start);'));
    });

    test('stays native scene geometry, not in the overlay', () {
      final overlay =
          File('lib/features/flight_path_3d/compass_annotation.dart')
              .readAsStringSync();
      expect(overlay, isNot(contains('startMarker')));
      expect(overlay, isNot(contains('.start')));
    });

    test('terrain clearance: rests just above the tile beneath it', () {
      final top = R.terrainTopAt(start);
      expect(padBottom - top, closeTo(R.startMarkerClearance, 1e-6));
      expect(padBottom, greaterThan(top));
      // The pad's footprint lies within its own tile (no neighbour pokes up).
      expect(R.startMarkerScale.x / 2,
          lessThan(FlightSceneConfig.tileSize * .98 / 2));
    });

    test('terrain clearance holds on every tile kind and height', () {
      for (final t in FlightSceneLayout.terrain()) {
        final p = WorldPoint(t.centre.x, 0, t.centre.z);
        final bottom = R.startMarkerPosition(p).y - R.startMarkerScale.y / 2;
        expect(bottom - (t.centre.y + t.height / 2),
            closeTo(R.startMarkerClearance, 1e-6),
            reason: '${t.kind} at ${t.centre.x},${t.centre.z}');
      }
    });

    test('aircraft occlusion: the waiting aircraft stays above the pad', () {
      const h = FlightSceneConfig.pathHeight;
      final trainerBottom =
          h + R.modelTransform().transform3(vm.Vector3(0, trainerMinY(), 0)).y;
      expect(trainerBottom, closeTo(.2255, 1e-4));
      expect(trainerBottom - padTop, greaterThan(.04));
      // Placeholder fuselage: 0.16 high, centred on the flight height.
      expect(padTop, lessThan(h - .08));
      // Path dashes fly at the same height as the aircraft.
      expect(padTop, lessThan(h - FlightSceneConfig.dashWidth * .25));
      for (final e in views.entries) {
        final cam = R.camera(e.value.width / e.value.height);
        final eye = cam.position;
        // On screen they overlap; the aircraft is nearer, so depth hides
        // the pad beneath it, as R1-02G intended.
        final aircraft = cam.worldToScreen(engine(0, h, 0), e.value)!;
        final pad = cam.worldToScreen(engine(0, padTop, 0), e.value)!;
        expect((aircraft - pad).distance, lessThan(12), reason: e.key);
        expect(eye.distanceTo(engine(0, h, 0)),
            lessThan(eye.distanceTo(engine(0, padTop, 0))),
            reason: e.key);
      }
    });

    test('projection alignment: pad centred in the compass ring', () {
      for (final e in views.entries) {
        final cam = R.camera(e.value.width / e.value.height);
        final c = CompassAnnotation.project(cam, e.value);
        final pts = [for (final (a, _) in c.ring) a];
        final cx = pts.map((p) => p.dx).reduce((a, b) => a + b) / pts.length;
        final cy = pts.map((p) => p.dy).reduce((a, b) => a + b) / pts.length;
        final r = pts
            .map((p) => (p - Offset(cx, cy)).distance)
            .reduce((a, b) => a < b ? a : b);
        final m = R.startMarkerPosition(start);
        final pad = cam.worldToScreen(engine(m.x, padTop, m.z), e.value)!;
        expect((pad - Offset(cx, cy)).distance, lessThan(r * .25),
            reason: e.key);
        // Every top corner projects inside the view.
        for (final dx in [-.25, .25]) {
          for (final dz in [-.25, .25]) {
            final q =
                cam.worldToScreen(engine(m.x + dx, padTop, m.z + dz), e.value)!;
            expect(Offset.zero & e.value, predicate<Rect>((v) => v.contains(q)),
                reason: e.key);
          }
        }
      }
    });

    test('no Z-fighting: pad underside and tile top resolve in depth', () {
      for (final e in views.entries) {
        final vp =
            R.camera(e.value.width / e.value.height).getViewTransform(e.value);
        double depth(double y) {
          final v = vp.transform(vm.Vector4(
              engine(0, y, 0).x, engine(0, y, 0).y, engine(0, y, 0).z, 1));
          return v.z / v.w;
        }

        final gap = (depth(R.terrainTopAt(start)) - depth(padBottom)).abs();
        // The authored near plane (0.1), the worst case: flutter_scene's
        // fitted near plane is far larger and separates them further. Still
        // over 32 steps of the Pixel's 24-bit (D24S8) depth buffer.
        expect(gap * (1 << 24), greaterThan(32), reason: '${e.key}: $gap');
      }
    });
  });
}
