import 'package:flutter/foundation.dart';

import '../core/integrity_holds/question_integrity_holds.dart';
import '../models/curriculum_manifest.dart';
import 'curriculum_manifest_service.dart';
import 'practice_availability_resolver.dart';
import 'session_history_service.dart';

/// MI-PRODUCT-23 — ALI (Adaptive Learning Intelligence) next-step
/// recommendation for the learner app.
///
/// This is a small set of fixed, deterministic rules. It is NOT a machine
/// learning model, a conversational AI or a mastery/readiness estimate, and
/// nothing it produces may be presented as one.
///
/// Evidence it uses (and nothing else):
///  * completed practice answers recorded by `SessionHistoryService` for the
///    active learner scope only (legacy unscoped records are excluded);
///  * per answer: whether it was correct, its session, its stage, its pack
///    question id, and its exact curriculum `topicId` tag. Answers without a
///    `topicId` tag (legacy records, or pack rows the curriculum retag left
///    untagged) are ignored — never guessed into a topic.
///
/// Evidence it deliberately does not use: question difficulty (pack values
/// are uncalibrated), timing (not recorded), the onboarding goal (one
/// app-wide value, not per learner) and exam dates (not recorded).
///
/// Rules, in order:
///  1. **Practise a topic.** For each (stage, topic) take the learner's most
///     recent [AliRecommendationPolicy.recentAnswersPerTopic] answers. A topic
///     needs practice when at least [AliRecommendationPolicy.minimumAnswers]
///     were answered and fewer than 70% were correct. Candidates are ranked:
///     mistakes repeated across sessions (or the same question missed twice)
///     first, then lowest accuracy, then most answers, then most recent,
///     then topic id. The first candidate whose real Topic Drill is available
///     is chosen.
///  2. **Not enough evidence.** If no topic qualified and fewer than
///     [AliRecommendationPolicy.minimumAnswers] tagged answers exist, say so.
///     No action is offered.
///  3. **Try a new topic.** Otherwise suggest the first topic at the current
///     stage, in curriculum-manifest order, that has an available Topic Drill
///     and no recorded answers yet.
///  4. **On track.** Otherwise report that recent answers are on track. No
///     action is offered.
///
/// Every action is checked against [PracticeAvailabilityResolver]: a topic
/// whose drill is unavailable is skipped, never shown (fail closed).
@immutable
class AliRecommendationPolicy {
  const AliRecommendationPolicy._();

  static const int recentAnswersPerTopic = 10;
  static const int minimumAnswers = 3;

  /// Needs practice when correct / answered < 7 / 10 (integer comparison,
  /// no floating-point thresholds).
  static bool belowTarget(int correct, int answered) =>
      correct * 10 < answered * 7;
}

enum AliRecommendationKind {
  practiseTopic,
  tryNewTopic,
  needMoreEvidence,
  onTrack,
}

/// The evidence behind one (stage, topic) pair, from the learner's most
/// recent answers on it.
@immutable
class AliTopicEvidence {
  const AliTopicEvidence({
    required this.stage,
    required this.topicId,
    required this.answered,
    required this.correct,
    required this.sessionsWithMistakes,
    required this.repeatedQuestionMistake,
    required this.lastAnsweredAt,
  });

  final String stage;
  final String topicId;
  final int answered;
  final int correct;

  /// Distinct completed sessions, within the recent answers, that contain at
  /// least one wrong answer on this topic.
  final int sessionsWithMistakes;

  /// The same pack question was answered wrongly more than once.
  final bool repeatedQuestionMistake;
  final DateTime lastAnsweredAt;

  bool get mistakesRepeated =>
      sessionsWithMistakes >= 2 || repeatedQuestionMistake;
}

@immutable
class AliRecommendation {
  const AliRecommendation._({
    required this.kind,
    this.stage,
    this.topicId,
    this.evidence,
  });

