import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/lesson/lesson.dart';
import 'learner_profiles_service.dart';
import 'learner_scope_resolver.dart';
import 'local_account_scope_token_store.dart';
import 'local_account_service.dart';
import 'onboarding_profile_service.dart';
import 'lesson_objective_evidence.dart';

export 'lesson_objective_evidence.dart'
    show
        ObjectiveEvidenceState,
        ObjectiveEvidenceSummary,
        LessonEvidenceThreshold;

/// The kinds of learning evidence a lesson records. Each is written only
/// for a completed learner action (see [LessonProgressService]).
enum LessonEvidenceType {
  lessonViewed('lesson_viewed'),
  lessonCompleted('lesson_completed'),
  practiceAttempted('practice_attempted'),
  questionAnswered('question_answered'),
  practiceSessionCompleted('practice_session_completed'),

  // LC-2R.A (policy 3), all additive. Old code ignores unknown types.

  /// A practice session instance began: its id, kind and item refs. Lets a
  /// relaunch resume the same session instead of starting a fresh one.
  assessmentSessionStarted('assessment_session_started'),

  /// A question was shown. Written before it can be answered, so a question
  /// seen but never answered still counts as exposed (D-5).
  itemPresented('item_presented'),

  /// Help (hint, worked step, revealed answer) was shown before answering.
  /// No current screen offers help; the type exists so help added later is
  /// recorded, and policy 3 already treats it as contamination.
  itemAssistance('item_assistance'),

  /// The learner has been shown objective states under this policy version
  /// (the one-time recalculation notice, LC-2R section 5).
  evidencePolicySeen('evidence_policy_seen');

  const LessonEvidenceType(this.wireValue);
  final String wireValue;
}

/// Minimal, profile-scoped, local-only lesson evidence (LC-1).
///
/// Follows `RatioFoundationsProgressService` exactly for scoping and
/// storage (one `SharedPreferences` string list per learner scope, corrupt
/// records skipped, records stamped with their scope). No network, no
/// Firebase, no analytics.
class LessonProgressService {
  LessonProgressService._();
  static final instance = LessonProgressService._();

  static const _keyPrefix = 'lesson_evidence_v1_';
  static const schemaVersion = 1;

  SharedPreferences? _prefs;
  bool _initialized = false;
  String? _localAccountScopeToken;
  LearnerScopeId _currentScope = LearnerScopeId.deviceGuest;
  List<Map<String, dynamic>> _evidence = [];

  final ValueNotifier<int> updateSerial = ValueNotifier(0);
  int _sessionCounter = 0;

