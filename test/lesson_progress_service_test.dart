import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/services/local_account_scope_token_store.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';

/// LC-1 progress evidence: viewed, completed, attempted, answered and
/// objective evidence are separate, and only answered practice can move
/// an objective's evidence state.
const _lesson = 'lc1_ks3_ratio_foundations';
const _objective = 'ks3_ratio.share';

LessonProgressService get _p => LessonProgressService.instance;

Future<void> _answer(int q, bool correct) => _p.recordQuestionAnswered(
      lessonId: _lesson,
      contentVersion: 1,
      objectiveId: _objective,
      contentRef: '$_lesson.practice.q${q.toString().padLeft(2, '0')}',
      sourceQuestionId: 'src$q',
      correct: correct,
    );

ObjectiveEvidenceState _state({bool hasPractice = true}) =>
    _p.objectiveEvidence(
      lessonId: _lesson,
      objectiveId: _objective,
      objectiveHasPractice: hasPractice,
    );

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await OnboardingProfileService.instance.init();
    await LearnerProfilesService.instance.init();
    await LocalAccountService.instance.init();
    await _p.init();
  });

  tearDown(() {
    _p.resetForTests();
    LocalAccountScopeTokenStore.instance.resetForTests();
  });

  test('starts empty', () {
    expect(_p.hasViewed(_lesson), isFalse);
    expect(_p.isCompleted(_lesson), isFalse);
    expect(_p.completedSessionCount(_lesson), 0);
    expect(_state(), ObjectiveEvidenceState.noEvidence);
  });

  test('viewing is not completion, and completion is not mastery', () async {
    await _p.recordLessonViewed(_lesson, 1);
    expect(_p.hasViewed(_lesson), isTrue);
    expect(_p.isCompleted(_lesson), isFalse);
    await _p.recordLessonCompleted(_lesson, 1);
    expect(_p.isCompleted(_lesson), isTrue);
    expect(_state(), ObjectiveEvidenceState.noEvidence,
        reason: 'finishing a lesson never counts as mastery');
  });

  test('objectives without practice are never assessed', () async {
    await _p.recordLessonCompleted(_lesson, 1);
    for (var q = 1; q <= 6; q++) {
      await _answer(q, true);
    }
    expect(_state(hasPractice: false), ObjectiveEvidenceState.notAssessed);
  });

  test('evidence types are recorded separately with their details', () async {
    await _p.recordLessonViewed(_lesson, 1);
    await _p.recordPracticeAttempted(
        lessonId: _lesson, contentVersion: 1, setId: 's', sessionIndex: 0);
    await _answer(1, true);
    await _p.recordPracticeSessionCompleted(
      lessonId: _lesson,
      contentVersion: 1,
      setId: 's',
      sessionIndex: 0,
      correctCount: 1,
      questionCount: 5,
    );
    final types = _p.evidenceForCurrentScope.map((e) => e['type']).toList();
    expect(types, [
      'lesson_viewed',
      'practice_attempted',
      'question_answered',
      'practice_session_completed',
    ]);
    final answer = _p.evidenceForCurrentScope[2];
    expect(answer['objectiveId'], _objective);
    expect(answer['contentRef'], '$_lesson.practice.q01');
    expect(answer['sourceQuestionId'], 'src1');
    expect(answer['result'], 'correct');
    for (final e in _p.evidenceForCurrentScope) {
      expect(e['learnerScopeId'], _p.currentLearnerScopeId);
      expect(e['lessonId'], _lesson);
      expect(e['contentVersion'], 1);
    }
  });

  test('fewer answers than the window is "practice attempted", not judged',
      () async {
    for (var q = 1; q <= 4; q++) {
      await _answer(q, true);
      expect(_state(), ObjectiveEvidenceState.practiceAttempted,
          reason: '$q answers is too few to judge, even if all correct');
    }
    await _answer(5, false);
    expect(_state(), ObjectiveEvidenceState.belowThreshold,
        reason: '5 answers can be judged; 4 distinct correct is below it');
  });

  test('threshold needs 5 distinct correct and 4 of the last 5', () async {
    // The same question five times is not five distinct questions.
    for (var i = 0; i < 5; i++) {
      await _answer(1, true);
    }
    expect(_state(), ObjectiveEvidenceState.belowThreshold);
    for (var q = 2; q <= 4; q++) {
      await _answer(q, true);
    }
    expect(_state(), ObjectiveEvidenceState.belowThreshold,
        reason: 'only 4 distinct correct so far');
    await _answer(5, true);
    expect(_state(), ObjectiveEvidenceState.thresholdMet);
    // Two recent wrong answers drop the recent window below 4 of 5.
    await _answer(6, false);
    await _answer(7, false);
    expect(_state(), ObjectiveEvidenceState.belowThreshold);
  });

  test('existing LC-1 (content v1) progress is preserved and still counts',
      () async {
    final scope = _p.currentLearnerScopeId;
    _p.resetForTests();
    String v1(String type, [Map<String, Object> extra = const {}]) =>
        jsonEncode({
          'schemaVersion': 1,
          'type': type,
          'lessonId': _lesson,
          'contentVersion': 1,
          ...extra,
          'timestamp': '2026-11-29T10:00:00.000Z',
          'learnerScopeId': scope,
        });
    final stored = [
      v1('lesson_viewed'),
      v1('lesson_completed'),
      for (var q = 1; q <= 5; q++)
        v1('question_answered', {
          'objectiveId': _objective,
          'contentRef': '$_lesson.practice.q0$q',
          'sourceQuestionId': 'src$q',
          'result': 'correct',
        }),
      v1('practice_session_completed', {
        'setId': 's',
        'sessionIndex': 0,
        'correctCount': 5,
        'questionCount': 5,
      }),
    ];
    SharedPreferences.setMockInitialValues(
        {'lesson_evidence_v1_$scope': stored});
    LocalAccountScopeTokenStore.instance.resetForTests();
    await _p.init();
    expect(_p.hasViewed(_lesson), isTrue);
    expect(_p.isCompleted(_lesson), isTrue);
    expect(_p.completedSessionCount(_lesson), 1);
    expect(_state(), ObjectiveEvidenceState.thresholdMet,
        reason: 'v1 answers refer to the same stable practice items');

    // New (v2) evidence is appended; the v1 records are kept verbatim.
    await _p.recordLessonViewed(_lesson, 2);
    final prefs = await SharedPreferences.getInstance();
    final after = prefs.getStringList('lesson_evidence_v1_$scope')!;
    expect(after.take(stored.length), stored);
    expect(after, hasLength(stored.length + 1));
    expect(jsonDecode(after.last)['contentVersion'], 2);
  });

  test('session rotation follows completed sessions', () async {
    expect(_p.nextSessionIndex(_lesson, 2), 0);
    await _p.recordPracticeSessionCompleted(
      lessonId: _lesson,
      contentVersion: 1,
      setId: 's',
      sessionIndex: 0,
      correctCount: 3,
      questionCount: 5,
    );
    expect(_p.nextSessionIndex(_lesson, 2), 1);
    await _p.recordPracticeSessionCompleted(
      lessonId: _lesson,
      contentVersion: 1,
      setId: 's',
      sessionIndex: 1,
      correctCount: 3,
      questionCount: 5,
    );
    expect(_p.nextSessionIndex(_lesson, 2), 0);
  });

  test('evidence persists across a reload of the same scope', () async {
    await _p.recordLessonCompleted(_lesson, 1);
    _p.resetForTests();
    await _p.init();
    expect(_p.isCompleted(_lesson), isTrue);
  });

  test('a corrupt or foreign-scope record is skipped, not trusted', () async {
    final scope = _p.currentLearnerScopeId;
    _p.resetForTests();
    SharedPreferences.setMockInitialValues({
      'lesson_evidence_v1_$scope': [
        '{not json',
        '{"type":"lesson_completed","lessonId":"$_lesson","learnerScopeId":"someone_else"}',
      ],
    });
    LocalAccountScopeTokenStore.instance.resetForTests();
    await _p.init();
    expect(_p.isCompleted(_lesson), isFalse);
  });

  test('nothing is recorded before init', () async {
    _p.resetForTests();
    await _p.recordLessonCompleted(_lesson, 1);
    expect(_p.evidenceForCurrentScope, isEmpty);
  });
}