  const AliRecommendation.needMoreEvidence()
      : this._(kind: AliRecommendationKind.needMoreEvidence);

  const AliRecommendation.onTrack()
      : this._(kind: AliRecommendationKind.onTrack);

  final AliRecommendationKind kind;
  final String? stage;
  final String? topicId;

  /// Present for [AliRecommendationKind.practiseTopic] only.
  final AliTopicEvidence? evidence;

  /// Only practise/try recommendations carry a launchable Topic Drill.
  bool get hasAction => stage != null && topicId != null;
}

typedef AliTopicDrillAvailability = Future<bool> Function(
    String stage, String topicId);

/// Per-(stage, topic) evidence from [scopedHistory] (newest session first,
/// as `SessionHistoryService` stores it). Pure. Answers to questions held
/// by `QuestionIntegrityHolds` are skipped (MI-CURR-20B).
List<AliTopicEvidence> aliTopicEvidence(
    List<PracticeSessionResult> scopedHistory) {
  final answersByKey = <String, List<_Answer>>{};
  final sessions = List<PracticeSessionResult>.of(scopedHistory)
    ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
  for (var s = 0; s < sessions.length; s++) {
    final session = sessions[s];
    final sessionKey = session.sessionId ?? 'session-$s';
    // Newest answer first within a session, too.
    for (final question in session.questions.reversed) {
      final topicId = question.topicId;
      if (topicId == null) continue;
      // MI-CURR-20B: an answer to a question now held for integrity review
      // (its key may be wrong or ambiguous) is not trusted as evidence. The
      // stored history itself is left exactly as recorded.
      if (QuestionIntegrityHolds.isHeldQuestion(
          session.stage, question.questionId)) {
        continue;
      }
      final key = '${session.stage}::$topicId';
      final list = answersByKey.putIfAbsent(key, () => []);
      if (list.length >= AliRecommendationPolicy.recentAnswersPerTopic) {
        continue;
      }
      list.add(_Answer(
        stage: session.stage,
        topicId: topicId,
        sessionKey: sessionKey,
        questionId: question.questionId,
        correct: question.selectedIndex == question.correctIndex,
        at: session.completedAt,
      ));
    }
  }
  final evidence = <AliTopicEvidence>[];
  for (final answers in answersByKey.values) {
    final wrong = answers.where((a) => !a.correct).toList();
    final wrongByQuestion = <String, int>{};
    for (final answer in wrong) {
      final id = answer.questionId;
      if (id != null) wrongByQuestion.update(id, (n) => n + 1, ifAbsent: () => 1);
    }
    evidence.add(AliTopicEvidence(
      stage: answers.first.stage,
      topicId: answers.first.topicId,
      answered: answers.length,
      correct: answers.length - wrong.length,
      sessionsWithMistakes: wrong.map((a) => a.sessionKey).toSet().length,
      repeatedQuestionMistake: wrongByQuestion.values.any((n) => n >= 2),
      lastAnsweredAt: answers.first.at,
    ));
  }
  return evidence;
}

