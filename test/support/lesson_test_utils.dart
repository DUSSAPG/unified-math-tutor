import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_practice_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_recap_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_worked_examples_screen.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/lesson_practice_resolver.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/services/local_account_scope_token_store.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';
import 'package:unified_math_tutor/services/ratio_foundations_progress_service.dart';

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
  RatioFoundationsProgressService.instance.resetForTests();
  LocalAccountScopeTokenStore.instance.resetForTests();
}

/// Records [count] completed practice sessions so the next practice run
/// starts at session [count] of `Lesson.practiceSessions` (LC-2: the
/// assessment pack's sessions come first, then the bank sessions).
Future<void> completePracticeSessions(int count) async {
  final progress = LessonProgressService.instance;
  await progress.init();
  for (var i = 0; i < count; i++) {
    await progress.recordPracticeSessionCompleted(
      lessonId: lessonId,
      contentVersion: 3,
      setId: 'test-setup',
      sessionIndex: i,
      correctCount: 0,
      questionCount: 0,
    );
  }
}

/// Loads the lesson, and the lesson-availability decision (configuration,
/// approvals, content identity), outside any widget test's fake-async zone.
/// Call from setUpAll in every file that pumps lesson screens.
Future<void> preloadLesson() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await LessonCatalogService.instance.load(lessonId, const Locale('en', 'GB'));
  await LessonAvailabilityService.instance.decisionFor(lessonId);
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
                    GoRoute(
                      path: 'recap',
                      builder: (_, s) => LessonRecapScreen(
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
/// Fails the test, naming [finder], if it never matches (GCSE-F1F, D-2).
Future<void> pumpUntilFound(WidgetTester tester, Finder finder) =>
    pumpUntil(tester, () => finder.evaluate().isNotEmpty,
        reason: 'a match for ${finder.describeMatch(Plurality.many)}');

/// Fails the test, naming [finder], if it never stops matching.
Future<void> pumpUntilGone(WidgetTester tester, Finder finder) =>
    pumpUntil(tester, () => finder.evaluate().isEmpty,
        reason: 'no remaining ${finder.describeMatch(Plurality.many)}');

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

/// The typed text that answers [entry] correctly (LC-2 typed items).
String correctTypedAnswer(LessonPracticeEntry entry) {
  final item = entry.assessmentItem!;
  return switch (item.format) {
    LessonAnswerFormat.integer ||
    LessonAnswerFormat.signedInteger =>
      '${item.integerAnswer}',
    LessonAnswerFormat.ratio =>
      '${item.ratioAnswer![0]}:${item.ratioAnswer![1]}',
    LessonAnswerFormat.multipleChoice => throw StateError('not typed'),
  };
}

/// Answers the question on screen ([entry]) correctly or not, then Checks.
/// Multiple choice taps an option; typed items enter text.
Future<void> answerAndCheck(
  WidgetTester tester,
  LessonPracticeEntry entry, {
  required bool correct,
}) async {
  if (entry.isTyped) {
    final field = find.byKey(const Key('lessonPracticeTypedAnswer'));
    await tester.ensureVisible(field);
    await tester.pump();
    final wrong = entry.format == LessonAnswerFormat.ratio ? '99:98' : '9999';
    await tester.enterText(field, correct ? correctTypedAnswer(entry) : wrong);
    await tester.pump();
  } else {
    final index = correct
        ? entry.correctIndex!
        : (entry.correctIndex! + 1) % entry.options.length;
    final option = find.byKey(ValueKey('lessonPracticeOption-$index'));
    await tester.ensureVisible(option);
    await tester.pump();
    await tester.tap(option);
    await tester.pump();
  }
  final check = find.byKey(const Key('lessonPracticeCheckButton'));
  await tester.ensureVisible(check);
  await tester.pump();
  await tapAndSettle(tester, check);
}

/// The entry whose question is on screen (LC-2R.A: policy-3 sessions are
/// composed from the learner's records, so tests read the question shown
/// instead of assuming a fixed session). [bank] are resolved bank
/// questions, for practice-only sessions.
LessonPracticeEntry entryOnScreen(
  WidgetTester tester,
  Lesson lesson, {
  List<LessonPracticeQuestion> bank = const [],
}) {
  final stem =
      tester.widget<Text>(find.byKey(const Key('lessonPracticeStem'))).data;
  for (final item in lesson.assessment!.items) {
    if (item.prompt == stem) return LessonPracticeEntry.assessment(item);
  }
  for (final q in bank) {
    if (q.question.question == stem) {
      return LessonPracticeEntry.bank(q, lesson.practice!.objectiveId);
    }
  }
  throw StateError('No item has the prompt on screen: $stem');
}

/// Marks every original assessment item as already seen (policy 3), so the
/// composer has nothing fresh and falls back to practice-only bank
/// sessions. Written as presentations outside any session.
Future<void> exposeAllAssessmentItems(Lesson lesson) async {
  final progress = LessonProgressService.instance;
  await progress.init();
  for (final item in lesson.assessment!.items) {
    await progress.recordItemPresented(
      lessonId: lesson.lessonId,
      contentVersion: lesson.contentVersion,
      sessionInstanceId: 'test-seen-before',
      contentRef: item.id,
      objectiveId: item.objectiveId,
      itemContentVersion: item.contentVersion,
      exposureKey: item.exposureKey,
      structureId: item.structureId,
      evidencePolicyVersion: 3,
    );
  }
}
