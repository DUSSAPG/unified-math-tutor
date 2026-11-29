import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'learner_profiles_service.dart';
import 'learner_scope_resolver.dart';
import 'local_account_scope_token_store.dart';
import 'local_account_service.dart';
import 'onboarding_profile_service.dart';

/// The kinds of learning evidence a lesson records. Each is written only
/// for a completed learner action (see [LessonProgressService]).
enum LessonEvidenceType {
  lessonViewed('lesson_viewed'),
  lessonCompleted('lesson_completed'),
  practiceAttempted('practice_attempted'),
  questionAnswered('question_answered'),
  practiceSessionCompleted('practice_session_completed');

  const LessonEvidenceType(this.wireValue);
  final String wireValue;
}

/// What the recorded practice evidence says about one objective (LC-1R).
///
/// Derived on read from `question_answered` records; never stored, so
/// changing these states never rewrites learner data. Viewing or completing
/// a lesson never moves an objective out of [notAssessed] or [noEvidence].
/// [thresholdMet] means the evidence threshold
/// ([LessonProgressService.thresholdRule]) is met by the lesson's own
/// practice; it is not a claim of whole-objective mastery.
enum ObjectiveEvidenceState {
  /// The lesson has no practice for this objective, so it cannot be judged.
  notAssessed,

  /// Practice exists but nothing has been answered yet.
  noEvidence,

  /// Some answers recorded, but fewer than
  /// [LessonProgressService.thresholdRecentWindow]: too few to judge.
  practiceAttempted,

  /// Enough answers to judge, and the threshold is not met.
  belowThreshold,

  /// The threshold is met.
  thresholdMet,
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

  /// Evidence threshold for an objective with practice: at least
  /// [thresholdDistinctCorrect] different questions answered correctly, and
  /// at least [thresholdRecentCorrect] of the most recent
  /// [thresholdRecentWindow] answers for that objective correct.
  static const thresholdDistinctCorrect = 5;
  static const thresholdRecentWindow = 5;
  static const thresholdRecentCorrect = 4;
  static const thresholdRule =
      '>= $thresholdDistinctCorrect distinct correct questions and '
      '>= $thresholdRecentCorrect of the last $thresholdRecentWindow answers '
      'correct';

  SharedPreferences? _prefs;
  bool _initialized = false;
  String? _localAccountScopeToken;
  LearnerScopeId _currentScope = LearnerScopeId.deviceGuest;
  List<Map<String, dynamic>> _evidence = [];

  final ValueNotifier<int> updateSerial = ValueNotifier(0);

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
  }) =>
      _record(lessonId, contentVersion, LessonEvidenceType.practiceAttempted, {
        'setId': setId,
        'sessionIndex': sessionIndex,
      });

  Future<void> recordQuestionAnswered({
    required String lessonId,
    required int contentVersion,
    required String objectiveId,
    required String contentRef,
    required String sourceQuestionId,
    required bool correct,
  }) =>
      _record(lessonId, contentVersion, LessonEvidenceType.questionAnswered, {
        'objectiveId': objectiveId,
        'contentRef': contentRef,
        'sourceQuestionId': sourceQuestionId,
        'result': correct ? 'correct' : 'incorrect',
      });

  Future<void> recordPracticeSessionCompleted({
    required String lessonId,
    required int contentVersion,
    required String setId,
    required int sessionIndex,
    required int correctCount,
    required int questionCount,
  }) =>
      _record(lessonId, contentVersion,
          LessonEvidenceType.practiceSessionCompleted, {
        'setId': setId,
        'sessionIndex': sessionIndex,
        'correctCount': correctCount,
        'questionCount': questionCount,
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

  /// Evidence for one objective. Answers recorded under any earlier
  /// `contentVersion` of the lesson still count: content versions change
  /// the lesson's wording, and the practice items an answer refers to are
  /// identified by their own stable `contentRef`.
  ObjectiveEvidenceState objectiveEvidence({
    required String lessonId,
    required String objectiveId,
    required bool objectiveHasPractice,
  }) {
    if (!objectiveHasPractice) return ObjectiveEvidenceState.notAssessed;
    final answers = _of(lessonId, LessonEvidenceType.questionAnswered)
        .where((e) => e['objectiveId'] == objectiveId)
        .toList();
    if (answers.isEmpty) return ObjectiveEvidenceState.noEvidence;
    if (answers.length < thresholdRecentWindow) {
      return ObjectiveEvidenceState.practiceAttempted;
    }
    final distinctCorrect = {
      for (final a in answers)
        if (a['result'] == 'correct') a['contentRef'],
    }.length;
    final recent = answers.sublist(answers.length - thresholdRecentWindow);
    final recentCorrect = recent.where((a) => a['result'] == 'correct').length;
    final met = distinctCorrect >= thresholdDistinctCorrect &&
        recentCorrect >= thresholdRecentCorrect;
    return met
        ? ObjectiveEvidenceState.thresholdMet
        : ObjectiveEvidenceState.belowThreshold;
  }

  /// Test isolation only.
  void resetForTests() {
    _prefs = null;
    _initialized = false;
    _localAccountScopeToken = null;
    _currentScope = LearnerScopeId.deviceGuest;
    _evidence = [];
  }
}
