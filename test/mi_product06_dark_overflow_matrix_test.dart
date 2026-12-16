import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/app/reading_size_text_scaler.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

import 'support/route_sweep_support.dart';

/// MI-PRODUCT-06 Phase 5: the MI-PRODUCT-01 overflow matrix in dark mode.
///
/// `mi_product01_overflow_matrix_test.dart` pumps the default (light) theme.
/// This file re-runs the shared polish-audit routes with the app's real
/// light/dark themes and `ThemeMode.dark`, on the Pixel 6a and Lenovo
/// viewports, at 1.0x and 2.0x (200%) text. Any RenderFlex overflow or other
/// layout/paint exception fails the test; nothing is clipped to hide one.
void main() {
  registerRouteSweepSetUp();

  const viewports = <(String, Size)>[
    ('Pixel 6a portrait', Size(412, 915)),
    ('Pixel 6a landscape', Size(915, 412)),
    ('Lenovo 2000x1200 landscape', Size(1333, 800)),
    ('Lenovo 2000x1200 portrait', Size(800, 1333)),
  ];

  Future<void> pumpRoute(
      WidgetTester tester, String route, Size size, double system) async {
    tester.platformDispatcher.textScaleFactorTestValue = system;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;

    appRouter.go(route);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: appRouter,
        builder: readingSizeAppBuilder,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.dark,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    );
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  for (final system in const [1.0, 2.0]) {
    for (final (viewportName, size) in viewports) {
      group('dark, $viewportName, text ${system}x', () {
        for (final route in polishAuditRoutes.entries) {
          testWidgets(route.key, (tester) async {
            await pumpRoute(tester, route.value, size, system);
            expect(
                Theme.of(tester.element(find.byType(Navigator).first))
                    .brightness,
                Brightness.dark);
            expect(tester.takeException(), isNull,
                reason: '${route.value} threw in dark at $viewportName '
                    '${system}x');
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump(const Duration(seconds: 1));
          });
        }
      });
    }
  }
}
