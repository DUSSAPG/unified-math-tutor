// MI-INT-02J: host-only lifecycle checks for the Flight Path Lab 3D view's
// GPU resources across rotation, exit and re-entry. Changes no app code.
//
// The 'real flutter_scene' group needs a Flutter GPU context, which the
// host tester only has with:
//   flutter test test/flight_path_3d/gpu_resource_lifecycle_test.dart \
//     --enable-impeller --enable-flutter-gpu
// Without those flags the group is skipped (as in the default suite).
//
// In that group the test sets the scene's public `maxGpuFramesInFlight` to 0
// so that every pumped frame renders: on the host, GPU completion callbacks
// lag the fake clock and most frames would otherwise be paced (the previous
// image re-presented without rendering). This is a test-only setting; the app
// keeps flutter_scene's default.
//
// Byte values are what flutter_scene's own accounting reports for the host
// backend's textures. They indicate sizes; device memtrack figures differ.
// ignore_for_file: invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, avoid_print, implementation_imports
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_scene/scene.dart' as fs;
import 'package:flutter_scene/src/render/render_graph.dart'
    show TransientTexturePool;
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_3d_screen.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_layout.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_renderer.dart';
import 'package:unified_math_tutor/features/flight_path_3d/scene_flight_renderer.dart';

/// Pixel 6a: 1080 × 2400 physical pixels at 2.625.
const _dpr = 2.625;
const _portrait = Size(1080, 2400);
const _landscape = Size(2400, 1080);

bool _gpuAvailable() {
  try {
    fs.Scene();
    return true;
  } catch (_) {
    return false;
  }
}

class _FakeRenderer implements FlightSceneRenderer {
  int disposeCalls = 0;
  final aspects = <double>[];
  @override
  bool ready = false;
  @override
  Future<void> initialize(FlightPerfProbe probe) async => ready = true;
  @override
  void apply(FlightSceneLayout layout) {}
  @override
  Widget viewport({required double aspect}) {
    aspects.add(aspect);
    return const SizedBox.expand(key: ValueKey('fake-scene'));
  }

  @override
  void dispose() {
    disposeCalls++;
    ready = false;
  }
}

