// MI-INT-02E (D-2): every 3D start-up failure ends in the 2D plan.
//
// On the Pixel (MI-INT-02D) the renderer threw from its constructor, before
// the old try block, and the screen stayed on its loading spinner. These
// tests inject each failure stage and check the fallback, the absence of an
// endless spinner, no automatic retry, the learner's explicit retry, state
// preservation, exit, and lifecycle safety.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_3d_screen.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_layout.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_renderer.dart';

enum Failure { none, initialize, sceneLoading, notReady, apply, never }

class ScriptedRenderer implements FlightSceneRenderer {
  ScriptedRenderer(this.failure);
  final Failure failure;
  final applied = <FlightSceneLayout>[];
  final _never = Completer<void>();
  bool disposed = false;
  int applyCalls = 0;

  @override
  bool ready = false;

  @override
  Future<void> initialize(FlightPerfProbe probe) async {
    switch (failure) {
      case Failure.initialize:
        throw StateError('injected initialize failure');
      case Failure.sceneLoading:
        // Same shape as SceneFlightRenderer: a failing phase inside initialize.
        await probe.phase('scene_construction',
            () async => throw Exception('injected scene loading failure'));
      case Failure.never:
        await _never.future;
      case Failure.notReady:
        return;
      case Failure.none:
      case Failure.apply:
        break;
    }
    if (!disposed) ready = true;
  }

  @override
  void apply(FlightSceneLayout layout) {
    applyCalls++;
    // The first apply (end of start-up) succeeds; later ones fail.
    if (failure == Failure.apply && applyCalls > 1) {
      throw StateError('injected apply failure');
    }
    applied.add(layout);
  }

  @override
  Widget viewport({required double aspect}) =>
      const SizedBox.expand(key: ValueKey('fake-scene'));

  @override
  void dispose() {
    disposed = true;
    ready = false;
  }
}

/// Hands out renderers in order; null in the script means "constructor
/// throws", like flutter_scene without the Flutter GPU opt-in.
class RendererScript {
  RendererScript(this.steps);
  final List<Failure?> steps;
  final created = <ScriptedRenderer>[];
  int calls = 0;

  FlightSceneRenderer call() {
    final step = steps[calls < steps.length ? calls : steps.length - 1];
    calls++;
    if (step == null) {
      throw Exception('Flutter GPU must be enabled via the Flutter GPU '
          'manifest setting. (injected)');
    }
    return ScriptedRenderer(step)..let(created.add);
  }
}

extension<T> on T {
  void let(void Function(T) f) => f(this);
}

const _spinner = CircularProgressIndicator;
final _banner = find.byKey(const ValueKey('flight3d-fallback-banner'));
final _plan2d = find.byKey(const ValueKey('flight3d-plan-2d'));
final _retry = find.byKey(const ValueKey('flight3d-retry-3d'));

