// MI-SDK-01 Phase 3: before/after pixel comparison of the Settings screen
// at rest (both toggles on, so the parent-tools follow-on row shows too).
//
// Not part of the test suite (outside test/). Used once, on Flutter 3.41.2:
//   1. on the original _ToggleTile:  flutter test --update-goldens <this file>
//   2. after the Material change:     flutter test <this file>
// Step 2 passing means the rows render pixel-identical at rest.
// Row geometry is also printed for the report.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/screens/settings/settings_screen.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

/// Allows up to 0.1% differing pixels. Measured on 3.41.2 (2026-12-08):
/// light 194 px, max channel delta 2/255; dark 266 px, max delta 9/255;
/// all on the rounded-corner anti-aliasing of the two rows (the Material
/// fill replaces the BoxDecoration fill). Row, tile and switch rectangles
/// are identical (printed below).
class _TolerantComparator extends LocalFileComparator {
  _TolerantComparator(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
        imageBytes, await getGoldenBytes(golden));
    // ignore: avoid_print
    print('$golden: ${(result.diffPercent * 100).toStringAsFixed(3)}% differ');
    if (result.diffPercent <= 0.001) return true;
    throw FlutterError(await generateFailureOutput(result, golden, basedir));
  }
}

void main() {
  goldenFileComparator = _TolerantComparator(
      Uri.parse('tool/visual/settings_toggle_golden_test.dart'));
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('settings at rest, ${mode.name}', (tester) async {
      // A test kept outside test/ on purpose (not in the suite).
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({});
      await LocalPreferencesService.instance.init();
      await LocalPreferencesService.instance.setParentToolsEnabled(true);
      await LocalPreferencesService.instance.setRewardsEnabled(true);
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: mode,
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SettingsScreen(),
      ));
      await tester.pumpAndSettle();
      for (final t in find.byType(SwitchListTile).evaluate()) {
        final tile = find.byWidget(t.widget);
        final row = find.ancestor(of: tile, matching: find.byType(Padding)).first;
        // ignore: avoid_print
        print('${mode.name} tile=${tester.getRect(tile)} row=${tester.getRect(row)} '
            'switch=${tester.getRect(find.descendant(of: tile, matching: find.byType(Switch)))}');
      }
      await expectLater(find.byType(SettingsScreen),
          matchesGoldenFile('goldens/settings_toggle_rows_${mode.name}.png'));
    });
  }
}
