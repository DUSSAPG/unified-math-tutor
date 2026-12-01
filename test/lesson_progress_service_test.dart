import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/services/local_account_scope_token_store.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';

import 'support/lesson_fixture.dart' show bindRatioRegistry;

/// Lesson progress evidence: viewed, completed, attempted, answered and
/// objective evidence are separate, only answered practice can move an
/// objective's evidence state, and stored LC-1 records stay valid.
const _lesson = 'lc1_ks3_ratio_foundations';
const _share = 'ks3_ratio.share';
const _bankSet = '$_lesson.practice_v1';

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

LessonProgressService get _p => LessonProgressService.instance;

Future<void> _answerBank(int q, bool correct) => _p.recordQuestionAnswered(
      lessonId: _lesson,
      contentVersion: 1,
      objectiveId: _share,
      contentRef: '$_lesson.practice.q${q.toString().padLeft(2, '0')}',
      sourceQuestionId: 'src$q',
      correct: correct,
    );

void main() {
  late Lesson lesson;

  setUpAll(() {
    final base = Lesson.bind(_json('assets/lessons/$_lesson.json'),
        _json('assets/lessons/$_lesson.en-GB.json'));
    lesson = base.withAssessment(LessonAssessmentPack.bind(
        _json('assets/lessons/lc2_ks3_ratio_assessment.json'),
        _json('assets/lessons/lc2_ks3_ratio_assessment.en-GB.json'),
        base,
        registry: bindRatioRegistry(base)));
  });

  ObjectiveEvidenceSummary evidence(String objectiveId) =>
      _p.objectiveEvidence(lesson: lesson, objectiveId: objectiveId);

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

  test('starts empty: every objective is not assessed', () {
    expect(_p.hasViewed(_lesson), isFalse);
    expect(_p.isCompleted(_lesson), isFalse);
    expect(_p.completedSessionCount(_lesson), 0);
    for (final o in lesson.objectives) {
      expect(evidence(o.id).state, ObjectiveEvidenceState.notAssessed);
    }
  });

  test('viewing and completing a lesson is never objective evidence', () async {
    await _p.recordLessonViewed(_lesson, 3);
    expect(_p.hasViewed(_lesson), isTrue);
    expect(_p.isCompleted(_lesson), isFalse);
    await _p.recordLessonCompleted(_lesson, 3);
    expect(_p.isCompleted(_lesson), isTrue);
    for (final o in lesson.objectives) {
      expect(evidence(o.id).state, ObjectiveEvidenceState.notAssessed,
          reason: 'finishing a lesson never counts as evidence for ${o.id}');
    }
  });

  test('evidence types are recorded separately with their details', () async {
    await _p.recordLessonViewed(_lesson, 3);
    await _p.recordPracticeAttempted(
        lessonId: _lesson, contentVersion: 3, setId: 's', sessionIndex: 0);
    await _answerBank(1, true);
    await _p.recordPracticeSessionCompleted(
      lessonId: _lesson,
      contentVersion: 3,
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
    expect(answer['objectiveId'], _share);
    expect(answer['contentRef'], '$_lesson.practice.q01');
    expect(answer['sourceQuestionId'], 'src1');
    expect(answer['result'], 'correct');
    expect(answer.containsKey('itemContentVersion'), isFalse,
        reason: 'bank answers keep the LC-1 record shape');
    for (final e in _p.evidenceForCurrentScope) {
      expect(e['learnerScopeId'], _p.currentLearnerScopeId);
      expect(e['lessonId'], _lesson);
    }
  });

  test('assessment answers record item version, format and detail additively',
      () async {
    await _p.recordQuestionAnswered(
      lessonId: _lesson,
      contentVersion: 3,
      objectiveId: 'ks3_ratio.simplify',
      contentRef: 'lc2_ks3_ratio_assessment.simplify_02',
      correct: false,
      itemContentVersion: 1,
      answerFormat: 'ratio',
      detail: 'equivalent_not_simplest',
    );
    final r = _p.evidenceForCurrentScope.single;
    expect(r['itemContentVersion'], 1);
    expect(r['answerFormat'], 'ratio');
    expect(r['detail'], 'equivalent_not_simplest');
    expect(r.containsKey('sourceQuestionId'), isFalse);
    expect(r['result'], 'incorrect');
  });

  test('LC-2R.C records the typed input contract version additively', () async {
    await _p.recordQuestionAnswered(
      lessonId: _lesson,
      contentVersion: 5,
      objectiveId: 'ks3_ratio.share',
      contentRef: 'lc2_ks3_ratio_assessment.share_05',
      correct: false,
      itemContentVersion: 1,
      answerFormat: 'integer',
      detail: 'non_integer',
      inputContractVersion: 2,
    );
    final r = _p.evidenceForCurrentScope.single;
    expect(r['inputContractVersion'], 2);
    expect(r['detail'], 'non_integer');
    expect(r['result'], 'incorrect');
  });

  test(
      'LC-2R.A leaves existing record formats unchanged: without the new '
      'arguments every record has exactly its LC-2 keys', () async {
    await _p.recordPracticeAttempted(
        lessonId: _lesson, contentVersion: 3, setId: 's', sessionIndex: 0);
    await _p.recordQuestionAnswered(
      lessonId: _lesson,
      contentVersion: 3,
      objectiveId: 'ks3_ratio.simplify',
      contentRef: 'lc2_ks3_ratio_assessment.simplify_02',
      correct: true,
      itemContentVersion: 1,
      answerFormat: 'ratio',
    );
    await _p.recordPracticeSessionCompleted(
      lessonId: _lesson,
      contentVersion: 3,
      setId: 's',
      sessionIndex: 0,
      correctCount: 1,
      questionCount: 1,
    );
    const common = {
      'schemaVersion',
      'type',
      'lessonId',
      'contentVersion',
      'timestamp',
      'learnerScopeId',
    };
    final keys = [for (final r in _p.evidenceForCurrentScope) r.keys.toSet()];
    expect(keys[0], {...common, 'setId', 'sessionIndex'});
    expect(keys[1], {
      ...common,
      'objectiveId',
      'contentRef',
      'itemContentVersion',
      'answerFormat',
      'result',
    });
    expect(keys[2],
        {...common, 'setId', 'sessionIndex', 'correctCount', 'questionCount'});
    expect(_p.evidenceForCurrentScope.map((r) => r['schemaVersion']).toSet(),
        {LessonProgressService.schemaVersion});
  });

  test(
      'LC-2R.A record types: session start returns a unique id; presentation, '
      'help and acknowledgement are additive records in the same store',
      () async {
    final a = await _p.recordAssessmentSessionStarted(
      lessonId: _lesson,
      contentVersion: 3,
      sessionKind: 'assessment',
      setId: 'lc2_ks3_ratio_assessment',
      setSessionIndex: 0,
      refs: const ['lc2_ks3_ratio_assessment.share_02'],
      evidencePolicyVersion: 3,
    );
    final b = await _p.recordAssessmentSessionStarted(
      lessonId: _lesson,
      contentVersion: 3,
      sessionKind: 'practice_only',
      setId: _bankSet,
      setSessionIndex: 1,
      refs: const ['$_lesson.practice.q01'],
      evidencePolicyVersion: 3,
    );
    expect(a, isNot(b));
    await _p.recordItemPresented(
      lessonId: _lesson,
      contentVersion: 3,
      sessionInstanceId: a,
      contentRef: 'lc2_ks3_ratio_assessment.share_02',
      objectiveId: _share,
      itemContentVersion: 1,
      exposureKey: 'k',
      structureId: 'ks3_ratio.share.part_part_share',
      evidencePolicyVersion: 3,
    );
    await _p.recordItemAssistance(
      lessonId: _lesson,
      contentVersion: 3,
      sessionInstanceId: a,
      contentRef: 'lc2_ks3_ratio_assessment.share_02',
      assistance: 'answer_revealed',
    );
    await _p.recordEvidencePolicySeen(
        lessonId: _lesson, contentVersion: 3, policyVersion: 3, changed: true);
    final records = _p.recordsFor(_lesson);
    expect(records.map((r) => r['type']), [
      'assessment_session_started',
      'assessment_session_started',
      'item_presented',
      'item_assistance',
      'evidence_policy_seen',
    ]);
    expect(records[0]['refs'], ['lc2_ks3_ratio_assessment.share_02']);
    expect(records[2]['sessionInstanceId'], a);
    expect(records[3]['assistance'], 'answer_revealed');
    expect(records[4]['policyVersion'], 3);
    expect(records[4]['noticeShown'], isTrue);
    // Policy-2 evidence ignores every new record type.
    for (final o in lesson.objectives) {
      expect(evidence(o.id).state, ObjectiveEvidenceState.notAssessed);
    }
    // They persist and reload like every other record.
    await _p.refreshForScopeChange();
    expect(_p.recordsFor(_lesson), hasLength(5));
  });

  test('all ten bank questions together count as one evidence group', () async {
    for (var q = 1; q <= 10; q++) {
      await _answerBank(q, true);
    }
    final share = evidence(_share);
    expect(share.countedGroups, 1,
        reason: 'every bank question shares one template');
    expect(share.state, ObjectiveEvidenceState.attempted);
    for (final id in [
      'ks3_ratio.notation',
      'ks3_ratio.simplify',
      'ks3_ratio.equivalent'
    ]) {
      expect(evidence(id).state, ObjectiveEvidenceState.notAssessed,
          reason: 'sharing answers never count for $id');
    }
  });

  test('session rotation follows completed sessions', () async {
    expect(_p.nextSessionIndex(_lesson, 2), 0);
    await _p.recordPracticeSessionCompleted(
      lessonId: _lesson,
      contentVersion: 3,
      setId: 's',
      sessionIndex: 0,
      correctCount: 3,
      questionCount: 5,
    );
    expect(_p.nextSessionIndex(_lesson, 2), 1);
    await _p.recordPracticeSessionCompleted(
      lessonId: _lesson,
      contentVersion: 3,
      setId: 's',
      sessionIndex: 1,
      correctCount: 3,
      questionCount: 5,
    );
    expect(_p.nextSessionIndex(_lesson, 2), 0);
  });

  test('evidence persists across a reload of the same scope', () async {
    await _p.recordLessonCompleted(_lesson, 3);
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
    await _p.recordLessonCompleted(_lesson, 3);
    expect(_p.evidenceForCurrentScope, isEmpty);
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
          'objectiveId': _share,
          'contentRef': '$_lesson.practice.q0$q',
          'sourceQuestionId': 'src$q',
          'result': 'correct',
        }),
      v1('practice_session_completed', {
        'setId': _bankSet,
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
    final share = evidence(_share);
    expect(share.countedGroups, 1,
        reason: 'the v1 bank answers still count, as one evidence group');
    expect(share.correctGroups, 1);
    expect(share.state, ObjectiveEvidenceState.attempted);

    // New evidence is appended; the v1 records are kept verbatim.
    await _p.recordLessonViewed(_lesson, 3);
    final prefs = await SharedPreferences.getInstance();
    final after = prefs.getStringList('lesson_evidence_v1_$scope')!;
    expect(after.take(stored.length), stored);
    expect(after, hasLength(stored.length + 1));
    expect(jsonDecode(after.last)['contentVersion'], 3);
  });
}
