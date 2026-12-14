import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/app/reading_size_text_scaler.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/shared/responsive/adaptive_footer_layout.dart';

import 'support/route_sweep_support.dart';

/// MI-PRODUCT-01 Phase 2 regressions: each defect reproduced by
/// mi_product01_overflow_matrix_test.dart, with its primary control checked
/// for reachability (scrolled into view, fully on screen, hit-testable), not
/// only for the absence of an overflow.
void main() {
  registerRouteSweepSetUp();
  final l10n = lookupAppLocalizations(const Locale('en'));

  const portrait = Size(412, 915);
  const landscape = Size(915, 412);

  Future<void> pumpRoute(
    WidgetTester tester,
    String route,
    Size size,
    double system, {
    double keyboard = 0,
  }) async {
    tester.platformDispatcher.textScaleFactorTestValue = system;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    if (keyboard > 0) {
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    }
    appRouter.go(route);
    await tester.pumpWidget(MaterialApp.router(
      routerConfig: appRouter,
      builder: readingSizeAppBuilder,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    ));
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  /// Scrolls [finder] into view and asserts it is fully inside the visible
  /// area (above the keyboard) and receives a tap at its centre.
  Future<void> expectReachable(
      WidgetTester tester, Finder finder, Size size, double keyboard) async {
    expect(finder, findsOneWidget);
    await tester.ensureVisible(finder);
    await tester.pump();
    final r = tester.getRect(finder);
    expect(r.left, greaterThanOrEqualTo(-0.5), reason: '$r');
    expect(r.right, lessThanOrEqualTo(size.width + 0.5), reason: '$r');
    expect(r.top, greaterThanOrEqualTo(-0.5), reason: '$r');
    expect(r.bottom, lessThanOrEqualTo(size.height - keyboard + 0.5),
        reason: '$r is under the keyboard or off screen');
    final hit = HitTestResult();
    WidgetsBinding.instance.hitTestInView(
        hit, r.center, tester.view.viewId);
    final target = tester.renderObject(finder);
    expect(hit.path.any((e) => identical(e.target, target)), isTrue,
        reason: 'tap at ${r.center} does not reach the control');
  }

  group('AdaptiveFooterLayout rule', () {
    test('pins on tall viewports, scrolls the footer on short or large text',
        () {
      bool pins(double h, double s) => AdaptiveFooterLayout.pinsFooter(
          maxHeight: h, textScaler: TextScaler.linear(s));
      expect(pins(891, 1), isTrue); // Pixel 6a portrait
      expect(pins(891, 2), isTrue);
      expect(pins(388, 1), isFalse); // Pixel 6a landscape
      expect(pins(776, 2), isFalse); // Lenovo landscape at 2x
      expect(pins(776, 1), isTrue);
      expect(pins(591, 2), isFalse); // portrait, keyboard open, 2x
      expect(pins(500, 0.9), isTrue); // Small never raises the bar
    });
  });

  group('onboarding Continue is reachable', () {
    for (final (name, size, scale, keyboard) in const [
      ('Pixel 6a landscape 2x', landscape, 2.0, 0.0),
      ('Pixel 6a landscape 1x, keyboard', landscape, 1.0, 200.0),
      ('Pixel 6a portrait 2x, keyboard', portrait, 2.0, 300.0),
      ('Pixel 6a portrait 1x', portrait, 1.0, 0.0),
    ]) {
      testWidgets('user type: $name', (tester) async {
        await pumpRoute(tester, '/onboarding', size, scale,
            keyboard: keyboard);
        expect(tester.takeException(), isNull);
        await expectReachable(tester,
            find.widgetWithText(FilledButton, l10n.onboardingContinue),
            size, keyboard);
      });

      testWidgets('study profile: $name', (tester) async {
        await pumpRoute(tester, '/onboarding/profile', size, scale,
            keyboard: keyboard);
        expect(tester.takeException(), isNull);
        await expectReachable(
            tester, find.byType(FilledButton).last, size, keyboard);
      });

      testWidgets('family preferences Finish: $name', (tester) async {
        await pumpRoute(
            tester, '/onboarding/family/preferences', size, scale,
            keyboard: keyboard);
        expect(tester.takeException(), isNull);
        await expectReachable(
            tester,
            find.widgetWithText(
                FilledButton, l10n.onboardingFamilyFinishButton),
            size,
            keyboard);
      });
    }

    testWidgets('portrait 1x keeps the footer pinned on screen without '
        'scrolling', (tester) async {
      await pumpRoute(tester, '/onboarding/profile', portrait, 1);
      final r = tester.getRect(find.byType(FilledButton).last);
      expect(r.bottom, lessThanOrEqualTo(portrait.height));
      expect(r.top, greaterThan(portrait.height / 2));
    });
  });

  testWidgets('privacy section headers wrap inside their card at 2x',
      (tester) async {
    await pumpRoute(tester, '/profile/privacy', portrait, 2);
    expect(tester.takeException(), isNull);
    // Body text only: the AppBar title ellipsises by Material design.
    final body = find.descendant(
        of: find.byType(Scrollable).first, matching: find.byType(RichText));
    expect(body, findsWidgets);
    for (final p in tester.renderObjectList<RenderParagraph>(body)) {
      expect(p.didExceedMaxLines, isFalse,
          reason: '"${p.text.toPlainText()}" is cut short');
    }
  });

  for (final keyboard in const [0.0, 300.0]) {
    testWidgets('tutor action chips stay inside the screen at 2x '
        '(keyboard $keyboard)', (tester) async {
      await pumpRoute(tester, '/tutor', portrait, 2, keyboard: keyboard);
      expect(tester.takeException(), isNull);
      for (final e in find.byType(GestureDetector).evaluate()) {
        final box = e.renderObject;
        if (box is! RenderBox || !box.hasSize || !box.attached) continue;
        final r = box.localToGlobal(Offset.zero) & box.size;
        if (r.width < 1) continue;
        expect(r.right, lessThanOrEqualTo(portrait.width + 0.5),
            reason: 'a control runs off the right edge: $r');
      }
    });
  }

  testWidgets('parent/teacher tools locked card scrolls with the keyboard '
      'open in landscape at 2x', (tester) async {
    await pumpRoute(tester, '/help/parent-teacher-tools', landscape, 2,
        keyboard: 200);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('parentToolsLockedScroll')), findsOneWidget);
    await tester.ensureVisible(find.text(l10n.unlockParentTools));
    await tester.pump();
    expect(tester.getRect(find.text(l10n.unlockParentTools)).top,
        greaterThanOrEqualTo(0));
  });
}
