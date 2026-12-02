import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/services/evidence/lesson_evidence_policy.dart';
import 'package:unified_math_tutor/services/evidence/lesson_evidence_v1.dart';
import 'package:unified_math_tutor/services/lesson_objective_evidence.dart';

import 'support/evidence_records.dart';
import 'support/lesson_fixture.dart';

/// Versioned policies (D-14), previous-policy inference and the one-time
/// recalculation notice (contract section 5, D-6).
const _share = 'ks3_ratio.share';

void main() {
  late Lesson lesson;
  setUpAll(() => lesson = bindRatioLesson());

  group('policy 1 (LC-1R at a2f4753), restored as a pure function', () {
    ObjectiveEvidenceState p1(EvidenceRecords r, [String o = _share]) =>
        LessonEvidencePolicy1.evaluate(
            lesson: lesson, objectiveId: o, records: r.records);

    test('only the practice objective is assessed', () {
      final r = EvidenceRecords(lesson);
      for (var i = 0; i < 10; i++) {
        r.bankAnswer(i, true);
      }
      expect(p1(r, 'ks3_ratio.notation'), ObjectiveEvidenceState.notAssessed);
    });

    test('no answers, fewer than 5, below threshold, met', () {
      final r = EvidenceRecords(lesson);
      expect(p1(r), ObjectiveEvidenceState.notAssessed);
      for (var i = 0; i < 4; i++) {
        r.bankAnswer(i, true);
      }
      expect(p1(r), ObjectiveEvidenceState.attempted);
      r.bankAnswer(4, false);
      expect(p1(r), ObjectiveEvidenceState.developing,
          reason: '4 distinct correct < 5');
      r.bankAnswer(5, true);
      expect(p1(r), ObjectiveEvidenceState.thresholdMet,
          reason: '5 distinct correct, 4 of the last 5');
      r.bankAnswer(6, false);
      r.bankAnswer(7, false);
      expect(p1(r), ObjectiveEvidenceState.developing,
          reason: '3 of the last 5');
    });

    test('the parameters are the shipped LC-1R ones', () {
      expect(LessonEvidencePolicy1.minDistinctCorrect, 5);
      expect(LessonEvidencePolicy1.recentWindow, 5);
      expect(LessonEvidencePolicy1.minRecentCorrect, 4);
    });
  });

  group('previous policy version', () {
    test('no answers: nothing to recalculate', () {
      expect(previousEvidencePolicyVersion(const [], 3), isNull);
    });

    test('LC-1 and LC-1R bank answers: policy 1', () {
      final r = EvidenceRecords(lesson)..bankAnswer(0, true);
      expect(previousEvidencePolicyVersion(r.records, 3), 1);
    });

    test('an LC-2 assessment answer: policy 2', () {
      final r = EvidenceRecords(lesson)
        ..legacySession()
        ..legacyAnswer('share_01', true);
      expect(previousEvidencePolicyVersion(r.records, 3), 2);
    });

    test('a bank answer under lesson content version 3 (LC-2 era): policy 2',
        () {
      final r = EvidenceRecords(lesson)..bankAnswer(0, true, contentVersion: 3);
      expect(previousEvidencePolicyVersion(r.records, 3), 2);
    });

    test('policy-3 answers are not evidence of an earlier policy', () {
      final r = EvidenceRecords(lesson)..bankAnswer(0, true);
      final s = r.session();
      r.answer(s, 'share_01', true);
      expect(previousEvidencePolicyVersion(r.records, 3), 1);
      final only = EvidenceRecords(lesson);
      only.answer(only.session(), 'share_01', true);
      expect(previousEvidencePolicyVersion(only.records, 3), isNull);
    });

    test('the latest acknowledgement wins', () {
      final r = EvidenceRecords(lesson)
        ..bankAnswer(0, true)
        ..policySeen(2);
      expect(previousEvidencePolicyVersion(r.records, 3), 2);
      r.policySeen(3);
      expect(previousEvidencePolicyVersion(r.records, 3), 3);
    });
  });

  group('recalculation notice', () {
    test('a new learner acknowledges silently', () {
      final r = EvidenceRecords(lesson);
      r.answer(r.session(), 'share_01', true);
      final ack =
          pendingPolicyAcknowledgement(lesson: lesson, records: r.records)!;
      expect(ack.fromVersion, isNull);
      expect(ack.toVersion, 3);
      expect(ack.showNotice, isFalse);
    });

    test('no state change: acknowledged silently, no notice', () {
      final r = EvidenceRecords(lesson)..bankAnswer(0, true);
      // Policy 1: one answer is "attempted"; policy 3: bank is not
      // evidence, so "not assessed": that is a change. Use no-change data:
      final quiet = EvidenceRecords(lesson)
        ..legacySession()
        ..legacyAnswer('notation_01', true);
      final ack =
          pendingPolicyAcknowledgement(lesson: lesson, records: quiet.records)!;
      expect(ack.fromVersion, 2);
      expect(ack.showNotice, isFalse,
          reason: 'one structure is attempted under policies 2 and 3');
      expect(
          pendingPolicyAcknowledgement(lesson: lesson, records: r.records)!
              .showNotice,
          isTrue);
    });

    test('after an acknowledgement of the current policy: nothing pending', () {
      final r = EvidenceRecords(lesson)
        ..bankAnswer(0, true)
        ..policySeen(3);
      expect(pendingPolicyAcknowledgement(lesson: lesson, records: r.records),
          isNull);
    });

    test(
        'a threshold lost through a policy change is shown as recalculated, '
        'never as "check again" (D-6)', () {
      final r = EvidenceRecords(lesson);
      for (var i = 0; i < 10; i++) {
        r.bankAnswer(i, true);
      }
      final ack =
          pendingPolicyAcknowledgement(lesson: lesson, records: r.records)!;
      for (final c in ack.changes) {
        expect(c.after, isNot(ObjectiveEvidenceState.reassessmentRequired));
      }
    });

    test(
        'the notice reports the rule change only, not the effect of answers '
        'given under the new policy', () {
      final r = EvidenceRecords(lesson);
      for (var i = 0; i < 10; i++) {
        r.bankAnswer(i, true);
      }
      final s = r.session();
      r.answer(s, 'notation_01', true);
      r.answer(s, 'share_02', true);
      final ack =
          pendingPolicyAcknowledgement(lesson: lesson, records: r.records)!;
      expect(ack.changes.map((c) => (c.objectiveId, c.before, c.after)), [
        (
          _share,
          ObjectiveEvidenceState.thresholdMet,
          ObjectiveEvidenceState.notAssessed
        ),
      ]);
    });

    test('computing the notice never rewrites a record', () {
      final r = EvidenceRecords(lesson)
        ..legacySession()
        ..legacyAnswer('equivalent_02', true)
        ..ratioFoundationsAttempt(2, true)
        ..ratioFoundationsAttempt(3, true);
      final before = jsonEncode([r.records, r.ratioFoundations]);
      pendingPolicyAcknowledgement(
          lesson: lesson,
          records: r.records,
          ratioFoundationsRecords: r.ratioFoundations);
      expect(jsonEncode([r.records, r.ratioFoundations]), before);
    });
  });

  test('every policy version evaluates; unknown versions fail loudly', () {
    final r = EvidenceRecords(lesson)..bankAnswer(0, true);
    for (final v in [1, 2, 3]) {
      expect(
          objectiveStateUnder(
              policyVersion: v,
              lesson: lesson,
              objectiveId: _share,
              records: r.records),
          isA<ObjectiveEvidenceState>());
    }
    expect(
        () => objectiveStateUnder(
            policyVersion: 4,
            lesson: lesson,
            objectiveId: _share,
            records: r.records),
        throwsArgumentError);
  });
}
