import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';
import 'package:unified_math_tutor/services/evidence/lesson_evidence_policy.dart';
import 'package:unified_math_tutor/services/evidence/lesson_evidence_v3.dart';
import 'package:unified_math_tutor/services/evidence/lesson_session_composer.dart';
import 'package:unified_math_tutor/services/lesson_objective_evidence.dart';

import 'support/evidence_records.dart';
import 'support/lesson_fixture.dart';

/// Policy 3 (LC-2R.A) over synthetic records: the eight contract scenarios
/// (LC2R_OBJECTIVE_EVIDENCE_CONTRACT.md section 12) plus restart, re-entry,
/// revealed answers, wording-only and number revisions, retirement and
/// exhausted content. Pure: no widgets, no storage.
const _notation = 'ks3_ratio.notation';
const _simplify = 'ks3_ratio.simplify';
const _equivalent = 'ks3_ratio.equivalent';
const _share = 'ks3_ratio.share';

void main() {
  late Lesson lesson;
  setUpAll(() => lesson = bindRatioLesson());

  ObjectiveEvidenceV3 v3(EvidenceRecords r, String objectiveId, [Lesson? l]) =>
      evaluateObjectiveV3(
        lesson: l ?? lesson,
        ledger: EvidenceLedger.build(l ?? lesson, r.records),
        objectiveId: objectiveId,
      );

  ObjectiveEvidenceState v2(EvidenceRecords r, String objectiveId) =>
      objectiveStateUnder(
        policyVersion: 2,
        lesson: lesson,
        objectiveId: objectiveId,
        records: r.records,
        ratioFoundationsRecords: r.ratioFoundations,
      );

  group('contract scenarios', () {
    test('1. succeeds first time (sharing): threshold met in two sessions', () {
      final r = EvidenceRecords(lesson);
      final s1 = r.session();
      r.answer(s1, 'share_02', true);
      r.answer(s1, 'share_05', true);
      r.complete(s1);
      var e = v3(r, _share);
      expect(e.state, ObjectiveEvidenceState.attempted);
      expect(e.availability, ObjectiveAvailability.availableNow);
      final s2 = r.session();
      r.answer(s2, 'share_04', true);
      r.answer(s2, 'share_03', true);
      e = v3(r, _share);
      expect(e.state, ObjectiveEvidenceState.thresholdMet);
      expect(e.availability, isNull);
      expect(e.check.demonstrated, hasLength(4));
      expect(e.check.typedDemonstrated, 2);
      expect(e.check.sessions, 2);
      expect(e.check.recentCorrect, 4);
    });

    test(
        '2. fails two early, recovers with fresh typed variants (simplifying); '
        'policy 2 stays stuck (R-3)', () {
      final r = EvidenceRecords(lesson);
      final s1 = r.session();
      r.answer(s1, 'simplify_01', false);
      r.answer(s1, 'simplify_04', false);
      r.complete(s1);
      expect(v3(r, _simplify).state, ObjectiveEvidenceState.attempted);
      final s2 = r.session();
      r.answer(s2, 'simplify_06', true);
      r.complete(s2);
      var e = v3(r, _simplify);
      expect(e.state, ObjectiveEvidenceState.developing);
      expect(e.availability, ObjectiveAvailability.availableNow);
      expect(e.check.demonstrated, {'ks3_ratio.simplify.identify_simplest'});
      final s3 = r.session();
      r.answer(s3, 'simplify_02', true);
      r.answer(s3, 'simplify_05', true);
      e = v3(r, _simplify);
      expect(e.state, ObjectiveEvidenceState.thresholdMet);
      expect(e.check.recentCorrect, 3, reason: 'last four: ✗ ✓ ✓ ✓');
      expect(v2(r, _simplify), ObjectiveEvidenceState.developing);
    });

    test(
        '3. a memorised repeat is not fresh; on the LC-2 pool the honest '
        'result is none remaining, on the LC-2R.B pool recovery is offered '
        '(simplifying)', () {
      final thin = bindRatioLessonLc2Pool();
      final r = EvidenceRecords(lesson);
      final s1 = r.session();
      r.answer(s1, 'simplify_01', false);
      r.complete(s1);
      final s2 = r.session();
      r.answer(s2, 'simplify_01', true); // seen before: practice only
      r.answer(s2, 'simplify_03', true); // fresh, typed: recovers H
      r.answer(s2, 'simplify_04', true);
      r.answer(s2, 'simplify_06', false);
      final ledger = EvidenceLedger.build(lesson, r.records);
      expect(
          ledger.counted
              .where((a) => a.contentRef == EvidenceRecords.ref('simplify_01'))
              .map((a) => a.correct),
          [false],
          reason: 'only the first, fresh answer counts');
      // R-7: simplify_03 no longer shares simplify_01's answer, so its
      // recovery is not a memorised 2:3.
      expect(
          lesson.assessment!
              .item(EvidenceRecords.ref('simplify_03'))!
              .answerValue,
          isNot(lesson.assessment!
              .item(EvidenceRecords.ref('simplify_01'))!
              .answerValue));
      for (final l in [thin, lesson]) {
        final e = v3(r, _simplify, l);
        expect(e.check.demonstrated, {
          'ks3_ratio.simplify.hcf_divide',
          'ks3_ratio.simplify.units_then_simplify',
        });
        expect(e.state, ObjectiveEvidenceState.developing);
      }
      expect(v3(r, _simplify, thin).availability,
          ObjectiveAvailability.noneRemaining,
          reason: 'LC-2: identify-simplest had one item, already answered');
      expect(v3(r, _simplify).availability, ObjectiveAvailability.availableNow,
          reason: 'LC-2R.B: identify-simplest has three fresh variants');
    });

    test(
        '4. hinted Ratio Foundations work never counts; a hinted lesson '
        'answer is stored, exposed and excluded (equivalent)', () {
      final r = EvidenceRecords(lesson);
      r.ratioFoundationsAttempt(2, true); // hint shown, not recorded (R-4)
      r.ratioFoundationsAttempt(3, true);
      final s1 = r.session();
      r.answer(s1, 'equivalent_02', true);
      r.complete(s1);
      var e = v3(r, _equivalent);
      expect(e.state, ObjectiveEvidenceState.attempted);
      expect(e.availability, ObjectiveAvailability.availableNow);
      expect(v2(r, _equivalent), ObjectiveEvidenceState.thresholdMet,
          reason: 'policy 2 still counts both rungs (its history is kept)');
      final s2 = r.session();
      r.answer(s2, 'equivalent_01', true, assistance: 'hint_before_answer');
      final ledger = EvidenceLedger.build(lesson, r.records);
      expect(ledger.counted, hasLength(1));
      expect(ledger.freshItems(lesson, _equivalent).map((i) => i.id),
          isNot(contains(EvidenceRecords.ref('equivalent_01'))));
      e = v3(r, _equivalent);
      expect(e.state, ObjectiveEvidenceState.attempted);
    });

    test('5. one reasoning structure is never three kinds of question', () {
      final r = EvidenceRecords(lesson);
      final s1 = r.session();
      r.answer(s1, 'equivalent_02', true);
      r.answer(s1, 'equivalent_06', true);
      r.complete(s1);
      final s2 = r.session();
      r.answer(s2, 'equivalent_03', true);
      r.ratioFoundationsAttempt(2, true);
      r.ratioFoundationsAttempt(3, true);
      final e = v3(r, _equivalent);
      expect(e.check.structuresAttempted, 1);
      expect(e.state, ObjectiveEvidenceState.attempted);
      expect(e.availability, ObjectiveAvailability.availableNow);
      expect(v2(r, _equivalent), ObjectiveEvidenceState.thresholdMet);
    });

    test(
        '6. old bank answers: practice only, history kept byte for byte, '
        'policy 1 met, policy 2 attempted, policy 3 not assessed', () {
      final r = EvidenceRecords(lesson);
      for (var i = 0; i < 10; i++) {
        r.bankAnswer(i, true);
        if (i == 4 || i == 9) r.bankSessionCompleted();
      }
      final before = jsonEncode(r.records);
      final e = v3(r, _share);
      expect(e.state, ObjectiveEvidenceState.notAssessed);
      expect(e.availability, ObjectiveAvailability.availableNow);
      expect(EvidenceLedger.build(lesson, r.records).bankAnswers, 10);
      for (final (policy, state) in [
        (1, ObjectiveEvidenceState.thresholdMet),
        (2, ObjectiveEvidenceState.attempted),
        (3, ObjectiveEvidenceState.notAssessed),
      ]) {
        expect(
            objectiveStateUnder(
                policyVersion: policy,
                lesson: lesson,
                objectiveId: _share,
                records: r.records),
            state,
            reason: 'policy $policy');
      }
      final ack =
          pendingPolicyAcknowledgement(lesson: lesson, records: r.records)!;
      expect(ack.fromVersion, 1);
      expect(ack.changes.map((c) => (c.objectiveId, c.before, c.after)), [
        (
          _share,
          ObjectiveEvidenceState.thresholdMet,
          ObjectiveEvidenceState.notAssessed
        ),
      ]);
      expect(jsonEncode(r.records), before, reason: 'never rewritten');
    });

    test(
        '7. returns after a policy change: recalculated to attempted with a '
        'notice, never "check again" (D-6); later sessions meet it', () {
      final r = EvidenceRecords(lesson);
      r.ratioFoundationsAttempt(2, true);
      r.legacySession();
      r.legacyAnswer('equivalent_02', true);
      r.ratioFoundationsAttempt(3, true);
      expect(v2(r, _equivalent), ObjectiveEvidenceState.thresholdMet);
      var e = v3(r, _equivalent);
      expect(e.state, ObjectiveEvidenceState.attempted);
      expect(e.availability, ObjectiveAvailability.availableNow);
      final ack = pendingPolicyAcknowledgement(
          lesson: lesson,
          records: r.records,
          ratioFoundationsRecords: r.ratioFoundations)!;
      expect(ack.fromVersion, 2);
      expect(ack.showNotice, isTrue);
      expect(ack.changes.single.objectiveId, _equivalent);
      expect(ack.changes.single.before, ObjectiveEvidenceState.thresholdMet);
      expect(ack.changes.single.after, ObjectiveEvidenceState.attempted);
      r.policySeen(3);
      expect(pendingPolicyAcknowledgement(lesson: lesson, records: r.records),
          isNull,
          reason: 'shown once per lesson and policy version');

      final s2 = r.session();
      r.answer(s2, 'equivalent_01', true);
      r.answer(s2, 'equivalent_04', true);
      r.complete(s2);
      final s3 = r.session();
      r.answer(s3, 'equivalent_05', true);
      e = v3(r, _equivalent);
      expect(e.state, ObjectiveEvidenceState.thresholdMet);
      expect(e.check.demonstrated, hasLength(4));
      expect(e.check.typedDemonstrated, 2);
      expect(e.check.sessions, 3);
    });

    test(
        '8. exhausted pool: developing with none remaining; a later pack '
        'with fresh variants makes questions available, no record changes', () {
      // The learner's records are written against the LC-2 pool (the thin
      // catalogue); the LC-2R.B pack is the "later pack with fresh
      // variants" of the contract scenario.
      final thin = bindRatioLessonLc2Pool();
      final r = EvidenceRecords(thin);
      final s1 = r.session();
      r.answer(s1, 'notation_01', true);
      r.answer(s1, 'notation_04', true);
      r.answer(s1, 'notation_03', false);
      r.answer(s1, 'notation_06', false);
      r.complete(s1);
      expect(v3(r, _notation, thin).state, ObjectiveEvidenceState.developing);
      final s2 = r.session();
      r.answer(s2, 'notation_02', true);
      r.answer(s2, 'notation_05', true);
      r.complete(s2);
      final e = v3(r, _notation, thin);
      expect(e.state, ObjectiveEvidenceState.developing);
      expect(e.availability, ObjectiveAvailability.noneRemaining);
      expect(
          composeLessonSession(
            lesson: thin,
            ledger: EvidenceLedger.build(thin, r.records),
            completedBankSessions: 0,
          ).refs.where((ref) => ref.contains('.notation_')),
          isEmpty,
          reason: 'nothing fresh to compose for notation');

      // The LC-2R.B pack adds three fresh variants to each failed structure
      // (part:part to fraction, part:whole to part:part): recovery is now
      // reachable, and no stored record changes.
      final before = jsonEncode(r.records);
      final grown = v3(r, _notation);
      expect(grown.state, ObjectiveEvidenceState.developing);
      expect(grown.availability, ObjectiveAvailability.availableNow);
      final next = composeLessonSession(
        lesson: lesson,
        ledger: EvidenceLedger.build(lesson, r.records),
        completedBankSessions: 0,
      );
      final notation = [
        for (final ref in next.refs)
          if (ref.contains('.notation_')) lesson.assessment!.item(ref)!,
      ];
      expect(
          notation.map((i) => i.structureId).toSet(),
          {
            'ks3_ratio.notation.part_part_to_fraction',
            'ks3_ratio.notation.part_whole_to_part_part',
          },
          reason: 'the composer offers the structures needing recovery first');
      expect(jsonEncode(r.records), before);
    });
  });

  group('exposure, sessions and help', () {
    test(
        'restart mid-session: the relaunch resumes the same session, and a '
        're-presented question no longer counts', () {
      final r = EvidenceRecords(lesson);
      final s1 = r.session(refs: ['notation_01', 'notation_04']);
      r.present(s1, 'notation_01'); // the app is killed here
      final open = findOpenLessonSession(lesson.lessonId, r.records)!;
      expect(open.sessionInstanceId, s1);
      expect(open.answered, isEmpty);
      r.present(s1, 'notation_01'); // shown again after the relaunch
      r.answer(s1, 'notation_01', true, presentFirst: false);
      final ledger = EvidenceLedger.build(lesson, r.records);
      expect(ledger.counted, isEmpty);
      expect(ledger.freshItems(lesson, _notation).map((i) => i.id),
          isNot(contains(EvidenceRecords.ref('notation_01'))));
      // The next question of the same session is still a fresh opportunity.
      r.answer(s1, 'notation_04', true);
      expect(EvidenceLedger.build(lesson, r.records).counted, hasLength(1));
    });

    test(
        'a question seen but never answered is exposed (D-5); leaving does not '
        'buy a fresh session', () {
      final r = EvidenceRecords(lesson);
      final s1 = r.session(refs: ['share_02', 'share_05']);
      r.present(s1, 'share_02');
      expect(
          findOpenLessonSession(lesson.lessonId, r.records)!.sessionInstanceId,
          s1);
      final ledger = EvidenceLedger.build(lesson, r.records);
      expect(ledger.freshItems(lesson, _share).map((i) => i.id),
          isNot(contains(EvidenceRecords.ref('share_02'))));
      r.answer(s1, 'share_02', true, presentFirst: false);
      r.answer(s1, 'share_05', true);
      expect(findOpenLessonSession(lesson.lessonId, r.records), isNull,
          reason: 'every ref answered');
      r.complete(s1);
      expect(findOpenLessonSession(lesson.lessonId, r.records), isNull);
    });

    test('a revealed answer or recorded help: stored, exposed, never counted',
        () {
      final r = EvidenceRecords(lesson);
      final s1 = r.session();
      r.present(s1, 'simplify_01');
      r.assist(s1, 'simplify_01', 'answer_revealed');
      r.answer(s1, 'simplify_01', true, presentFirst: false);
      r.answer(s1, 'simplify_02', true, assistance: 'answer_revealed');
      r.answer(s1, 'simplify_04', true,
          assistance: 'worked_step_before_answer');
      final ledger = EvidenceLedger.build(lesson, r.records);
      expect(ledger.counted, isEmpty);
      expect(ledger.freshItems(lesson, _simplify).map((i) => i.id), [
        for (final n in [
          '03', '05', '06', '07', '08', '09', '10', '11', //
          '12', '13', '14'
        ])
          EvidenceRecords.ref('simplify_$n'),
      ]);
      expect(v3(r, _simplify).state, ObjectiveEvidenceState.notAssessed);
    });

    test(
        'spacing: after a failure, a fresh variant of the same structure in '
        'the same session does not count; the next session it does', () {
      final r = EvidenceRecords(lesson);
      final s1 = r.session();
      r.answer(s1, 'simplify_01', false);
      r.answer(s1, 'simplify_02', true); // same structure, same session
      var e = v3(r, _simplify);
      expect(e.check.attemptsByStructure['ks3_ratio.simplify.hcf_divide'],
          hasLength(1));
      expect(e.availability, isNot(ObjectiveAvailability.availableNextSession),
          reason: 'other structures still have fresh items');
      r.complete(s1);
      final s2 = r.session();
      r.answer(s2, 'simplify_03', true);
      e = v3(r, _simplify);
      expect(e.check.demonstrated, contains('ks3_ratio.simplify.hcf_divide'),
          reason: 'typed recovery in a later session');
    });

    test(
        'available next session: every fresh item is on a structure failed '
        'in the current session, and the threshold is still reachable', () {
      // On the LC-2 pool, where every other structure is used up.
      final thin = bindRatioLessonLc2Pool();
      final r = EvidenceRecords(thin);
      final s1 = r.session();
      // Simplifying: HCF divide (every variant) and identify-simplest shown;
      // units-then-simplify failed. Its fresh typed variant could recover
      // it, but only in a later session (spacing).
      r.answer(s1, 'simplify_01', true);
      r.answer(s1, 'simplify_02', true);
      r.answer(s1, 'simplify_03', true);
      r.answer(s1, 'simplify_06', true);
      r.answer(s1, 'simplify_04', false);
      final e = v3(r, _simplify, thin);
      expect(e.state, ObjectiveEvidenceState.developing);
      expect(e.availability, ObjectiveAvailability.availableNextSession);
      // The LC-2R.B pool still has fresh variants of unfailed structures.
      expect(v3(r, _simplify).availability, ObjectiveAvailability.availableNow);
      r.complete(s1);
      final s2 = r.session();
      expect(
          evaluateObjectiveV3(
                  lesson: thin,
                  ledger: EvidenceLedger.build(thin, r.records),
                  objectiveId: _simplify,
                  currentSessionInstanceId: s2)
              .availability,
          ObjectiveAvailability.availableNow);
      r.answer(s2, 'simplify_05', true);
      expect(v3(r, _simplify, thin).state, ObjectiveEvidenceState.thresholdMet);
    });

    test(
        'T4 can make recovery impossible: two recent failures with only two '
        'fresh items left is honestly none remaining (LC-2 pool); the '
        'LC-2R.B pool makes the same learner recoverable', () {
      final thin = bindRatioLessonLc2Pool();
      final r = EvidenceRecords(thin);
      final s1 = r.session();
      r.answer(s1, 'share_03', true);
      r.answer(s1, 'share_04', true);
      r.answer(s1, 'share_02', false);
      r.answer(s1, 'share_06', false);
      final e = v3(r, _share, thin);
      expect(e.state, ObjectiveEvidenceState.developing);
      expect(e.availability, ObjectiveAvailability.noneRemaining);
      expect(v3(r, _share).availability, ObjectiveAvailability.availableNow);
    });

    test('recovery by multiple choice needs two consecutive correct (D-3)', () {
      final s = 'ks3_ratio.x';
      EvidenceAttempt a(bool correct, {bool typed = false}) => EvidenceAttempt(
          contentRef: 'r',
          objectiveId: 'o',
          structureId: s,
          sessionInstanceId: 's',
          correct: correct,
          typed: typed,
          order: 0);
      expect(ThresholdCheck.isDemonstrated([a(true)]), isTrue);
      expect(ThresholdCheck.isDemonstrated([a(false), a(true)]), isFalse);
      expect(
          ThresholdCheck.isDemonstrated([a(false), a(true), a(true)]), isTrue);
      expect(ThresholdCheck.isDemonstrated([a(false), a(true, typed: true)]),
          isTrue);
      expect(
          ThresholdCheck.isDemonstrated([a(true), a(false), a(true)]), isFalse);
      expect(ThresholdCheck.isDemonstrated([a(true), a(false)]), isFalse);
    });

    test('answers to another objective never count here (isolation)', () {
      final r = EvidenceRecords(lesson);
      final s1 = r.session();
      for (final id in ['share_01', 'share_02', 'share_03', 'share_04']) {
        r.answer(s1, id, true);
      }
      for (final o in [_notation, _simplify, _equivalent]) {
        expect(v3(r, o).state, ObjectiveEvidenceState.notAssessed, reason: o);
      }
    });
  });

  group('catalogue changes', () {
    // Simplifying met with units-then-simplify demonstrated by simplify_04.
    EvidenceRecords metWithSimplify04() {
      final r = EvidenceRecords(lesson);
      final s1 = r.session();
      r.answer(s1, 'simplify_02', true);
      r.answer(s1, 'simplify_04', true);
      r.complete(s1);
      final s2 = r.session();
      r.answer(s2, 'simplify_06', true);
      r.complete(s2);
      return r;
    }

    test(
        'new story wording, same numbers: the old answer is stale, and the '
        'revised item is not fresh (same exposure key, D-11)', () {
      final r = metWithSimplify04();
      expect(v3(r, _simplify).state, ObjectiveEvidenceState.thresholdMet);
      final reworded = bindRatioLessonWith((s, t) {
        packItem(s, 'simplify_04')['contentVersion'] = 2;
        final text = (t['items'] as Map)['$ratioPackId.simplify_04'] as Map;
        text['prompt'] = 'A shelf is 40 cm long and a plank is 2 m long. '
            'Write the ratio of their lengths in its simplest form.';
      });
      final item =
          reworded.assessment!.item(EvidenceRecords.ref('simplify_04'))!;
      expect(
          item.exposureKey,
          lesson.assessment!
              .item(EvidenceRecords.ref('simplify_04'))!
              .exposureKey);
      var e = v3(r, _simplify, reworded);
      expect(e.state, ObjectiveEvidenceState.reassessmentRequired);
      final ledger = EvidenceLedger.build(reworded, r.records);
      expect(ledger.freshItems(reworded, _simplify).map((i) => i.id),
          isNot(contains(item.id)));
      final s3 = r.session();
      r.answer(s3, 'simplify_04', true, itemContentVersion: 2);
      e = v3(r, _simplify, reworded);
      expect(e.state, ObjectiveEvidenceState.reassessmentRequired,
          reason: 'answering the reworded question again is not fresh');
    });

    test(
        'revised numbers under a new content version: stale evidence means '
        'check again, and the revised item is a fresh opportunity', () {
      final r = metWithSimplify04();
      final revised = bindRatioLessonWith((s, t) {
        final i = packItem(s, 'simplify_04');
        i['contentVersion'] = 2;
        final check = i['check'] as Map<String, dynamic>;
        (check['quantities'] as List)[0] = {'value': 50, 'unit': 'cm'};
        final values = ['25:1', '5:20', '4:1', '1:4'];
        final options =
            (i['answer']['options'] as List).cast<Map<String, dynamic>>();
        for (var k = 0; k < 4; k++) {
          options[k]['value'] = values[k];
        }
        i['exposureKey'] = lessonExposureKey(check, values);
      });
      final item =
          revised.assessment!.item(EvidenceRecords.ref('simplify_04'))!;
      var e = v3(r, _simplify, revised);
      expect(e.state, ObjectiveEvidenceState.reassessmentRequired);
      expect(e.availability, ObjectiveAvailability.availableNow);
      expect(
          EvidenceLedger.build(revised, r.records)
              .freshItems(revised, _simplify)
              .map((i) => i.id),
          contains(item.id));
      final s3 = r.session();
      r.answer(s3, 'simplify_04', true,
          itemContentVersion: 2, exposureKey: item.exposureKey);
      e = v3(r, _simplify, revised);
      expect(e.state, ObjectiveEvidenceState.thresholdMet);
    });

    test(
        'a retired item stops counting, is never offered, and its answers stay',
        () {
      final r = metWithSimplify04();
      final retired = bindRatioLessonWith((s, t) {
        final i = packItem(s, 'simplify_04');
        i['status'] = 'retired';
        i['retiredReason'] = 'test_retirement';
      });
      final e = v3(r, _simplify, retired);
      expect(e.state, ObjectiveEvidenceState.reassessmentRequired);
      final ledger = EvidenceLedger.build(retired, r.records);
      expect(ledger.freshItems(retired, _simplify).map((i) => i.id),
          isNot(contains(EvidenceRecords.ref('simplify_04'))));
      expect(
          r.records.where((x) =>
              x['type'] == 'question_answered' &&
              x['contentRef'] == EvidenceRecords.ref('simplify_04')),
          hasLength(1));
    });

    test('a pack that exposes everything: every unmet objective has none left',
        () {
      final r = EvidenceRecords(lesson);
      final s = r.session();
      for (final item in lesson.assessment!.items) {
        r.present(s, item.id.split('.').last);
      }
      for (final o in lesson.objectives) {
        final e = v3(r, o.id);
        expect(e.state, ObjectiveEvidenceState.notAssessed);
        expect(e.availability, ObjectiveAvailability.noneRemaining);
      }
    });
  });

  test('legacy LC-2 answers count under policy 3 when fresh and current', () {
    final r = EvidenceRecords(lesson);
    r.legacySession();
    r.legacyAnswer('share_02', true);
    r.legacyAnswer('share_05', true);
    r.legacySession();
    r.legacyAnswer('share_04', true);
    r.legacyAnswer('share_03', true);
    final e = v3(r, _share);
    expect(e.state, ObjectiveEvidenceState.thresholdMet);
    expect(e.check.sessions, 2,
        reason: 'legacy sessions from practice_attempted');
  });
}
