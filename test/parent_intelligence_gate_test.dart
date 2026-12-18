import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/core/config/build_flags.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_intelligence_screen.dart';

void main() {
  test('debug + exact dev + explicit opt-in, never prod/uat/profile/release',
      () {
    for (final debug in [true, false]) {
      for (final enabled in [true, false]) {
        for (final env in ['dev', 'prod', 'uat', 'unknown', 'DEV']) {
          expect(
              BuildFlags.parentIntelligencePilotAllowed(
                  debugMode: debug, optInFlag: enabled, environment: env),
              debug && enabled && env == 'dev');
        }
      }
    }
  });
  test('actual route registered only under compiled gate', () {
    final routes = appRouter.configuration.routes.whereType<GoRoute>();
    expect(routes.any((r) => r.path == parentIntelligenceLocation),
        BuildFlags.parentIntelligencePilot);
    expect(
        BuildFlags.parentIntelligencePilot,
        kDebugMode &&
            const bool.fromEnvironment('MI_PARENT_PILOT') &&
            const String.fromEnvironment('ENV', defaultValue: 'dev') == 'dev');
  });
  testWidgets('actual Profile entry obeys compiled opt-in', (tester) async {
    await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ParentIntelligenceDevEntry())));
    expect(find.byKey(const Key('parentIntelligenceDevEntry')),
        BuildFlags.parentIntelligencePilot ? findsOneWidget : findsNothing);
  });
}
