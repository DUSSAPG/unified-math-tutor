import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';
import 'package:unified_math_tutor/services/lesson_objective_evidence.dart';

import 'support/lesson_fixture.dart' show bindRatioRegistry;

/// LC-2 objective evidence policy: pure functions over stored records.
/// First answer per evidence group only, at least one typed answer, recent
/// consistency, per-objective isolation, stale-version handling and the
/// Ratio Foundations mapping.
const _lessonId = 'lc1_ks3_ratio_foundations';
const _pack = 'lc2_ks3_ratio_assessment';
const _simplify = 'ks3_ratio.simplify';
const _equivalent = 'ks3_ratio.equivalent';
const _share = 'ks3_ratio.share';
const _notation = 'ks3_ratio.notation';

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  late Lesson lesson;
  setUpAll(() {
    final base = Lesson.bind(_json('assets/lessons/$_lessonId.json'),
        _json('assets/lessons/$_lessonId.en-GB.json'));
    lesson = base.withAssessment(LessonAssessmentPack.bind(
        _json('assets/lessons/$_pack.json'),
        _json('assets/lessons/$_pack.en-GB.json'),
        base,
        registry: bindRatioRegistry(base)));
  });

  var clock = 0;
  setUp(() => clock = 0);
  String tick() => DateTime.utc(2026, 11, 29, 10, 0, clock++).toIso8601String();

  /// [version] defaults to the item's current content version (LC-2R.B put
  /// five items at version 2); pass a number to write another version, or
  /// null for a record without one.
  Map<String, dynamic> answer(String suffix, bool correct,
      {int? version = -1, String? objectiveId, String? timestamp}) {
    final item = lesson.assessment!.item('$_pack.$suffix')!;
    return {
      'type': 'question_answered',
      'lessonId': _lessonId,
      'objectiveId': objectiveId ?? item.objectiveId,
      'contentRef': item.id,
      'result': correct ? 'correct' : 'incorrect',
      if (version != null)
        'itemContentVersion': version == -1 ? item.contentVersion : version,
      'timestamp': timestamp ?? tick(),
    };
  }

  Map<String, dynamic> bank(int q, bool correct) => {
        'type': 'question_answered',
        'lessonId': _lessonId,
        'objectiveId': _share,
        'contentRef': '$_lessonId.practice.q${q.toString().padLeft(2, '0')}',
        'sourceQuestionId': 'src$q',
        'result': correct ? 'correct' : 'incorrect',
        'timestamp': tick(),
      };

  Map<String, dynamic> rf(int rung, bool correct,
          {int version = 1,
          String objectiveId = 'ratio_scaling_and_equivalence',
          String family = 'ratio_scaling_foundations',
          int index = 0}) =>
      {
        'taskFamilyId': family,
        'taskFamilyVersion': version,
        'rung': rung,
        'itemIndexInRung': index,
        'seed': 7,
        'result': correct ? 'correct' : 'incorrect',
        'objectiveId': objectiveId,
        'timestamp': tick(),
      };

  ObjectiveEvidenceSummary eval(
          String objectiveId, List<Map<String, dynamic>> records,
          [List<Map<String, dynamic>> rfRecords = const []]) =>
      evaluateObjectiveEvidence(
          objectiveId,
          collectLessonEvidenceUnits(
              lesson: lesson,
              lessonRecords: records,
              ratioFoundationsRecords: rfRecords));

  test('no records: not assessed', () {
    for (final o in lesson.objectives) {
      expect(eval(o.id, []).state, ObjectiveEvidenceState.notAssessed);
    }
  });

  test('fewer than three groups: attempted, never judged', () {
    final s = eval(_simplify, [
      answer('simplify_01', true),
      answer('simplify_03', true),
    ]);
    expect(s.state, ObjectiveEvidenceState.attempted);
    expect(s.countedGroups, 2);
    expect(s.correctGroups, 2);
  });

  test('three correct groups including a typed one: threshold met', () {
    final s = eval(_simplify, [
      answer('simplify_01', true), // mcq, plain
      answer('simplify_03', true), // typed, in context
      answer('simplify_06', true), // mcq, identify simplest
    ]);
    expect(s.state, ObjectiveEvidenceState.thresholdMet);
    expect(s.countedGroups, 3);
  });

  test('three correct multiple-choice groups alone are not enough', () {
    final s = eval(_simplify, [
      answer('simplify_01', true),
      answer('simplify_04', true),
      answer('simplify_06', true),
    ]);
    expect(s.state, ObjectiveEvidenceState.developing,
        reason: 'a typed answer is required');
  });

  test('a repeated question or near-duplicate is not independent evidence', () {
    final s = eval(_simplify, [
      answer('simplify_01', true),
      answer('simplify_01', true), // the same item again
      answer('simplify_02', true), // same group (simplify.plain)
      answer('simplify_03', true),
    ]);
    expect(s.countedGroups, 2);
    expect(s.state, ObjectiveEvidenceState.attempted);
  });

  test('only the first answer in a group counts, even if later ones are right',
      () {
    final s = eval(_simplify, [
      answer('simplify_03', false),
      answer('simplify_03', true), // retry after seeing the explanation
      answer('simplify_01', true),
      answer('simplify_06', true),
    ]);
    expect(s.countedGroups, 3);
    expect(s.correctGroups, 2);
    expect(s.state, ObjectiveEvidenceState.developing);
  });

  test('recent consistency: 3 of the last 4 counted answers must be right', () {
    // Three correct groups (one typed) first, then two wrong in new groups.
    final records = [
      answer('simplify_01', true),
      answer('simplify_03', true),
      answer('simplify_06', true),
      answer('simplify_04', false),
    ];
    expect(eval(_simplify, records).state, ObjectiveEvidenceState.thresholdMet,
        reason: '3 of the last 4 right');
    final s = eval(_notation, [
      answer('notation_01', true),
      answer('notation_04', true),
      answer('notation_03', true),
      answer('notation_05', false),
      answer('notation_06', false),
    ]);
    expect(s.state, ObjectiveEvidenceState.reassessmentRequired,
        reason: 'it was met, then 2 of the last 4 were wrong');
  });

  test('reassessment when the items behind the evidence are revised', () {
    final s = eval(_simplify, [
      answer('simplify_01', true, version: 0),
      answer('simplify_03', true, version: 0),
      answer('simplify_06', true, version: 0),
    ]);
    expect(s.state, ObjectiveEvidenceState.reassessmentRequired);
    expect(s.countedGroups, 0, reason: 'stale answers are not counted');
  });

  test('an answer without an item version is stale, not counted', () {
    final s = eval(_simplify, [answer('simplify_01', true, version: null)]);
    expect(s.state, ObjectiveEvidenceState.notAssessed);
  });

  test('after a revision the next current answer in the group counts', () {
    final s = eval(_simplify, [
      answer('simplify_01', false, version: 0),
      answer('simplify_01', true),
      answer('simplify_03', true),
      answer('simplify_06', true),
    ]);
    expect(s.countedGroups, 3);
    expect(s.state, ObjectiveEvidenceState.thresholdMet);
  });

  test('evidence never crosses objectives', () {
    final sharing = [
      answer('share_01', true),
      answer('share_03', true),
      answer('share_04', true),
      answer('share_05', true),
    ];
    expect(eval(_share, sharing).state, ObjectiveEvidenceState.thresholdMet);
    for (final o in [_notation, _simplify, _equivalent]) {
      expect(eval(o, sharing).state, ObjectiveEvidenceState.notAssessed,
          reason: 'sharing success never counts for $o');
    }
  });

  test('a record whose objective does not match its item is skipped', () {
    final s = eval(_notation, [
      answer('share_01', true, objectiveId: _notation),
    ]);
    expect(s.state, ObjectiveEvidenceState.notAssessed);
    expect(
        eval(_share, [answer('share_01', true, objectiveId: _notation)])
            .countedGroups,
        0);
  });

  test('unknown refs, other lessons and other record types are skipped', () {
    final units = collectLessonEvidenceUnits(lesson: lesson, lessonRecords: [
      {...answer('share_01', true), 'contentRef': '$_pack.share_99'},
      {...answer('share_01', true), 'lessonId': 'other_lesson'},
      {...answer('share_01', true), 'type': 'practice_attempted'},
      {...answer('share_01', true)}..remove('result'),
    ]);
    expect(units, isEmpty);
  });

  test('the ten bank questions are one group in total', () {
    final s = eval(_share, [for (var q = 1; q <= 10; q++) bank(q, true)]);
    expect(s.countedGroups, 1);
    expect(s.state, ObjectiveEvidenceState.attempted);
    // With two typed assessment groups it can reach the threshold.
    final t = eval(_share, [
      bank(1, true),
      answer('share_01', true),
      answer('share_05', true),
    ]);
    expect(t.countedGroups, 3);
    expect(t.state, ObjectiveEvidenceState.thresholdMet);
  });

  group('Ratio Foundations', () {
    test('rungs 2 and 3 count once each for equivalent ratios only', () {
      final rfRecords = [
        rf(2, true, index: 0),
        rf(2, true, index: 1),
        rf(2, true, index: 2),
        rf(3, true, index: 0),
        rf(3, false, index: 1),
      ];
      final s = eval(_equivalent, [], rfRecords);
      expect(s.countedGroups, 2, reason: 'one group per rung');
      expect(s.correctGroups, 2);
      expect(s.state, ObjectiveEvidenceState.attempted);
      for (final o in [_notation, _simplify, _share]) {
        expect(
            eval(o, [], rfRecords).state, ObjectiveEvidenceState.notAssessed);
      }
    });

    test('Ratio Foundations alone can never meet the threshold', () {
      final s = eval(_equivalent, [],
          [for (var i = 0; i < 20; i++) rf(i.isEven ? 2 : 3, true, index: i)]);
      expect(s.state, isNot(ObjectiveEvidenceState.thresholdMet),
          reason: 'it is multiple choice; a typed answer is required');
    });

    test('rung 1, another version, family or objective is ignored', () {
      final s = eval(_equivalent, [], [
        rf(1, true),
        rf(2, true, version: 2),
        rf(2, true, family: 'other_family'),
        rf(3, true, objectiveId: 'other_objective'),
        rf(4, true),
      ]);
      expect(s.countedGroups, 0);
      expect(s.state, ObjectiveEvidenceState.notAssessed);
    });

    test('combines with lesson answers in time order', () {
      final records = <Map<String, dynamic>>[];
      final rfRecords = <Map<String, dynamic>>[];
      rfRecords.add(rf(2, true));
      records.add(answer('equivalent_02', true)); // typed
      rfRecords.add(rf(3, true));
      final s = eval(_equivalent, records, rfRecords);
      expect(s.countedGroups, 3);
      expect(s.state, ObjectiveEvidenceState.thresholdMet);
      final units = collectLessonEvidenceUnits(
          lesson: lesson,
          lessonRecords: records,
          ratioFoundationsRecords: rfRecords);
      expect(units.map((u) => u.source),
          ['ratio_foundations', 'lesson', 'ratio_foundations']);
    });
  });

  test('the threshold constants match the documented rule', () {
    expect(LessonEvidenceThreshold.minCorrectGroups, 3);
    expect(LessonEvidenceThreshold.minConstructedCorrect, 1);
    expect(LessonEvidenceThreshold.recentWindow, 4);
    expect(LessonEvidenceThreshold.minRecentCorrect, 3);
    expect(LessonEvidenceThreshold.minUnitsToJudge, 3);
  });
}
