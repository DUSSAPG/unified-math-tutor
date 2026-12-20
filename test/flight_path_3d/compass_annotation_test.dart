// MI-INT-02H O-4: the compass is an annotation layer over the 3D view.
//
// Root cause: as depth-tested scene meshes, the south tick and the ring's
// south-west arc lay inside the raised hill tile south of the start, so the
// GPU never drew them (MI-INT-02G O-4, Pixel 6a). The repair projects the
// same layout points with the same camera and paints them above the view.
//
// These tests use the real camera (SceneFlightRenderer.camera), a real world
// root (flutter_scene Node.globalTransform) and flutter_scene's own
// Camera.worldToScreen. Screen convention: logical pixels, y down.
import 'dart:convert';
import 'dart:io' show File;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_scene/scene.dart' as fs;
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/features/flight_path_3d/compass_annotation.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_model.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_math.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_layout.dart';
import 'package:unified_math_tutor/features/flight_path_3d/scene_flight_renderer.dart';
import 'package:vector_math/vector_math.dart' as vm;

/// Scene areas: Pixel 6a portrait as measured in MI-INT-02G, a generic
/// portrait, and landscape.
const views = {
  'pixel 6a 02G': Size(411.4, 352.4),
  'portrait': Size(412, 420),
  'landscape': Size(560, 380),
};

const ringHeight = 0.06; // FlightSceneLayout.compassRing

WorldPoint ground(double bearing, double km) => FlightSceneConfig.scale
    .toWorld(FlightPathMath.unitDirection(bearing) * km, height: ringHeight);

vm.Vector3 throughRoot(fs.Node root, WorldPoint p) {
  final n = fs.Node()..position = vm.Vector3(p.x, p.y, p.z);
  root.add(n);
  final out = n.globalTransform.getTranslation();
  root.remove(n);
  return out;
}

double cross(Offset a, Offset b) => a.dx * b.dy - a.dy * b.dx;
double dot(Offset a, Offset b) => a.dx * b.dx + a.dy * b.dy;

/// Clockwise screen angle in degrees, 0 = straight up.
double screenAngle(Offset from, Offset to) {
  final d = to - from;
  return (math.atan2(d.dx, -d.dy) * 180 / math.pi + 360) % 360;
}

/// Terrain tile under a layout (x, z), or null in a gap between tiles.
TerrainTile? tileAt(double x, double z, {bool historical = false}) {
  final data = jsonDecode(
      File('test/flight_path_3d/fixtures/mi_3d02_baseline.json')
          .readAsStringSync()) as Map;
  final tiles = historical
      ? [
          for (final row in data['terrain_tiles'] as List)
            TerrainTile(
                WorldPoint(
                    (row['x'] as num).toDouble(),
                    (row['top'] as num).toDouble() -
                        (row['thickness'] as num).toDouble() / 2,
                    (row['z'] as num).toDouble()),
                (row['size'] as num).toDouble(),
                (row['thickness'] as num).toDouble(),
                TerrainKind.values.byName(row['kind'] as String))
        ]
      : FlightSceneLayout.terrain();
  for (final t in tiles) {
    if ((x - t.centre.x).abs() <= t.size / 2 &&
        (z - t.centre.z).abs() <= t.size / 2) {
      return t;
    }
  }
  return null;
}

