// Host-only real Flutter Scene GPU evidence. No app route or camera changes.
// Run with --enable-impeller --enable-flutter-gpu.
// ignore_for_file: invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_scene/scene.dart' as fs;
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_math/vector_math.dart' as vm;
import 'package:unified_math_tutor/features/flight_path_3d/scene_axes.dart';
import 'package:unified_math_tutor/features/flight_path_3d/scene_flight_renderer.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_3d_screen.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

List<Map<String, Object?>> geometryMetrics(fs.Node root) {
  final seen = <fs.Geometry>{};
  final rows = <Map<String, Object?>>[];
  void visit(fs.Node node) {
    for (final primitive in node.mesh?.primitives ?? <fs.MeshPrimitive>[]) {
      final geometry = primitive.geometry;
      if (!seen.add(geometry)) continue;
      final data = geometry.cpuMeshData;
      rows.add({
        'node': node.name,
        'vertices': data.vertexCount,
        'indices': data.indexCount,
        'retainedPositionOrInterleavedBytes':
            data.positions?.lengthInBytes ?? data.vertices?.lengthInBytes ?? 0,
        'retainedIndexBytes': data.indices?.lengthInBytes ?? 0,
        // Conservative full unskinned layout estimate, not a GPU heap reading.
        'fullLayoutByteEnvelope':
            data.vertexCount * 72 + (data.indices?.lengthInBytes ?? 0),
      });
    }
    for (final child in node.children) {
      visit(child);
    }
  }

  visit(root);
  return rows;
}

class CaptureRenderer extends SceneFlightRenderer {
  final view = ValueNotifier('existing');
  final sceneKey = GlobalKey();
  @override
  Widget viewport({required double aspect}) => RepaintBoundary(
      key: sceneKey,
      child: ColoredBox(
          color: const Color(0xFFBFDDF0),
          child: ValueListenableBuilder<String>(
            valueListenable: view,
            builder: (context, mode, child) {
              if (mode == 'existing') return super.viewport(aspect: aspect);
              // Inspection cameras exist only in this host evidence tool.
              final eye = switch (mode) {
                'above' => vm.Vector3(0, 5, .001),
                'behind' => vm.Vector3(-5, 1.6, .1),
                _ => vm.Vector3(4, 3.5, 4),
              };
              return fs.SceneView(scene,
                  cameraBuilder: (_) => fs.PerspectiveCamera(
                        fovRadiansY: .7853981633974483,
                        position: SceneAxes.toEngine(eye),
                        target: SceneAxes.toEngine(vm.Vector3(0, .35, 0)),
                      ));
            },
          )));
}

void main() {
  testWidgets('real GPU aircraft/terrain capture and retained resource metrics',
      (t) async {
    const label =
        String.fromEnvironment('MI3D_LABEL', defaultValue: 'candidate');
    final out = Directory('build/mi_3d04/$label')..createSync(recursive: true);
    rootBundle.clear();
    await t.runAsync(() async {
      await (FontLoader('DMSans')
            ..addFont(rootBundle.load('assets/fonts/DMSans-Variable.ttf')))
          .load();
      await (FontLoader('DMSerifDisplay')
            ..addFont(
                rootBundle.load('assets/fonts/DMSerifDisplay-Regular.ttf')))
          .load();
      await (FontLoader('MaterialIcons')
            ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
          .load();
    });
    t.view.devicePixelRatio = 2.625;
    t.view.physicalSize = const Size(1080, 2400);
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final key = GlobalKey();
    final renderer = CaptureRenderer();
    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: FlightPathLab3DScreen(rendererFactory: () => renderer),
        )));
    final state =
        t.state<FlightPathLab3DScreenState>(find.byType(FlightPathLab3DScreen));
    for (var i = 0; i < 1000 && !renderer.ready; i++) {
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(renderer.ready, isTrue, reason: state.fallbackReason);
    expect(renderer.usedPlaceholderAircraft, isFalse);
    renderer.scene.maxGpuFramesInFlight = 0; // test pacing only
    Future<void> frames(int count) async {
      for (var i = 0; i < count; i++) {
        await t.pump(const Duration(milliseconds: 16));
        await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)));
      }
    }

    final metrics = <String, Object?>{};
    Future<void> capture(String name) async {
      await frames(8);
      await t.runAsync(() async {
        final boundary =
            (name.startsWith('plane_terrain') ? renderer.sceneKey : key)
                .currentContext!
                .findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2.625);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('${out.path}/$name.png').writeAsBytes(bytes!.buffer
            .asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
        image.dispose();
      });
      metrics[name] = {
        'heldTextures': renderer.scene.surface.debugHeldTextureCount,
        'transientBytes': renderer.scene.surface.transientBytes,
        'renderStats': renderer.scene.renderStats.latest?.toJson()
      };
      expect(t.takeException(), isNull);
    }

    await capture('portrait_100');
    t.platformDispatcher.textScaleFactorTestValue = 2;
    await capture('portrait_200');
    t.view.physicalSize = const Size(2400, 1080);
    await capture('landscape_200');
    t.platformDispatcher.textScaleFactorTestValue = 1;
    await capture('landscape_100');
    t.view.physicalSize = const Size(1600, 1600);
    for (final mode in ['above', 'behind', 'isometric']) {
      renderer.view.value = mode;
      await capture('inspect_$mode');
      await capture('plane_terrain_$mode');
    }
    await capture('plane_terrain');
    renderer.view.value = 'existing';
    for (final heading in [0.0, 225.0]) {
      state.setState(() => state.model.setHeading(heading));
      renderer.apply(state.layout);
      await capture(
          'plane_terrain_heading${heading.toInt().toString().padLeft(3, '0')}');
    }
    metrics['geometry'] = geometryMetrics(renderer.worldRoot);
    metrics['headingChecks'] = [0, 90, 225];
    metrics['probe'] = state.probe.summary();
    metrics['asset'] = SceneFlightRenderer.defaultAircraftAsset;
    metrics['aircraftScale'] = SceneFlightRenderer.aircraftScale;
    metrics['initialHeading'] = 90;
    metrics['inspectionCameras'] = {
      'above': [0, 5, .001],
      'behind': [-5, 1.6, .1],
      'isometric': [4, 3.5, 4]
    };
    metrics['backend'] =
        'real host Flutter Scene GPU, test frame pacing disabled; not Pixel measurements';
    await t.runAsync(() =>
        File('${out.path}/metrics.json').writeAsString(jsonEncode(metrics)));
    await t.pumpWidget(const SizedBox());
    await t.pump();
    expect(renderer.scene.isDisposed, isTrue);
    expect(renderer.scene.surface.transientBytes, 0);
  });
}