  bool get isInitialized => _initialized;

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _localAccountScopeToken =
        await LocalAccountScopeTokenStore.instance.ensureToken();
    _currentScope = _resolveScope();
    _load();
    _initialized = true;
    updateSerial.value++;
  }

  /// Re-resolves the learner scope on screen entry, as
  /// `RatioFoundationsProgressService.refreshForScopeChange` does.
  Future<void> refreshForScopeChange() async {
    if (!_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _currentScope = _resolveScope();
    _load();
    updateSerial.value++;
  }

  LearnerScopeId _resolveScope() => resolveLearnerScope(
        userType: OnboardingProfileService.instance.userType.value,
        activeLearnerId: LearnerProfilesService.instance.activeLearnerId.value,
        isSignedInLocally: LocalAccountService.instance.state.isSignedIn,
        localAccountScopeToken: _localAccountScopeToken,
      );

  String get currentLearnerScopeId => _currentScope.value;
  String get _key => '$_keyPrefix${_currentScope.value}';

  void _load() {
    final raw = _prefs?.getStringList(_key) ?? const [];
    final decoded = <Map<String, dynamic>>[];
    for (final entry in raw) {
      try {
        final parsed = jsonDecode(entry);
        if (parsed is Map<String, dynamic> &&
            parsed['learnerScopeId'] == _currentScope.value) {
          decoded.add(parsed);
        }
      } catch (_) {
        // Skip one corrupt record rather than lose the scope's evidence.
      }
    }
    _evidence = decoded;
  }

  List<Map<String, dynamic>> get evidenceForCurrentScope =>
      List.unmodifiable(_evidence);

  /// Every record of [lessonId] in this scope, in stored order (policy 3
  /// and the session composer read these).
  List<Map<String, dynamic>> recordsFor(String lessonId) => [
        for (final e in _evidence)
          if (e['lessonId'] == lessonId) e,
      ];

  Iterable<Map<String, dynamic>> _of(String lessonId, LessonEvidenceType t) =>
      _evidence
          .where((e) => e['lessonId'] == lessonId && e['type'] == t.wireValue);

  Future<void> _record(
    String lessonId,
    int contentVersion,
    LessonEvidenceType type, [
    Map<String, dynamic> details = const {},
  ]) async {
    if (!_initialized) return;
    final record = <String, dynamic>{
      'schemaVersion': schemaVersion,
      'type': type.wireValue,
      'lessonId': lessonId,
      'contentVersion': contentVersion,
      ...details,
      'timestamp': DateTime.now().toUtc().toIso8601String(),
      'learnerScopeId': _currentScope.value,
    };
    _evidence = [..._evidence, record];
    await _prefs?.setStringList(_key, _evidence.map(jsonEncode).toList());
    updateSerial.value++;
  }

  Future<void> recordLessonViewed(String lessonId, int contentVersion) =>
      _record(lessonId, contentVersion, LessonEvidenceType.lessonViewed);

  /// Recorded only when the learner finishes the worked examples and
  /// chooses to finish the lesson. Not mastery.
  Future<void> recordLessonCompleted(String lessonId, int contentVersion) =>
      _record(lessonId, contentVersion, LessonEvidenceType.lessonCompleted);

  /// Recorded once per session, when the first answer is checked (opening
  /// practice alone is not an attempt).
  Future<void> recordPracticeAttempted({
    required String lessonId,
    required int contentVersion,
    required String setId,
    required int sessionIndex,
    String? sessionInstanceId,
  }) =>
      _record(lessonId, contentVersion, LessonEvidenceType.practiceAttempted, {
        'setId': setId,
        'sessionIndex': sessionIndex,
        if (sessionInstanceId != null) 'sessionInstanceId': sessionInstanceId,
      });

  /// [sourceQuestionId] is set for referenced bank questions.
  /// [itemContentVersion] and [answerFormat] are set for original
  /// assessment items (LC-2); [detail] records why a typed answer was
  /// marked wrong (e.g. `equivalent_not_simplest`). All additive: LC-1
  /// records without them stay valid.
  Future<void> recordQuestionAnswered({
    required String lessonId,
    required int contentVersion,
    required String objectiveId,
    required String contentRef,
    String? sourceQuestionId,
    required bool correct,
    int? itemContentVersion,
    String? answerFormat,
    String? detail,
    String? sessionInstanceId,
    String? exposureKey,
    String? structureId,
    String? assistance,
    int? evidencePolicyVersion,
    int? inputContractVersion,
  }) =>
      _record(lessonId, contentVersion, LessonEvidenceType.questionAnswered, {
        'objectiveId': objectiveId,
        'contentRef': contentRef,
        if (sourceQuestionId != null) 'sourceQuestionId': sourceQuestionId,
        if (itemContentVersion != null)
          'itemContentVersion': itemContentVersion,
        if (answerFormat != null) 'answerFormat': answerFormat,
        if (detail != null) 'detail': detail,
        // LC-2R.A additive fields; exposureKey and structureId are audit
        // snapshots (the catalogue stays authoritative).
        if (sessionInstanceId != null) 'sessionInstanceId': sessionInstanceId,
        if (exposureKey != null) 'exposureKey': exposureKey,
        if (structureId != null) 'structureId': structureId,
        if (assistance != null) 'assistance': assistance,
        if (evidencePolicyVersion != null)
          'evidencePolicyVersion': evidencePolicyVersion,
        // LC-2R.C (C-4): typed answers marked under input contract 2.
        // Absent on older records, which are read unchanged.
        if (inputContractVersion != null)
          'inputContractVersion': inputContractVersion,
        'result': correct ? 'correct' : 'incorrect',
      });

  Future<void> recordPracticeSessionCompleted({
    required String lessonId,
    required int contentVersion,
    required String setId,
    required int sessionIndex,
    required int correctCount,
    required int questionCount,
    String? sessionInstanceId,
  }) =>
      _record(lessonId, contentVersion,
          LessonEvidenceType.practiceSessionCompleted, {
        'setId': setId,
        'sessionIndex': sessionIndex,
        'correctCount': correctCount,
        'questionCount': questionCount,
        if (sessionInstanceId != null) 'sessionInstanceId': sessionInstanceId,
      });

  /// Starts a session instance and returns its id (LC-2R.A). [sessionKind]
  /// is `assessment` or `practice_only`; [refs] are the items in order.
  Future<String> recordAssessmentSessionStarted({
    required String lessonId,
    required int contentVersion,
    required String sessionKind,
    required String setId,
    required int setSessionIndex,
    required List<String> refs,
    required int evidencePolicyVersion,
  }) async {
    final id = 'si_${DateTime.now().toUtc().microsecondsSinceEpoch}_'
        '${_evidence.length}_${_sessionCounter++}';
    await _record(
        lessonId, contentVersion, LessonEvidenceType.assessmentSessionStarted, {
      'sessionInstanceId': id,
      'sessionKind': sessionKind,
      'setId': setId,
      'setSessionIndex': setSessionIndex,
      'refs': refs,
      'evidencePolicyVersion': evidencePolicyVersion,
    });
    return id;
  }

  /// Records that a question is on screen. Awaited before it can be
  /// answered (exposure before answerability, LC-2R.A).
  Future<void> recordItemPresented({
    required String lessonId,
    required int contentVersion,
    required String sessionInstanceId,
    required String contentRef,
    required String objectiveId,
    int? itemContentVersion,
    String? exposureKey,
    String? structureId,
    required int evidencePolicyVersion,
  }) =>
      _record(lessonId, contentVersion, LessonEvidenceType.itemPresented, {
        'sessionInstanceId': sessionInstanceId,
        'contentRef': contentRef,
        'objectiveId': objectiveId,
        if (itemContentVersion != null)
          'itemContentVersion': itemContentVersion,
        if (exposureKey != null) 'exposureKey': exposureKey,
        if (structureId != null) 'structureId': structureId,
        'evidencePolicyVersion': evidencePolicyVersion,
      });

  /// Records help shown before answering ([assistance] is
  /// `hint_before_answer`, `worked_step_before_answer` or
  /// `answer_revealed`). The answer that follows never counts.
  Future<void> recordItemAssistance({
    required String lessonId,
    required int contentVersion,
    required String sessionInstanceId,
    required String contentRef,
    required String assistance,
  }) =>
      _record(lessonId, contentVersion, LessonEvidenceType.itemAssistance, {
        'sessionInstanceId': sessionInstanceId,
        'contentRef': contentRef,
        'assistance': assistance,
      });

  /// The learner has seen results under [policyVersion]; [changed] says
  /// whether the recalculation notice was shown.
  Future<void> recordEvidencePolicySeen({
    required String lessonId,
    required int contentVersion,
    required int policyVersion,
    required bool changed,
  }) =>
      _record(lessonId, contentVersion, LessonEvidenceType.evidencePolicySeen, {
        'policyVersion': policyVersion,
        'noticeShown': changed,
      });

  bool hasViewed(String lessonId) =>
      _of(lessonId, LessonEvidenceType.lessonViewed).isNotEmpty;

  bool isCompleted(String lessonId) =>
      _of(lessonId, LessonEvidenceType.lessonCompleted).isNotEmpty;

  int completedSessionCount(String lessonId) =>
      _of(lessonId, LessonEvidenceType.practiceSessionCompleted).length;

  /// Which fixed session the next practice run uses: rotates through the
  /// lesson's sessions as sessions are completed.
  int nextSessionIndex(String lessonId, int sessionCount) =>
      completedSessionCount(lessonId) % sessionCount;

  /// Evidence for one objective of [lesson], derived on read from this
  /// scope's answers (any lesson content version) and, through the lesson
  /// pack's declared mappings only, from [ratioFoundationsRecords]. See
  /// `lesson_objective_evidence.dart` for the rules. Never stored.
  ObjectiveEvidenceSummary objectiveEvidence({
    required Lesson lesson,
    required String objectiveId,
    Iterable<Map<String, dynamic>> ratioFoundationsRecords = const [],
  }) =>
      evaluateObjectiveEvidence(
        objectiveId,
        collectLessonEvidenceUnits(
          lesson: lesson,
          lessonRecords:
              _evidence.where((e) => e['lessonId'] == lesson.lessonId),
          ratioFoundationsRecords: ratioFoundationsRecords,
        ),
      );

  /// Test isolation only.
  void resetForTests() {
    _prefs = null;
    _initialized = false;
    _localAccountScopeToken = null;
    _currentScope = LearnerScopeId.deviceGuest;
    _evidence = [];
    _sessionCounter = 0;
  }
}
