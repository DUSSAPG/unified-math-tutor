import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/services/local_account_scope_token_store.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';

/// LC-1 progress evidence: viewed, completed, attempted, answered and
/// objective mastery are separate, and only answered practice can move
/// mastery.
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

ObjectiveMasteryEvidence _mastery({bool hasPractice = true}) =>
    _p.masteryEvidence(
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
    expect(_mastery(), ObjectiveMasteryEvidence.noEvidence);
  });

  test('viewing is not completion, and completion is not mastery', () async {
    await _p.recordLessonViewed(_lesson, 1);
    expect(_p.hasViewed(_lesson), isTrue);
    expect(_p.isCompleted(_lesson), isFalse);
    await _p.recordLessonCompleted(_lesson, 1);
    expect(_p.isCompleted(_lesson), isTrue);
    expect(_mastery(), ObjectiveMasteryEvidence.noEvidence,
        reason: 'finishing a lesson never counts as mastery');
  });

  test('objectives without practice are never assessed', () async {
    await _p.recordLessonCompleted(_lesson, 1);
    for (var q = 1; q <= 6; q++) {
      await _answer(q, true);
    }
    expect(_mastery(hasPractice: false), ObjectiveMasteryEvidence.notAssessed);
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

  test('mastery needs 5 distinct correct and 4 of the last 5', () async {
    // The same question five times is not five distinct questions.
    for (var i = 0; i < 5; i++) {
      await _answer(1, true);
    }
    expect(_mastery(), ObjectiveMasteryEvidence.developing);
    for (var q = 2; q <= 4; q++) {
      await _answer(q, true);
    }
    expect(_mastery(), ObjectiveMasteryEvidence.developing,
        reason: 'only 4 distinct correct so far');
    await _answer(5, true);
    expect(_mastery(), ObjectiveMasteryEvidence.demonstrated);
    // Two recent wrong answers drop the recent window below 4 of 5.
    await _answer(6, false);
    await _answer(7, false);
    expect(_mastery(), ObjectiveMasteryEvidence.developing);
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
