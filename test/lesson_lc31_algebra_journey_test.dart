import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:unified_math_tutor/models/interactive_lab_id.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_practice_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_worked_examples_screen.dart';
import 'package:unified_math_tutor/services/interactive_labs_progress_service.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';

import 'support/lesson_test_utils.dart';

/// LC-3.1 KS3 Algebra lesson journey on the real lesson screens: Learn
/// (objectives, the supporting idea, the "no questions yet" statement),
/// Worked examples (spoken maths, Finish lesson), the direct practice route
/// (fails closed without starting a session), the practice-only Algebra
/// Balance link and Back, large-text layouts, production denial, and proof
/// that viewing, finishing and lab completions never become evidence.
const algebraId = 'lc3_ks3_linear_equations';
const labRoute = '/math-studio/interactive-labs/algebra-balance';

/// The lesson routes under stand-in Topics and Hub pages (as
/// [lessonRouter]) plus a stand-in Algebra Balance at its real root path.
GoRouter algebraRouter(String initialLocation) {
  final base = lessonRouter(initialLocation);
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      ...base.configuration.routes,
      GoRoute(
        path: labRoute,
        builder: (_, __) =>
            const Scaffold(body: Text('algebra-balance-stand-in')),
      ),
    ],
  );
}

void main() {
  final development = LessonAvailabilityService.instance;
  final production =
      LessonAvailabilityService(environment: LessonBuildEnvironment.production);
  late Lesson lesson;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    lesson = await LessonCatalogService.instance
        .load(algebraId, const Locale('en', 'GB'));
    await development.decisionFor(algebraId);
    await production.decisionFor(algebraId);
  });
  tearDown(() {
    LessonAvailabilityService.instance = development;
    resetLessonServices();
  });

  Future<void> open(WidgetTester tester, String path,
      {Size size = pixel6aPortrait, double scale = 1.0}) async {
    await initLessonServices();
    setViewport(tester, size, textScale: scale);
    await tester.pumpWidget(lessonApp(algebraRouter(path)));
  }

  Future<void> openLesson(WidgetTester tester,
      {Size size = pixel6aPortrait, double scale = 1.0}) async {
    await open(tester, '/topics/hub/lesson/$algebraId',
        size: size, scale: scale);
    await pumpUntilFound(
        tester, find.byKey(const ValueKey('lessonSection-substitute_verify')));
  }

  Future<void> openExamples(WidgetTester tester,
      {Size size = pixel6aPortrait, double scale = 1.0}) async {
    await open(tester, '/topics/hub/lesson/$algebraId/examples',
        size: size, scale: scale);
    await pumpUntilFound(tester, find.byKey(const Key('lessonFinishButton')));
  }

  List<Map<String, dynamic>> records() =>
      LessonProgressService.instance.recordsFor(algebraId);

  group('Learn', () {
    testWidgets('objectives, supporting idea and no-questions statement',
        (tester) async {
      await openLesson(tester);
      expect(find.byType(LessonScreen), findsOneWidget);
      expect(find.text('Solving equations: keeping both sides equal'),
          findsOneWidget);
      for (final o in lesson.objectives) {
        expect(find.byKey(ValueKey('lessonObjective-${o.id}')), findsOneWidget);
      }
      expect(
          find.text('Supporting idea: taught here, not assessed on its own.'),
          findsOneWidget,
          reason: 'only inverse operations is a supporting idea');
      final note = find.byKey(const Key('lessonNoQuestionsNote'));
      expect(note, findsOneWidget);
      expect(find.byKey(const Key('lessonReviewPendingNote')), findsOneWidget);
      // No Practise button: there are no questions to practise.
      await tester
          .ensureVisible(find.byKey(const Key('lessonWorkedExamplesButton')));
      await tester.pump();
      expect(find.byKey(const Key('lessonPracticeButton')), findsNothing);
      for (final s in lesson.sections) {
        expect(find.byKey(ValueKey('lessonSection-${s.id}')), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('viewing is recorded but is not evidence', (tester) async {
      await openLesson(tester);
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
      expect(records().map((r) => r['type']), contains('lesson_viewed'));
      for (final o in lesson.objectives) {
        expect(
            LessonProgressService.instance
                .objectiveEvidence(lesson: lesson, objectiveId: o.id)
                .state,
            ObjectiveEvidenceState.notAssessed,
            reason: o.id);
      }
    });
  });

  group('Worked examples', () {
    testWidgets('five examples with spoken maths', (tester) async {
      await openExamples(tester);
      expect(find.byType(LessonWorkedExamplesScreen), findsOneWidget);
      for (final e in lesson.workedExamples) {
        expect(find.byKey(ValueKey('lessonWorkedExample-${e.id}')),
            findsOneWidget);
      }
      final handle = tester.ensureSemantics();
      final problem =
          find.byKey(const ValueKey('lessonWorkedExampleProblem-we4_two_step'));
      await tester.ensureVisible(problem);
      await tester.pump();
      expect(find.bySemanticsLabel('Solve 5 x minus 3 equals 27.'),
          findsOneWidget);
      expect(
          find.byKey(const Key('lessonFinishAndPractiseButton')), findsNothing);
      handle.dispose();
    });

    testWidgets('Finish lesson records completion and returns to the lesson',
        (tester) async {
      await openLesson(tester);
      await tapAndSettle(
          tester, find.byKey(const Key('lessonWorkedExamplesButton')));
      await pumpUntilFound(tester, find.byKey(const Key('lessonFinishButton')));
      expect(find.text('Finish lesson'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('lessonFinishButton')));
      await pumpUntilFound(tester, find.byType(LessonScreen));
      expect(find.byType(LessonWorkedExamplesScreen), findsNothing);
      expect(find.byType(LessonPracticeScreen), findsNothing);
      expect(records().map((r) => r['type']), contains('lesson_completed'));
      // Completion and a finished Algebra Balance are never evidence.
      await InteractiveLabsProgressService.instance.init();
      await InteractiveLabsProgressService.instance
          .recordCompletion(InteractiveLabId.algebraBalance);
      expect(
          records().where((r) =>
              r['type'] == 'question_answered' ||
              r['type'] == 'assessment_session_started'),
          isEmpty);
      for (final o in lesson.objectives) {
        expect(
            LessonProgressService.instance
                .objectiveEvidence(lesson: lesson, objectiveId: o.id)
                .state,
            ObjectiveEvidenceState.notAssessed,
            reason: o.id);
      }
    });
  });

  testWidgets('direct practice route fails closed without a session',
      (tester) async {
    await open(tester, '/topics/hub/lesson/$algebraId/practice');
    await pumpUntilFound(
        tester, find.byKey(const Key('lessonPracticeUnavailable')));
    expect(
        find.text('This lesson has no questions yet, so none of its '
            'objectives are assessed. Reading the lesson or using an '
            'activity does not count as evidence.'),
        findsOneWidget);
    expect(find.byKey(const Key('lessonPracticeTypedAnswer')), findsNothing);
    // The deep link builds the lesson page underneath (which records
    // "viewed"); practice itself starts and records nothing.
    expect(
        records().map((r) => r['type']).toSet().difference({'lesson_viewed'}),
        isEmpty,
        reason: 'no session, attempt or answer is recorded');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Algebra Balance opens from the lesson and Back returns',
      (tester) async {
    await openLesson(tester);
    final link =
        find.byKey(const ValueKey('lessonStudioLink-algebra_balance_equality'));
    expect(find.textContaining('Practice only:'), findsNWidgets(2));
    await tapAndSettle(tester, link);
    await pumpUntilFound(tester, find.text('algebra-balance-stand-in'));
    // Only the lab's real root path reaches the stand-in.
    GoRouter.of(tester.element(find.text('algebra-balance-stand-in'))).pop();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.byType(LessonScreen), findsOneWidget);
    expect(find.text('algebra-balance-stand-in'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  group('large text', () {
    for (final (name, size, scale) in [
      ('portrait 2.0x', pixel6aPortrait, 2.0),
      ('landscape 2.0x', pixel6aLandscape, 2.0),
    ]) {
      testWidgets('lesson renders without overflow, $name', (tester) async {
        await openLesson(tester, size: size, scale: scale);
        await tester
            .ensureVisible(find.byKey(const Key('lessonWorkedExamplesButton')));
        await tester.pump();
        expect(tester.takeException(), isNull);
        for (final b in tester.widgetList(find.byType(FilledButton))) {
          expect(tester.getSize(find.byWidget(b)).height,
              greaterThanOrEqualTo(48));
        }
      });

      testWidgets('worked examples render without overflow, $name',
          (tester) async {
        await openExamples(tester, size: size, scale: scale);
        await tester.ensureVisible(find.byKey(const Key('lessonFinishButton')));
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('production', () {
    test('the Algebra Hub offers no lesson in production', () async {
      final shown = await production.availableLessonsFor(
          topicId: 'algebra', stage: 'KS3');
      expect(shown, isEmpty);
      final dev = await development.availableLessonsFor(
          topicId: 'algebra', stage: 'KS3');
      expect([for (final e in dev) e.lessonId], [algebraId]);
      expect((await production.decisionFor(algebraId)).available, isFalse);
    });

    for (final suffix in ['', '/examples', '/practice']) {
      testWidgets('direct route "$suffix" is denied', (tester) async {
        LessonAvailabilityService.instance = production;
        await open(tester, '/topics/hub/lesson/$algebraId$suffix');
        await pumpUntilFound(
            tester, find.byKey(const Key('lessonUnavailableNotice')));
        expect(find.text('Solving equations: keeping both sides equal'),
            findsNothing);
        expect(records(), isEmpty);
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('de-CH says plainly the lesson is in English', (tester) async {
    await initLessonServices();
    setViewport(tester, pixel6aPortrait);
    await tester.pumpWidget(lessonApp(
        algebraRouter('/topics/hub/lesson/$algebraId'),
        locale: const Locale('de', 'CH')));
    await pumpUntilFound(
        tester, find.byKey(const ValueKey('lessonSection-substitute_verify')));
    expect(find.byKey(const Key('lessonEnglishContentNotice')), findsOneWidget);
  });
}
