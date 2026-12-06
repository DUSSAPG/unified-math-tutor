import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_practice_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_widgets.dart';
import 'package:unified_math_tutor/screens/topics/topic_learning_hub_screen.dart';
import 'package:unified_math_tutor/services/curriculum_service.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/mascot_fuel_service.dart';
import 'package:unified_math_tutor/services/mental_maths_progress_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';
import 'package:unified_math_tutor/services/ratio_foundations_progress_service.dart';
import 'package:unified_math_tutor/services/recall_cards_progress_service.dart';
import 'package:unified_math_tutor/services/streak_service.dart';

import 'support/lesson_test_utils.dart' as lesson;
import 'support/topic_hub_practice_crash_test_utils.dart';

/// LC-2 integration safety gate on the real appRouter: in a production
/// build the pending KS3 Ratio lesson has no Hub card, and every lesson
/// route (lesson, worked examples, practice), whether reached by a cold
/// deep link or by navigation, shows "not available" without loading the
/// lesson or touching learner records. Development keeps working.
void main() {
  final development = LessonAvailabilityService.instance;
  final production =
      LessonAvailabilityService(environment: LessonBuildEnvironment.production);
  final paths = {
    'lesson': lessonPath(lesson.lessonId),
    'worked examples': lessonExamplesPath(lesson.lessonId),
    'practice': lessonPracticePath(lesson.lessonId),
  };
  const existingRecord = '{"type":"existing_record_kept"}';
  late String evidenceKey;

  setUpAll(() async {
    await preloadCrashRegressionCatalogs();
    await lesson.preloadLesson();
    await production.decisionFor(lesson.lessonId);
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalPreferencesService.instance.init();
    await StreakService.instance.init();
    await MascotFuelService.instance.init();
    await MentalMathsProgressService.instance.init();
    await OnboardingProfileService.instance.init();
    await LearnerProfilesService.instance.init();
    await LocalAccountService.instance.init();
    await RecallCardsProgressService.instance.init();
    await CurriculumService.instance.select('ks3');
    // An existing learner record that must survive a denied visit.
    final prefs = await SharedPreferences.getInstance();
    evidenceKey = 'lesson_evidence_v1_routes_test';
    await prefs.setStringList(evidenceKey, [existingRecord]);
  });
  tearDown(() {
    LessonAvailabilityService.instance = development;
    lesson.resetLessonServices();
    RatioFoundationsProgressService.instance.resetForTests();
  });

  Future<Map<String, Object?>> prefsSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    return {for (final k in prefs.getKeys()) k: prefs.get(k)};
  }

  /// Cold start on [path] with the real appRouter, as a deep link would.
  /// No pumpAndSettle: a loading spinner never settles.
  Future<void> coldStart(WidgetTester tester, String path) async {
    appRouter.go(path);
    await tester.pumpWidget(appWithRealRouter());
    await tester.pump();
  }

  void expectDenied(WidgetTester tester) {
    expect(find.byKey(const Key('lessonUnavailableNotice')), findsOneWidget);
    expect(find.text('Ratio: notation, simplifying and sharing'), findsNothing);
    expect(find.byKey(const Key('lessonReviewPendingNote')), findsNothing);
    expect(LessonProgressService.instance.recordsFor(lesson.lessonId), isEmpty);
    expect(tester.takeException(), isNull);
  }

  // First in the file: the cold starts below build a Hub underneath, whose
  // real asset loads must not begin inside an earlier test's fake-async zone.
  testWidgets('production: the KS3 Ratio Hub has no lesson card',
      (tester) async {
    LessonAvailabilityService.instance = production;
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await pumpRealRoute(tester, '/topics');
    await tapNoSettle(tester, 'Ratio & Proportion');
    await pumpUntilLoaded(tester);
    expect(find.byType(TopicLearningHubScreen), findsOneWidget);
    // Ordinary Hub activities, Topic Drill included, are unaffected.
    expect(activityCard('topicDrill'), findsOneWidget);
    expect(activityCard('quickStart'), findsOneWidget);
    expect(find.byKey(const ValueKey('topicHubRatioFoundationsCard')),
        findsOneWidget);
    // Let the Hub's lesson lookup finish before asserting its absence.
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
        find.byKey(
            const ValueKey('topicHubLessonCard-lc1_ks3_ratio_foundations')),
        findsNothing);
    expect(find.text('LESSON'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final MapEntry(key: name, value: path) in paths.entries) {
    testWidgets('production: cold deep link to the $name route is denied',
        (tester) async {
      LessonAvailabilityService.instance = production;
      lesson.setViewport(tester, lesson.pixel6aPortrait);
      final before = await prefsSnapshot();
      await coldStart(tester, path);
      await lesson.pumpUntilFound(
          tester, find.byKey(const Key('lessonUnavailableNotice')));
      expectDenied(tester);
      expect(await prefsSnapshot(), before,
          reason: 'learner data is unchanged');
      expect((await SharedPreferences.getInstance()).getStringList(evidenceKey),
          [existingRecord]);
    });
  }

  testWidgets('production: navigating to the practice route is denied',
      (tester) async {
    LessonAvailabilityService.instance = production;
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await pumpRealRoute(tester, '/topics');
    appRouter.go(lessonPracticePath(lesson.lessonId));
    await tester.pump();
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonUnavailableNotice')));
    expect(find.byType(LessonPracticeScreen), findsOneWidget);
    expectDenied(tester);
  });

  testWidgets('development: the same deep link opens the lesson',
      (tester) async {
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await coldStart(tester, paths['lesson']!);
    await lesson.pumpUntilFound(tester, find.byType(LessonScreen));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonReviewPendingNote')));
    expect(find.byKey(const Key('lessonUnavailableNotice')), findsNothing);
  });

  test('every lesson route builds through the gated LessonLoader', () {
    final router = File('lib/app/router.dart').readAsStringSync();
    final lessonRoutes = RegExp(r"path: 'lesson/:lessonId'[\s\S]*?LessonScreen"
            r"[\s\S]*?path: 'examples'[\s\S]*?LessonWorkedExamplesScreen"
            r"[\s\S]*?path: 'practice'[\s\S]*?LessonPracticeScreen")
        .hasMatch(router);
    expect(lessonRoutes, isTrue);
    for (final screen in [
      'lib/screens/lessons/lesson_screen.dart',
      'lib/screens/lessons/lesson_worked_examples_screen.dart',
      'lib/screens/lessons/lesson_practice_screen.dart',
    ]) {
      expect(File(screen).readAsStringSync(),
          contains('Widget build(BuildContext context) => LessonLoader('),
          reason: screen);
    }
    final loader =
        File('lib/screens/lessons/lesson_widgets.dart').readAsStringSync();
    expect(loader, contains('LessonAvailabilityService.instance.decisionFor'));
    // Nothing else in lib/ opens a lesson's content directly.
    final direct = <String>[];
    for (final f
        in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final p = f.path.replaceAll('\\', '/');
      if (p.endsWith('lesson_widgets.dart') ||
          p.endsWith('lesson_availability_service.dart') ||
          p.endsWith('topic_learning_hub_screen.dart')) {
        continue;
      }
      if (f
          .readAsStringSync()
          .contains('LessonCatalogService.instance.load(')) {
        direct.add(p);
      }
    }
    expect(direct, isEmpty);
    // The Hub only offers cards the policy allows.
    expect(
        RegExp(r'LessonAvailabilityService\.instance\s+\.availableLessonsFor\(')
            .hasMatch(File('lib/screens/topics/topic_learning_hub_screen.dart')
                .readAsStringSync()),
        isTrue);
    // No other code opens a lesson route.
    final openers = <String>[];
    for (final f
        in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final p = f.path.replaceAll('\\', '/');
      if (!p.endsWith('.dart') || p.contains('/screens/lessons/')) continue;
      final s = f.readAsStringSync();
      if (s.contains('lessonPath(') || s.contains("'/topics/hub/lesson")) {
        openers.add(p);
      }
    }
    // GCSE-C1D: the isolated UAT launcher also opens a lesson route (still
    // through the gated LessonLoader). It is unreachable from lib/main.dart;
    // test/gcse_c1d_isolated_uat_test.dart enforces that.
    expect(openers..sort(), [
      'lib/screens/topics/topic_learning_hub_screen.dart',
      'lib/uat/gcse_c1d/gcse_c1d_uat_app.dart',
    ]);
  });
}