void main() {
  Future<FlightPathLab3DScreenState> pump(
    WidgetTester tester,
    RendererScript script, {
    Size size = const Size(412, 915),
    double textScale = 1,
    Duration startTimeout = FlightPathLab3DScreen.defaultStartTimeout,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
            size: size,
            disableAnimations: true,
            textScaler: TextScaler.linear(textScale)),
        child: FlightPathLab3DScreen(
          rendererFactory: script.call,
          startTimeout: startTimeout,
        ),
      ),
    ));
    await tester.pump();
    await tester.pump();
    return tester.state<FlightPathLab3DScreenState>(
        find.byType(FlightPathLab3DScreen));
  }

  void expectFallback(WidgetTester tester, FlightPathLab3DScreenState s) {
    expect(tester.takeException(), isNull, reason: 'failure must be handled');
    expect(find.byType(_spinner), findsNothing, reason: 'no endless spinner');
    expect(s.loading, isFalse);
    expect(_plan2d, findsOneWidget);
    expect(find.byKey(const ValueKey('fake-scene')), findsNothing);
    expect(_banner, findsOneWidget);
    expect(find.text(FlightPathLab3DScreenState.failureMessage), findsOneWidget);
    expect(s.startFailed, isTrue);
    expect(s.renderer, isNull);
  }

  testWidgets('constructor throws: 2D fallback, no spinner, no stack trace',
      (tester) async {
    final script = RendererScript([null]);
    final s = await pump(tester, script);
    expectFallback(tester, s);
    expect(s.rendererAttempts, 1);
    expect(s.probe.assetFailures.single, startsWith('renderer_construction:'));
    // Learner-facing text carries no exception text.
    final banner = tester.widgetList<Text>(
        find.descendant(of: _banner, matching: find.byType(Text)));
    for (final t in banner) {
      expect(t.data, isNot(matches(RegExp(r'Exception|Error|#\d|GPU|dart:'))));
    }
  });

  testWidgets('initialize() throws: fallback and the renderer is disposed',
      (tester) async {
    final script = RendererScript([Failure.initialize]);
    final s = await pump(tester, script);
    expectFallback(tester, s);
    expect(script.created.single.disposed, isTrue);
    expect(s.probe.assetFailures.single, startsWith('renderer_initialization:'));
  });

  testWidgets('scene loading fails inside initialize: fallback', (tester) async {
    final script = RendererScript([Failure.sceneLoading]);
    final s = await pump(tester, script);
    expectFallback(tester, s);
    expect(s.probe.phasesMicros, contains('scene_construction'));
    expect(script.created.single.disposed, isTrue);
  });

  testWidgets('initialize() returns without a ready scene: fallback',
      (tester) async {
    final s = await pump(tester, RendererScript([Failure.notReady]));
    expectFallback(tester, s);
  });

  testWidgets('a start that never finishes times out to the fallback',
      (tester) async {
    final script = RendererScript([Failure.never]);
    final s = await pump(tester, script,
        startTimeout: const Duration(seconds: 5));
    expect(find.byType(_spinner), findsOneWidget, reason: 'still starting');
    await tester.pump(const Duration(seconds: 4));
    expect(find.byType(_spinner), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expectFallback(tester, s);
    expect(s.probe.assetFailures.single, startsWith('renderer_start_timeout:'));
    expect(script.created.single.disposed, isTrue);
  });

  testWidgets('the default start timeout bounds the spinner', (tester) async {
    final s = await pump(tester, RendererScript([Failure.never]));
    await tester.pump(FlightPathLab3DScreen.defaultStartTimeout);
    await tester.pump();
    expectFallback(tester, s);
  });

  testWidgets('a scene that fails after starting falls back on the next update',
      (tester) async {
    final script = RendererScript([Failure.apply]);
    final s = await pump(tester, script);
    expect(find.byKey(const ValueKey('fake-scene')), findsOneWidget);
    tester
        .widget<Slider>(find.byKey(const ValueKey('flight3d-heading')))
        .onChanged!(180);
    await tester.pump();
    expectFallback(tester, s);
    expect(s.probe.assetFailures.single, startsWith('renderer_apply:'));
    expect(find.text('Heading (180°)'), findsOneWidget, reason: 'input kept');
  });

  testWidgets('no automatic retry after a known failure', (tester) async {
    final script = RendererScript([null]);
    final s = await pump(tester, script);
    // Time passing, rebuilds and a layout change (rotation) never retry.
    await tester.pump(const Duration(minutes: 1));
    tester.view.physicalSize = const Size(915, 412);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilot')); // an ordinary rebuild
    await tester.pump();
    expect(script.calls, 1);
    expect(s.rendererAttempts, 1);
    expect(_banner, findsOneWidget);
  });

  testWidgets('Try 3D again: explicit retry, state kept, success shows 3D',
      (tester) async {
    final script = RendererScript([null, Failure.none]);
    final s = await pump(tester, script);
    tester
        .widget<Slider>(find.byKey(const ValueKey('flight3d-heading')))
        .onChanged!(45);
    tester
        .widget<Slider>(find.byKey(const ValueKey('flight3d-speed')))
        .onChanged!(150);
    await tester.pump();
    await tester.tap(_retry);
    await tester.pump();
    await tester.pump();
    expect(script.calls, 2);
    expect(s.rendererAttempts, 2);
    expect(find.byKey(const ValueKey('fake-scene')), findsOneWidget);
    expect(_banner, findsNothing);
    expect(find.text('Heading (045°)'), findsOneWidget);
    expect(find.text('Speed (150 km/h)'), findsOneWidget);
    // The new scene received the kept heading and speed.
    final l = script.created.single.applied.last;
    expect(l.predictedEnd.x, closeTo(l.predictedEnd.z.abs(), 1e-9));
  });

  testWidgets('a retry that fails again returns to the fallback once',
      (tester) async {
    final script = RendererScript([null, Failure.initialize]);
    final s = await pump(tester, script);
    await tester.tap(_retry);
    await tester.pump();
    await tester.pump();
    expectFallback(tester, s);
    expect(script.calls, 2);
    await tester.pump(const Duration(minutes: 1));
    expect(script.calls, 2);
  });

  testWidgets('the lab still works on the fallback: maths unchanged',
      (tester) async {
    final s = await pump(tester, RendererScript([null]));
    await tester.ensureVisible(find.byKey(const ValueKey('flight3d-test-flight')));
    await tester.tap(find.byKey(const ValueKey('flight3d-test-flight')));
    await tester.pump();
    expect(find.text('On target.'), findsOneWidget);
    tester
        .widget<Slider>(find.byKey(const ValueKey('flight3d-speed')))
        .onChanged!(115);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('flight3d-test-flight')));
    await tester.pump();
    expect(find.text('30 km'), findsOneWidget);
    expect(find.text('Close. Check the bearing and the speed.'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('flight3d-restart')));
    await tester.tap(find.byKey(const ValueKey('flight3d-restart')));
    await tester.pump();
    expect(find.text('Heading (090°)'), findsOneWidget);
    expect(find.text('Run a Test Flight'), findsOneWidget);
    expect(s.rendererAttempts, 1, reason: 'Restart does not recreate 3D');
  });

  testWidgets('Back/Exit from the fallback pops the lab', (tester) async {
    final script = RendererScript([null]);
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) =>
                    FlightPathLab3DScreen(rendererFactory: script.call))),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(_banner, findsOneWidget);
    await tester.tap(find.byKey(const Key('flightPath3dExit')));
    await tester.pumpAndSettle();
    expect(find.byType(FlightPathLab3DScreen), findsNothing);
    expect(find.text('open'), findsOneWidget);
    // System Back from the fallback as well.
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final popped = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(popped, isTrue);
    expect(find.byType(FlightPathLab3DScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving while 3D is starting disposes it without errors',
      (tester) async {
    final script = RendererScript([Failure.never]);
    final s = await pump(tester, script);
    expect(s.loading, isTrue);
    await tester.pumpWidget(const SizedBox());
    expect(script.created.single.disposed, isTrue);
    // The start timeout no longer matters after the screen is gone.
    await tester.pump(FlightPathLab3DScreen.defaultStartTimeout * 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a late failure from an abandoned start is ignored',
      (tester) async {
    final gate = Completer<void>();
    var calls = 0;
    late _LateFailRenderer first;
    await tester.pumpWidget(MaterialApp(
      home: FlightPathLab3DScreen(
        startTimeout: const Duration(seconds: 1),
        rendererFactory: () {
          calls++;
          return calls == 1
              ? (first = _LateFailRenderer(gate.future))
              : ScriptedRenderer(Failure.none);
        },
      ),
    ));
    await tester.pump(const Duration(seconds: 2)); // timed out: fallback
    await tester.tap(_retry);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('fake-scene')), findsOneWidget);
    gate.complete(); // the abandoned first start now fails
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('fake-scene')), findsOneWidget,
        reason: 'a stale failure must not replace the working scene');
    expect(first.disposed, isTrue);
    expect(tester.takeException(), isNull);
  });

  for (final (name, size, scale) in [
    ('phone at 2x text', const Size(412, 915), 2.0),
    ('phone landscape at 2x text', const Size(915, 412), 2.0),
    ('tablet landscape', const Size(1280, 800), 1.0),
  ]) {
    testWidgets('fallback banner layout has no overflow: $name', (tester) async {
      await pump(tester, RendererScript([null]), size: size, textScale: scale);
      expect(tester.takeException(), isNull);
      expect(_banner, findsOneWidget);
      expect(_retry, findsOneWidget);
    });
  }
}

class _LateFailRenderer extends ScriptedRenderer {
  _LateFailRenderer(this.gate) : super(Failure.none);
  final Future<void> gate;

  @override
  Future<void> initialize(FlightPerfProbe probe) async {
    await gate;
    throw StateError('late failure');
  }
}