String _mib(int bytes) => (bytes / 1048576).toStringAsFixed(2);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'app: rotating a working 3D view keeps its renderer; exit disposes it '
      'once; re-entry creates a new one', (tester) async {
    tester.view.devicePixelRatio = _dpr;
    tester.view.physicalSize = _portrait;
    addTearDown(tester.view.reset);
    final created = <_FakeRenderer>[];
    Widget lab() => MaterialApp(
          home: FlightPathLab3DScreen(rendererFactory: () {
            final r = _FakeRenderer();
            created.add(r);
            return r;
          }),
        );
    await tester.pumpWidget(lab());
    await tester.pump();
    final s = tester
        .state<FlightPathLab3DScreenState>(find.byType(FlightPathLab3DScreen));
    final first = created.single;
    expect(first.ready, isTrue);

    tester.view.physicalSize = _landscape;
    await tester.pump();
    tester.view.physicalSize = _portrait;
    await tester.pump();
    expect(created, hasLength(1), reason: 'rotation never creates a renderer');
    expect(s.rendererAttempts, 1);
    expect(identical(s.renderer, first), isTrue);
    expect(first.disposeCalls, 0, reason: 'rotation never disposes');
    expect(first.aspects.toSet().length, greaterThanOrEqualTo(2),
        reason: 'the view is rebuilt with each orientation\'s aspect');

    await tester.pumpWidget(const SizedBox());
    expect(first.disposeCalls, 1);

    await tester.pumpWidget(lab());
    await tester.pump();
    expect(created, hasLength(2));
    expect(identical(created[0], created[1]), isFalse);
    expect(created[1].ready, isTrue);
  });

  group('real flutter_scene (needs --enable-impeller --enable-flutter-gpu)',
      () {
    late FlightPathLab3DScreenState state;
    late SceneFlightRenderer renderer;
    late fs.Surface surface;

    // rootBundle caches load futures; one created in an earlier test's fake
    // async zone never completes in the next test (known gotcha).
    setUp(rootBundle.clear);

    Future<void> mount(WidgetTester tester) async {
      tester.view.devicePixelRatio = _dpr;
      tester.view.physicalSize = _portrait;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: FlightPathLab3DScreen()));
      state = tester.state<FlightPathLab3DScreenState>(
          find.byType(FlightPathLab3DScreen));
      // Host GPU warm-up can be slow: up to 50 s real time, while fake time
      // (16 ms a pump, 16 s in all) stays inside the screen's 20 s start
      // timeout.
      for (var i = 0; i < 1000 && !(state.renderer?.ready ?? false); i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(state.renderer?.ready, isTrue, reason: '${state.fallbackReason}');
      renderer = state.renderer! as SceneFlightRenderer;
      renderer.scene.maxGpuFramesInFlight = 0; // test only: no pacing
      surface = renderer.scene.surface;
    }

    Future<void> frames(WidgetTester tester, int n) async {
      for (var i = 0; i < n; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    String out() {
      final t = surface.lastSwapchainColorTexture();
      return t == null ? '-' : '${t.width}x${t.height}';
    }

    testWidgets('rotation: same scene and surface, a second size set is '
        'allocated, the first stays referenced, then the idle size is '
        'released after 240 frames; exit releases everything; re-entry '
        'builds a new scene and surface', (tester) async {
      await mount(tester);
      final scene = renderer.scene;

      // Before settling, the surface also holds the warm-up render's size
      // set (a third size), which the first rotation or 240 frames evicts.
      await frames(tester, 6);
      final warmBytes = surface.transientBytes;
      final warmHeld = surface.debugHeldTextureCount;
      await frames(tester, 245); // settle: only the portrait set remains
      print('MI02J entry (portrait + warm-up size) pool=${_mib(warmBytes)} MiB '
          'held=$warmHeld');
      expect(surface.debugHeldTextureCount, lessThan(warmHeld));
      final portraitPool = surface.transientTexturePool();
      final portraitOut = out();
      final pBytes = surface.transientBytes;
      final pHeld = surface.debugHeldTextureCount;
      final createdAfterPortrait = TransientTexturePool.texturesCreated;

      tester.view.physicalSize = _landscape;
      await frames(tester, 6);
      final landscapeOut = out();
      final bothBytes = surface.transientBytes;
      final lBytes = bothBytes - pBytes;
      final bothHeld = surface.debugHeldTextureCount;
      final createdForLandscape =
          TransientTexturePool.texturesCreated - createdAfterPortrait;

      tester.view.physicalSize = _portrait;
      await frames(tester, 6);
      final backBytes = surface.transientBytes;
      final createdOnReturn = TransientTexturePool.texturesCreated -
          createdAfterPortrait -
          createdForLandscape;

      await frames(tester, 245);
      final afterIdleBytes = surface.transientBytes;
      final afterIdleHeld = surface.debugHeldTextureCount;

      print('MI02J portrait out=$portraitOut pool=${_mib(pBytes)} MiB '
          'held=$pHeld');
      print('MI02J landscape out=$landscapeOut pool=${_mib(lBytes)} MiB '
          'both=${_mib(bothBytes)} MiB held=$bothHeld '
          'created=$createdForLandscape');
      print('MI02J back-to-portrait both=${_mib(backBytes)} MiB '
          'created=$createdOnReturn');
      print('MI02J after 245 portrait frames pool=${_mib(afterIdleBytes)} MiB '
          'held=$afterIdleHeld');

      // 1. Rotation does not replace the scene or its surface.
      expect(identical(renderer.scene, scene), isTrue);
      expect(identical(scene.surface, surface), isTrue);
      expect(state.rendererAttempts, 1);
      expect(scene.isDisposed, isFalse);

      // 2. Rotation allocates a separate set for the new output size, while
      //    the portrait set stays referenced by the surface.
      expect(landscapeOut, isNot(portraitOut));
      expect(createdForLandscape, greaterThan(0));
      expect(lBytes, greaterThan(pBytes ~/ 2));
      expect(bothHeld, greaterThan(pHeld));

      // Returning reuses the kept portrait set: same pool, nothing new.
      expect(identical(surface.transientTexturePool(), portraitPool), isTrue);
      expect(createdOnReturn, 0);
      expect(backBytes, bothBytes);

      // 3. The landscape set is dropped by the surface only after 240 rendered
      //    frames at another size (flutter_scene _ViewSurface._idleFrames).
      expect(afterIdleBytes, pBytes);
      expect(afterIdleHeld, pHeld);

      // 4. Exit: the renderer defers scene disposal to the next frame; then
      //    the surface holds nothing.
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(scene.isDisposed, isTrue);
      expect(surface.debugHeldTextureCount, 0);
      expect(surface.transientBytes, 0);

      // 5. Re-entry: a new renderer, scene and surface; the old surface stays
      //    empty. Checked structurally, without a second warm-up: on the host
      //    a second full initialisation in one test process can stall in
      //    warm-up (GPU completion callbacks under the fake clock), which is
      //    a harness limit, not app behaviour.
      final firstRenderer = renderer;
      await tester.pumpWidget(const MaterialApp(home: FlightPathLab3DScreen()));
      await frames(tester, 3);
      final again = tester
          .state<FlightPathLab3DScreenState>(find.byType(FlightPathLab3DScreen));
      final second = again.renderer! as SceneFlightRenderer;
      expect(identical(second, firstRenderer), isFalse);
      expect(identical(second.scene, scene), isFalse);
      expect(identical(second.scene.surface, surface), isFalse);
      expect(second.scene.isDisposed, isFalse);
      expect(surface.debugHeldTextureCount, 0);
      expect(surface.transientBytes, 0);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(second.scene.isDisposed, isTrue,
          reason: 'leaving while 3D is starting still disposes the scene');
      // Let the abandoned start's 20 s timeout fire; the unmounted screen
      // ignores it.
      await tester.pump(const Duration(seconds: 21));
    });

  }, skip: _gpuAvailable() ? false : 'Requires a Flutter GPU context.');
}
