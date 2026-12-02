import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_practice_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_worked_examples_screen.dart';
import 'package:unified_math_tutor/screens/topics/ratio_foundations_screen.dart';
import 'package:unified_math_tutor/screens/topics/topic_learning_hub_screen.dart';
import 'package:unified_math_tutor/services/curriculum_service.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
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

/// LC-1 learner journey on the real appRouter, one real Hub load:
/// Topic Hub → Lesson (Learn) → Ratio Foundations and back → Worked
/// examples → Finish → Practice → Back returns to the lesson → Back
/// returns to the Hub. Existing Hub cards stay as they were.
void main() {
  setUpAll(() async {
    await preloadCrashRegressionCatalogs();
    await lesson.preloadLesson();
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
    lesson.resetLessonServices();
    RatioFoundationsProgressService.instance.resetForTests();
  });

  testWidgets('Hub → Learn → Studio → Worked examples → Practice → back',
      (tester) async {
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await pumpRealRoute(tester, '/topics');
    await tapNoSettle(tester, 'Ratio & Proportion');
    await pumpUntilLoaded(tester);
    expect(find.byType(TopicLearningHubScreen), findsOneWidget);

    // Existing cards unchanged; the lesson card is added alongside.
    expect(activityCard('topicDrill'), findsOneWidget);
    expect(activityCard('quickStart'), findsOneWidget);
    expect(find.byKey(const ValueKey('topicHubRatioFoundationsCard')),
        findsOneWidget);
    final card = find
        .byKey(const ValueKey('topicHubLessonCard-lc1_ks3_ratio_foundations'));
    await lesson.pumpUntilFound(tester, card);
    expect(find.text('LESSON'), findsOneWidget); // SectionLabel uppercases
    expect(
        find.text('Ratio: notation, simplifying and sharing'), findsOneWidget);

    // Hub → Learn.
    await lesson.tapAndSettle(tester, card);
    await lesson.pumpUntilFound(tester, find.byType(LessonScreen));
    await lesson.pumpUntilFound(
        tester, find.byKey(const ValueKey('lessonSection-share')));
    expect(find.byKey(const Key('lessonReviewPendingNote')), findsOneWidget);
    expect(find.byKey(const Key('lessonEnglishContentNotice')), findsNothing);
    expect(LessonProgressService.instance.hasViewed(lesson.lessonId), isTrue);

    // Learn → Ratio Foundations (Studio link) → back to the lesson.
    final studio =
        find.byKey(const ValueKey('lessonStudioLink-ratio_foundations'));
    await lesson.tapAndSettle(tester, studio);
    await lesson.pumpUntilFound(tester, find.byType(RatioFoundationsScreen));
    await lesson.tapAndSettle(tester, find.byTooltip('Back').last);
    await lesson.pumpUntilGone(tester, find.byType(RatioFoundationsScreen));
    expect(find.byType(LessonScreen), findsOneWidget);

    // Learn → Worked examples.
    await lesson.tapAndSettle(
        tester, find.byKey(const Key('lessonWorkedExamplesButton')));
    await lesson.pumpUntilFound(
        tester, find.byKey(const ValueKey('lessonWorkedExample-we3_share')));
    expect(find.byType(LessonWorkedExamplesScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('lessonWorkedExample-we1_simplify')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('lessonWorkedExample-we2_equivalent')),
        findsOneWidget);

    // Worked examples → Finish → Practice (replaces the examples page).
    await lesson.tapAndSettle(
        tester, find.byKey(const Key('lessonFinishAndPractiseButton')));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonPracticeStem')));
    expect(find.byType(LessonPracticeScreen), findsOneWidget);
    expect(LessonProgressService.instance.isCompleted(lesson.lessonId), isTrue);

    // Practice → Back → the lesson (not the worked examples).
    await lesson.tapAndSettle(tester, find.byTooltip('Back').last);
    await lesson.pumpUntilGone(tester, find.byType(LessonPracticeScreen));
    expect(find.byType(LessonWorkedExamplesScreen), findsNothing);
    expect(find.byType(LessonScreen), findsOneWidget);
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonCompletedLabel')));

    // Lesson → Back → the Hub.
    await lesson.tapAndSettle(tester, find.byTooltip('Back').last);
    await lesson.pumpUntilGone(tester, find.byType(LessonScreen));
    expect(find.byType(TopicLearningHubScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
