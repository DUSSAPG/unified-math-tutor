import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/models/fractions_of_a_set/fractions_of_a_set_session.dart';
import 'package:unified_math_tutor/screens/labs/fractions_of_a_set/fractions_of_a_set_screen.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

/// MI-INT-01C: Fractions of a Set at 200% text in landscape (gap G-1 of the
/// MI-INT-01B reconciliation; the layout test covers 2.0x in portrait only).
///
/// Test-only. Walks all eight items touching every control, at 2.0x text on
/// Pixel 6a landscape and a short landscape, light and dark, and checks a
/// 20-counter, five-group item (d = 5, g = 4) at 2.0x in both orientations:
/// no overflow or exception, the landscape split layout is used, every
/// control is reachable and genuinely tappable, and each reveal follows the
/// screen's contract (whole feedback card in view, or its top when it is
/// taller than the panel; Next then reached by scrolling).
///
/// Observed on 2026-12-08: at 2.0x landscape the card is taller than the
/// panel for 2 of 8 items at 915 x 412 and 4 of 8 at 780 x 360, so the
/// learner scrolls to Next there.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalPreferencesService.instance.init();
  });

  Future<void> pump(WidgetTester tester,
      {required Size size, bool dark = false, int seed = 0}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(2.0)),
        child: child!,
      ),
      home: FractionsOfASetScreen(seedForTesting: seed),
    ));
    await tester.pumpAndSettle();
  }

  Finder k(String key) => find.byKey(Key(key));
  bool present(String key) => k(key).evaluate().isNotEmpty;

  Future<void> tapVisible(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String key) {
    final w = tester.widget(k(key));
    return switch (w) {
      OutlinedButton(:final onPressed) => onPressed != null,
      FilledButton(:final onPressed) => onPressed != null,
      _ => throw StateError(key),
    };
  }

  /// Items whose feedback card was taller than the panel, so Next needed a
  /// scroll after the reveal (reported, not a failure).
  final scrolledToNext = <String>[];

  /// The reveal contract (screen `_revealFeedback`): the feedback card is
  /// brought fully into view, or, when it is taller than the panel, its top
  /// is shown. Next sits at the bottom of the card, so in the second case it
  /// is reached by scrolling the panel.
  void expectFeedbackRevealed(WidgetTester tester, String label) {
    final panel = tester.getRect(k('fractionsOfASetPanelScroll'));
    final card = tester.getRect(k('fractionsOfASetFeedback'));
    if (card.height <= panel.height + 0.5) {
      expect(card.top, greaterThanOrEqualTo(panel.top - 0.5), reason: label);
      expect(card.bottom, lessThanOrEqualTo(panel.bottom + 0.5),
          reason: label);
    } else {
      expect(card.top, closeTo(panel.top, 1),
          reason: '$label: card top shown ($card in $panel)');
      final next = tester.getRect(k('fractionsOfASetNext'));
      if (next.bottom > panel.bottom + 0.5) scrolledToNext.add(label);
    }
  }

  void expectNextOnScreen(WidgetTester tester, [String label = '']) {
    final screen = Offset.zero & tester.view.physicalSize;
    final next = tester.getRect(k('fractionsOfASetNext'));
    expect(screen.contains(next.topLeft), isTrue, reason: '$label $next');
    expect(screen.contains(next.bottomRight - const Offset(1, 1)), isTrue,
        reason: '$label $next');
  }

  /// Answers the current item, touching every control type on the way.
  Future<void> walkItem(WidgetTester tester, String label) async {
    if (present('fractionsOfASetYes')) {
      await tapVisible(tester, k('fractionsOfASetNo'));
      await tapVisible(tester, k('fractionsOfASetYes'));
    } else if (present('fractionsOfASetOptionFirst')) {
      await tapVisible(tester, k('fractionsOfASetOptionSame'));
      await tapVisible(tester, k('fractionsOfASetOptionSecond'));
      await tapVisible(tester, k('fractionsOfASetOptionFirst'));
    } else {
      final s = present('fractionsOfASetTopNumber')
          ? 'fractionsOfASetTopNumber'
          : 'fractionsOfASetPrediction';
      final inc = find.descendant(of: k(s), matching: k('increase'));
      final dec = find.descendant(of: k(s), matching: k('decrease'));
      await tapVisible(tester, inc);
      await tapVisible(tester, inc);
      await tapVisible(tester, dec);
    }
    await tapVisible(tester, k('fractionsOfASetConfirm'));
    if (present('fractionsOfASetDeal')) {
      await tapVisible(tester, k('fractionsOfASetTray-1'));
      await tapVisible(tester, k('fractionsOfASetTakeOneOut-1'));
      await tapVisible(tester, k('fractionsOfASetCollection'));
      await tapVisible(tester, k('fractionsOfASetStartAgain'));
      while (enabled(tester, 'fractionsOfASetDeal')) {
        await tapVisible(tester, k('fractionsOfASetDeal'));
      }
      await tapVisible(tester, k('fractionsOfASetGroupsReady'));
      expect(k('fractionsOfASetTakeConfirm'), findsOneWidget);
      for (var t = 1; !present('fractionsOfASetNext'); t++) {
        await tapVisible(tester, k('fractionsOfASetTray-$t'));
        await tapVisible(tester, k('fractionsOfASetTakeConfirm'));
      }
    }
    expectFeedbackRevealed(tester, label);
    // Next is reachable: scrolled to if needed, then genuinely on screen.
    await tester.ensureVisible(k('fractionsOfASetNext'));
    await tester.pumpAndSettle();
    expectNextOnScreen(tester, label);
    await tapVisible(tester, k('fractionsOfASetNext'));
  }

  for (final (name, size, dark) in [
    ('Pixel 6a landscape 915x412, light', const Size(915, 412), false),
    ('Pixel 6a landscape 915x412, dark', const Size(915, 412), true),
    ('short landscape 780x360, light', const Size(780, 360), false),
  ]) {
    testWidgets('2.0x text, $name: all eight items usable', (tester) async {
      final previous = WidgetController.hitTestWarningShouldBeFatal;
      WidgetController.hitTestWarningShouldBeFatal = true;
      addTearDown(
          () => WidgetController.hitTestWarningShouldBeFatal = previous);
      await pump(tester, size: size, dark: dark);
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 8; i++) {
        if (fosDeck(0)[i].trayCount > 0) {
          expect(k('fractionsOfASetLandscapeLayout'), findsOneWidget,
              reason: '$name slot ${i + 1}');
        }
        await walkItem(tester, '$name item ${i + 1}');
        expect(tester.takeException(), isNull, reason: '$name item ${i + 1}');
      }
      await tapVisible(tester, k('fractionsOfASetExploreAgain'));
      expect(tester.takeException(), isNull, reason: name);
      // ignore: avoid_print
      print('[$name] Next below the fold after the reveal: '
          '${scrolledToNext.where((l) => l.startsWith(name)).length}/8 items');
    });
  }

  /// First seed whose slot-1 item is a find over 20 counters in 5 groups.
  int seedFor20In5() {
    for (var seed = 0; seed < 5000; seed++) {
      final f = fosDeck(seed)[0].find;
      if (f != null && f.d == 5 && f.g == 4) return seed;
    }
    return -1;
  }

  for (final (name, size) in [
    ('portrait 412x915', const Size(412, 915)),
    ('landscape 915x412', const Size(915, 412)),
  ]) {
    testWidgets('2.0x text, $name: 20 counters in five groups', (tester) async {
      final seed = seedFor20In5();
      expect(seed, isNonNegative);
      final f = fosDeck(seed)[0].find!;
      expect(f.total, 20);
      await pump(tester, size: size, seed: seed);
      await tapVisible(tester, k('fractionsOfASetConfirm'));
      // Group phase: exactly five trays, dealt to four each.
      expect(k('fractionsOfASetTray-5'), findsOneWidget);
      expect(k('fractionsOfASetTray-6'), findsNothing);
      while (enabled(tester, 'fractionsOfASetDeal')) {
        await tapVisible(tester, k('fractionsOfASetDeal'));
      }
      await tapVisible(tester, k('fractionsOfASetGroupsReady'));
      expect(present('fractionsOfASetGroupNotice'), isFalse,
          reason: 'dealing 20 into 5 makes equal groups');
      for (var t = 1; !present('fractionsOfASetNext'); t++) {
        await tapVisible(tester, k('fractionsOfASetTray-$t'));
        await tapVisible(tester, k('fractionsOfASetTakeConfirm'));
      }
      expectFeedbackRevealed(tester, '20 in 5, $name');
      await tester.ensureVisible(k('fractionsOfASetNext'));
      await tester.pumpAndSettle();
      expectNextOnScreen(tester, name);
      expect(tester.takeException(), isNull);
    });
  }
}
