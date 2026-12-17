import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_3d_screen.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_layout.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_renderer.dart';

class _FakeRenderer implements FlightSceneRenderer {
  @override
  bool ready = false;
  @override
  Future<void> initialize(FlightPerfProbe probe) async => ready = true;
  @override
  void apply(FlightSceneLayout layout) {}
  @override
  Widget viewport({required double aspect}) =>
      const SizedBox.expand(key: ValueKey('fake-scene'));
  @override
  void dispose() => ready = false;
}

const _check = ValueKey('flight3d-challenge-check');
const _input = ValueKey('flight3d-challenge-input');
const _feedback = ValueKey('flight3d-challenge-feedback');

/// MI-PRODUCT-03 regressions for the MI-PRODUCT-02 Pixel findings:
/// O-2 (feedback below the fold), O-3 (Check behind the keyboard) and
/// O-4 (chips crowding the field label at 200%). Visibility is judged
/// against the real scroll viewport, not the screen, and the keyboard is
/// simulated through the view's insets so the Scaffold resizes exactly as it
/// does on a device.
void main() {
  Future<void> pump(WidgetTester tester, Size size, double textScale) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: child!,
      ),
      home: FlightPathLab3DScreen(
          rendererFactory: _FakeRenderer.new, enable3D: true),
    ));
    await tester.pump();
    await tester.pump();
  }

  Future<void> openKeyboard(WidgetTester tester, double height) async {
    tester.view.viewInsets = FakeViewPadding(bottom: height);
    await tester.pump();
    await tester.pump();
  }

  /// The scroll viewport that holds the challenge panel.
  Rect viewport(WidgetTester tester) => tester.getRect(find
      .ancestor(of: find.byKey(_check), matching: find.byType(Scrollable))
      .first);

  ScrollPosition position(WidgetTester tester) => tester
      .state<ScrollableState>(find
          .ancestor(of: find.byKey(_check), matching: find.byType(Scrollable))
          .first)
      .position;

  /// Scrolls minimally so [key] just reaches the bottom edge, which is how a
  /// learner meets it on the Pixel (MI-PRODUCT-02 P3, P5).
  Future<void> bringToBottomEdge(WidgetTester tester, Key key) async {
    Scrollable.ensureVisible(tester.element(find.byKey(key)),
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
    await tester.pumpAndSettle();
  }

  Future<void> start(WidgetTester tester, String challenge) async {
    final f = find.byKey(ValueKey(challenge));
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  bool fullyInside(Rect r, Rect v) =>
      r.top >= v.top - .5 && r.bottom <= v.bottom + .5;

  /// O-2 contract: the feedback is fully visible, or (when taller than the
  /// viewport) its first line is at the top of the viewport.
  void expectFeedbackVisible(WidgetTester tester, String why) {
    final v = viewport(tester);
    final f = tester.getRect(find.byKey(_feedback));
    expect(f.top, greaterThanOrEqualTo(v.top - .5), reason: why);
    expect(f.top, lessThan(v.bottom - 20), reason: '$why: first line shown');
    if (f.height <= v.height) {
      expect(f.bottom, lessThanOrEqualTo(v.bottom + .5), reason: why);
    }
  }

  const layouts = [
    ('Pixel 6a portrait', Size(412, 915)),
    ('Pixel 6a landscape', Size(915, 412)),
    ('Lenovo landscape', Size(1333, 800)),
  ];

  group('O-2 feedback is revealed after Check', () {
    for (final (name, size) in layouts) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets('$name ${scale}x: A wrong (chip), A correct (typed), '
            'B wrong, B correct', (tester) async {
          await pump(tester, size, scale);

          // A, wrong, via a chip: plane stays north, feedback in view.
          await start(tester, 'flight3d-challenge-a');
          await bringToBottomEdge(tester, _check);
          await tester.tap(find.byKey(const ValueKey('flight3d-bearing-option-180')));
          await tester.pumpAndSettle();
          expectFeedbackVisible(tester, 'A wrong');
          expect(find.textContaining('Not quite'), findsOneWidget);

          // Retry, then a typed correct answer.
          await tester.ensureVisible(
              find.byKey(const ValueKey('flight3d-challenge-retry')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('flight3d-challenge-retry')));
          await tester.pumpAndSettle();
          await bringToBottomEdge(tester, _check);
          await tester.enterText(find.byKey(_input), '90');
          await tester.pumpAndSettle();
          await bringToBottomEdge(tester, _check);
          await tester.tap(find.byKey(_check));
          await tester.pumpAndSettle();
          expectFeedbackVisible(tester, 'A correct');
          expect(find.textContaining('Correct'), findsWidgets);

          // B, wrong: the typed answer is preserved for the learner to edit.
          await start(tester, 'flight3d-challenge-b');
          await bringToBottomEdge(tester, _check);
          await tester.enterText(find.byKey(_input), '7');
          await tester.pumpAndSettle();
          await bringToBottomEdge(tester, _check);
          await tester.tap(find.byKey(_check));
          await tester.pumpAndSettle();
          expectFeedbackVisible(tester, 'B wrong');
          expect(find.textContaining('along both legs'), findsOneWidget);
          expect(tester.widget<TextField>(find.byKey(_input)).controller!.text,
              '7');

          // B, correct: the 3-4-5 explanation starts in view.
          await tester.enterText(find.byKey(_input), '5');
          await tester.pumpAndSettle();
          await bringToBottomEdge(tester, _check);
          await tester.tap(find.byKey(_check));
          await tester.pumpAndSettle();
          expectFeedbackVisible(tester, 'B correct');
          expect(find.textContaining('Correct: 5 km'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('a second answer with the feedback already in view does '
        'not move the page', (tester) async {
      await pump(tester, const Size(1333, 800), 1);
      await start(tester, 'flight3d-challenge-a');
      await bringToBottomEdge(tester, _check);
      await tester.enterText(find.byKey(_input), '180');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expectFeedbackVisible(tester, 'first answer');
      final before = position(tester).pixels;

      await tester.enterText(find.byKey(_input), '180.0');
      await tester.pumpAndSettle();
      expect(position(tester).pixels, before, reason: 'typing does not scroll');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.textContaining('Not quite'), findsOneWidget);
      expect(position(tester).pixels, before,
          reason: 'already-visible feedback does not move the page');
      expectFeedbackVisible(tester, 'second answer');
    });
  });

  group('O-3 Check stays reachable with the keyboard open', () {
    for (final (name, size, keyboard) in const [
      ('Pixel 6a portrait', Size(412, 915), 350.0),
      ('Lenovo landscape', Size(1333, 800), 330.0),
      ('Lenovo portrait', Size(800, 1333), 380.0),
    ]) {
      for (final scale in const [1.0, 2.0]) {
        for (final challenge in const [
          'flight3d-challenge-a',
          'flight3d-challenge-b'
        ]) {
          testWidgets('$name ${scale}x $challenge: focus, then the keyboard '
              'opens', (tester) async {
            await pump(tester, size, scale);
            await start(tester, challenge);
            await bringToBottomEdge(tester, _input);
            await tester.tap(find.byKey(_input));
            await tester.pump();
            await openKeyboard(tester, keyboard);
            final v = viewport(tester);
            expect(v.bottom, lessThanOrEqualTo(size.height - keyboard + .5),
                reason: 'the viewport ends above the keyboard');
            expect(fullyInside(tester.getRect(find.byKey(_check)), v), isTrue,
                reason: 'Check is above the keyboard');
            expect(fullyInside(tester.getRect(find.byKey(_input)), v), isTrue,
                reason: 'the field stays in view');

            // Typing does not move the page.
            final before = position(tester).pixels;
            await tester.enterText(find.byKey(_input), '5');
            await tester.pump();
            expect(position(tester).pixels, before);
            expect(
                tester
                    .widget<EditableText>(find.descendant(
                        of: find.byKey(_input),
                        matching: find.byType(EditableText)))
                    .focusNode
                    .hasFocus,
                isTrue,
                reason: 'focus is kept');
            expect(tester.takeException(), isNull);
          });
        }
      }

      testWidgets('$name: keyboard already open, then the field is focused',
          (tester) async {
        await pump(tester, size, 1);
        await openKeyboard(tester, keyboard);
        await start(tester, 'flight3d-challenge-b');
        await bringToBottomEdge(tester, _input);
        await tester.tap(find.byKey(_input));
        await tester.pump();
        await tester.pump();
        expect(
            fullyInside(
                tester.getRect(find.byKey(_check)), viewport(tester)),
            isTrue);
      });
    }

    for (final scale in const [1.0, 2.0]) {
      testWidgets('Pixel 6a landscape ${scale}x (about 66 dp above the '
          'keyboard): the field stays visible and Done runs Check',
          (tester) async {
        await pump(tester, const Size(915, 412), scale);
        await start(tester, 'flight3d-challenge-b');
        await bringToBottomEdge(tester, _input);
        await tester.tap(find.byKey(_input));
        await tester.pump();
        await openKeyboard(tester, 261);
        final v = viewport(tester);
        final field = tester.getRect(find.byKey(_input));
        final check = tester.getRect(find.byKey(_check));
        expect(field.top, greaterThanOrEqualTo(v.top - .5),
            reason: 'the field is never pushed above the viewport');
        expect(field.top, lessThan(v.bottom));
        if (!fullyInside(check, v)) {
          // Where field and Check cannot both fit, the keyboard's Done key
          // is the Check action and is always on screen.
          expect(
              tester.widget<TextField>(find.byKey(_input)).textInputAction,
              TextInputAction.done);
        }
        await tester.enterText(find.byKey(_input), '5');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(find.textContaining('Correct: 5 km'), findsOneWidget);
        expect(tester.getRect(find.byKey(_feedback)).top,
            lessThan(viewport(tester).bottom),
            reason: 'O-2 also holds in the narrow landscape viewport');
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('O-4 spacing between the bearing chips and the field label', () {
    for (final (name, size) in const [
      ('Pixel 6a portrait', Size(412, 915)),
      ('Pixel 6a landscape', Size(915, 412)),
    ]) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets('$name ${scale}x', (tester) async {
          await pump(tester, size, scale);
          await start(tester, 'flight3d-challenge-a');
          await tester.ensureVisible(find.byKey(_input));
          await tester.pumpAndSettle();
          // Floating label: the field has text.
          await tester.enterText(find.byKey(_input), '9');
          await tester.pumpAndSettle();

          final chips = [
            for (final b in const [0, 90, 180, 270])
              tester.getRect(find.byKey(ValueKey('flight3d-bearing-option-$b')))
          ];
          final chipsBottom =
              chips.map((r) => r.bottom).reduce((a, b) => a > b ? a : b);
          final label = tester.getRect(find.descendant(
              of: find.byKey(_input), matching: find.text('Bearing (degrees)')));
          final gap = label.top - chipsBottom;
          // 1x is the original design (about 3 px); at 2x the label used to
          // overlap the chips by about 3 px (MI-PRODUCT-02 O-4).
          expect(gap, greaterThanOrEqualTo(scale == 1 ? 2.5 : 8),
              reason: 'label clear of the chips (gap $gap)');

          // 1x keeps the original 8 px design gap.
          final spacer = tester.getSize(
              find.byKey(const ValueKey('flight3d-challenge-field-gap')));
          expect(spacer.height, scale == 1 ? 8 : 20);

          // Tap targets stay at least 48 dp tall.
          for (final r in chips) {
            expect(r.height, greaterThanOrEqualTo(48));
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