void main() {
  group('O-4 root cause', () {
    test(
        'original terrain buried the south tick; historical root cause remains pinned',
        () {
      final ticks = FlightSceneLayout.cardinalTicks();
      bool buried(SceneSegment s) {
        // Tick cuboid: height width/2 about its centre (placeSegment).
        final top = s.a.y + s.width * .25;
        for (final p in [s.a, s.b]) {
          final t = tileAt(p.x, p.z, historical: true);
          if (t == null || t.centre.y + t.height / 2 <= top) return false;
        }
        return true;
      }

      expect([for (final t in ticks) buried(t)], [false, false, true, false]);
    });

    test('continuous terrain still needs a depth-independent compass layer',
        () {
      for (final segment in FlightSceneLayout.cardinalTicks()) {
        final tickTop = segment.a.y + segment.width * .25;
        for (final point in [segment.a, segment.b]) {
          final tile = tileAt(point.x, point.z)!;
          expect(tile.centre.y + tile.height / 2, greaterThan(tickTop));
        }
      }
      final annotation = CompassAnnotation.project(
          SceneFlightRenderer.camera(1), const Size(400, 400));
      expect(annotation.ticks, hasLength(4));
      expect(annotation.ring, hasLength(FlightSceneConfig.compassSegments));
    });

    test('the scene builds no compass meshes; only the layer draws it', () {
      // fs.Scene needs a GPU, so the scene's construction is checked at
      // source level: a depth-tested compass would be buried again.
      // MI-PARENT-11A: normalise line endings; the checkout may be CRLF
      // (core.autocrlf=true, no .gitattributes) while blobs are LF.
      final src = File('lib/features/flight_path_3d/scene_flight_renderer.dart')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');
      expect(src, isNot(contains('compassRing()')));
      expect(src, isNot(contains('cardinalTicks()')));
      expect(src, contains('withCompassLayer(\n      fs.SceneView('));
    });
  });

  for (final MapEntry(key: name, value: size) in views.entries) {
    group('$name view', () {
      final cam = SceneFlightRenderer.camera(size.aspectRatio);
      final root = SceneFlightRenderer.createWorldRoot();
      Offset project(WorldPoint p) =>
          cam.worldToScreen(throughRoot(root, p), size)!;
      final c = CompassAnnotation.project(cam, size);
      final centre = project(ground(0, 0));

      test('same positions as the scene: every end through the world root', () {
        final ring = FlightSceneLayout.compassRing();
        final ticks = FlightSceneLayout.cardinalTicks();
        expect(c.ring, hasLength(ring.length));
        expect(c.ticks, hasLength(4));
        for (var i = 0; i < ring.length; i++) {
          expect((c.ring[i].$1 - project(ring[i].a)).distance, lessThan(1e-3));
          expect((c.ring[i].$2 - project(ring[i].b)).distance, lessThan(1e-3));
        }
        for (var i = 0; i < 4; i++) {
          expect(
              (c.ticks[i].$1 - project(ticks[i].a)).distance, lessThan(1e-3));
          expect(
              (c.ticks[i].$2 - project(ticks[i].b)).distance, lessThan(1e-3));
        }
      });

      test('all four ticks and the whole ring are inside the view', () {
        final bounds = Offset.zero & size;
        for (final (a, b) in [...c.ring, ...c.ticks]) {
          expect(bounds.contains(a) && bounds.contains(b), isTrue,
              reason: '$a-$b outside $size');
        }
      });

      test('ticks run N, E, S, W clockwise; N upper-right, S lower-left', () {
        final angles = [
          for (final (a, b) in c.ticks) screenAngle(centre, (a + b) / 2),
        ];
        for (var i = 0; i < 4; i++) {
          final gap = (angles[(i + 1) % 4] - angles[i] + 360) % 360;
          expect(gap, inExclusiveRange(0, 180),
              reason: 'tick $i -> ${(i + 1) % 4} must turn clockwise');
        }
        Offset mid(int i) => (c.ticks[i].$1 + c.ticks[i].$2) / 2;
        expect(mid(0).dx, greaterThan(centre.dx));
        expect(mid(0).dy, lessThan(centre.dy));
        expect(mid(1).dx, greaterThan(centre.dx));
        expect(mid(2).dx, lessThan(centre.dx));
        expect(mid(2).dy, greaterThan(centre.dy));
        expect(mid(3).dx, lessThan(centre.dx));
      });

      for (var h = 0.0; h < 360; h += 45) {
        test(
            'heading ${FlightPathMath.threeFigureBearing(h)}: the flight '
            'path crosses the ring on its bearing', () {
          final model = FlightPathLabModel()..setHeading(h);
          final layout = FlightSceneLayout.of(model);
          // The path, dropped to the ring's height, projected like the ring.
          final far = layout.dashes.last.b;
          final p0 =
              project(WorldPoint(layout.start.x, ringHeight, layout.start.z));
          final p1 = project(WorldPoint(far.x, ringHeight, far.z));
          final dir = p1 - p0;
          final crossing = [
            for (final (a, b) in c.ring)
              if (cross(dir, a - p0) * cross(dir, b - p0) <= 1e-9 &&
                  dot((a + b) / 2 - p0, dir) > 0)
                (a, b),
          ];
          expect(crossing, hasLength(inInclusiveRange(1, 2)),
              reason: 'exactly one place on the ring (two chords at a vertex)');
          if (h % 90 == 0) {
            final (a, b) = c.ticks[(h ~/ 90)];
            final len = dir.distance;
            expect(cross(dir, a - p0).abs() / len, lessThan(.5));
            expect(cross(dir, b - p0).abs() / len, lessThan(.5));
            expect(dot((a + b) / 2 - p0, dir), greaterThan(0),
                reason: 'the tick on the path side, not the opposite one');
          }
        });
      }
    });
  }

  testWidgets('the layer paints above the 3D view and ignores pointers',
      (tester) async {
    const sceneKey = ValueKey('scene');
    var taps = 0;
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox.fromSize(
          size: views['pixel 6a 02G'],
          child: SceneFlightRenderer.withCompassLayer(
            GestureDetector(
              key: sceneKey,
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
            ),
            views['pixel 6a 02G']!.aspectRatio,
          ),
        ),
      ),
    ));
    final layer = find.byKey(SceneFlightRenderer.compassLayerKey);
    expect(layer, findsOneWidget);
    expect(tester.getSize(layer), views['pixel 6a 02G']);
    // Above the scene: later in the Stack's paint order.
    final stack = tester.widget<Stack>(find
        .ancestor(of: find.byKey(sceneKey), matching: find.byType(Stack))
        .first);
    expect(stack.children.first.key, sceneKey);
    expect(
        find.descendant(
            of: find.byWidget(stack.children.last), matching: layer),
        findsOneWidget);
    // Its own repaint boundary, inside the layer: not repainted with the
    // scene every frame.
    expect(
        find.descendant(
            of: find.byWidget(stack.children.last),
            matching: find.ancestor(
                of: layer, matching: find.byType(RepaintBoundary))),
        findsOneWidget);
    // 36 ring chords + 4 ticks, the north tick in red, drawn last.
    expect(layer, paintsExactlyCountTimes(#drawLine, 40));
    final order = paints;
    for (var i = 0; i < 36; i++) {
      order.line(color: CompassAnnotationPainter.ringColor);
    }
    expect(
        layer,
        order
          ..line(color: CompassAnnotationPainter.northColor)
          ..line(color: CompassAnnotationPainter.tickColor)
          ..line(color: CompassAnnotationPainter.tickColor)
          ..line(color: CompassAnnotationPainter.tickColor));
    // Pointers reach the scene through the layer.
    await tester.tap(find.byKey(sceneKey));
    expect(taps, 1);
  });

  test('repaints only when the aspect changes', () {
    final a = CompassAnnotationPainter(SceneFlightRenderer.camera(1), 1);
    expect(
        a.shouldRepaint(
            CompassAnnotationPainter(SceneFlightRenderer.camera(1), 1)),
        isFalse);
    expect(
        a.shouldRepaint(
            CompassAnnotationPainter(SceneFlightRenderer.camera(1.5), 1.5)),
        isTrue);
  });
}
