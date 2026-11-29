import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';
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
  late List<LessonPracticeEntry> assessment0;
  late List<LessonPracticeEntry> assessment1;

  test('the real resolver binds session 0 to unchanged pack records', () async {
    lesson = await LessonCatalogService.instance
        .load(lessonId, const Locale('en', 'GB'));
    session0 = await LessonPracticeResolver.resolveSession(lesson, 0);
    expect(session0.map((q) => q.item.contentRef), lesson.practice.sessions[0]);
    final session1 = await LessonPracticeResolver.resolveSession(lesson, 1);
    expect(session1.map((q) => q.item.contentRef), lesson.practice.sessions[1]);
    // LC-2: the first two playable sessions are original assessment ones.
    assessment0 = await LessonPracticeResolver.resolveEntries(lesson, 0);
    assessment1 = await LessonPracticeResolver.resolveEntries(lesson, 1);
    expect(
        assessment0.map((e) => e.contentRef), lesson.assessment!.sessions[0]);
    expect(
        assessment1.map((e) => e.contentRef), lesson.assessment!.sessions[1]);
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
    // The three assessment sessions come first; start at bank session 0.
    await completePracticeSessions(lesson.assessment!.sessions.length);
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
    // Every objective is listed with its actual state.
    for (final o in lesson.objectives) {
      expect(find.byKey(ValueKey('lessonObjectiveEvidence-${o.id}')),
          findsOneWidget,
          reason: '${o.id} must be visible on Results');
      expect(find.text(o.text), findsOneWidget);
    }
    // LC-2: the ten bank questions share one template, so a whole bank
    // session is one counted answer for sharing: too little to judge.
    expect(
        find.byKey(const ValueKey('lessonEvidence-ks3_ratio.share-attempted')),
        findsOneWidget);
    expect(find.text('Question types answered first time: 1 right out of 1'),
        findsOneWidget);
    for (final id in [
      'ks3_ratio.notation',
      'ks3_ratio.simplify',
      'ks3_ratio.equivalent'
    ]) {
      expect(find.byKey(ValueKey('lessonEvidence-$id-notAssessed')),
          findsOneWidget,
          reason: 'sharing answers never count for $id');
    }
    expect(find.text('Not assessed yet'), findsNWidgets(3));
    expect(
        find.byKey(const Key('lessonEvidenceThresholdText')), findsOneWidget);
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
    expect(
        progress.evidenceForCurrentScope.where((e) =>
            e['type'] == 'practice_session_completed' &&
            e['setId'] == lesson.practice.setId),
        hasLength(1));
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
      'Results at 2.0x landscape: an assessment session, typed and multiple '
      'choice, and all four objective states reachable without overflow',
      (tester) async {
    resetLessonServices();
    await initLessonServices(prefs: {'reduce_motion': true});
    setViewport(tester, pixel6aLandscape, textScale: 2.0);
    await tester.pumpWidget(
        lessonApp(lessonRouter('/topics/hub/lesson/$lessonId/practice')));
    for (var q = 0; q < assessment0.length; q++) {
      await pumpUntilFound(
          tester, find.text('Question ${q + 1} of ${assessment0.length}'));
      if (assessment0[q].isTyped) {
        final field = find.byKey(const Key('lessonPracticeTypedAnswer'));
        await tester.ensureVisible(field);
        await tester.pump();
        expect(tester.getSize(field).height, greaterThanOrEqualTo(48));
      }
      await answerAndCheck(tester, assessment0[q], correct: true);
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
      // Two different question types per objective: not enough to judge.
      expect(find.byKey(ValueKey('lessonEvidence-${o.id}-attempted')),
          findsOneWidget);
    }
    expect(find.text('Question types answered first time: 2 right out of 2'),
        findsNWidgets(4));
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'assessment journey: objective label, typed answers with labelled '
      'field, unreadable input is not marked, not-simplest feedback, Done '
      'checks, two sessions reach the threshold for every objective',
      (tester) async {
    setViewport(tester, pixel6aPortrait);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
        lessonApp(lessonRouter('/topics/hub/lesson/$lessonId/practice')));
    final pack = lesson.assessment!;
    var checkedUnreadable = false;
    var checkedNotSimplest = false;
    for (final session in [assessment0, assessment1]) {
      for (var q = 0; q < session.length; q++) {
        final entry = session[q];
        await pumpUntilFound(
            tester, find.text('Question ${q + 1} of ${session.length}'));
        expect(find.text(entry.prompt), findsOneWidget);
        expect(
            find.text('Objective: ${pack.objectiveLabels[entry.objectiveId]}'),
            findsOneWidget);
        final next = find.byKey(const Key('lessonPracticeNextButton'));
        final item = entry.assessmentItem!;
        if (entry.isTyped) {
          final field = find.byKey(const Key('lessonPracticeTypedAnswer'));
          // The field is announced with its label.
          expect(
              find.bySemanticsLabel(RegExp(RegExp.escape(entry.inputLabel!))),
              findsWidgets);
          // Check stays disabled until something is typed.
          final check = find.byKey(const Key('lessonPracticeCheckButton'));
          expect(
              tester
                  .widget<FilledButton>(find.descendant(
                      of: check,
                      matching:
                          find.byWidgetPredicate((w) => w is FilledButton)))
                  .onPressed,
              isNull);
          if (!checkedUnreadable) {
            checkedUnreadable = true;
            await tester.enterText(field, '0:5 or so');
            await tester.pump();
            await tester.ensureVisible(check);
            await tester.pump();
            await tapAndSettle(tester, check);
            expect(
                find.byKey(const Key('lessonPracticeFeedback')), findsNothing,
                reason: 'unreadable input is explained, not marked');
            expect(find.textContaining('Enter a'), findsOneWidget);
          }
          if (!checkedNotSimplest &&
              item.ratioAcceptance == RatioAcceptance.simplest) {
            checkedNotSimplest = true;
            final a = item.ratioAnswer!;
            await tester.enterText(field, '${a[0] * 2}:${a[1] * 2}');
            await tester.pump();
            // The keyboard's Done action runs Check.
            await tester.testTextInput.receiveAction(TextInputAction.done);
            await pumpUntilFound(
                tester, find.byKey(const Key('lessonPracticeFeedback')));
            expect(
                find.text('That ratio is equivalent, but it is not in its '
                    'simplest form. The answer is ${entry.answerText}.'),
                findsOneWidget);
            // This is the item's first (incorrect) answer; its group is
            // spent. Every other answer below is correct.
            await tester.ensureVisible(next);
            await tester.pump();
            await tapAndSettle(tester, next);
            continue;
          }
        }
        await answerAndCheck(tester, entry, correct: true);
        expect(
            find.descendant(
                of: find.byKey(const Key('lessonPracticeFeedback')),
                matching: find.text('Correct')),
            findsOneWidget);
        for (final step in entry.explanationSteps) {
          expect(find.text(step), findsOneWidget);
        }
        await tester.ensureVisible(next);
        await tester.pump();
        await tapAndSettle(tester, next);
      }
      await pumpUntilFound(
          tester, find.byKey(const Key('lessonPracticeResults')));
      if (identical(session, assessment0)) {
        final again = find.byKey(const Key('lessonPractiseAgainButton'));
        await tester.ensureVisible(again);
        await tester.pump();
        await tapAndSettle(tester, again);
      }
    }
    expect(checkedUnreadable, isTrue);
    expect(checkedNotSimplest, isTrue);
    // After two sessions notation, simplifying and equivalent ratios have
    // four question types each; sharing has three, because the second
    // session repeats a first-session group, which does not count again.
    // The one not-simplest answer still leaves simplifying with 3 types
    // right (including a typed one) and 3 of the last 4 right.
    for (final o in lesson.objectives) {
      expect(find.byKey(ValueKey('lessonEvidence-${o.id}-thresholdMet')),
          findsOneWidget,
          reason: o.id);
    }
    String counts(int right, int counted) =>
        'Question types answered first time: $right right out of $counted';
    for (final (id, text) in [
      ('ks3_ratio.notation', counts(4, 4)),
      ('ks3_ratio.simplify', counts(3, 4)),
      ('ks3_ratio.equivalent', counts(4, 4)),
      ('ks3_ratio.share', counts(3, 3)),
    ]) {
      expect(
          tester
              .widget<Text>(find.byKey(ValueKey('lessonEvidenceCounts-$id')))
              .data,
          text,
          reason: id);
    }
    final answers = LessonProgressService.instance.evidenceForCurrentScope
        .where((e) => e['type'] == 'question_answered')
        .toList();
    expect(answers, hasLength(assessment0.length + assessment1.length),
        reason: 'the unreadable attempt was not recorded');
    expect(answers.where((a) => a['detail'] == 'equivalent_not_simplest'),
        hasLength(1));
    for (final a in answers) {
      expect(a['itemContentVersion'], 1);
      expect(
          pack.item(a['contentRef'] as String)!.objectiveId, a['objectiveId']);
    }
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });
}
