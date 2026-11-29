import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_practice_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_worked_examples_screen.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/services/local_account_scope_token_store.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';

import 'topic_learning_hub_test_utils.dart' show pumpUntil;

/// Shared LC-1 lesson test harness (no `main()`, never run on its own).
const lessonId = 'lc1_ks3_ratio_foundations';

Future<void> initLessonServices({
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  await LocalPreferencesService.instance.init();
  await OnboardingProfileService.instance.init();
  await LearnerProfilesService.instance.init();
  await LocalAccountService.instance.init();
}

/// Resets per-test learner state. The lesson catalog cache is deliberately
/// kept: rootBundle caches each asset-load future, so re-loading an asset
/// first loaded inside an earlier widget test's fake-async zone hangs.
void resetLessonServices() {
  LessonProgressService.instance.resetForTests();
  LocalAccountScopeTokenStore.instance.resetForTests();
}

/// Loads the lesson outside any widget test's fake-async zone. Call from
/// setUpAll in every file that pumps lesson screens.
Future<void> preloadLesson() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await LessonCatalogService.instance.load(lessonId, const Locale('en', 'GB'));
}

/// The lesson routes at their real paths (`/topics/hub/lesson/...`), under
/// stand-in Topics and Hub pages, so push/pop behaves as on device.
GoRouter lessonRouter(String initialLocation) => GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/topics',
          builder: (_, __) => const Scaffold(body: Text('topics-root')),
          routes: [
            GoRoute(
              path: 'hub',
              builder: (_, __) => const Scaffold(body: Text('hub-stand-in')),
              routes: [
                GoRoute(
                  path: 'ratio-foundations',
                  builder: (_, __) =>
                      const Scaffold(body: Text('ratio-foundations-stand-in')),
                ),
                GoRoute(
                  path: 'lesson/:lessonId',
                  builder: (_, s) =>
                      LessonScreen(lessonId: s.pathParameters['lessonId']!),
                  routes: [
                    GoRoute(
                      path: 'examples',
                      builder: (_, s) => LessonWorkedExamplesScreen(
                          lessonId: s.pathParameters['lessonId']!),
                    ),
                    GoRoute(
                      path: 'practice',
                      builder: (_, s) => LessonPracticeScreen(
                          lessonId: s.pathParameters['lessonId']!),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );

Widget lessonApp(GoRouter router, {Locale locale = const Locale('en', 'GB')}) =>
    MaterialApp.router(
      routerConfig: router,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );

/// Waits for real asset loads (lesson JSON, question pack) to finish.
Future<void> pumpUntilFound(WidgetTester tester, Finder finder) =>
    pumpUntil(tester, () => finder.evaluate().isNotEmpty);

Future<void> pumpUntilGone(WidgetTester tester, Finder finder) =>
    pumpUntil(tester, () => finder.evaluate().isEmpty);

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
  // No pumpAndSettle: a loading spinner never settles. Pump through the
  // page transition and let real async work (asset loads, prefs) run.
  for (var i = 0; i < 4; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 150));
  }
}

void setViewport(WidgetTester tester, Size size, {double textScale = 1.0}) {
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
}

const pixel6aPortrait = Size(412, 915);
const pixel6aLandscape = Size(915, 412);
