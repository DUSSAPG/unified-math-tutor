import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_3d_screen.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_layout.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_renderer.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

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

/// MI-PRODUCT-04 Phase 2: the O-2/O-3 repairs (MI-PRODUCT-03) also hold with
/// system safe-area insets (gesture bar, landscape display cutout) and in the
/// dark theme, with the keyboard closed and open.
void main() {
  // Pixel 6a: ~24 dp status bar, ~16 dp gesture bar; in landscape the
  // camera cutout sits on one long edge.
  const cases = <(String, Size, FakeViewPadding, double)>[
    ('Pixel 6a portrait', Size(412, 915),
        FakeViewPadding(top: 24, bottom: 16), 350),
    ('Pixel 6a landscape (cutout left)', Size(915, 412),
        FakeViewPadding(left: 32, bottom: 16), 261),
    ('Lenovo portrait', Size(800, 1333),
        FakeViewPadding(top: 24, bottom: 24), 380),
  ];

  Future<void> pump(WidgetTester tester, Size size, FakeViewPadding pad,
      double scale, bool dark) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.view.padding = pad;
    tester.view.viewPadding = pad;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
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

  Rect visibleArea(WidgetTester tester, Size size, FakeViewPadding pad,
      double keyboard) {
    final scroll = tester.getRect(find
        .ancestor(of: find.byKey(_check), matching: find.byType(Scrollable))
        .first);
    final screen = Rect.fromLTRB(pad.left, pad.top, size.width - pad.right,
        size.height - (keyboard > 0 ? keyboard : pad.bottom));
    return scroll.intersect(screen);
  }

  bool inside(Rect r, Rect v) =>
      r.top >= v.top - .5 &&
      r.bottom <= v.bottom + .5 &&
      r.left >= v.left - .5 &&
      r.right <= v.right + .5;

  for (final dark in const [false, true]) {
    for (final (name, size, pad, keyboard) in cases) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets('$name ${scale}x${dark ? ' dark' : ''}: Check and '
            'feedback clear the system insets and the keyboard',
            (tester) async {
          await pump(tester, size, pad, scale, dark);
          final start = find.byKey(const ValueKey('flight3d-challenge-b'));
          await tester.ensureVisible(start);
          await tester.pumpAndSettle();
          await tester.tap(start);
          await tester.pumpAndSettle();

          // Keyboard closed: Check can be brought fully into the safe area.
          await tester.ensureVisible(find.byKey(_check));
          await tester.pumpAndSettle();
          expect(
              inside(tester.getRect(find.byKey(_check)),
                  visibleArea(tester, size, pad, 0)),
              isTrue,
              reason: 'Check clear of status/gesture bar and cutout');

          // Keyboard open after focus.
          await tester.tap(find.byKey(_input));
          await tester.pump();
          tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
          await tester.pump();
          await tester.pump();
          final area = visibleArea(tester, size, pad, keyboard);
          final field = tester.getRect(find.byKey(_input));
          expect(field.top, greaterThanOrEqualTo(area.top - .5),
              reason: 'field not pushed under the top inset');
          final checkVisible =
              inside(tester.getRect(find.byKey(_check)), area);
          if (!checkVisible) {
            // Narrow landscape: Done is the Check action and is on screen.
            expect(tester.widget<TextField>(find.byKey(_input)).textInputAction,
                TextInputAction.done);
          }

          // Wrong answer: feedback shown, answer kept for retry.
          await tester.enterText(find.byKey(_input), '7');
          if (checkVisible) {
            await tester.tap(find.byKey(_check));
          } else {
            await tester.testTextInput.receiveAction(TextInputAction.done);
          }
          await tester.pumpAndSettle();
          final fb = tester.getRect(find.byKey(_feedback));
          final after = visibleArea(tester, size, pad, keyboard);
          expect(fb.top, greaterThanOrEqualTo(after.top - .5));
          expect(fb.top, lessThan(after.bottom - 20),
              reason: 'feedback starts inside the visible area');
          expect(tester.widget<TextField>(find.byKey(_input)).controller!.text,
              '7');
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
