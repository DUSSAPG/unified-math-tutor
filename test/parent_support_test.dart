import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_support.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_progress.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_maths_help_catalog.dart';

final now = DateTime.utc(2026, 12, 19, 12);
Map<String, dynamic> checkpoint(
        {String learner = 'synthetic-a',
        String stage = 'KS3',
        String? topic = 'algebra',
        int age = 0}) =>
    {
      'schemaVersion': 1,
      'checkpointId': 'cp-a',
      'learnerScopeId': 'learner:$learner',
      'activityType': 'practice_session',
      'contentVersion': stage.toLowerCase(),
      'curriculumLevel': stage,
      'topicId': topic,
      'currentStep': 1,
      'totalSteps': 2,
      'startedAtUtc':
          now.subtract(Duration(days: age, hours: 1)).toIso8601String(),
      'updatedAtUtc': now.subtract(Duration(days: age)).toIso8601String(),
      'resumeCount': 3,
      'restorationPayload': {
        'questionIds': ['q1', 'q2'],
        'selectedIndices': [0],
        'answerChecked': true,
        'unknownFeedbackMetadata': {'preserve': true}
      }
    };

/// MI-PARENT-08: rows carry the current pack's guide-covered subtopic by
/// default, so matching exercises the real subtopic contract.
const fixtureSubtopics = {
  'fractions': 'fractions_of_amount',
  'percentages': 'percentages',
  'ratio_proportion': 'ratio_proportion',
  'algebra': 'linear_equations_basic',
};
List<Map<String, dynamic>> pack(
        {String stage = 'KS3', String topic = 'algebra', String? subtopic}) =>
    [
      for (final id in ['q1', 'q2'])
        {
          'id': id,
          'stage': stage,
          'topicId': topic,
          'subtopicId': subtopic ?? fixtureSubtopics[topic] ?? topic,
          'options': ['1', '2'],
          'correct_index': 0
        }
    ];
Map<String, dynamic> completion(
        {String learner = 'synthetic-a',
        String lesson = 'lc3_ks3_linear_equations',
        String session = 'done-1',
        int age = 1}) =>
    {
      'schemaVersion': 1,
      'learnerScopeId': 'learner:$learner',
      'lessonId': lesson,
      'contentVersion': 1,
      'timestamp': now.subtract(Duration(days: age)).toIso8601String(),
      'type': 'practice_session_completed',
      'sessionInstanceId': session,
      'questionCount': 3,
      'correctCount': 1,
      'setId': 'fixture-set',
      'sessionIndex': 0
    };
ParentSupportRecommendation recommend(
        {Map<String, dynamic>? cp,
        List<Map<String, dynamic>> records = const [],
        List<Map<String, dynamic>>? content,
        String learner = 'synthetic-a',
        Map<String, String>? topics,
        Map<String, String>? stages,
        List<String>? rawRecords,
        String? rawCheckpoint}) =>
    recommendParentSupport(
        learnerId: learner,
        nowUtc: now,
        checkpoint: rawCheckpoint ?? (cp == null ? null : jsonEncode(cp)),
        records: rawRecords ?? records.map(jsonEncode).toList(),
        packRecords: content ?? pack(),
        lessonTopics: topics ??
            const {
              'lc3_ks3_linear_equations': 'algebra',
              'lc1_ks3_ratio_foundations': 'ratio_proportion'
            },
        lessonStages: stages ??
            const {
              'lc3_ks3_linear_equations': 'KS3',
              'lc1_ks3_ratio_foundations': 'KS3'
            },
        lessonVersions: const {
          'lc3_ks3_linear_equations': 1,
          'lc1_ks3_ratio_foundations': 1
        });

class DeferredSupportSource implements ParentProgressSource {
  final calls = <Completer<ParentProgressSnapshot>>[];
  @override
  Future<ParentProgressSnapshot> load(String id) {
    final c = Completer<ParentProgressSnapshot>();
    calls.add(c);
    return c.future;
  }
}

