import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/screens/labs/pitch_coordinates/pitch_coordinates_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_practice_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_widgets.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_worked_examples_screen.dart';
import 'package:unified_math_tutor/screens/topics/topic_learning_hub_screen.dart';
import 'package:unified_math_tutor/services/curriculum_service.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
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

/// LC-4.1 learner journey on the real appRouter, teaching only:
/// Topic Hub → Learn → Pitch Coordinates (practice only) and back →
/// Worked examples → Finish lesson → back to Learn → back to the Hub.
/// No practice or assessment call to action; nothing assessed; the Pitch
/// visit writes nothing. Production denies every lesson route.
const _id = 'lc4_ks3_coordinates_translation';

void main() {
  final development = LessonAvailabilityService.instance;
  final production =
      LessonAvailabilityService(environment: LessonBuildEnvironment.production);

  setUpAll(() async {
    await preloadCrashRegressionCatalogs();
    await lesson.preloadLesson();
    // Real asset loads outside any fake-async zone (see lesson_test_utils).
    await LessonCatalogService.instance.load(_id, const Locale('en', 'GB'));
    await LessonCatalogService.instance.load(_id, const Locale('de', 'CH'));
    await development.decisionFor(_id);
    await production.decisionFor(_id);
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

  Future<void> coldStart(WidgetTester tester, String path) async {
    appRouter.go(path);
    await tester.pumpWidget(appWithRealRouter());
    await tester.pump();
  }

  testWidgets('Hub → Learn → Pitch → Worked examples → Finish → back',
      (tester) async {
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await pumpRealRoute(tester, '/topics');
    await tapNoSettle(tester, 'Geometry & Measures');
    await pumpUntilLoaded(tester);
    expect(find.byType(TopicLearningHubScreen), findsOneWidget);

    final card = find.byKey(const ValueKey('topicHubLessonCard-$_id'));
    await lesson.pumpUntilFound(tester, card);
    expect(find.text('Coordinates and translations'), findsOneWidget);
    // The card promises no practice.
    expect(find.text('Explanations and worked examples (no questions yet)'),
        findsOneWidget);
    expect(
        find.text('Explanations, worked examples and practice'), findsNothing);

    // Hub → Learn.
    await lesson.tapAndSettle(tester, card);
    await lesson.pumpUntilFound(tester, find.byType(LessonScreen));
    await lesson.pumpUntilFound(
        tester, find.byKey(const ValueKey('lessonSection-describe_reverse')));
    expect(find.byKey(const Key('lessonReviewPendingNote')), findsOneWidget);
    expect(
        find.byKey(
            const ValueKey('lessonObjectiveSupporting-ks3_coord.grid_basics')),
        findsOneWidget);
    for (final o in [
      'four_quadrants',
      'translate',
      'describe_move',
    ]) {
      expect(find.byKey(ValueKey('lessonObjectiveSupporting-ks3_coord.$o')),
          findsNothing);
    }
    // No enabled practice or assessment call to action.
    expect(find.byKey(const Key('lessonPracticeButton')), findsNothing);
    expect(find.byKey(const Key('lessonNoQuestionsNote')), findsOneWidget);

    // Learn → Pitch Coordinates (practice only) → Back → Learn.
    final before = await prefsSnapshot();
    final link =
        find.byKey(const ValueKey('lessonStudioLink-pitch_coordinates'));
    await lesson.tapAndSettle(tester, link);
    await lesson.pumpUntilFound(tester, find.byType(PitchCoordinatesScreen));
    await lesson.tapAndSettle(tester, find.byTooltip('Back').last);
    await lesson.pumpUntilGone(tester, find.byType(PitchCoordinatesScreen));
    expect(find.byType(LessonScreen), findsOneWidget);
    expect(await prefsSnapshot(), before,
        reason: 'opening the activity writes nothing');

    // Learn → Worked examples: the five examples, Finish lesson only.
    await lesson.tapAndSettle(
        tester, find.byKey(const Key('lessonWorkedExamplesButton')));
    await lesson.pumpUntilFound(
        tester, find.byType(LessonWorkedExamplesScreen));
    for (final we in [
      'we1_read_signed_pair',
      'we2_identify_quadrant',
      'we3_plot_point',
      'we4_translate_point',
      'we5_shape_and_reverse',
    ]) {
      expect(find.byKey(ValueKey('lessonWorkedExample-$we')), findsOneWidget,
          reason: we);
    }
    expect(
        find.byKey(const Key('lessonFinishAndPractiseButton')), findsNothing);

    // Finish lesson → back on Learn, completed; no evidence recorded.
    await lesson.tapAndSettle(
        tester, find.byKey(const Key('lessonFinishButton')));
    await lesson.pumpUntilGone(tester, find.byType(LessonWorkedExamplesScreen));
    expect(find.byType(LessonPracticeScreen), findsNothing);
    expect(find.byType(LessonScreen), findsOneWidget);
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonCompletedLabel')));
    expect(LessonProgressService.instance.isCompleted(_id), isTrue);
    final types = LessonProgressService.instance
        .recordsFor(_id)
        .map((r) => r['type'])
        .toSet();
    expect(types, {'lesson_viewed', 'lesson_completed'},
        reason: 'only view and completion; never an answer or session');

    // Learn → Back → the Hub.
    await lesson.tapAndSettle(tester, find.byTooltip('Back').last);
    await lesson.pumpUntilGone(tester, find.byType(LessonScreen));
    expect(find.byType(TopicLearningHubScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'a direct practice link shows "no questions" and records '
      'nothing', (tester) async {
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await coldStart(tester, lessonPracticePath(_id));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonPracticeUnavailable')));
    expect(find.textContaining('This lesson has no questions yet'),
        findsOneWidget);
    expect(find.byKey(const Key('lessonPracticeStem')), findsNothing);
    // The deep link builds Learn underneath, which records a view (as for
    // every lesson); practice itself records nothing.
    expect(
        LessonProgressService.instance
            .recordsFor(_id)
            .map((r) => r['type'])
            .toSet()
            .difference({'lesson_viewed'}),
        isEmpty);
    expect(tester.takeException(), isNull);
  });

  for (final MapEntry(key: name, value: path) in {
    'lesson': lessonPath(_id),
    'worked examples': lessonExamplesPath(_id),
    'practice': lessonPracticePath(_id),
  }.entries) {
    testWidgets('production: cold deep link to the $name route is denied',
        (tester) async {
      LessonAvailabilityService.instance = production;
      lesson.setViewport(tester, lesson.pixel6aPortrait);
      final before = await prefsSnapshot();
      await coldStart(tester, path);
      await lesson.pumpUntilFound(
          tester, find.byKey(const Key('lessonUnavailableNotice')));
      expect(find.text('Coordinates and translations'), findsNothing);
      expect(find.byKey(const Key('lessonReviewPendingNote')), findsNothing);
      expect(LessonProgressService.instance.recordsFor(_id), isEmpty);
      expect(await prefsSnapshot(), before);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('production: the KS3 Geometry & Measures Hub has no lesson card',
      (tester) async {
    LessonAvailabilityService.instance = production;
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await pumpRealRoute(tester, '/topics');
    await tapNoSettle(tester, 'Geometry & Measures');
    await pumpUntilLoaded(tester);
    expect(find.byType(TopicLearningHubScreen), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const ValueKey('topicHubLessonCard-$_id')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  group('lesson screens in the stand-in router', () {
    testWidgets('de-CH shows the English-content notice', (tester) async {
      lesson.setViewport(tester, lesson.pixel6aPortrait);
      await tester.pumpWidget(lesson.lessonApp(
          lesson.lessonRouter(lessonPath(_id)),
          locale: const Locale('de', 'CH')));
      await lesson.pumpUntilFound(tester, find.byType(LessonScreen));
      await lesson.pumpUntilFound(
          tester, find.byKey(const Key('lessonEnglishContentNotice')));
      expect(find.byKey(const Key('lessonNoQuestionsNote')), findsOneWidget);
      expect(find.byKey(const Key('lessonPracticeButton')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('worked examples speak signed maths in words', (tester) async {
      lesson.setViewport(tester, lesson.pixel6aPortrait);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
          lesson.lessonApp(lesson.lessonRouter(lessonExamplesPath(_id))));
      await lesson.pumpUntilFound(
          tester,
          find.byKey(
              const ValueKey('lessonWorkedExampleProblem-we3_plot_point')));
      expect(
          tester
              .getSemantics(find.byKey(
                  const ValueKey('lessonWorkedExampleProblem-we3_plot_point')))
              .label,
          'Plot P at negative 3, negative 7.');
      // The unspoken problem keeps its visible text as its label.
      expect(
          tester
              .getSemantics(find.byKey(const ValueKey(
                  'lessonWorkedExampleProblem-we1_read_signed_pair')))
              .label,
          'Point R is 6 units left of the origin and 3 units up. '
          'Write its coordinates.');
      handle.dispose();
    });

    for (final (name, size) in [
      ('portrait', lesson.pixel6aPortrait),
      ('landscape', lesson.pixel6aLandscape),
    ]) {
      testWidgets('2.0× text, $name: Learn and Worked examples lay out',
          (tester) async {
        lesson.setViewport(tester, size, textScale: 2.0);
        await tester
            .pumpWidget(lesson.lessonApp(lesson.lessonRouter(lessonPath(_id))));
        await lesson.pumpUntilFound(tester, find.byType(LessonScreen));
        await lesson.pumpUntilFound(
            tester, find.byKey(const Key('lessonNoQuestionsNote')));
        await tester
            .ensureVisible(find.byKey(const Key('lessonNoQuestionsNote')));
        await tester.pump();
        expect(tester.takeException(), isNull);
        await lesson.tapAndSettle(
            tester, find.byKey(const Key('lessonWorkedExamplesButton')));
        await lesson.pumpUntilFound(
            tester, find.byKey(const Key('lessonFinishButton')));
        await tester.ensureVisible(find.byKey(const Key('lessonFinishButton')));
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(
            tester.getSize(find.byKey(const Key('lessonFinishButton'))).height,
            greaterThanOrEqualTo(48));
      });
    }
  });
}
