// MI-INT-02: integration checks for the Flight Path Lab 3D prototype on top
// of the MI-INT-01F baseline. These cover what the spike's own tests do not:
// dark theme, phone landscape at 200% text, exit through the app bar, and
// that a default build still exposes only the existing 2D lab.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/core/config/build_flags.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_3d_screen.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_model.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_math.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_layout.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_renderer.dart';

/// Stands in for the flutter_scene renderer (flutter_tester has no GPU).
class _FakeRenderer implements FlightSceneRenderer {
  bool disposed = false;
  @override
  bool ready = false;

  @override
  Future<void> initialize(FlightPerfProbe probe) async {
    await probe.phase('fake', () async {});
    ready = true;
  }

  @override
  void apply(FlightSceneLayout layout) {}

  @override
  Widget viewport({required double aspect}) =>
      const SizedBox.expand(key: ValueKey('fake-scene'));

  @override
  void dispose() {
    disposed = true;
    ready = false;
  }
}

void main() {
  late _FakeRenderer fake;

  Future<void> pump(
    WidgetTester tester, {
    required Size size,
    double textScale = 1,
    bool dark = false,
    bool reducedMotion = false,
  }) async {
    fake = _FakeRenderer();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      // Above the Navigator, so pushed routes see the same text scale and
      // motion setting as the device would give them.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reducedMotion,
        ),
        child: child!,
      ),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              key: const ValueKey('open-3d'),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) =>
                    FlightPathLab3DScreen(rendererFactory: () => fake),
              )),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.byKey(const ValueKey('open-3d')));
    await tester.pumpAndSettle();
    // The lab itself must see the requested text scale and motion setting.
    final lab = tester.element(find.byType(FlightPathLab3DScreen));
    expect(MediaQuery.textScalerOf(lab).scale(10), 10 * textScale);
    expect(MediaQuery.disableAnimationsOf(lab), reducedMotion);
  }

  Future<void> tapVisible(WidgetTester tester, String key) async {
    final f = find.byKey(ValueKey(key));
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  for (final (name, size, scale, dark) in [
    ('dark, phone portrait', const Size(412, 915), 1.0, true),
    ('dark, phone portrait at 2x text', const Size(412, 915), 2.0, true),
    ('light, phone landscape at 2x text', const Size(915, 412), 2.0, false),
    ('dark, phone landscape at 2x text', const Size(915, 412), 2.0, true),
  ]) {
    testWidgets('$name: Test Flight, miss feedback and Restart are reachable',
        (tester) async {
      await pump(tester, size: size, textScale: scale, dark: dark);
      expect(tester.takeException(), isNull);
      expect(Theme.of(tester.element(find.byType(FlightPathLab3DScreen)))
          .brightness, dark ? Brightness.dark : Brightness.light);

      await tapVisible(tester, 'flight3d-test-flight');
      expect(tester.takeException(), isNull);
      // Default settings hit the first target (090, 200 km) exactly.
      final state = tester.state<FlightPathLab3DScreenState>(
          find.byType(FlightPathLab3DScreen));
      expect(state.model.result, isNotNull);
      expect(state.model.result!.missKm, 0);
      expect(state.model.result!.band, FlightResultBand.onTarget);

      await tapVisible(tester, 'flight3d-restart');
      expect(state.model.result, isNull);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('reduced motion at 2x landscape lands without animating',
      (tester) async {
    await pump(tester,
        size: const Size(915, 412), textScale: 2, reducedMotion: true);
    final f = find.byKey(const ValueKey('flight3d-test-flight'));
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    // One frame only: with reduced motion the result is shown at once.
    await tester.pump();
    final state = tester.state<FlightPathLab3DScreenState>(
        find.byType(FlightPathLab3DScreen));
    expect(state.model.result, isNotNull);
    expect(find.text('On target.'), findsOneWidget);
    expect(find.text('Run a Test Flight'), findsNothing);
  });

  testWidgets('exit: the app bar Back leaves the lab and disposes the renderer',
      (tester) async {
    await pump(tester, size: const Size(412, 915));
    expect(find.byType(FlightPathLab3DScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(FlightPathLab3DScreen), findsNothing);
    expect(fake.disposed, isTrue);
  });

  test('a fixed setting always gives the same trajectory and destination', () {
    final a = FlightPathLabModel()
      ..scenarioIndex = 1
      ..setHeading(45)
      ..setSpeed(150);
    final b = FlightPathLabModel()
      ..scenarioIndex = 1
      ..setHeading(45)
      ..setSpeed(150);
    final ra = a.testFlight(), rb = b.testFlight();
    expect(ra.prediction.destination.eastKm, rb.prediction.destination.eastKm);
    expect(ra.prediction.destination.northKm, rb.prediction.destination.northKm);
    expect(ra.missKm, rb.missKm);
    // 045 at 150 km/h for 2 h reaches the (045, 300 km) target.
    expect(ra.missKm, lessThan(1e-9));
    expect(FlightPathMath.threeFigureBearing(ra.prediction.bearingDegrees),
        '045');
  });

  // Skipped in a --dart-define=FLIGHT_PATH_3D_PROTOTYPE=true run, where the
  // flagged behaviour is covered by flight_path_3d_dev_entry_test.dart.
  group('default build (no --dart-define)', skip: BuildFlags.flightPath3dPrototype,
      () {
    test('the 3D prototype flag is off', () {
      expect(BuildFlags.flightPath3dPrototype, isFalse);
    });

    test('the 3D route is not registered; the 2D lab route is', () {
      final cfg = appRouter.configuration;
      final lab2d = cfg.findMatch(
          Uri.parse('/math-studio/interactive-labs/flight-path-lab'));
      expect(lab2d.isError, isFalse);
      expect(lab2d.uri.path, '/math-studio/interactive-labs/flight-path-lab');
      expect(
          cfg
              .findMatch(
                  Uri.parse('/math-studio/interactive-labs/flight-path-lab-3d'))
              .isError,
          isTrue);
    });
  });
}
