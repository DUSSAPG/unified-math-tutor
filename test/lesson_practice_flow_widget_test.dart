import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_practice_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_screen.dart';
import 'package:unified_math_tutor/services/evidence/lesson_evidence_v3.dart';
import 'package:unified_math_tutor/services/evidence/lesson_session_composer.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/lesson_practice_resolver.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';

import 'support/lesson_test_utils.dart';

/// Lesson practice and results against the real KS3 lesson and pack, under
/// evidence policy 3 (LC-2R.A): composed sessions, exposure recorded before
/// a question can be answered, resume instead of a fresh session, the bank
/// as practice only. The resolver runs first in a plain test() so the pack
/// load completes outside any widget test's fake-async zone (rootBundle
/// caches the load future).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Lesson lesson;
  late List<LessonPracticeQuestion> bank0;
  late List<LessonPracticeQuestion> bank1;
  // LC-2 safety gate: decide availability outside any fake-async zone too.
  setUpAll(() => LessonAvailabilityService.instance.decisionFor(lessonId));

  test(
      'the real resolver binds the bank sessions to unchanged pack records, '
      'and the pack declares policy 3 with its registry', () async {
    lesson = await LessonCatalogService.instance
        .load(lessonId, const Locale('en', 'GB'));
    bank0 = await LessonPracticeResolver.resolveSession(lesson, 0);
    expect(bank0.map((q) => q.item.contentRef), lesson.practice!.sessions[0]);
    bank1 = await LessonPracticeResolver.resolveSession(lesson, 1);
    expect(bank1.map((q) => q.item.contentRef), lesson.practice!.sessions[1]);
    for (final q in [...bank0, ...bank1]) {
      expect(q.record['id'], q.item.sourceQuestionId);
      expect(q.record['topicId'], 'ratio_proportion');
      expect(q.question.correctIndex, q.record['answer_index']);
    }
    expect(lesson.evidencePolicyVersion, 3);
    expect(lesson.assessment!.structureRegistry, isNotNull);
    expect(lesson.practice!.evidenceRole, LessonEvidenceRole.practiceOnly);
  });

  setUp(() => initLessonServices());
  tearDown(resetLessonServices);

  List<Map<String, dynamic>> records() =>
      LessonProgressService.instance.recordsFor(lessonId);

  Future<void> answerCurrent(WidgetTester tester,
      {required bool correct}) async {
    final entry = entryOnScreen(tester, lesson, bank: [...bank0, ...bank1]);
    await answerAndCheck(tester, entry, correct: correct);
    final next = find.byKey(const Key('lessonPracticeNextButton'));
    await tester.ensureVisible(next);
    await tester.pump();
    await tapAndSettle(tester, next);
  }

  testWidgets(
      'nothing fresh left: the bank is played as labelled practice only, '
      'never counts, keeps its history, and practise again rotates it',
      (tester) async {
    setViewport(tester, pixel6aPortrait);
    await exposeAllAssessmentItems(lesson);
    final router = lessonRouter('/topics/hub/lesson/$lessonId');
    await tester.pumpWidget(lessonApp(router));
    await pumpUntilFound(tester, find.byType(LessonScreen));
    await pumpUntilFound(tester, find.byKey(const Key('lessonPracticeButton')));
    await tapAndSettle(tester, find.byKey(const Key('lessonPracticeButton')));
    await pumpUntilFound(tester, find.byKey(const Key('lessonPracticeStem')));
    expect(find.byType(LessonPracticeScreen), findsOneWidget);
    expect(find.byKey(const Key('lessonPracticeOnlySession')), findsOneWidget);
    expect(
        find.text("Practice session: these questions don't count towards any "
            'objective.'),
        findsOneWidget);

    final semantics = tester.ensureSemantics();
    final expectedCorrect = <bool>[];
    for (var i = 0; i < bank0.length; i++) {
      final q = bank0[i];
      expect(find.text('Question ${i + 1} of ${bank0.length}'), findsOneWidget);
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
      for (final step in q.item.explanationSteps) {
        expect(find.text(step), findsOneWidget);
      }
      await tapAndSettle(
          tester, find.byKey(const Key('lessonPracticeNextButton')));
    }
    semantics.dispose();

    expect(find.byKey(const Key('lessonPracticeResults')), findsOneWidget);
    final correct = expectedCorrect.where((c) => c).length;
    expect(find.text('$correct of ${bank0.length} correct'), findsOneWidget);
    for (final o in lesson.objectives) {
      expect(find.byKey(ValueKey('lessonObjectiveEvidence-${o.id}')),
          findsOneWidget,
          reason: '${o.id} must be visible on Results');
      expect(find.text(o.text), findsOneWidget);
      // Bank answers never count, and every item has been seen: practice
      // cannot change any state, and the app must say so.
      expect(find.byKey(ValueKey('lessonEvidence-${o.id}-notAssessed')),
          findsOneWidget,
          reason: o.id);
      expect(
          find.byKey(
              ValueKey('lessonEvidenceAvailability-${o.id}-noneRemaining')),
          findsOneWidget,
          reason: o.id);
    }
    expect(find.text('Not assessed yet'), findsNWidgets(4));
    expect(find.textContaining('keep practising'), findsNothing);
    expect(
        find.text('${bank0.length} earlier answers on practice questions are '
            "kept in your history. They don't count towards this objective."),
        findsOneWidget);
    expect(
        find.byKey(const Key('lessonEvidenceThresholdText')), findsOneWidget);
    expect(find.byKey(const Key('lessonEvidenceNotice')), findsNothing,
        reason: 'no answers from before policy 3: nothing to recalculate');
    expect(find.textContaining('mastered'), findsNothing);
    expect(find.textContaining('securely'), findsNothing);

    final types = records().map((e) => e['type'] as String).toList();
    expect(types.where((t) => t == 'lesson_viewed'), hasLength(1));
    expect(types.where((t) => t == 'lesson_completed'), isEmpty,
        reason: 'practising straight from the lesson is not completion');
    expect(types.where((t) => t == 'practice_attempted'), hasLength(1));
    expect(types.where((t) => t == 'assessment_session_started'), hasLength(1));
    expect(
        types.where((t) => t == 'question_answered'), hasLength(bank0.length));
    final started =
        records().firstWhere((r) => r['type'] == 'assessment_session_started');
    expect(started['sessionKind'], 'practice_only');
    expect(started['setId'], lesson.practice!.setId);
    expect(
        records().where((e) =>
            e['type'] == 'practice_session_completed' &&
            e['setId'] == lesson.practice!.setId &&
            e['sessionInstanceId'] == started['sessionInstanceId']),
        hasLength(1));
    final answers =
        records().where((e) => e['type'] == 'question_answered').toList();
    for (var i = 0; i < answers.length; i++) {
      expect(answers[i]['contentRef'], bank0[i].item.contentRef);
      expect(answers[i]['sourceQuestionId'], bank0[i].item.sourceQuestionId);
      expect(
          answers[i]['result'], expectedCorrect[i] ? 'correct' : 'incorrect');
      expect(answers[i]['objectiveId'], 'ks3_ratio.share');
    }

    // Practise again: the next bank session is the other authored set.
    await tapAndSettle(
        tester, find.byKey(const Key('lessonPractiseAgainButton')));
    await pumpUntilFound(tester, find.byKey(const Key('lessonPracticeStem')));
    expect(find.text(bank1.first.question.question), findsOneWidget);
    expect(find.text('Question 1 of ${bank1.length}'), findsOneWidget);
    expect(find.byKey(const Key('lessonPracticeOnlySession')), findsOneWidget);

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
    // The composer's first item is multiple choice with four options.
    expect(entryOnScreen(tester, lesson).format,
        LessonAnswerFormat.multipleChoice);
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
      'Results at 2.0x landscape: one composed session, typed and multiple '
      'choice, every objective row and its lines reachable without overflow',
      (tester) async {
    resetLessonServices();
    await initLessonServices(prefs: {'reduce_motion': true});
    setViewport(tester, pixel6aLandscape, textScale: 2.0);
    await tester.pumpWidget(
        lessonApp(lessonRouter('/topics/hub/lesson/$lessonId/practice')));
    await pumpUntilFound(tester, find.byKey(const Key('lessonPracticeStem')));
    final total = (records().firstWhere(
            (r) => r['type'] == 'assessment_session_started')['refs'] as List)
        .length;
    expect(total, 8, reason: 'two items for each of the four objectives');
    var typed = 0;
    for (var q = 0; q < total; q++) {
      await pumpUntilFound(tester, find.text('Question ${q + 1} of $total'));
      final entry = entryOnScreen(tester, lesson);
      if (entry.isTyped) {
        typed++;
        final field = find.byKey(const Key('lessonPracticeTypedAnswer'));
        await tester.ensureVisible(field);
        await tester.pump();
        expect(tester.getSize(field).height, greaterThanOrEqualTo(48));
      }
      await answerCurrent(tester, correct: true);
    }
    expect(typed, 4, reason: 'one typed item per objective');
    await pumpUntilFound(
        tester, find.byKey(const Key('lessonPracticeResults')));
    for (final o in lesson.objectives) {
      final row = find.byKey(ValueKey('lessonObjectiveEvidence-${o.id}'));
      await tester.ensureVisible(row);
      await tester.pump();
      expect(row, findsOneWidget);
      // Two different structures per objective: not enough to judge.
      expect(find.byKey(ValueKey('lessonEvidence-${o.id}-attempted')),
          findsOneWidget);
      expect(
          find.byKey(
              ValueKey('lessonEvidenceAvailability-${o.id}-availableNow')),
          findsOneWidget);
    }
    expect(find.text('Started: not enough evidence yet'), findsNWidgets(4));
    expect(
        find.text('Your counted answers cover 2 of the 3 kinds of question '
            'needed.'),
        findsNWidgets(4));
    expect(find.text('Kinds of question answered correctly: 2 of 2 tried'),
        findsNWidgets(4));
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'assessment journey: objective label, labelled typed field, unreadable '
      'input is not marked, not-simplest feedback, Done checks; two composed '
      'sessions meet the threshold for every objective, simplifying through '
      'a fresh typed recovery variant', (tester) async {
    setViewport(tester, pixel6aPortrait);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
        lessonApp(lessonRouter('/topics/hub/lesson/$lessonId/practice')));
    final pack = lesson.assessment!;
    var checkedUnreadable = false;
    var checkedNotSimplest = false;
    for (var session = 0; session < 2; session++) {
      await pumpUntilFound(tester, find.byKey(const Key('lessonPracticeStem')));
      final starts = records()
          .where((r) => r['type'] == 'assessment_session_started')
          .toList();
      expect(starts, hasLength(session + 1));
      expect(starts.last['sessionKind'], 'assessment');
      final refs = (starts.last['refs'] as List).cast<String>();
      // A8: no two items of a session share a structure or an answer.
      final items = [for (final r in refs) pack.item(r)!];
      expect(items.map((i) => i.structureId).toSet(), hasLength(refs.length));
      expect(items.map((i) => i.answerValue).toSet(), hasLength(refs.length));
      for (var q = 0; q < refs.length; q++) {
        await pumpUntilFound(
            tester, find.text('Question ${q + 1} of ${refs.length}'));
        final entry = entryOnScreen(tester, lesson);
        expect(entry.contentRef, refs[q]);
        // Exposure was recorded before the question could be answered.
        expect(
            records().where((r) =>
                r['type'] == 'item_presented' &&
                r['contentRef'] == entry.contentRef &&
                r['sessionInstanceId'] == starts.last['sessionInstanceId']),
            hasLength(1));
        expect(
            find.text('Objective: ${pack.objectiveLabels[entry.objectiveId]}'),
            findsOneWidget);
        final next = find.byKey(const Key('lessonPracticeNextButton'));
        final item = entry.assessmentItem!;
        if (entry.isTyped) {
          final field = find.byKey(const Key('lessonPracticeTypedAnswer'));
          expect(
              find.bySemanticsLabel(RegExp(RegExp.escape(entry.inputLabel!))),
              findsWidgets);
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
            expect(find.textContaining("We can't read that as a ratio"),
                findsOneWidget);
          }
          if (!checkedNotSimplest &&
              item.ratioAcceptance == RatioAcceptance.simplest) {
            checkedNotSimplest = true;
            expect(item.structureId, 'ks3_ratio.simplify.units_then_simplify');
            final a = item.ratioAnswer!;
            await tester.enterText(field, '${a[0] * 2}:${a[1] * 2}');
            await tester.pump();
            await tester.testTextInput.receiveAction(TextInputAction.done);
            await pumpUntilFound(
                tester, find.byKey(const Key('lessonPracticeFeedback')));
            expect(
                find.text('That ratio is equivalent, but it is not in its '
                    'simplest form. The answer is ${entry.answerText}.'),
                findsOneWidget);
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
      if (session == 0) {
        // Units-then-simplify failed. LC-2R.B gave it fresh typed variants,
        // so recovery is reachable and new questions are ready (on the LC-2
        // pool its only fresh variant was multiple choice: noneRemaining).
        expect(
            find.byKey(const ValueKey('lessonEvidenceAvailability-'
                'ks3_ratio.simplify-availableNow')),
            findsOneWidget);
        expect(
            find.byKey(const ValueKey('lessonEvidenceAvailability-'
                'ks3_ratio.notation-availableNow')),
            findsOneWidget);
        final again = find.byKey(const Key('lessonPractiseAgainButton'));
        await tester.ensureVisible(again);
        await tester.pump();
        await tapAndSettle(tester, again);
      }
    }
    expect(checkedUnreadable, isTrue);
    expect(checkedNotSimplest, isTrue);
    // Notation, equivalent ratios and sharing: four structures each, two
    // typed, two sessions, last four right.
    for (final id in [
      'ks3_ratio.notation',
      'ks3_ratio.equivalent',
      'ks3_ratio.share'
    ]) {
      expect(find.byKey(ValueKey('lessonEvidence-$id-thresholdMet')),
          findsOneWidget,
          reason: id);
      expect(
          tester
              .widget<Text>(find.byKey(ValueKey('lessonEvidenceDetail-$id')))
              .data,
          'You answered 4 different kinds of question correctly on your first '
          'try, across 2 sessions. This is a check on your answers so far, '
          'not a final grade.',
          reason: id);
    }
    // Simplifying: units-then-simplify failed once. The composer put its
    // fresh typed variant first in session 2 (LC-2R.B, simplify_09), one
    // typed answer recovered it, and three structures were reached. On the
    // LC-2 pool this objective could not get there (engine tests cover
    // that with the LC-2 pool fixture).
    expect(
        find.byKey(const ValueKey('lessonEvidence-ks3_ratio.simplify-'
            'thresholdMet')),
        findsOneWidget);
    expect(
        tester
            .widget<Text>(find.byKey(
                const ValueKey('lessonEvidenceDetail-ks3_ratio.simplify')))
            .data,
        'You answered 3 different kinds of question correctly on your first '
        'try, across 2 sessions. This is a check on your answers so far, '
        'not a final grade.');
    expect(
        tester
            .widget<Text>(
                find.byKey(const ValueKey('lessonEvidenceStructureCounts-'
                    'ks3_ratio.simplify')))
            .data,
        'Kinds of question answered correctly: 3 of 3 tried');
    final s2 = (records()
            .where((r) => r['type'] == 'assessment_session_started')
            .last['refs'] as List)
        .cast<String>();
    expect(s2.firstWhere((r) => r.contains('.simplify_')),
        '${pack.packId}.simplify_09',
        reason: 'the recovery variant comes first and is typed');
    expect(pack.item('${pack.packId}.simplify_09')!.structureId,
        'ks3_ratio.simplify.units_then_simplify');
    // LC-2R.C wording (was "Threshold met for now"); one per objective.
    expect(find.text('Shown so far'), findsNWidgets(4));

    final all = records();
    final answers = all.where((e) => e['type'] == 'question_answered').toList();
    expect(answers, hasLength(16),
        reason: 'the unreadable attempt was not recorded');
    expect(answers.where((a) => a['detail'] == 'equivalent_not_simplest'),
        hasLength(1));
    for (final a in answers) {
      final item = pack.item(a['contentRef'] as String)!;
      expect(a['itemContentVersion'], item.contentVersion);
      expect(item.objectiveId, a['objectiveId']);
      expect(a['sessionInstanceId'], isA<String>());
      expect(a['exposureKey'], item.exposureKey);
      expect(a['structureId'], item.structureId);
      expect(a['assistance'], 'none');
      expect(a['evidencePolicyVersion'], 3);
      // Every answer follows its own presentation in the same session.
      final answeredAt = all.indexOf(a);
      final presentedAt = all.indexWhere((r) =>
          r['type'] == 'item_presented' &&
          r['contentRef'] == a['contentRef'] &&
          r['sessionInstanceId'] == a['sessionInstanceId']);
      expect(presentedAt, inInclusiveRange(0, answeredAt - 1));
    }
    // No item was offered twice.
    expect(answers.map((a) => a['contentRef']).toSet(), hasLength(16));
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'leaving mid-session and coming back resumes the same session: no new '
      'session, no fresh opportunity, answers kept', (tester) async {
    setViewport(tester, pixel6aPortrait);
    await tester
        .pumpWidget(lessonApp(lessonRouter('/topics/hub/lesson/$lessonId')));
    await pumpUntilFound(tester, find.byKey(const Key('lessonPracticeButton')));
    await tapAndSettle(tester, find.byKey(const Key('lessonPracticeButton')));
    await pumpUntilFound(tester, find.text('Question 1 of 8'));
    await answerCurrent(tester, correct: true);
    await pumpUntilFound(tester, find.text('Question 2 of 8'));
    final second = entryOnScreen(tester, lesson);

    // Leave without answering question 2, then come back.
    await tapAndSettle(tester, find.byTooltip('Back'));
    await pumpUntilFound(tester, find.byType(LessonScreen));
    await tapAndSettle(tester, find.byKey(const Key('lessonPracticeButton')));
    await pumpUntilFound(tester, find.text('Question 2 of 8'));
    expect(entryOnScreen(tester, lesson).contentRef, second.contentRef);

    final all = records();
    final starts =
        all.where((r) => r['type'] == 'assessment_session_started').toList();
    expect(starts, hasLength(1), reason: 're-entry resumes, never recomposes');
    final open = findOpenLessonSession(lessonId, all)!;
    expect(open.sessionInstanceId, starts.single['sessionInstanceId']);
    expect(open.answered, hasLength(1));
    expect(
        all.where((r) =>
            r['type'] == 'item_presented' &&
            r['contentRef'] == second.contentRef),
        hasLength(2),
        reason: 'shown before leaving and again on return');

    // Answering it now is stored but is not a fresh opportunity.
    await answerCurrent(tester, correct: true);
    final ledger = EvidenceLedger.build(lesson, records());
    expect(ledger.counted.map((a) => a.contentRef),
        isNot(contains(second.contentRef)));
    expect(ledger.counted, hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'LC-2R.B R-8: feedback only after Check; a typed answer with a unit '
      'shows its own hint, explains a wrong unit without marking it, and '
      'accepts the number with its unit', (tester) async {
    setViewport(tester, pixel6aPortrait, textScale: 1.3);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
        lessonApp(lessonRouter('/topics/hub/lesson/$lessonId/practice')));
    const target = 'lc2_ks3_ratio_assessment.equivalent_02';
    for (var q = 1; q <= 8; q++) {
      await pumpUntilFound(tester, find.text('Question $q of 8'));
      expect(find.byKey(const Key('lessonPracticeFeedback')), findsNothing,
          reason: 'no correctness shown before Check');
      final entry = entryOnScreen(tester, lesson);
      if (entry.contentRef == target) break;
      await answerCurrent(tester, correct: true);
      expect(q, lessThan(8), reason: '$target is in the first session');
    }
    final entry = entryOnScreen(tester, lesson);
    expect(entry.inputHint, isNotNull);
    expect(entry.inputHint, contains('g'));
    final field = find.byKey(const Key('lessonPracticeTypedAnswer'));
    await tester.ensureVisible(field);
    await tester.pump();
    expect(find.text(entry.inputHint!), findsOneWidget);
    expect(tester.getSize(field).height, greaterThanOrEqualTo(48));

    // A money sign on a grams question: explained, not marked, not stored.
    await tester.enterText(field, '£20');
    await tester.pump();
    final check = find.byKey(const Key('lessonPracticeCheckButton'));
    await tester.ensureVisible(check);
    await tester.pump();
    await tapAndSettle(tester, check);
    expect(find.byKey(const Key('lessonPracticeFeedback')), findsNothing);
    expect(find.text(entry.invalidAnswerHint!), findsOneWidget);
    expect(
        records().where((r) =>
            r['type'] == 'question_answered' && r['contentRef'] == target),
        isEmpty);

    // The number with the item's own unit is marked correct.
    await tester.enterText(field, '20 g');
    await tester.pump();
    await tester.ensureVisible(check);
    await tester.pump();
    await tapAndSettle(tester, check);
    expect(
        find.descendant(
            of: find.byKey(const Key('lessonPracticeFeedback')),
            matching: find.text('Correct')),
        findsOneWidget);
    final stored = records().singleWhere(
        (r) => r['type'] == 'question_answered' && r['contentRef'] == target);
    expect(stored['result'], 'correct');
    expect(stored['answerFormat'], 'integer');
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'LC-2R.C C-4/C-2: a decimal typed answer is marked and recorded, not '
      'a free retry; a unit field gets a text keyboard; no option reveals '
      'the answer before Check', (tester) async {
    setViewport(tester, pixel6aPortrait);
    await tester.pumpWidget(
        lessonApp(lessonRouter('/topics/hub/lesson/$lessonId/practice')));
    const target = 'lc2_ks3_ratio_assessment.equivalent_02';
    for (var q = 1; q <= 8; q++) {
      await pumpUntilFound(tester, find.text('Question $q of 8'));
      final entry = entryOnScreen(tester, lesson);
      if (!entry.isTyped) {
        // C-2: the shown options are the item's display order, and nothing
        // marks the correct one before Check.
        final item = entry.assessmentItem!;
        expect(entry.options, item.displayOptionLabels);
        expect(find.text('Correct answer'), findsNothing);
        expect(find.text('Your answer'), findsNothing);
      }
      if (entry.contentRef == target) break;
      await answerCurrent(tester, correct: true);
      expect(q, lessThan(8), reason: '$target is in the first session');
    }
    final field = find.byKey(const Key('lessonPracticeTypedAnswer'));
    await tester.ensureVisible(field);
    await tester.pump();
    expect(tester.widget<TextField>(field).keyboardType, TextInputType.text,
        reason: 'R-8 promises the unit can be typed');

    await tester.enterText(field, '20.5 g');
    await tester.pump();
    final check = find.byKey(const Key('lessonPracticeCheckButton'));
    await tester.ensureVisible(check);
    await tester.pump();
    await tapAndSettle(tester, check);
    expect(
        find.descendant(
            of: find.byKey(const Key('lessonPracticeFeedback')),
            matching: find.text('Not quite. The correct answer is 20 g.')),
        findsOneWidget);
    final stored = records().singleWhere(
        (r) => r['type'] == 'question_answered' && r['contentRef'] == target);
    expect(stored['result'], 'incorrect');
    expect(stored['detail'], 'non_integer');
    expect(stored['inputContractVersion'], 2);
    expect(tester.takeException(), isNull);
  });
}
