import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_widgets.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_practice_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_worked_examples_screen.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';

import 'support/gcse_c1a_fixture.dart';
import 'support/lesson_test_utils.dart' as lesson;

/// GCSE-C1A: the proposed teaching-only shell on the real lesson screens.
///
/// Uses the placeholder fixture from `support/gcse_c1a_fixture.dart` (no
/// teaching content). With the committed configuration every lesson route
/// shows the truthful unavailable state and writes nothing. With the
/// fixture enabled for development review testing, Learn has no Practise
/// button, Worked examples ends with Finish lesson only, Finish writes only
/// view and completion progress (never an answer, session or evidence
/// record), and the direct practice route says there are no questions.
void main() {
  final id = proposedLessonId();
  final originalCatalog = LessonCatalogService.instance;
  final originalAvailability = LessonAvailabilityService.instance;

  // Committed configuration, fixture assets present in the index.
  final (defaultCatalog, defaultAvailability) = fixtureServices(
    environment: LessonBuildEnvironment.development,
    overrides: {indexAsset: indexWithFixture()},
  );
  // Fixture explicitly enabled for development review testing.
  final (reviewCatalog, reviewAvailability) = fixtureServices(
    environment: LessonBuildEnvironment.development,
    overrides: {
      indexAsset: indexWithFixture(),
      configAsset: configEnabling(LessonBuildEnvironment.development),
    },
  );

  void use(LessonCatalogService c, LessonAvailabilityService a) {
    LessonCatalogService.instance = c;
    LessonAvailabilityService.instance = a;
  }

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect((await defaultAvailability.decisionFor(id)).reason,
        LessonAvailabilityReason.notEnabled);
    expect((await reviewAvailability.decisionFor(id)).reason,
        LessonAvailabilityReason.enabledForReviewTesting);
    await reviewCatalog.load(id, const Locale('en', 'GB'));
  });
  setUp(() async {
    await lesson.initLessonServices();
  });
  tearDown(() {
    LessonCatalogService.instance = originalCatalog;
    LessonAvailabilityService.instance = originalAvailability;
    lesson.resetLessonServices();
  });

  Future<Map<String, Object?>> prefsSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    return {for (final k in prefs.getKeys()) k: prefs.get(k)};
  }

  Set<Object?> recordTypes() => LessonProgressService.instance
      .recordsFor(id)
      .map((r) => r['type'])
      .toSet();

  for (final MapEntry(key: name, value: path) in {
    'lesson': lessonPath(id),
    'worked examples': lessonExamplesPath(id),
    'practice': lessonPracticePath(id),
  }.entries) {
    testWidgets('disabled by default: the $name route is unavailable',
        (tester) async {
      use(defaultCatalog, defaultAvailability);
      lesson.setViewport(tester, lesson.pixel6aPortrait);
      final before = await prefsSnapshot();
      await tester.pumpWidget(lesson.lessonApp(lesson.lessonRouter(path)));
      await lesson.pumpUntilFound(
          tester, find.byKey(const Key('lessonUnavailableNotice')));
      expect(
          find.text('This lesson is not available right now.'), findsOneWidget);
      expect(find.textContaining(placeholder), findsNothing);
      expect(LessonProgressService.instance.recordsFor(id), isEmpty);
      expect(await prefsSnapshot(), before, reason: 'nothing is written');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('review testing: Learn → Worked examples → Finish, no Practice',
      (tester) async {
    use(reviewCatalog, reviewAvailability);
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    final keysBefore = (await prefsSnapshot()).keys.toSet();
    await tester
        .pumpWidget(lesson.lessonApp(lesson.lessonRouter(lessonPath(id))));
    await lesson.pumpUntilFound(tester, find.byType(LessonScreen));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonNoQuestionsNote')));
    expect(find.byKey(const Key('lessonPracticeButton')), findsNothing);
    expect(find.byKey(const Key('lessonReviewPendingNote')), findsWidgets);

    await lesson.tapAndSettle(
        tester, find.byKey(const Key('lessonWorkedExamplesButton')));
    await lesson.pumpUntilFound(
        tester, find.byType(LessonWorkedExamplesScreen));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonFinishButton')));
    expect(
        find.byKey(const Key('lessonFinishAndPractiseButton')), findsNothing);

    await lesson.tapAndSettle(
        tester, find.byKey(const Key('lessonFinishButton')));
    await lesson.pumpUntilGone(tester, find.byType(LessonWorkedExamplesScreen));
    expect(find.byType(LessonPracticeScreen), findsNothing);
    expect(find.byType(LessonScreen), findsOneWidget);
    expect(LessonProgressService.instance.isCompleted(id), isTrue);
    expect(recordTypes(), {'lesson_viewed', 'lesson_completed'},
        reason: 'only view and completion; never an answer or session');
    // The only key written is the lesson progress store itself (its
    // historical name is `lesson_evidence_v1_<scope>`; it holds view and
    // completion records too). Every record in it for this lesson is a
    // view or completion, checked above: no answer, session or evidence.
    final newKeys = (await prefsSnapshot()).keys.toSet().difference(keysBefore);
    // The account scope token is identity set-up, created on first use of
    // any scoped store; it holds no lesson data.
    expect(
        newKeys.every((k) =>
            k.startsWith('lesson_evidence_v1_') ||
            k == 'continue_learning_local_account_scope_token'),
        isTrue,
        reason: 'no other store is created: $newKeys');
    final stored = LessonProgressService.instance
        .recordsFor(id)
        .map((r) => r['type'] as String)
        .toList();
    expect(stored.where((t) => t != 'lesson_viewed' && t != 'lesson_completed'),
        isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('review testing: the direct practice route has no questions',
      (tester) async {
    use(reviewCatalog, reviewAvailability);
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await tester.pumpWidget(
        lesson.lessonApp(lesson.lessonRouter(lessonPracticePath(id))));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonPracticeUnavailable')));
    expect(find.textContaining('This lesson has no questions yet'),
        findsOneWidget);
    expect(find.byKey(const Key('lessonPracticeStem')), findsNothing);
    expect(recordTypes().difference({'lesson_viewed'}), isEmpty);
    expect(tester.takeException(), isNull);
  });

  for (final (name, size) in [
    ('portrait', lesson.pixel6aPortrait),
    ('landscape', lesson.pixel6aLandscape),
  ]) {
    testWidgets('2.0× text, $name: the shell lays out', (tester) async {
      use(reviewCatalog, reviewAvailability);
      lesson.setViewport(tester, size, textScale: 2.0);
      await tester
          .pumpWidget(lesson.lessonApp(lesson.lessonRouter(lessonPath(id))));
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
      expect(tester.getSize(find.byKey(const Key('lessonFinishButton'))).height,
          greaterThanOrEqualTo(48));
    });
  }
}
