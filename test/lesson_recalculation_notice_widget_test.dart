import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';

import 'support/lesson_test_utils.dart';

/// The one-time recalculation notice on lesson Results (LC-2R.A, contract
/// section 5 and 9.3), and Swiss locales receiving the pending drafts
/// rather than hard-coded English.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Lesson lesson;

  setUpAll(() async {
    lesson = await LessonCatalogService.instance
        .load(lessonId, const Locale('en', 'GB'));
    // LC-2 safety gate: decide availability outside any fake-async zone.
    await LessonAvailabilityService.instance.decisionFor(lessonId);
  });
  setUp(() => initLessonServices());
  tearDown(resetLessonServices);

  /// Ten LC-1 (lesson content v1) bank answers, all right: policy 1 met.
  Future<void> seedLc1History() async {
    final progress = LessonProgressService.instance;
    await progress.init();
    for (final item in lesson.practice!.items) {
      await progress.recordQuestionAnswered(
        lessonId: lessonId,
        contentVersion: 1,
        objectiveId: lesson.practice!.objectiveId,
        contentRef: item.contentRef,
        sourceQuestionId: item.sourceQuestionId,
        correct: true,
      );
    }
  }

  Future<void> playSession(WidgetTester tester) async {
    await pumpUntilFound(tester, find.byKey(const Key('lessonPracticeStem')));
    while (find.byKey(const Key('lessonPracticeResults')).evaluate().isEmpty) {
      await answerAndCheck(tester, entryOnScreen(tester, lesson),
          correct: true);
      await tapAndSettle(
          tester, find.byKey(const Key('lessonPracticeNextButton')));
    }
  }

  testWidgets(
      'an LC-1 learner sees the notice once: what changed, why, all answers '
      'kept, then it is acknowledged and never shown again', (tester) async {
    setViewport(tester, pixel6aPortrait);
    await seedLc1History();
    final before = LessonProgressService.instance
        .recordsFor(lessonId)
        .map((r) => Map.of(r))
        .toList();
    await tester.pumpWidget(
        lessonApp(lessonRouter('/topics/hub/lesson/$lessonId/practice')));
    await playSession(tester);

    final notice = find.byKey(const Key('lessonEvidenceNotice'));
    expect(notice, findsOneWidget);
    expect(
        find.ancestor(
            of: notice,
            matching: find.byWidgetPredicate(
                (w) => w is Semantics && w.properties.liveRegion == true)),
        findsOneWidget,
        reason: 'announced politely to screen readers');
    expect(find.text("We've updated how this lesson checks your progress."),
        findsOneWidget);
    final label = lesson.assessment!.objectiveLabels['ks3_ratio.share'];
    expect(
        tester
            .widget<Text>(find.byKey(
                const ValueKey('lessonEvidenceNoticeChange-ks3_ratio.share')))
            .data,
        '$label: was Shown so far, now Not assessed yet.');
    expect(
        find.byKey(const ValueKey('lessonEvidenceNoticeChange-'
            'ks3_ratio.notation')),
        findsNothing,
        reason: 'answers given under the new policy are not a rule change');
    expect(find.textContaining('wrong'), findsNothing);

    await tapAndSettle(
        tester, find.byKey(const Key('lessonEvidenceNoticeWhatChanged')));
    expect(
        find.text('A question counts only the first time you see it, and '
            'only without help.'),
        findsOneWidget);

    // The bank answers are history, not evidence.
    expect(
        find.text('10 earlier answers on practice questions are kept in your '
            "history. They don't count towards this objective."),
        findsOneWidget);

    final seen = LessonProgressService.instance
        .recordsFor(lessonId)
        .where((r) => r['type'] == 'evidence_policy_seen')
        .toList();
    expect(seen, hasLength(1));
    expect(seen.single['policyVersion'], 3);
    expect(seen.single['noticeShown'], isTrue);

    await tapAndSettle(
        tester, find.byKey(const Key('lessonEvidenceNoticeDismiss')));
    expect(notice, findsNothing);

    // The stored history is unchanged.
    final after = LessonProgressService.instance.recordsFor(lessonId);
    for (var i = 0; i < before.length; i++) {
      expect(after[i], before[i]);
    }

    // Another session: no second notice.
    await tapAndSettle(
        tester, find.byKey(const Key('lessonPractiseAgainButton')));
    await playSession(tester);
    expect(find.byKey(const Key('lessonEvidenceNotice')), findsNothing);
    expect(
        LessonProgressService.instance
            .recordsFor(lessonId)
            .where((r) => r['type'] == 'evidence_policy_seen'),
        hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'de-CH: the practice-only label is the pending Swiss draft, not '
      'hard-coded English', (tester) async {
    setViewport(tester, pixel6aPortrait);
    await exposeAllAssessmentItems(lesson);
    await tester.pumpWidget(lessonApp(
        lessonRouter('/topics/hub/lesson/$lessonId/practice'),
        locale: const Locale('de', 'CH')));
    await pumpUntilFound(
        tester, find.byKey(const Key('lessonPracticeOnlySession')));
    expect(find.text('Übungssitzung: Diese Aufgaben zählen für kein Lernziel.'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
