import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/services/evidence/lesson_evidence_policy.dart';
import 'package:unified_math_tutor/services/evidence/lesson_evidence_v3.dart';

import 'support/evidence_records.dart';
import 'support/lesson_fixture.dart';

/// GCSE-F1B: malformed or unknown `evidence_policy_seen` versions (and
/// unreadable `evidencePolicyVersion` values on answers) never throw, are
/// never rewritten, and never change evidence. An unreadable
/// acknowledgement is ignored exactly as a non-int one always was (the
/// contract's inference applies); a future one still means "acknowledged".
/// Every record here is a synthetic test fixture.
void main() {
  late Lesson lesson;
  setUpAll(() => lesson = bindRatioLesson());

  /// LC-2 answers: the inferred previous policy is 2.
  EvidenceRecords lc2History() => EvidenceRecords(lesson)
    ..legacySession()
    ..legacyAnswer('share_02', true)
    ..legacyAnswer('notation_01', true);

  void addSeen(EvidenceRecords r, Object? version) {
    r.policySeen(3);
    r.records.last['policyVersion'] = version;
  }

  PolicyAcknowledgement? ack(EvidenceRecords r) =>
      pendingPolicyAcknowledgement(lesson: lesson, records: r.records);

  group('unreadable acknowledgement versions', () {
    for (final bad in <Object?>[0, -1, -99, '3', 3.0, null, true, <int>[3]]) {
      test('policyVersion ${jsonEncode(bad)}: ignored, no exception', () {
        final r = lc2History();
        addSeen(r, bad);
        final stored = jsonEncode(r.records);
        expect(previousEvidencePolicyVersion(r.records, 3), 2,
            reason: 'falls back to the contract inference');
        late PolicyAcknowledgement? a;
        expect(() => a = ack(r), returnsNormally);
        expect(a, isNotNull);
        expect(a!.fromVersion, 2);
        expect(a!.toVersion, 3);
        expect(jsonEncode(r.records), stored, reason: 'never rewritten');
      });
    }

    test('a later unreadable record does not hide an earlier valid one', () {
      final r = lc2History()..policySeen(1);
      addSeen(r, 0);
      expect(previousEvidencePolicyVersion(r.records, 3), 1);
      final done = lc2History()..policySeen(3);
      addSeen(done, -1);
      expect(ack(done), isNull, reason: 'policy 3 was already acknowledged');
    });

    test('a new learner with only an unreadable record: silent, no throw', () {
      final r = EvidenceRecords(lesson);
      addSeen(r, 0);
      final a = ack(r)!;
      expect(a.fromVersion, isNull);
      expect(a.showNotice, isFalse);
    });
  });

  group('future acknowledgement versions keep their established meaning', () {
    for (final v in [4, 5, 99]) {
      test('policyVersion $v: treated as acknowledged, nothing recomputed',
          () {
        final r = lc2History();
        addSeen(r, v);
        expect(previousEvidencePolicyVersion(r.records, 3), v);
        expect(ack(r), isNull);
      });
    }
  });

  group('unreadable evidencePolicyVersion on an earlier answer', () {
    for (final bad in [0, -2]) {
      test('$bad: inferred from the record instead, no exception', () {
        final r = lc2History();
        r.records
            .where((x) => x['type'] == 'question_answered')
            .last['evidencePolicyVersion'] = bad;
        final stored = jsonEncode(r.records);
        // The LC-2 answer still carries itemContentVersion: policy 2.
        expect(previousEvidencePolicyVersion(r.records, 3), 2);
        expect(() => ack(r), returnsNormally);
        expect(jsonEncode(r.records), stored);
      });
    }

    test('valid declared versions are unchanged (1 and 2)', () {
      for (final v in [1, 2]) {
        final r = lc2History();
        r.records
            .where((x) => x['type'] == 'question_answered')
            .last['evidencePolicyVersion'] = v;
        expect(previousEvidencePolicyVersion(r.records, 3), v);
      }
    });
  });

  test('unreadable acknowledgements never change evidence or states', () {
    final clean = EvidenceRecords(lesson);
    final s1 = clean.session();
    clean.answer(s1, 'share_02', true);
    clean.answer(s1, 'share_05', true);
    clean.complete(s1);
    final noisy = EvidenceRecords(lesson)..records.addAll(clean.records);
    for (final bad in [0, -1, '3', 4]) {
      addSeen(noisy, bad);
    }
    List<String> counted(EvidenceRecords r) => [
          for (final a in EvidenceLedger.build(lesson, r.records).counted)
            a.contentRef,
        ];
    expect(counted(noisy), counted(clean));
    for (final o in lesson.objectives) {
      expect(
        evaluateObjectiveV3(
          lesson: lesson,
          ledger: EvidenceLedger.build(lesson, noisy.records),
          objectiveId: o.id,
        ).state,
        evaluateObjectiveV3(
          lesson: lesson,
          ledger: EvidenceLedger.build(lesson, clean.records),
          objectiveId: o.id,
        ).state,
        reason: o.id,
      );
    }
  });
}
