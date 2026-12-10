// MI-INT-02F: the two small repairs for the MI-INT-02E-R2 observations.
// O-1: selected level chip label contrast in the app's real themes.
// O-2: the formula overlay steps aside at large text.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_3d_screen.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_layout.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_renderer.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

class _ReadyRenderer implements FlightSceneRenderer {
  @override
  bool ready = false;
  @override
  Future<void> initialize(FlightPerfProbe probe) async => ready = true;
  @override
  void apply(FlightSceneLayout layout) {}
  @override
  Widget viewport({required double aspect}) => const SizedBox.expand();
  @override
  void dispose() => ready = false;
}

double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + .05) / (lo + .05);
}

void main() {
  Future<void> pump(WidgetTester tester,
      {required ThemeData theme, double textScale = 1}) async {
    const size = Size(412, 915);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: theme,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: FlightPathLab3DScreen(rendererFactory: _ReadyRenderer.new),
        ),
      ),
    ));
    await tester.pump();
    await tester.pump();
  }

  Color labelColour(WidgetTester tester, String label) => tester
      .renderObject<RenderParagraph>(find.text(label))
      .text
      .style!
      .color!;

  for (final (name, theme) in [
    ('dark', AppTheme.dark()),
    ('light', AppTheme.light()),
  ]) {
    testWidgets('O-1 $name: selected chip label is at least 4.5:1 on its fill',
        (tester) async {
      await pump(tester, theme: theme);
      final fill = theme.colorScheme.secondaryContainer;
      final chip = tester.widget<ChoiceChip>(
          find.widgetWithText(ChoiceChip, 'Navigator'));
      expect(chip.selected, isTrue);
      expect(chip.selectedColor, fill);
      final label = labelColour(tester, 'Navigator');
      expect(contrast(label, fill), greaterThanOrEqualTo(4.5),
          reason: 'label $label on $fill');
      expect(chip.checkmarkColor, label);
      // Unselected chips keep the theme's own label style.
      final other = tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Pilot'));
      expect(other.labelStyle, isNull);
    });
  }

  test('O-1 evidence: the theme default pair measured on the Pixel fails', () {
    // White on the dark scheme's secondary tone: what vc5 drew (2.74:1
    // measured from the device screenshot).
    final fill = AppTheme.dark().colorScheme.secondaryContainer;
    expect(contrast(Colors.white, fill), lessThan(3));
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('O-2 the formula card shows at text scale $scale',
        (tester) async {
      await pump(tester, theme: AppTheme.light(), textScale: scale);
      expect(find.byKey(const ValueKey('flight3d-formula-card')),
          findsOneWidget);
    });
  }

  for (final scale in [1.5, 2.0]) {
    testWidgets('O-2 at text scale $scale the card steps aside and the panel '
        'keeps the formula', (tester) async {
      await pump(tester, theme: AppTheme.light(), textScale: scale);
      expect(find.byKey(const ValueKey('flight3d-formula-card')), findsNothing);
      expect(
          find.textContaining('Distance = speed × time = 100 km/h × 2 h = 200 km',
              skipOffstage: false),
          findsOneWidget);
    });
  }
}
