import 'package:unified_math_tutor/models/lesson/lesson.dart';

/// Builds synthetic learner records in the stored shapes (LC-1, LC-2 and
/// LC-2R.A) for pure evidence tests. No `main()`, never run on its own.
class EvidenceRecords {
  EvidenceRecords(this.lesson);

  final Lesson lesson;
  final List<Map<String, dynamic>> records = [];
  final List<Map<String, dynamic>> ratioFoundations = [];
  int _clock = 0;
  int _sessions = 0;

  static const _pack = 'lc2_ks3_ratio_assessment';
  static String ref(String short) => '$_pack.$short';

  String _ts() {
    final t = DateTime.utc(2026, 11, 1).add(Duration(minutes: _clock++));
    return t.toIso8601String();
  }

  Map<String, dynamic> _base(String type, {int contentVersion = 3}) => {
        'schemaVersion': 1,
        'type': type,
        'lessonId': lesson.lessonId,
        'contentVersion': contentVersion,
      };

  void _add(Map<String, dynamic> r) =>
      records.add({...r, 'timestamp': _ts(), 'learnerScopeId': 'test'});

  /// A policy-3 session instance; returns its id.
  String session({List<String> refs = const [], String kind = 'assessment'}) {
    final id = 'si_test_${_sessions++}';
    _add({
      ..._base('assessment_session_started'),
      'sessionInstanceId': id,
      'sessionKind': kind,
      'setId': _pack,
      'setSessionIndex': 0,
      'refs': [for (final r in refs) ref(r)],
      'evidencePolicyVersion': 3,
    });
    return id;
  }

  void complete(String sessionId) => _add({
        ..._base('practice_session_completed'),
        'setId': _pack,
        'sessionIndex': 0,
        'correctCount': 0,
        'questionCount': 0,
        'sessionInstanceId': sessionId,
      });

  void present(String sessionId, String short, {String? exposureKey}) {
    final item = lesson.assessment!.item(ref(short))!;
    _add({
      ..._base('item_presented'),
      'sessionInstanceId': sessionId,
      'contentRef': item.id,
      'objectiveId': item.objectiveId,
      'itemContentVersion': item.contentVersion,
      'exposureKey': exposureKey ?? item.exposureKey,
      'structureId': item.structureId,
      'evidencePolicyVersion': 3,
    });
  }

  void assist(String sessionId, String short, String assistance) => _add({
        ..._base('item_assistance'),
        'sessionInstanceId': sessionId,
        'contentRef': ref(short),
        'assistance': assistance,
      });

  /// A policy-3 answer, presented first unless [present] is false.
  void answer(
    String sessionId,
    String short,
    bool correct, {
    bool presentFirst = true,
    String assistance = 'none',
    int? itemContentVersion,
    String? exposureKey,
  }) {
    final item = lesson.assessment!.item(ref(short))!;
    if (presentFirst) present(sessionId, short, exposureKey: exposureKey);
    _add({
      ..._base('question_answered'),
      'objectiveId': item.objectiveId,
      'contentRef': item.id,
      'itemContentVersion': itemContentVersion ?? item.contentVersion,
      'answerFormat': item.format.wireValue,
      'sessionInstanceId': sessionId,
      'exposureKey': exposureKey ?? item.exposureKey,
      'structureId': item.structureId,
      'assistance': assistance,
      'evidencePolicyVersion': 3,
      'result': correct ? 'correct' : 'incorrect',
    });
  }

  /// An LC-2 session start (first Check) and answer, exactly as LC-2 wrote
  /// them: no session id, no exposure records.
  void legacySession() => _add({
        ..._base('practice_attempted'),
        'setId': _pack,
        'sessionIndex': 0,
      });

  void legacyAnswer(String short, bool correct) {
    final item = lesson.assessment!.item(ref(short))!;
    _add({
      ..._base('question_answered'),
      'objectiveId': item.objectiveId,
      'contentRef': item.id,
      'itemContentVersion': item.contentVersion,
      'answerFormat': item.format.wireValue,
      'result': correct ? 'correct' : 'incorrect',
    });
  }

  /// An LC-1 (lesson content v1) bank answer.
  void bankAnswer(int index, bool correct, {int contentVersion = 1}) {
    final item = lesson.practice!.items[index];
    _add({
      ..._base('question_answered', contentVersion: contentVersion),
      'objectiveId': lesson.practice!.objectiveId,
      'contentRef': item.contentRef,
      'sourceQuestionId': item.sourceQuestionId,
      'result': correct ? 'correct' : 'incorrect',
    });
  }

  void bankSessionCompleted({int contentVersion = 1}) => _add({
        ..._base('practice_session_completed', contentVersion: contentVersion),
        'setId': lesson.practice!.setId,
        'sessionIndex': 0,
        'correctCount': 5,
        'questionCount': 5,
      });

  void policySeen(int version) => _add({
        ..._base('evidence_policy_seen'),
        'policyVersion': version,
        'noticeShown': false,
      });

  /// A Ratio Foundations attempt as its service stores it (read only).
  void ratioFoundationsAttempt(int rung, bool correct) => ratioFoundations.add({
        'taskFamilyId': 'ratio_scaling_foundations',
        'taskFamilyVersion': 1,
        'rung': rung,
        'itemIndexInRung': 0,
        'seed': 1,
        'result': correct ? 'correct' : 'incorrect',
        'objectiveId': 'ratio_scaling_and_equivalence',
        'timestamp': _ts(),
      });
}
