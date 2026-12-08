import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_3d_screen.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_model.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_layout.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_renderer.dart';

/// Stands in for the flutter_scene renderer (flutter_tester has no GPU).
class FakeRenderer implements FlightSceneRenderer {
  FakeRenderer({this.fail = false});
  final bool fail;
  final applied = <FlightSceneLayout>[];
  bool disposed = false;
  @override
  bool ready = false;

  @override
  Future<void> initialize(FlightPerfProbe probe) async {
    await probe.phase('fake', () async {});
    if (fail) throw StateError('injected renderer failure');
    ready = true;
  }

  @override
  void apply(FlightSceneLayout layout) => applied.add(layout);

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
  late FakeRenderer fake;

  Future<FlightPathLab3DScreenState> pump(
    WidgetTester tester, {
    Size size = const Size(412, 915),
    bool reducedMotion = false,
    double textScale = 1,
    FakeRenderer? renderer,
    bool enable3D = true,
  }) async {
    fake = renderer ?? FakeRenderer();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          disableAnimations: reducedMotion,
          textScaler: TextScaler.linear(textScale),
        ),
        child: FlightPathLab3DScreen(
          rendererFactory: () => fake,
          enable3D: enable3D,
        ),
      ),
    ));
    await tester.pump();
    await tester.pump();
    return tester.state<FlightPathLab3DScreenState>(
        find.byType(FlightPathLab3DScreen));
  }

  void slide(WidgetTester tester, String key, double v) =>
      tester.widget<Slider>(find.byKey(ValueKey(key))).onChanged!(v);

  testWidgets('renders the 3D view with the initial prediction', (tester) async {
    await pump(tester);
    expect(find.byKey(const ValueKey('fake-scene')), findsOneWidget);
    expect(find.text('Heading (090°)'), findsOneWidget);
    expect(find.text('Speed (100 km/h)'), findsOneWidget);
    expect(find.textContaining('200 km = 100 km/h × 2 h'), findsOneWidget);
    expect(find.text('Run a Test Flight'), findsOneWidget);
    expect(fake.applied.last.dashes.length, 10);
  });

  testWidgets('sliders update readouts and the dashed path at once', (tester) async {
    await pump(tester);
    slide(tester, 'flight3d-heading', 180);
    slide(tester, 'flight3d-speed', 150);
    await tester.pump();
    expect(find.text('Heading (180°)'), findsOneWidget);
    expect(find.text('Speed (150 km/h)'), findsOneWidget);
    expect(find.text('300 km'), findsOneWidget); // predicted distance
    expect(find.text('-300 km'), findsOneWidget); // north displacement
    final l = fake.applied.last;
    expect(l.dashes.length, 15);
    expect(l.predictedEnd.z, closeTo(6, 1e-9));
  });

  testWidgets('slider limits: the heading slider cannot show 360', (tester) async {
    await pump(tester);
    final h = tester.widget<Slider>(find.byKey(const ValueKey('flight3d-heading')));
    expect((h.min, h.max, h.divisions), (0, 355, 71));
    final s = tester.widget<Slider>(find.byKey(const ValueKey('flight3d-speed')));
    expect((s.min, s.max, s.divisions), (50, 300, 50));
  });

  testWidgets('Test Flight animates, lands, and reports the miss', (tester) async {
    await pump(tester);
    slide(tester, 'flight3d-speed', 110);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('flight3d-test-flight')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.text('Run a Test Flight'), findsOneWidget, reason: 'still flying');
    expect(tester.widget<Slider>(find.byKey(const ValueKey('flight3d-heading'))).onChanged,
        isNull, reason: 'sliders lock during the flight');
    final mid = fake.applied.last;
    expect(mid.aircraft.x, greaterThan(0));
    expect(mid.aircraft.x, lessThan(mid.predictedEnd.x));
    await tester.pumpAndSettle();
    expect(find.text('20 km'), findsOneWidget); // miss: 220 km vs 200 km
    expect(find.text('Close. Check the bearing and the speed.'), findsOneWidget);
    expect(fake.applied.last.showLanding, isTrue);
  });

  testWidgets('reduced motion lands at once', (tester) async {
    await pump(tester, reducedMotion: true);
    await tester.tap(find.byKey(const ValueKey('flight3d-test-flight')));
    await tester.pump();
    expect(find.text('0 km'), findsWidgets);
    expect(find.text('On target.'), findsOneWidget);
    expect(fake.applied.last.showLanding, isTrue);
  });

  testWidgets('Restart clears the result and resets the sliders', (tester) async {
    await pump(tester, reducedMotion: true);
    slide(tester, 'flight3d-heading', 270);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('flight3d-test-flight')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('flight3d-restart')));
    await tester.tap(find.byKey(const ValueKey('flight3d-restart')));
    await tester.pump();
    expect(find.text('Heading (090°)'), findsOneWidget);
    expect(find.text('Run a Test Flight'), findsOneWidget);
    expect(fake.applied.last.showLanding, isFalse);
  });

  testWidgets('learning level changes only the explanation', (tester) async {
    await pump(tester);
    expect(find.textContaining('Bearing 090° is measured clockwise'), findsOneWidget);
    await tester.tap(find.text('Pilot'));
    await tester.pump();
    expect(find.text('East = 200 × sin 090° = 200 km. North = 200 × cos 090° = 0 km.'),
        findsOneWidget);
    await tester.tap(find.text('Explorer'));
    await tester.pump();
    expect(find.text('The plane flies east for 200 km.'), findsOneWidget);
    // Predicted distance and east displacement: the same prediction.
    expect(find.text('200 km'), findsNWidgets(2));
  });

  testWidgets('renderer failure falls back to the 2D plan', (tester) async {
    await pump(tester, renderer: FakeRenderer(fail: true));
    expect(find.byKey(const ValueKey('flight3d-plan-2d')), findsOneWidget);
    expect(find.text('3D view could not start. Showing the 2D plan.'), findsOneWidget);
    expect(fake.disposed, isTrue);
    await tester.tap(find.byKey(const ValueKey('flight3d-test-flight')));
    await tester.pumpAndSettle();
    expect(find.text('On target.'), findsOneWidget, reason: 'lab still works');
  });

  testWidgets('3D off shows the 2D plan without creating a renderer', (tester) async {
    await pump(tester, enable3D: false);
    expect(find.byKey(const ValueKey('flight3d-plan-2d')), findsOneWidget);
    expect(fake.applied, isEmpty);
  });

  testWidgets('accessibility: scene description and slider values', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    expect(
        find.bySemanticsLabel(RegExp(r'^Map\. Target pin on bearing 090 degrees, '
            r'200 kilometres from the start\. Dashed flight path on bearing '
            r'090 degrees, 200 kilometres long\.$')),
        findsOneWidget);
    expect(find.semantics.byValue('Heading 090 degrees'), findsOne);
    expect(find.semantics.byValue('Speed 100 kilometres per hour'), findsOne);
    slide(tester, 'flight3d-heading', 5);
    await tester.pump();
    expect(find.semantics.byValue('Heading 005 degrees'), findsOne);
    handle.dispose();
  });

  for (final (name, size, scale) in [
    ('phone', const Size(360, 780), 1.0),
    ('phone at 2x text', const Size(412, 915), 2.0),
    ('tablet landscape', const Size(1280, 800), 1.0),
    ('tablet landscape at 1.5x text', const Size(1280, 800), 1.5),
  ]) {
    testWidgets('layout has no overflow: $name', (tester) async {
      await pump(tester, size: size, textScale: scale);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byKey(const ValueKey('flight3d-test-flight')));
      await tester.tap(find.byKey(const ValueKey('flight3d-test-flight')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('closing the screen disposes the renderer', (tester) async {
    await pump(tester);
    await tester.pumpWidget(const SizedBox());
    expect(fake.disposed, isTrue);
  });

  test('model defaults match the screen', () {
    final m = FlightPathLabModel();
    expect((m.heading, m.speed, m.level), (90, 100, FlightLearningLevel.navigator));
  });
}
