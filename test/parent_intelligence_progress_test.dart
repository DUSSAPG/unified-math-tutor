import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_progress.dart';
import 'package:unified_math_tutor/models/continue_learning_checkpoint.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/services/local_account_scope_token_store.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';

Map<String, dynamic> answer(
        {String owner = 'a',
        String ref = 'q1',
        bool correct = true,
        String session = 's1',
        String day = '2026-01-01'}) =>
    {
      'schemaVersion': 1,
      'learnerScopeId': 'learner:$owner',
      'lessonId': 'algebra',
      'contentVersion': 1,
      'timestamp': '${day}T12:00:00Z',
      'type': 'question_answered',
      'contentRef': ref,
      'sessionInstanceId': session,
      'result': correct ? 'correct' : 'incorrect',
    };

ParentProgressSnapshot project(List<Map<String, dynamic>> records,
        {String? checkpoint}) =>
    projectParentProgress(
        learnerId: 'a',
        records: records.map(jsonEncode).toList(),
        checkpoint: checkpoint,
        lessonTopics: const {'algebra': 'algebra'});

class PendingSource implements ParentProgressSource {
  final calls = <Completer<ParentProgressSnapshot>>[];
  @override
  Future<ParentProgressSnapshot> load(String learnerId) {
    final c = Completer<ParentProgressSnapshot>();
    calls.add(c);
    return c.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('empty records remain empty, no fabricated topic or completion', () {
    final s = project([]);
    expect([s.answered, s.correct, s.completedSessions], [0, 0, 0]);
    expect(s.topics, isEmpty);
    expect(s.days, isEmpty);
    expect(s.unfinished, isNull);
  });
  test('answers and completion summaries are not added together', () {
    final s = project([
      answer(),
      answer(ref: 'q2', correct: false),
      {
        ...answer(),
        'type': 'practice_session_completed',
        'questionCount': 2,
        'correctCount': 1,
      }
    ]);
    expect([s.completedSessions, s.answered, s.correct], [1, 2, 1]);
    expect(s.topics, ['Algebra']);
  });
  test('cross-scope record and checkpoint never counted', () {
    final s = project([answer(owner: 'b')],
        checkpoint: jsonEncode(ContinueLearningCheckpoint(
            schemaVersion: 1,
            checkpointId: 'c',
            learnerScopeId: 'learner:b',
            activityType: ContinueLearningActivityType.practiceSession,
            contentVersion: '1',
            curriculumLevel: 'KS3',
            topicId: 'algebra',
            currentStep: 1,
            totalSteps: 3,
            startedAtUtc: DateTime.utc(2026),
            updatedAtUtc: DateTime.utc(2026),
            resumeCount: 0,
            restorationPayload: const {}).toJson()));
    expect(s.answered, 0);
    expect(s.unfinished, isNull);
    expect(s.incompleteRecords, isTrue);
  });
  test('scope-matching checkpoint is a recorded unfinished session', () {
    final c = ContinueLearningCheckpoint(
        schemaVersion: 1,
        checkpointId: 'c',
        learnerScopeId: 'learner:a',
        activityType: ContinueLearningActivityType.practiceSession,
        contentVersion: '1',
        curriculumLevel: 'KS3',
        topicId: 'algebra',
        currentStep: 1,
        totalSteps: 3,
        startedAtUtc: DateTime.utc(2026),
        updatedAtUtc: DateTime.utc(2026),
        resumeCount: 0,
        restorationPayload: const {});
    expect(
        project([], checkpoint: jsonEncode(c.toJson())).unfinished?.currentStep,
        1);
  });
  test('replayed answer/completion are counted once; conflicts excluded', () {
    final a = answer();
    final c = {
      ...a,
      'type': 'practice_session_completed',
      'questionCount': 1,
      'correctCount': 1
    };
    expect(project([a, a, c, c]).answered, 1);
    expect(project([a, a, c, c]).completedSessions, 1);
    final conflict = project([
      a,
      {...a, 'result': 'incorrect'},
      c,
      {...c, 'correctCount': 0}
    ]);
    expect([conflict.answered, conflict.completedSessions], [0, 0]);
    expect(conflict.incompleteRecords, isTrue);
  });
  test('legacy exact records deduplicated without combining different dates',
      () {
    final a = answer()..remove('sessionInstanceId');
    final b = {...a, 'timestamp': '2026-01-02T12:00:00Z'};
    expect(project([a, a, b]).answered, 2);
  });
  test('corrupt, unsupported, invalid result/count excluded without repair',
      () {
    for (final invalid in [
      {...answer(), 'schemaVersion': 2},
      {...answer(), 'schemaVersion': 1.0},
      {...answer(), 'result': 'mastered'},
      {...answer(), 'contentRef': ''},
      {
        ...answer(),
        'type': 'practice_session_completed',
        'questionCount': 1,
        'correctCount': 3
      },
    ]) {
      final s = project([invalid]);
      expect(s.answered + s.completedSessions, 0);
      expect(s.incompleteRecords, isTrue);
    }
    expect(
        projectParentProgress(
            learnerId: 'a',
            records: ['{'],
            checkpoint: '{',
            lessonTopics: const {}).incompleteRecords,
        isTrue);
  });
  test('activity timeline requires actual dated answers, not inferred ability',
      () {
    final s = project(
        [answer(), answer(ref: 'q2', day: '2026-01-03', correct: false)]);
    expect(s.days, {
      '2026-01-01': [1, 1],
      '2026-01-03': [1, 0]
    });
  });
  test('unknown lesson cannot invent a topic', () {
    expect(
        project([
          {...answer(), 'lessonId': 'unmapped'}
        ]).topics,
        isEmpty);
  });
  test('switch clears synchronously; late A and stale A-B-A never revive',
      () async {
    final source = PendingSource();
    final c = ParentProgressController(source);
    final a = c.select('a');
    final b = c.select('b');
    final a2 = c.select('a');
    expect(c.snapshot, isNull);
    expect(c.loading, isTrue);
    source.calls[0]
        .complete(const ParentProgressSnapshot(learnerId: 'a', answered: 99));
    source.calls[1]
        .complete(const ParentProgressSnapshot(learnerId: 'b', answered: 22));
    await a;
    await b;
    expect(c.snapshot, isNull);
    source.calls[2]
        .complete(const ParentProgressSnapshot(learnerId: 'a', answered: 1));
    await a2;
    expect(c.snapshot?.answered, 1);
    await c.select(null);
    expect(c.snapshot, isNull);
    c.dispose();
  });
  test('wrong scope and failed response leave no old records', () async {
    final s = PendingSource();
    final c = ParentProgressController(s);
    final first = c.select('a');
    s.calls[0].complete(const ParentProgressSnapshot(learnerId: 'b'));
    await first;
    expect(c.failed, isTrue);
    expect(c.snapshot, isNull);
    final retry = c.select('a');
    s.calls[1].completeError(StateError('synthetic'));
    await retry;
    expect(c.failed, isTrue);
    c.dispose();
  });
  test('disposed and cleared controller ignores late callbacks', () async {
    final s = PendingSource();
    final c = ParentProgressController(s);
    final a = c.select('a');
    c.dispose();
    s.calls.single.complete(const ParentProgressSnapshot(learnerId: 'a'));
    await a;
  });
  test(
      'real synthetic storage through existing writer is read-only and isolated',
      () async {
    SharedPreferences.setMockInitialValues({});
    await OnboardingProfileService.instance.init();
    await OnboardingProfileService.instance.setUserType('parent');
    await LearnerProfilesService.instance.init();
    final id =
        await LearnerProfilesService.instance.addLearner('Synthetic only');
    await LocalAccountService.instance.init();
    final writer = LessonProgressService.instance;
    writer.resetForTests();
    await writer.init();
    await writer.recordQuestionAnswered(
        lessonId: 'lc1_ks3_ratio_foundations',
        contentVersion: 1,
        objectiveId: 'test',
        contentRef: 'q1',
        correct: true,
        sessionInstanceId: 's1');
    await writer.recordPracticeSessionCompleted(
        lessonId: 'lc1_ks3_ratio_foundations',
        contentVersion: 1,
        setId: 'set',
        sessionIndex: 0,
        correctCount: 1,
        questionCount: 1,
        sessionInstanceId: 's1');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'practice_session_history', 'unscoped must not be read');
    await prefs.setString('continue_learning_checkpoint_v1_learner:$id', '{');
    final before = {for (final k in prefs.getKeys()) k: prefs.get(k)};
    final a = await LocalParentProgressSource().load(id);
    final b = await LocalParentProgressSource().load('other-synthetic');
    expect([a.answered, a.correct, a.completedSessions], [1, 1, 1]);
    expect(a.topics, ['Ratio and proportion']);
    expect(b.answered, 0);
    expect(b.completedSessions, 0);
    expect({for (final k in prefs.getKeys()) k: prefs.get(k)}, before);
    writer.resetForTests();
    LocalAccountScopeTokenStore.instance.resetForTests();
  });
}
