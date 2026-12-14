import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/app/reading_size_text_scaler.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';

import 'support/route_sweep_support.dart';

/// MI-PRODUCT-01 Phase 2: the consolidated overflow matrix.
///
/// Every route in the shared polish-audit sweep, plus the lesson / entrance
/// exam / lab routes it does not list, on:
///
/// * Pixel 6a portrait (412x915) and landscape (915x412);
/// * Lenovo 2000x1200 tablet at DPR 1.5 (1333x800 landscape, 800x1333
///   portrait);
///
/// with Android's text size at 1.0x and 2.0x (the platform maximum; 200%),
/// through the app's real `MaterialApp.builder`. A RenderFlex overflow or any
/// other layout/paint exception fails the test (FlutterError is reported to
/// the binding and surfaced by `takeException`).
///
/// A second group re-runs every text-entry route with a 300 dp keyboard
/// inset (keyboard open) on the phone, where the inset is most damaging.
void main() {
  registerRouteSweepSetUp();

  const viewports = <(String, Size)>[
    ('Pixel 6a portrait', Size(412, 915)),
    ('Pixel 6a landscape', Size(915, 412)),
    ('Lenovo 2000x1200 landscape', Size(1333, 800)),
    ('Lenovo 2000x1200 portrait', Size(800, 1333)),
  ];

  const routes = <String, String>{
    ...polishAuditRoutes,
    'Topics — Learning Hub': '/topics/hub',
    'Visual Maths — number sense lab':
        '/math-studio/visual-maths/number-sense-lab',
    'Entrance exam hub': '/entrance-exam',
    'Entrance exam skills': '/entrance-exam/skills',
    'Entrance exam review': '/entrance-exam/review',
    'Lab — Early Maths hub':
        '/math-studio/interactive-labs/early-maths-playground',
    'Lab — Applied Maths Studio':
        '/math-studio/interactive-labs/applied-maths-studio',
    'Lab — Create the Angle':
        '/math-studio/interactive-labs/applied-maths-studio/create-the-angle',
    'Lab — Fractions of a Set':
        '/math-studio/interactive-labs/applied-maths-studio/fractions-of-a-set',
    'Lab — Pitch Coordinates':
        '/math-studio/interactive-labs/applied-maths-studio/pitch-coordinates',
    'Lab — Binomial Volume':
        '/math-studio/interactive-labs/applied-maths-studio/binomial-volume-lab',
  };

  /// Routes that take typed input, re-run with the keyboard open.
  const textEntryRoutes = <String, String>{
    'Onboarding — profile': '/onboarding/profile',
    'Sign in': '/auth/sign-in',
    'Create account': '/auth/create',
    'Forgot password': '/auth/forgot-password',
    'Help — parent/teacher tools': '/help/parent-teacher-tools',
    'Tutor': '/tutor',
    'Formula Library': '/formulas',
    'Recall Cards — browse': '/math-studio/recall-cards/browse',
  };

  Future<void> pumpRoute(
    WidgetTester tester,
    String route,
    Size size,
    double system, {
    double keyboardInset = 0,
  }) async {
    tester.platformDispatcher.textScaleFactorTestValue = system;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    if (keyboardInset > 0) {
      tester.view.viewInsets =
          FakeViewPadding(bottom: keyboardInset);
    }

    appRouter.go(route);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: appRouter,
        builder: readingSizeAppBuilder,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    );
    // Bounded pumps: some screens run repeating timers that never let
    // pumpAndSettle converge.
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  for (final system in const [1.0, 2.0]) {
    for (final (viewportName, size) in viewports) {
      group('$viewportName, text ${system}x', () {
        for (final route in routes.entries) {
          testWidgets(route.key, (tester) async {
            await pumpRoute(tester, route.value, size, system);
            expect(tester.takeException(), isNull,
                reason: '${route.value} threw at $viewportName ${system}x');
            await unmount(tester);
          });
        }
      });
    }
  }

  for (final system in const [1.0, 2.0]) {
    for (final (viewportName, size) in viewports.take(2)) {
      group('keyboard open, $viewportName, text ${system}x', () {
        for (final route in textEntryRoutes.entries) {
          testWidgets(route.key, (tester) async {
            await pumpRoute(tester, route.value, size, system,
                keyboardInset: size.height > size.width ? 300 : 200);
            expect(tester.takeException(), isNull,
                reason: '${route.value} threw with keyboard open at '
                    '$viewportName ${system}x');
            await unmount(tester);
          });
        }
      });
    }
  }
}
