import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_practice_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_screen.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/lesson_practice_resolver.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';

import 'support/lesson_test_utils.dart';

/// LC-1 practice and results against the real KS3 pack. The resolver runs
/// first in a plain test() so the pack load completes outside any widget
/// test's fake-async zone (rootBundle caches the load future).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Lesson lesson;
  late List<LessonPracticeQuestion> session0;

  test('the real resolver binds session 0 to unchanged pack records', () async {
    lesson = await LessonCatalogService.instance
        .load(lessonId, const Locale('en', 'GB'));
    session0 = await LessonPracticeResolver.resolveSession(lesson, 0);
    expect(session0.map((q) => q.item.contentRef), lesson.practice.sessions[0]);
    final session1 = await LessonPracticeResolver.resolveSession(lesson, 1);
    expect(session1.map((q) => q.item.contentRef), lesson.practice.sessions[1]);
    for (final q in [...session0, ...session1]) {
      expect(q.record['id'], q.item.sourceQuestionId);
      expect(q.record['topicId'], 'ratio_proportion');
      expect(q.question.correctIndex, q.record['answer_index']);
    }
  });

  setUp(() => initLessonServices());
  tearDown(resetLessonServices);

  testWidgets(
      'practice: select, check, explanation, results, evidence, back to '
      'lesson, practise again rotates the session', (tester) async {
    setViewport(tester, pixel6aPortrait);
    final router = lessonRouter('/topics/hub/lesson/$lessonId');
    await tester.pumpWidget(lessonApp(router));
    await pumpUntilFound(tester, find.byType(LessonScreen));
    await pumpUntilFound(tester, find.byKey(const Key('lessonPracticeButton')));
    await tapAndSettle(tester, find.byKey(const Key('lessonPracticeButton')));
    await pumpUntilFound(tester, find.byKey(const Key('lessonPracticeStem')));
    expect(find.byType(LessonPracticeScreen), findsOneWidget);

    final semantics = tester.ensureSemantics();
    final expectedCorrect = <bool>[];
    for (var i = 0; i < session0.length; i++) {
      final q = session0[i];
      expect(
          find.text('Question ${i + 1} of ${session0.length}'), findsOneWidget);
      expect(find.text(q.question.question), findsOneWidget);

      // Check is disabled until an option is chosen.
      final check = find.byKey(const Key('lessonPracticeCheckButton'));
      expect(
          tester
              .widget<FilledButton>(find.descendant(
                  of: check,
                  matching: find.byWidgetPredicate((w) => w is FilledButton)))
              .onPressed,
          isNull);

      // Answer wrongly on question 2 only.
      final choose = i == 1
          ? (q.question.correctIndex + 1) % q.question.options.length
          : q.question.correctIndex;
      expectedCorrect.add(choose == q.question.correctIndex);
      final option = find.byKey(ValueKey('lessonPracticeOption-$choose'));
      await tester.ensureVisible(option);
      await tester.tap(option);
      await tester.pump();
      final optionNode = tester.getSemantics(option);
      expect(optionNode.flagsCollection.isSelected, Tristate.isTrue);
      expect(optionNode.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      expect(optionNode.flagsCollection.isButton, isTrue);

      await tapAndSettle(tester, check);
      final feedback = find.byKey(const Key('lessonPracticeFeedback'));
      expect(feedback, findsOneWidget);
      if (choose == q.question.correctIndex) {
        expect(find.descendant(of: feedback, matching: find.text('Correct')),
            findsOneWidget);
      } else {
        final answer = q.question.options[q.question.correctIndex];
        expect(
            find.descendant(
                of: feedback,
                matching:
                    find.text('Not quite. The correct answer is $answer.')),
            findsOneWidget);
        expect(
            tester
                .getSemantics(
                    find.byKey(ValueKey('lessonPracticeOption-$choose')))
                .value,
            'Your answer');
      }
      expect(
          tester
              .getSemantics(find.byKey(
                  ValueKey('lessonPracticeOption-${q.question.correctIndex}')))
              .value,
          'Correct answer');
      // The lesson's own explanation for this exact item is shown in full.
      for (final step in q.item.explanationSteps) {
        expect(find.text(step), findsOneWidget);
      }
      await tapAndSettle(
          tester, find.byKey(const Key('lessonPracticeNextButton')));
    }
    semantics.dispose();

    expect(find.byKey(const Key('lessonPracticeResults')), findsOneWidget);
    final correct = expectedCorrect.where((c) => c).length;
    expect(find.text('$correct of ${session0.length} correct'), findsOneWidget);
    // Every objective is listed with its actual state (C-4).
    for (final o in lesson.objectives) {
      expect(find.byKey(ValueKey('lessonObjectiveEvidence-${o.id}')),
          findsOneWidget,
          reason: '${o.id} must be visible on Results');
      expect(find.text(o.text), findsOneWidget);
    }
    expect(
        find.byKey(
            const ValueKey('lessonEvidence-ks3_ratio.share-belowThreshold')),
        findsOneWidget,
        reason: '5 answers, 4 distinct correct: judged, below the threshold');
    expect(find.text('Evidence below the threshold: keep practising'),
        findsOneWidget);
    for (final id in [
      'ks3_ratio.notation',
      'ks3_ratio.simplify',
      'ks3_ratio.equivalent'
    ]) {
      expect(find.byKey(ValueKey('lessonEvidence-$id-notAssessed')),
          findsOneWidget,
          reason: '$id has no practice in this lesson');
      expect(find.byKey(ValueKey('lessonEvidenceScope-$id')), findsNothing);
    }
    expect(find.text('Not assessed: this lesson has no practice for this yet'),
        findsNWidgets(3));
    // The sharing evidence is described narrowly.
    expect(
        find.descendant(
            of: find.byKey(
                const ValueKey('lessonObjectiveEvidence-ks3_ratio.share')),
            matching: find.text(lesson.practice.evidenceScopeText)),
        findsOneWidget);
    expect(
        find.text('The threshold is at least 5 different questions right, '
            'and at least 4 of your last 5 answers right.'),
        findsOneWidget);
    expect(find.textContaining('mastered'), findsNothing);
    expect(find.textContaining('securely'), findsNothing);

    final progress = LessonProgressService.instance;
    final types = progress.evidenceForCurrentScope
        .map((e) => e['type'] as String)
        .toList();
    expect(types.where((t) => t == 'lesson_viewed'), hasLength(1));
    expect(types.where((t) => t == 'lesson_completed'), isEmpty,
        reason: 'practising straight from the lesson is not completion');
    expect(types.where((t) => t == 'practice_attempted'), hasLength(1));
    expect(types.where((t) => t == 'question_answered'),
        hasLength(session0.length));
    expect(types.where((t) => t == 'practice_session_completed'), hasLength(1));
    final answers = progress.evidenceForCurrentScope
        .where((e) => e['type'] == 'question_answered')
        .toList();
    for (var i = 0; i < answers.length; i++) {
      expect(answers[i]['contentRef'], session0[i].item.contentRef);
      expect(answers[i]['sourceQuestionId'], session0[i].item.sourceQuestionId);
      expect(
          answers[i]['result'], expectedCorrect[i] ? 'correct' : 'incorrect');
      expect(answers[i]['objectiveId'], 'ks3_ratio.share');
    }

    // Practise again: the next session is the other authored set.
    await tapAndSettle(
        tester, find.byKey(const Key('lessonPractiseAgainButton')));
    await pumpUntilFound(tester, find.byKey(const Key('lessonPracticeStem')));
    final next = lesson.practice.itemFor(lesson.practice.sessions[1].first);
    final record = session0.first.record; // sanity: a different question
    expect(next.sourceQuestionId, isNot(record['id']));
    expect(find.text('Question 1 of 5'), findsOneWidget);

    // Back returns to the lesson.
    await tapAndSettle(tester, find.byTooltip('Back'));
    await pumpUntilFound(tester, find.byType(LessonScreen));
    expect(find.byType(LessonPracticeScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'practice at 2.0x landscape with Reduce Motion: no overflow, 48 dp '
      'options, explanation reachable, nothing animating', (tester) async {
    resetLessonServices();
    await initLessonServices(prefs: {'reduce_motion': true});
    setViewport(tester, pixel6aLandscape, textScale: 2.0);
    await tester.pumpWidget(
        lessonApp(lessonRouter('/topics/hub/lesson/$lessonId/practice')));
    await pumpUntilFound(tester, find.byKey(const Key('lessonPracticeStem')));
    for (var i = 0; i < 4; i++) {
      final option = find.byKey(ValueKey('lessonPracticeOption-$i'));
      await tester.ensureVisible(option);
      await tester.pump();
      expect(tester.getSize(option).height, greaterThanOrEqualTo(48));
    }
    final first = find.byKey(const ValueKey('lessonPracticeOption-0'));
    await tester.ensureVisible(first);
    await tester.pump();
    await tester.tap(first);
    await tester.pump();
    final check = find.byKey(const Key('lessonPracticeCheckButton'));
    await tester.ensureVisible(check);
    await tester.pump();
    await tester.tap(check);
    await tester.pump();
    final explanation = find.byKey(const Key('lessonPracticeExplanation'));
    await tester.ensureVisible(explanation);
    await tester.pump();
    final next = find.byKey(const Key('lessonPracticeNextButton'));
    await tester.ensureVisible(next);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getSize(next).height, greaterThanOrEqualTo(48));
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Results at 2.0x landscape: all four objectives and their states are '
      'reachable without overflow', (tester) async {
    resetLessonServices();
    await initLessonServices(prefs: {'reduce_motion': true});
    setViewport(tester, pixel6aLandscape, textScale: 2.0);
    await tester.pumpWidget(
        lessonApp(lessonRouter('/topics/hub/lesson/$lessonId/practice')));
    final count = lesson.practice.sessions.first.length;
    for (var q = 0; q < count; q++) {
      await pumpUntilFound(tester, find.text('Question ${q + 1} of $count'));
      final option = find.byKey(const ValueKey('lessonPracticeOption-0'));
      await tester.ensureVisible(option);
      await tester.pump();
      await tester.tap(option);
      await tester.pump();
      final check = find.byKey(const Key('lessonPracticeCheckButton'));
      await tester.ensureVisible(check);
      await tester.pump();
      await tapAndSettle(tester, check);
      final next = find.byKey(const Key('lessonPracticeNextButton'));
      await tester.ensureVisible(next);
      await tester.pump();
      await tapAndSettle(tester, next);
    }
    await pumpUntilFound(
        tester, find.byKey(const Key('lessonPracticeResults')));
    for (final o in lesson.objectives) {
      final row = find.byKey(ValueKey('lessonObjectiveEvidence-${o.id}'));
      await tester.ensureVisible(row);
      await tester.pump();
      expect(row, findsOneWidget);
    }
    for (final id in [
      'ks3_ratio.notation',
      'ks3_ratio.simplify',
      'ks3_ratio.equivalent'
    ]) {
      expect(find.byKey(ValueKey('lessonEvidence-$id-notAssessed')),
          findsOneWidget);
    }
    expect(
        find.byKey(const ValueKey('lessonObjectiveEvidence-ks3_ratio.share')),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
