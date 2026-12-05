import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/services/evidence/lesson_evidence_policy.dart';
import 'package:unified_math_tutor/services/evidence/lesson_evidence_v1.dart';
import 'package:unified_math_tutor/services/evidence/lesson_evidence_v3.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/lesson_objective_evidence.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/services/local_account_scope_token_store.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';

import 'support/evidence_records.dart';
import 'support/lesson_fixture.dart';

/// GCSE-F1A (CG-2): evidence isolation by answer contract.
///
/// A known item id alone never makes a record count: a record written under
/// an input contract, answer format or evidence policy this build does not
/// understand is kept unchanged, still exposes its item, and is never
/// counted. Legacy records without that metadata keep their meaning.
/// Every record here is a synthetic test fixture.
const _share = 'ks3_ratio.share';

/// Metadata no current build writes or understands.
const _future = <String, Map<String, dynamic>>{
  'input contract 3': {'inputContractVersion': 3},
  'answer format "fraction"': {'answerFormat': 'fraction'},
  'evidence policy 4': {'evidencePolicyVersion': 4},
  'non-int contract': {'inputContractVersion': '2'},
};

void main() {
  late Lesson lesson;
  setUpAll(() => lesson = bindRatioLesson());

  ObjectiveEvidenceV3 v3(List<Map<String, dynamic>> records) =>
      evaluateObjectiveV3(
        lesson: lesson,
        ledger: EvidenceLedger.build(lesson, records),
        objectiveId: _share,
      );

  /// Two sessions of four correct sharing answers: meets the threshold.
  EvidenceRecords thresholdRun() {
    final r = EvidenceRecords(lesson);
    final s1 = r.session();
    r.answer(s1, 'share_02', true);
    r.answer(s1, 'share_05', true);
    r.complete(s1);
    final s2 = r.session();
    r.answer(s2, 'share_04', true);
    r.answer(s2, 'share_03', true);
    return r;
  }

  group('policy 3 (current Ratio behaviour)', () {
    test('baseline: supported records meet the threshold', () {
      expect(v3(thresholdRun().records).state,
          ObjectiveEvidenceState.thresholdMet);
    });

    test('current contract metadata (input contract 1 or 2) still counts', () {
      for (final v in [1, 2]) {
        final r = thresholdRun();
        for (final rec in r.records) {
          if (rec['type'] == 'question_answered') {
            rec['inputContractVersion'] = v;
          }
        }
        expect(v3(r.records).state, ObjectiveEvidenceState.thresholdMet,
            reason: 'inputContractVersion $v');
      }
    });

    for (final e in _future.entries) {
      test('a known item answered under ${e.key}: kept, exposed, not counted',
          () {
        final r = EvidenceRecords(lesson);
        final s1 = r.session();
        r.answer(s1, 'share_02', true);
        r.records.last.addAll(e.value);
        final stored = jsonEncode(r.records);

        final ledger = EvidenceLedger.build(lesson, r.records);
        expect(ledger.counted, isEmpty);
        expect(ledger.history, isEmpty);
        expect(ledger.freshItems(lesson, _share).map((i) => i.id),
            isNot(contains(EvidenceRecords.ref('share_02'))),
            reason: 'its presentation still exposes the item');
        expect(v3(r.records).state, isNot(ObjectiveEvidenceState.thresholdMet));
        expect(jsonEncode(r.records), stored, reason: 'never mutated');
      });
    }

    test('one unsupported answer removes only itself from the evidence', () {
      final r = thresholdRun();
      final base = EvidenceLedger.build(lesson, r.records).counted;
      expect(base, hasLength(4));
      final answers =
          r.records.where((x) => x['type'] == 'question_answered').toList();
      answers.last['answerFormat'] = 'fraction';
      final counted = EvidenceLedger.build(lesson, r.records).counted;
      expect(counted.map((a) => a.contentRef),
          base.take(3).map((a) => a.contentRef));
      expect(v3(r.records).check.recentCorrect, 3);
    });

    test('legacy LC-2 answers (no contract metadata) keep counting', () {
      final r = EvidenceRecords(lesson);
      r.legacySession();
      r.legacyAnswer('share_02', true);
      r.legacyAnswer('share_05', true);
      r.legacySession();
      r.legacyAnswer('share_04', true);
      r.legacyAnswer('share_03', true);
      expect(
          r.records.where((x) =>
              x.containsKey('inputContractVersion') ||
              x.containsKey('evidencePolicyVersion')),
          isEmpty);
      expect(v3(r.records).state, ObjectiveEvidenceState.thresholdMet);
    });
  });

  group('policies 1 and 2 (recalculation-notice history)', () {
    test('policy 1 skips unsupported bank answers, keeps legacy ones', () {
      expect(lesson.practice!.items.length, greaterThanOrEqualTo(5));
      final r = EvidenceRecords(lesson);
      for (var i = 0; i < 5; i++) {
        r.bankAnswer(i, true);
      }
      List<Map<String, dynamic>> answers() =>
          r.records.where((x) => x['type'] == 'question_answered').toList();
      ObjectiveEvidenceState p1() => LessonEvidencePolicy1.evaluate(
          lesson: lesson,
          objectiveId: lesson.practice!.objectiveId,
          records: r.records);
      expect(p1(), ObjectiveEvidenceState.thresholdMet);
      answers().first['inputContractVersion'] = 3;
      expect(p1(), ObjectiveEvidenceState.attempted,
          reason: 'four supported answers are below the window');
    });

    test('policy 2 collects no unit from an unsupported record', () {
      final r = thresholdRun();
      final before = collectLessonEvidenceUnits(
          lesson: lesson, lessonRecords: r.records);
      expect(before, isNotEmpty);
      r.records
          .where((x) => x['type'] == 'question_answered')
          .first['evidencePolicyVersion'] = 4;
      final after = collectLessonEvidenceUnits(
          lesson: lesson, lessonRecords: r.records);
      expect(after.length, before.length - 1);
      // Every answer unsupported: policy 2 sees no evidence at all.
      for (final x in r.records) {
        if (x['type'] == 'question_answered') x['answerFormat'] = 'fraction';
      }
      expect(
        objectiveStateUnder(
          policyVersion: 2,
          lesson: lesson,
          objectiveId: _share,
          records: r.records,
        ),
        ObjectiveEvidenceState.notAssessed,
      );
    });
  });

  group('persistence and restart', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await OnboardingProfileService.instance.init();
      await LearnerProfilesService.instance.init();
      await LocalAccountService.instance.init();
      LessonProgressService.instance.resetForTests();
      LocalAccountScopeTokenStore.instance.resetForTests();
    });
    tearDown(() {
      LessonProgressService.instance.resetForTests();
      LocalAccountScopeTokenStore.instance.resetForTests();
    });

    test(
        'a newer-contract record (e.g. restored from a backup) survives a '
        'restart unchanged and is not counted; current records still count',
        () async {
      final svc = LessonProgressService.instance;
      await svc.init();
      final item = lesson.assessment!.item(EvidenceRecords.ref('share_02'))!;
      await svc.recordQuestionAnswered(
        lessonId: lesson.lessonId,
        contentVersion: lesson.contentVersion,
        objectiveId: item.objectiveId,
        contentRef: item.id,
        correct: true,
        itemContentVersion: item.contentVersion,
        answerFormat: item.format.wireValue,
        evidencePolicyVersion: 3,
        inputContractVersion: 2,
      );
      // Simulate a record written by a newer app (Auto Backup restore).
      final prefs = await SharedPreferences.getInstance();
      final key = 'lesson_evidence_v1_${svc.currentLearnerScopeId}';
      final stored = prefs.getStringList(key)!;
      expect(stored, hasLength(1));
      final future = {
        ...jsonDecode(stored.single) as Map<String, dynamic>,
        'contentRef': EvidenceRecords.ref('share_05'),
        'answerFormat': 'fraction',
        'inputContractVersion': 3,
        'evidencePolicyVersion': 4,
      };
      await prefs.setStringList(key, [...stored, jsonEncode(future)]);

      // Restart.
      svc.resetForTests();
      await svc.init();
      final records = svc.recordsFor(lesson.lessonId);
      expect(records, hasLength(2));
      expect(jsonEncode(records.last), jsonEncode(future),
          reason: 'kept exactly as stored');

      final ledger = EvidenceLedger.build(lesson, records);
      expect(ledger.counted.map((a) => a.contentRef),
          [EvidenceRecords.ref('share_02')]);

      // Writing more evidence never rewrites the newer record.
      await svc.recordLessonViewed(lesson.lessonId, lesson.contentVersion);
      final after = prefs.getStringList(key)!;
      expect(after, hasLength(3));
      expect(after[1], jsonEncode(future));
    });
  });
}
