import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_3d_screen.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_layout.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_renderer.dart';

class _FakeRenderer implements FlightSceneRenderer {
  final applied = <FlightSceneLayout>[];
  @override
  bool ready = false;
  @override
  Future<void> initialize(FlightPerfProbe probe) async => ready = true;
  @override
  void apply(FlightSceneLayout layout) => applied.add(layout);
  @override
  Widget viewport({required double aspect}) =>
      const SizedBox.expand(key: ValueKey('fake-scene'));
  @override
  void dispose() => ready = false;
}

/// MI-PRODUCT-01 Phase 4: the two developer-only challenges inside the 3D
/// lab, on the 3D view and on the 2D fallback, at phone and tablet sizes and
/// 1x/2x text, with the keyboard open.
void main() {
  late _FakeRenderer fake;

  Future<FlightPathLab3DScreenState> pump(
    WidgetTester tester, {
    Size size = const Size(412, 915),
    double textScale = 1,
    bool enable3D = true,
    double keyboard = 0,
  }) async {
    fake = _FakeRenderer();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
          viewInsets: EdgeInsets.only(bottom: keyboard),
        ),
        child: child!,
      ),
      home: FlightPathLab3DScreen(
        rendererFactory: () => fake,
        enable3D: enable3D,
      ),
    ));
    await tester.pump();
    await tester.pump();
    return tester.state<FlightPathLab3DScreenState>(
        find.byType(FlightPathLab3DScreen));
  }

  Future<void> tap(WidgetTester tester, String key) async {
    final f = find.byKey(ValueKey(key));
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await tester.pump();
  }

  Future<void> enter(WidgetTester tester, String value) async {
    final f = find.byKey(const ValueKey('flight3d-challenge-input'));
    await tester.ensureVisible(f);
    await tester.enterText(f, value);
    await tester.pump();
  }

  String feedback(WidgetTester tester) => tester
      .widgetList<Text>(find.descendant(
          of: find.byKey(const ValueKey('flight3d-challenge-feedback')),
          matching: find.byType(Text)))
      .map((t) => t.data)
      .join(' ');

  for (final enable3D in [true, false]) {
    final mode = enable3D ? '3D view' : '2D fallback';

    testWidgets('A: starts north; 180 is wrong; retry; 090 turns east ($mode)',
        (tester) async {
      final s = await pump(tester, enable3D: enable3D);
      await tap(tester, 'flight3d-challenge-a');
      expect(s.model.heading, 0);
      expect(s.layout.aircraftYawRadians, 0);
      expect(find.text('Heading (000°)'), findsOneWidget);

      await enter(tester, '180');
      await tap(tester, 'flight3d-challenge-check');
      expect(feedback(tester), contains('Not quite'));
      expect(s.model.heading, 0, reason: 'a wrong answer does not move it');

      await tap(tester, 'flight3d-challenge-retry');
      expect(find.byKey(const ValueKey('flight3d-challenge-feedback')),
          findsNothing);

      await tap(tester, 'flight3d-bearing-option-90');
      expect(feedback(tester), contains('Correct'));
      expect(s.model.heading, 90);
      expect(find.text('Heading (090°)'), findsOneWidget);
      expect(s.layout.aircraftYawRadians, closeTo(-math.pi / 2, 1e-12));
      expect(s.model.prediction.displacement.northKm, 0);
      if (enable3D) {
        expect(fake.applied.last.aircraftYawRadians,
            closeTo(-math.pi / 2, 1e-12));
      } else {
        expect(find.byKey(const ValueKey('flight3d-plan-2d')), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('B: 7 is wrong with a hint; 5 is right with the 3-4-5 '
        'explanation; continue closes ($mode)', (tester) async {
      await pump(tester, enable3D: enable3D);
      await tap(tester, 'flight3d-challenge-b');
      expect(find.byKey(const ValueKey('flight3d-route-diagram')),
          findsOneWidget);

      await enter(tester, '7');
      await tap(tester, 'flight3d-challenge-check');
      expect(feedback(tester), contains('along both legs'));

      await enter(tester, '5');
      await tap(tester, 'flight3d-challenge-check');
      final f = feedback(tester);
      expect(f, contains('Correct: 5 km'));
      expect(f, contains('3-4-5'));

      await tap(tester, 'flight3d-challenge-continue');
      expect(find.byKey(const ValueKey('flight3d-challenge-prompt')),
          findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (name, size) in const [
    ('Pixel 6a portrait', Size(412, 915)),
    ('Pixel 6a landscape', Size(915, 412)),
    ('Lenovo landscape', Size(1333, 800)),
    ('Lenovo portrait', Size(800, 1333)),
  ]) {
    for (final scale in const [1.0, 2.0]) {
      testWidgets('both challenges lay out without overflow: $name ${scale}x '
          'with the keyboard open', (tester) async {
        await pump(tester,
            size: size,
            textScale: scale,
            keyboard: size.height > size.width ? 300 : 200);
        for (final c in ['flight3d-challenge-a', 'flight3d-challenge-b']) {
          await tap(tester, c);
          await enter(tester, '5');
          await tap(tester, 'flight3d-challenge-check');
          expect(tester.takeException(), isNull, reason: '$c at $name $scale');
          final check = tester
              .getRect(find.byKey(const ValueKey('flight3d-challenge-check')));
          expect(check.right, lessThanOrEqualTo(size.width + .5));
          expect(check.left, greaterThanOrEqualTo(-.5));
        }
      });
    }
  }
}