/// Applies the documented rules. [currentStage] is the stage the learner
/// just practised; [manifestTopicsForStage] lists topic ids for that stage
/// in curriculum-manifest order. Pure apart from the injected
/// [isTopicDrillAvailable] check.
Future<AliRecommendation> recommendAliNextStep({
  required List<PracticeSessionResult> scopedHistory,
  required String currentStage,
  required List<String> manifestTopicsForStage,
  required AliTopicDrillAvailability isTopicDrillAvailable,
}) async {
  final evidence = aliTopicEvidence(scopedHistory);

  final needsPractice = evidence
      .where((e) =>
          e.answered >= AliRecommendationPolicy.minimumAnswers &&
          AliRecommendationPolicy.belowTarget(e.correct, e.answered))
      .toList()
    ..sort(_practiseOrder);
  for (final candidate in needsPractice) {
    if (await isTopicDrillAvailable(candidate.stage, candidate.topicId)) {
      return AliRecommendation._(
        kind: AliRecommendationKind.practiseTopic,
        stage: candidate.stage,
        topicId: candidate.topicId,
        evidence: candidate,
      );
    }
  }

  final taggedAnswers = evidence.fold<int>(0, (sum, e) => sum + e.answered);
  if (taggedAnswers < AliRecommendationPolicy.minimumAnswers) {
    return const AliRecommendation.needMoreEvidence();
  }

  final practisedHere = {
    for (final e in evidence)
      if (e.stage == currentStage) e.topicId,
  };
  for (final topicId in manifestTopicsForStage) {
    if (practisedHere.contains(topicId)) continue;
    if (await isTopicDrillAvailable(currentStage, topicId)) {
      return AliRecommendation._(
        kind: AliRecommendationKind.tryNewTopic,
        stage: currentStage,
        topicId: topicId,
      );
    }
  }
  return const AliRecommendation.onTrack();
}

int _practiseOrder(AliTopicEvidence a, AliTopicEvidence b) {
  if (a.mistakesRepeated != b.mistakesRepeated) {
    return a.mistakesRepeated ? -1 : 1;
  }
  // Lower accuracy first: a.correct/a.answered < b.correct/b.answered.
  final accuracy = (a.correct * b.answered).compareTo(b.correct * a.answered);
  if (accuracy != 0) return accuracy;
  if (a.answered != b.answered) return b.answered.compareTo(a.answered);
  final recency = b.lastAnsweredAt.compareTo(a.lastAnsweredAt);
  if (recency != 0) return recency;
  final stage = a.stage.compareTo(b.stage);
  if (stage != 0) return stage;
  return a.topicId.compareTo(b.topicId);
}

@immutable
class _Answer {
  const _Answer({
    required this.stage,
    required this.topicId,
    required this.sessionKey,
    required this.questionId,
    required this.correct,
    required this.at,
  });

  final String stage;
  final String topicId;
  final String sessionKey;
  final String? questionId;
  final bool correct;
  final DateTime at;
}

/// Wires [recommendAliNextStep] to the app's real services: the learner's
/// scoped practice history, the curriculum manifest's topic order and the
/// exact [PracticeAvailabilityResolver.resolveTopicDrill] check that
/// starting the drill will use.
class AliLearningRecommendationService {
  AliLearningRecommendationService({
    SessionHistoryService? history,
    CurriculumManifestService? manifest,
    AliTopicDrillAvailability? isTopicDrillAvailable,
  })  : _history = history ?? SessionHistoryService.instance,
        _manifest = manifest ?? CurriculumManifestService.instance,
        _isTopicDrillAvailable =
            isTopicDrillAvailable ?? _resolverAvailability;

  static final instance = AliLearningRecommendationService();

  final SessionHistoryService _history;
  final CurriculumManifestService _manifest;
  final AliTopicDrillAvailability _isTopicDrillAvailable;

  static Future<bool> _resolverAvailability(
      String stage, String topicId) async {
    final outcome =
        await PracticeAvailabilityResolver.resolveTopicDrill(stage, topicId);
    return outcome is PracticeLoadReady;
  }

  Future<AliRecommendation> recommendFor({
    required String learnerScopeId,
    required String currentStage,
  }) async {
    final scoped = await _history.loadForLearnerScope(learnerScopeId);
    final CurriculumManifest manifest = await _manifest.load();
    final topics = <String>[
      for (final record in manifest.records.values)
        if (record.stage == currentStage && record.topicDrillReady)
          record.topicId,
    ];
    final checked = <String, bool>{};
    return recommendAliNextStep(
      scopedHistory: scoped,
      currentStage: currentStage,
      manifestTopicsForStage: topics,
      isTopicDrillAvailable: (stage, topicId) async =>
          checked['$stage::$topicId'] ??=
              await _isTopicDrillAvailable(stage, topicId),
    );
  }
}
