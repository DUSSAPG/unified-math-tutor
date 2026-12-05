import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';

import 'support/lesson_test_utils.dart';

/// GCSE-F1B: lesson Results opens normally when the store holds an
/// unreadable acknowledgement (here `policyVersion: 0`, which before F1B
/// made Results' initState throw on every visit). The record is kept, the
/// contract's inference decides the notice, and the current policy's
/// acknowledgement is appended once. Synthetic records only.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Lesson lesson;

  setUpAll(() async {
    lesson = await LessonCatalogService.instance
        .load(lessonId, const Locale('en', 'GB'));
    await LessonAvailabilityService.instance.decisionFor(lessonId);
  });
  setUp(() => initLessonServices());
  tearDown(resetLessonServices);

  Future<void> playSession(WidgetTester tester) async {
    await pumpUntilFound(tester, find.byKey(const Key('lessonPracticeStem')));
    while (find.byKey(const Key('lessonPracticeResults')).evaluate().isEmpty) {
      await answerAndCheck(tester, entryOnScreen(tester, lesson),
          correct: true);
      await tapAndSettle(
          tester, find.byKey(const Key('lessonPracticeNextButton')));
    }
  }

  for (final bad in [0, -1]) {
    testWidgets('policyVersion $bad: Results opens, record kept, no crash',
        (tester) async {
      setViewport(tester, pixel6aPortrait);
      final progress = LessonProgressService.instance;
      await progress.init();
      // LC-1 history (policy 1 met) plus one unreadable acknowledgement.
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
      await progress.recordEvidencePolicySeen(
        lessonId: lessonId,
        contentVersion: lesson.contentVersion,
        policyVersion: bad,
        changed: false,
      );
      final before = progress.recordsFor(lessonId).map(Map.of).toList();

      await tester.pumpWidget(
          lessonApp(lessonRouter('/topics/hub/lesson/$lessonId/practice')));
      await playSession(tester);

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('lessonPracticeResults')), findsOneWidget);
      // The unreadable record is ignored, so the LC-1 learner gets the
      // same one-time notice as one with no acknowledgement at all.
      expect(find.byKey(const Key('lessonEvidenceNotice')), findsOneWidget);

      final after = progress.recordsFor(lessonId);
      for (var i = 0; i < before.length; i++) {
        expect(after[i], before[i], reason: 'stored history unchanged');
      }
      final seen = after
          .where((r) => r['type'] == 'evidence_policy_seen')
          .map((r) => r['policyVersion'])
          .toList();
      expect(seen, [bad, 3]);

      // Another session: acknowledged, no second notice, still no crash.
      await tapAndSettle(
          tester, find.byKey(const Key('lessonPractiseAgainButton')));
      await playSession(tester);
      expect(find.byKey(const Key('lessonEvidenceNotice')), findsNothing);
      expect(
          progress
              .recordsFor(lessonId)
              .where((r) => r['type'] == 'evidence_policy_seen'),
          hasLength(2));
      expect(tester.takeException(), isNull);
    });
  }
}