void main() {
  test('impossible calendar dates cannot normalise into fresh evidence', () {
    for (final stamp in [
      '2026-11-40T12:00:00Z',
      '2026-12-18T24:00:00Z',
      '2026-12-18T12:61:00Z',
      '2026-12-18T12:00:00+99:00'
    ]) {
      expect(
          recommend(records: [
            {...completion(), 'timestamp': stamp}
          ]).guideId,
          isNull);
      expect(recommend(cp: {...checkpoint(), 'updatedAtUtc': stamp}).guideId,
          isNull);
    }
    expect(
        recommend(records: [
          {...completion(), 'timestamp': '2026-12-18T13:00:00+01:00'}
        ]).state,
        ParentEvidenceState.completed);
  });

  test(
      'valid active session beats newer completed practice and has explicit contract',
      () {
    final r = recommend(
        cp: checkpoint(age: 2),
        records: [completion(lesson: 'lc1_ks3_ratio_foundations', age: 0)]);
    expect(r.state, ParentEvidenceState.active);
    expect(r.topicId, 'algebra');
    expect(r.guideId,
        parentMathsHelp.singleWhere((g) => g.topicId == 'algebra').id);
    expect(r.sessionId, 'cp-a');
    expect(r.source, 'continue_learning_checkpoint_v1');
    expect(r.evidenceAtUtc, now.subtract(const Duration(days: 2)));
    final json = r.toJson();
    expect(json['schemaVersion'], ParentSupportRecommendation.schema);
    expect(json['educatorReview'], 'pending');
    expect(json['stageReview'], 'pending');
    expect(() => json['guideId'] = 'bad', throwsUnsupportedError);
    expect(json.containsKey('restorationPayload'), isFalse);
  });
  test('most recent completed lesson binds exact version topic and stage', () {
    final r = recommend(records: [
      completion(age: 3),
      completion(lesson: 'lc1_ks3_ratio_foundations', session: 'new', age: 1)
    ]);
    expect(r.state, ParentEvidenceState.completed);
    expect(r.topicId, 'ratio_proportion');
    expect(r.sessionId, 'new');
    expect(r.source, 'lesson_evidence_v1');
  });
  for (final pair in [
    ('fractions', 'KS2'),
    ('percentages', 'KS2'),
    ('ratio_proportion', 'KS3'),
    ('algebra', 'KS3'),
  ]) {
    test('exact proposed guide pair ${pair.$1}/${pair.$2}', () {
      final r = recommend(
          cp: checkpoint(stage: pair.$2, topic: pair.$1),
          content: pack(stage: pair.$2, topic: pair.$1));
      expect(r.state, ParentEvidenceState.active);
      expect(r.guideId,
          parentMathsHelp.singleWhere((g) => g.topicId == pair.$1).id);
    });
  }
  test('MI-PARENT-08: geometry guide is browse-only at its KS2 audience', () {
    final r = recommend(
        cp: checkpoint(stage: 'KS2', topic: 'geometry_measures'),
        content: pack(stage: 'KS2', topic: 'geometry_measures'));
    expect(r.state, ParentEvidenceState.unsupported);
    expect(r.guideId, isNull);
    expect(r.explanation, contains('browse-only'));
  });
  test('compatible topic at incompatible stage is not transferred', () {
    final r =
        recommend(cp: checkpoint(stage: 'KS4'), content: pack(stage: 'KS4'));
    expect(r.state, ParentEvidenceState.unsupported);
    expect(r.guideId, isNull);
  });
  test('known topic without guide is unsupported, not an older completion', () {
    final r = recommend(
        cp: checkpoint(topic: 'decimals'),
        content: pack(topic: 'decimals'),
        records: [completion()]);
    expect(r.state, ParentEvidenceState.unsupported);
    expect(r.guideId, isNull);
  });
  test('empty and non-synthetic profiles receive no fabricated recommendation',
      () {
    expect(recommend().state, ParentEvidenceState.missing);
    expect(
        recommend(learner: 'real-child', cp: checkpoint(learner: 'real-child'))
            .state,
        ParentEvidenceState.unavailable);
    expect(
        recommend(learner: ' synthetic-a', cp: checkpoint()).guideId, isNull);
  });
  test('stale active falls back to recent completed evidence', () {
    final r = recommend(
        cp: checkpoint(age: 31),
        records: [completion(lesson: 'lc1_ks3_ratio_foundations')]);
    expect(r.state, ParentEvidenceState.completed);
    expect(r.topicId, 'ratio_proportion');
  });
  test('stale active and completed evidence withhold guide', () {
    for (final r in [
      recommend(cp: checkpoint(age: 31)),
      recommend(records: [completion(age: 31)])
    ]) {
      expect(r.state, ParentEvidenceState.stale);
      expect(r.guideId, isNull);
    }
    expect(
        recommend(cp: checkpoint(age: 30)).state, ParentEvidenceState.active);
  });
  test(
      'duplicate completed replay is idempotent, reordered keys also deduplicate',
      () {
    final c = completion();
    final reversed =
        Map<String, dynamic>.fromEntries(c.entries.toList().reversed);
    expect(recommend(records: [c, c, reversed]).state,
        ParentEvidenceState.completed);
  });
  test('conflicting same session and equal-latest sessions are ambiguous', () {
    expect(
        recommend(records: [
          completion(),
          {...completion(), 'correctCount': 2}
        ]).state,
        ParentEvidenceState.ambiguous);
    expect(
        recommend(records: [
          completion(),
          completion(session: 'second', lesson: 'lc1_ks3_ratio_foundations')
        ]).state,
        ParentEvidenceState.ambiguous);
    expect(
        recommend(records: [
          completion(),
          completion(lesson: 'lc1_ks3_ratio_foundations')
        ]).guideId,
        isNull);
  });
  test('future dates, missing IDs and undated records are rejected', () {
    for (final c in [
      {...completion(), 'timestamp': null},
      {...completion(), 'timestamp': '2026-12-18'},
      {...completion(), 'sessionInstanceId': null},
      completion(age: -1),
      {...completion(), 'schemaVersion': 2},
      {...completion(), 'questionCount': 0},
      {...completion(), 'correctCount': 4}
    ]) {
      final r = recommend(records: [c]);
      expect(r.state, ParentEvidenceState.unavailable);
      expect(r.guideId, isNull);
    }
    expect(recommend(cp: checkpoint(age: -1)).guideId, isNull);
  });
  test(
      'cross profile records/checkpoints and unowned legacy evidence are rejected',
      () {
    expect(recommend(cp: checkpoint(learner: 'synthetic-b')).guideId, isNull);
    expect(recommend(records: [completion(learner: 'synthetic-b')]).guideId,
        isNull);
    expect(
        recommend(records: [
          {...completion(), 'learnerScopeId': 'device-guest'}
        ]).guideId,
        isNull);
  });
  test('unknown lesson version and display labels never create associations',
      () {
    expect(
        recommend(records: [
          {...completion(), 'contentVersion': 2}
        ]).state,
        ParentEvidenceState.unsupported);
    expect(recommend(records: [completion(lesson: 'not-in-index')]).guideId,
        isNull);
    expect(recommend(cp: checkpoint(topic: 'Algebra')).guideId, isNull);
    expect(recommend(cp: checkpoint(topic: null)).guideId, isNull);
    expect(
        recommend(
            records: [completion()],
            topics: const {'lc3_ks3_linear_equations': 'Algebra'}).guideId,
        isNull);
  });
  test('corrupted JSON or future checkpoint schema is never repaired or used',
      () {
    expect(recommend(rawCheckpoint: '{broken').guideId, isNull);
    expect(
        recommend(cp: {...checkpoint(), 'schemaVersion': 9}).guideId, isNull);
    expect(recommend(rawRecords: ['{broken', jsonEncode(completion())]).guideId,
        isNull);
  });
  test('duplicate, missing, cross-stage or conflicting pack references refuse',
      () {
    for (final content in [
      [...pack(), pack().first],
      <Map<String, dynamic>>[],
      pack(stage: 'KS4'),
      pack(topic: 'fractions')
    ]) {
      expect(recommend(cp: checkpoint(), content: content).guideId, isNull);
    }
  });
  test('invalid saved indices or duplicate payload references refuse', () {
    for (final payload in [
      {
        'questionIds': ['q1', 'q1'],
        'selectedIndices': [0]
      },
      {
        'questionIds': ['q1', 'q2'],
        'selectedIndices': [9]
      },
      {
        'questionIds': ['q1'],
        'selectedIndices': [0]
      },
      {
        'questionIds': ['q1', 'q2'],
        'selectedIndices': []
      },
    ]) {
      expect(
          recommend(cp: {...checkpoint(), 'restorationPayload': payload})
              .guideId,
          isNull);
    }
  });
  test('unavailable content does not call a resume or learner writer', () {
    final r = recommendParentSupport(
        learnerId: 'synthetic-a',
        nowUtc: now,
        checkpoint: jsonEncode(checkpoint()),
        records: const [],
        lessonTopics: const {},
        lessonStages: const {},
        lessonVersions: const {});
    expect(r.state, ParentEvidenceState.unavailable);
    expect(r.guideId, isNull);
  });
  test('projection leaves every input byte and collection unchanged', () {
    final cp = checkpoint();
    final records = [completion()];
    final content = pack();
    final before = jsonEncode([cp, records, content]);
    recommend(cp: cp, records: records, content: content);
    expect(jsonEncode([cp, records, content]), before);
  });
  test('A-B-A pending support cannot revive old session or guide', () async {
    final source = DeferredSupportSource();
    final c = ParentProgressController(source);
    final first = c.select('synthetic-a');
    final second = c.select('synthetic-b');
    final latest = c.select('synthetic-a');
    expect(c.snapshot, isNull);
    source.calls[0].complete(ParentProgressSnapshot(
        learnerId: 'synthetic-a', support: recommend(cp: checkpoint())));
    source.calls[1].complete(ParentProgressSnapshot(learnerId: 'synthetic-b'));
    await first;
    await second;
    expect(c.snapshot, isNull);
    source.calls[2].complete(
        ParentProgressSnapshot(learnerId: 'synthetic-a', support: recommend()));
    await latest;
    expect(c.snapshot!.support!.state, ParentEvidenceState.missing);
    c.dispose();
  });
}
