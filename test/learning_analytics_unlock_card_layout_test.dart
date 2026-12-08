import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/screens/settings/parent_teacher_tools_screen.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';

import 'support/responsive_layout_test_utils.dart';

/// Learning Analytics, locked state ("Unlock Learning Analytics" card).
///
/// Defect: the card stretched to the full height of the screen around two
/// short lines of text. Cause: in the locked state the card is the screen
/// body directly (not inside the ListView the unlocked state uses), so it
/// gets a bounded height, and its Column used the default
/// MainAxisSize.max, which fills all of it. Fix: the card's Column is
/// MainAxisSize.min, so the card is as tall as its text plus padding.
///
/// Covers Pixel 6a portrait/landscape x 1.0/2.0 text x light/dark, plus the
/// unlocked state (PIN gating) to show it is unchanged.
void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  Future<void> pumpTools(WidgetTester tester, LayoutScenario scenario,
      {required bool enabled}) async {
    SharedPreferences.setMockInitialValues({});
    await LocalPreferencesService.instance.init();
    await LocalPreferencesService.instance.setParentToolsEnabled(enabled);
    useViewport(tester, scenario.size);
    await tester.pumpWidget(
        layoutHarness(const ParentTeacherToolsScreen(), scenario: scenario));
    await tester.pumpAndSettle();
  }

  // The card's own Container is the nearest Container above its title.
  Finder cardOf(String title) => find
      .ancestor(of: find.text(title), matching: find.byType(Container))
      .first;

  for (final scenario in layoutScenarios) {
    testWidgets('locked card sizes to its content — $scenario',
        (tester) async {
      await pumpTools(tester, scenario, enabled: false);
      final title = l10n.unlockParentTools;
      final body = '${l10n.enableParentTools} · ${l10n.settingsTitle}';
      final card = tester.getRect(cardOf(title));
      final titleRect = tester.getRect(find.text(title));
      final bodyRect = tester.getRect(find.text(body));
      final screen = tester.getRect(find.byType(Scaffold));
      // ignore: avoid_print
      print('[$scenario] card=$card title=$titleRect body=$bodyRect '
          'screen=$screen');

      // Each edge inset is 17 px: 16 padding + the 1 px border, which
      // Container adds to its padding. Content height = 17 + title + 6 gap
      // + body + 17. Allow 1 px for rounding; anything taller is empty
      // stretched space.
      final contentHeight = 17 + titleRect.height + 6 + bodyRect.height + 17;
      expect(card.height, lessThanOrEqualTo(contentHeight + 1),
          reason: 'card stretched beyond its content ($card)');
      expect(card.top, closeTo(titleRect.top - 17, 1));
      expect(card.bottom, closeTo(bodyRect.bottom + 17, 1));
      // Width is unchanged by the fix: as before, the card starts at the
      // 16 px screen padding and is as wide as its widest line, never past
      // the right-hand padding.
      expect(card.left, closeTo(16, 0.5));
      expect(card.right,
          closeTo(math.max(titleRect.right, bodyRect.right) + 17, 1));
      expect(card.right, lessThanOrEqualTo(scenario.size.width - 16 + 0.5));
      // Text fully visible, nothing overflowing.
      expect(isContained(titleRect, card), isTrue);
      expect(isContained(bodyRect, card), isTrue);
      expectHorizontallyOnScreen(tester, find.text(body), scenario.size);
      expect(bodyRect.bottom, lessThanOrEqualTo(scenario.size.height));
      expectNoLayoutException(tester);

      // Gating unchanged: no PIN entry or tool buttons while locked.
      expect(find.byType(TextField), findsNothing);
      expect(find.byKey(const Key('parentToolsPrimaryActionButton')),
          findsNothing);
    });
  }

  for (final scenario in [layoutScenarios.first, layoutScenarios.last]) {
    testWidgets('unlocked state keeps PIN gate and tools — $scenario',
        (tester) async {
      await pumpTools(tester, scenario, enabled: true);
      final card = tester.getRect(cardOf(l10n.parentPinStorageNotice));
      final noticeRect = tester.getRect(find.text(l10n.parentPinStorageNotice));
      expect(card.bottom, closeTo(noticeRect.bottom + 17, 1));
      expect(find.byType(TextField), findsOneWidget);
      // At 2x text in landscape the button is below the fold of the list.
      final primary = find.byKey(const Key('parentToolsPrimaryActionButton'));
      await tester.scrollUntilVisible(primary, 100,
          scrollable: find.byType(Scrollable).first);
      expect(primary, findsOneWidget);
      expectNoLayoutException(tester);
    });
  }
}
