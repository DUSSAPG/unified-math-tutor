import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/screens/settings/settings_screen.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

/// MI-SDK-01 Phase 3: Settings toggle rows paint on their own Material.
///
/// Flutter 3.47 asserts when a ListTile sits inside a coloured DecoratedBox,
/// because the tile's ink (ripple, focus and hover highlights) is painted on
/// the nearest Material ancestor, underneath the box's colour, and so is
/// invisible. The rows now use a Material with the same colour, radius and
/// border. These tests check that the look, touch targets, focus, tap and
/// semantics are preserved and that the ink now lands on the row itself.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalPreferencesService.instance.init();
  });

  Future<void> pumpSettings(WidgetTester tester, ThemeMode mode,
      {bool inkSplash = false}) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    ThemeData t(ThemeData d) =>
        inkSplash ? d.copyWith(splashFactory: InkSplash.splashFactory) : d;
    await tester.pumpWidget(MaterialApp(
      theme: t(AppTheme.light()),
      darkTheme: t(AppTheme.dark()),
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
  }

  Finder rowMaterial(Finder tile) => find
      .ancestor(of: tile, matching: find.byType(Material))
      .first;

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    group('${mode.name} theme', () {
      testWidgets('rows keep their colour, 14 px radius and divider border',
          (tester) async {
        await pumpSettings(tester, mode);
        final colors =
            tester.element(find.byType(SettingsScreen)).appColors;
        final tiles = find.byType(SwitchListTile);
        expect(tiles, findsNWidgets(2));
        for (final t in tiles.evaluate()) {
          final tile = find.byWidget(t.widget);
          // The nearest Material is the row, carrying the row colour.
          final m = tester.widget<Material>(rowMaterial(tile));
          expect(m.color, colors.cardSurface);
          expect(m.borderRadius, BorderRadius.circular(14));
          // Between it and the tile, nothing paints a background colour
          // (the 3.47 ListTile assertion), and the border is unchanged.
          final boxes = find.descendant(
              of: rowMaterial(tile),
              matching: find.ancestor(of: tile, matching: find.byType(DecoratedBox)));
          final decorations = [
            for (final e in boxes.evaluate())
              (e.widget as DecoratedBox).decoration as BoxDecoration
          ];
          expect(decorations, hasLength(1));
          expect(decorations.single.color, isNull);
          expect(decorations.single.borderRadius, BorderRadius.circular(14));
          expect(decorations.single.border, Border.all(color: colors.divider));
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('touch targets meet the 48 dp guideline and are labelled',
          (tester) async {
        final handle = tester.ensureSemantics();
        await pumpSettings(tester, mode);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        for (final t in find.byType(SwitchListTile).evaluate()) {
          expect(tester.getSize(find.byWidget(t.widget)).height,
              greaterThanOrEqualTo(48));
        }
        handle.dispose();
      });
    });
  }

  testWidgets('tapping a row toggles and persists the preference',
      (tester) async {
    await pumpSettings(tester, ThemeMode.light);
    final l10n = AppLocalizations.of(tester.element(find.byType(SettingsScreen)));
    final prefs = LocalPreferencesService.instance;
    expect(prefs.rewardsEnabled.value, isFalse);
    await tester.tap(find.text(l10n.rewardsAnimations));
    await tester.pumpAndSettle();
    expect(prefs.rewardsEnabled.value, isTrue);
    expect((await SharedPreferences.getInstance()).getKeys(), isNotEmpty);
    await tester.tap(find.text(l10n.rewardsAnimations));
    await tester.pumpAndSettle();
    expect(prefs.rewardsEnabled.value, isFalse);
    // Parent tools reveals its follow-on row, as before.
    expect(find.text(l10n.unlockParentTools), findsNothing);
    await tester.tap(find.text(l10n.enableParentTools));
    await tester.pumpAndSettle();
    expect(prefs.parentToolsEnabled.value, isTrue);
    expect(find.text(l10n.unlockParentTools), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a press paints its ripple on the row Material', (tester) async {
    await pumpSettings(tester, ThemeMode.light, inkSplash: true);
    final l10n = AppLocalizations.of(tester.element(find.byType(SettingsScreen)));
    final tile = find.ancestor(
        of: find.text(l10n.rewardsAnimations),
        matching: find.byType(SwitchListTile));
    final colors = tester.element(find.byType(SettingsScreen)).appColors;
    // The ink controller the row's InkWell paints into...
    final controller = Material.of(tester.element(find.text(l10n.rewardsAnimations)));
    // ...belongs to the row Material (coloured cardSurface), not to the
    // Scaffold underneath the row, so the ripple is drawn on top.
    expect(controller.color, colors.cardSurface);
    final gesture = await tester.startGesture(tester.getCenter(tile));
    await tester.pump(const Duration(milliseconds: 200));
    // InkSplash (forced for determinism) paints a circle on that Material.
    expect(controller as RenderBox, paints..circle());
    await gesture.up();
    await tester.pumpAndSettle();
    expect(LocalPreferencesService.instance.rewardsEnabled.value, isTrue);
  });

  testWidgets('keyboard focus reaches each row and Space toggles it',
      (tester) async {
    await pumpSettings(tester, ThemeMode.dark);
    final l10n = AppLocalizations.of(tester.element(find.byType(SettingsScreen)));
    final prefs = LocalPreferencesService.instance;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic);
    final rewardsTile = find.ancestor(
        of: find.text(l10n.rewardsAnimations),
        matching: find.byType(SwitchListTile));
    var reached = false;
    for (var i = 0; i < 8 && !reached; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focused = FocusManager.instance.primaryFocus?.context;
      reached = focused != null &&
          find
              .descendant(of: rewardsTile, matching: find.byWidget(focused.widget))
              .evaluate()
              .isNotEmpty;
    }
    expect(reached, isTrue, reason: 'Tab reaches the rewards row');
    // Focus belongs to the row Material, so its highlight is visible.
    final focusedContext = FocusManager.instance.primaryFocus!.context!;
    expect(Material.of(focusedContext),
        same(Material.of(tester.element(find.text(l10n.rewardsAnimations)))));
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(prefs.rewardsEnabled.value, isTrue);
  });

  testWidgets('each row is one switch node with its title, state and actions',
      (tester) async {
    final handle = tester.ensureSemantics();
    await pumpSettings(tester, ThemeMode.light);
    final l10n = AppLocalizations.of(tester.element(find.byType(SettingsScreen)));
    final tile = find.ancestor(
        of: find.text(l10n.rewardsAnimations),
        matching: find.byType(SwitchListTile));
    expect(
      tester.getSemantics(tile),
      isSemantics(
        label: '${l10n.rewardsAnimations}\n${l10n.rewardsAnimationsSubtitle}',
        hasToggledState: true,
        isToggled: false,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });
}
