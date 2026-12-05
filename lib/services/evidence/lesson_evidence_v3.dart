/// Objective-evidence policy 3: recoverable, structure-based evidence
/// (LC-2R contract, decisions D-1 to D-14, engineering-approved in LC-2R.A).
///
/// Pure functions of (stored records, catalogue). No clock, no I/O, nothing
/// stored: changing the catalogue or the policy never rewrites learner data.
///
/// An answer counts (is an *opportunity*, contract 3.1) only if:
/// * its item is in the catalogue, `active`, has a reasoning structure, and
///   the record's objective is the item's objective;
/// * it was given under the item's current content version;
/// * it is **fresh**: nothing earlier exposed the learner to the item's
///   exposure key. For records written by policy 3 the only allowed earlier
///   exposure is this item's own presentation in the same session instance
///   (a question re-presented after a relaunch is no longer fresh). Records
///   from before policy 3 have no presentation records; they are fresh only
///   if the key was never exposed before;
/// * it is **unassisted**: `assistance` is `none` and no help was recorded
///   for that question in that session.
///
/// Contract compatibility (GCSE-F1A, CG-2): an answer record written under
/// an input contract, answer format or evidence policy this build does not
/// understand ([isLessonAnswerRecordSupported]) never counts, even for a
/// known item. It is kept, and it still exposes its item's key.
///
/// Spacing (3.3): after an incorrect counted answer on a structure, later
/// answers on that structure in the same session instance do not count.
///
/// Answers to the legacy bank and Ratio Foundations activity never count
/// under this policy (D-7, D-8). Bank answers are counted only for the
/// neutral history line.
library;

import '../../models/lesson/lesson.dart';
import '../../models/lesson/lesson_assessment.dart';
import '../../models/lesson/lesson_capabilities.dart';
import '../lesson_objective_evidence.dart' show ObjectiveEvidenceState;

/// Whether answering more questions could still change an objective's state
/// (contract section 4).
enum ObjectiveAvailability {
  /// A fresh, eligible question can be offered in the next session.
  availableNow,

  /// Fresh questions exist, but each is on a structure the learner got
  /// wrong in the current session instance: the next session can use them.
  availableNextSession,

  /// Even answering every remaining fresh question correctly could not meet
  /// the threshold. The app must not suggest that practice will help.
  noneRemaining,
}

abstract final class LessonEvidencePolicy3 {
  static const version = 3;

  /// T1: distinct reasoning structures demonstrated.
  static const minStructures = 3;

  /// T2: demonstrated structures whose demonstration includes a typed answer.
  static const minTypedStructures = 1;

  /// T3: distinct session instances among the demonstrating answers.
  static const minSessions = 2;

  /// T4: the objective's most recent counted answers that are checked...
  static const recentWindow = 4;

  /// ...and how many of them must be correct.
  static const minRecentCorrect = 3;
}

/// One counted answer.
class EvidenceAttempt {
  const EvidenceAttempt({
    required this.contentRef,
    required this.objectiveId,
    required this.structureId,
    required this.sessionInstanceId,
    required this.correct,
    required this.typed,
    required this.order,
  });

  final String contentRef;
  final String objectiveId;
  final String structureId;
  final String sessionInstanceId;
  final bool correct;
  final bool typed;

  /// Position of the record in the store (chronological).
  final int order;
}

/// T1–T4 evaluated over one objective's counted answers, in order.
class ThresholdCheck {
  ThresholdCheck._({
    required this.attemptsByStructure,
    required this.demonstrated,
    required this.typedDemonstrated,
    required this.sessions,
    required this.recentCorrect,
    required this.recentCount,
  });

  factory ThresholdCheck.of(List<EvidenceAttempt> attempts) {
    final byStructure = <String, List<EvidenceAttempt>>{};
    for (final a in attempts) {
      (byStructure[a.structureId] ??= []).add(a);
    }
    final demonstrated = <String>{};
    var typed = 0;
    final sessions = <String>{};
    for (final e in byStructure.entries) {
      if (!isDemonstrated(e.value)) continue;
      demonstrated.add(e.key);
      // The demonstration is the run of correct answers the list ends with.
      final run = <EvidenceAttempt>[];
      for (final a in e.value.reversed) {
        if (!a.correct) break;
        run.add(a);
      }
      if (run.any((a) => a.typed)) typed++;
      sessions.addAll(run.map((a) => a.sessionInstanceId));
    }
    final recent = attempts.length <= LessonEvidencePolicy3.recentWindow
        ? attempts
        : attempts
            .sublist(attempts.length - LessonEvidencePolicy3.recentWindow);
    return ThresholdCheck._(
      attemptsByStructure: byStructure,
      demonstrated: demonstrated,
      typedDemonstrated: typed,
      sessions: sessions.length,
      recentCorrect: recent.where((a) => a.correct).length,
      recentCount: recent.length,
    );
  }

  /// Contract 3.2. The latest counted answer is correct; after any earlier
  /// failure it must also be typed, or the second of two consecutive
  /// correct answers (D-3, the anti-guessing rule).
  static bool isDemonstrated(List<EvidenceAttempt> onStructure) {
    if (onStructure.isEmpty || !onStructure.last.correct) return false;
    final earlier = onStructure.sublist(0, onStructure.length - 1);
    if (earlier.every((a) => a.correct)) return true;
    return onStructure.last.typed ||
        (onStructure.length >= 2 &&
            onStructure[onStructure.length - 2].correct);
  }

  final Map<String, List<EvidenceAttempt>> attemptsByStructure;
  final Set<String> demonstrated;
  final int typedDemonstrated;
  final int sessions;
  final int recentCorrect;
  final int recentCount;

  int get structuresAttempted => attemptsByStructure.length;

  bool get met =>
      demonstrated.length >= LessonEvidencePolicy3.minStructures &&
      typedDemonstrated >= LessonEvidencePolicy3.minTypedStructures &&
      sessions >= LessonEvidencePolicy3.minSessions &&
      recentCorrect >= LessonEvidencePolicy3.minRecentCorrect;
}

class _Exposure {
  const _Exposure(this.presented, this.session, this.ref);
  final bool presented;
  final String session;
  final String ref;
}

/// Everything policy 3 derives from one lesson's records, built once.
class EvidenceLedger {
  EvidenceLedger._({
    required this.counted,
    required this.history,
    required this.exposedKeys,
    required this.latestSessionInstanceId,
    required this.bankAnswers,
  });

  /// Counted answers under the current catalogue (current versions, active
  /// items only).
  final List<EvidenceAttempt> counted;

  /// Counted answers as they were when given: stale versions and retired
  /// items included. Used only to decide "Check again" (contract 3.5).
  final List<EvidenceAttempt> history;

  /// Every exposure key the learner has been shown or has answered.
  final Set<String> exposedKeys;

  /// The latest session instance (open or just finished), if any.
  final String? latestSessionInstanceId;

  /// Answers to the legacy bank, kept as history only.
  final int bankAnswers;

  static EvidenceLedger build(
    Lesson lesson,
    Iterable<Map<String, dynamic>> records,
  ) {
    final pack = lesson.assessment;
    final bankRefs = {
      for (final i in lesson.practice?.items ?? const <LessonPracticeItem>[])
        i.contentRef,
    };
    final exposures = <String, List<_Exposure>>{};
    final assisted = <String>{};
    final counted = <EvidenceAttempt>[];
    final history = <EvidenceAttempt>[];
    String? session;
    var legacySessions = 0;
    var bank = 0;

    void countIfSpaced(List<EvidenceAttempt> into, EvidenceAttempt a) {
      final blocked = into.any((x) =>
          x.structureId == a.structureId &&
          x.sessionInstanceId == a.sessionInstanceId &&
          !x.correct);
      if (!blocked) into.add(a);
    }

    var order = -1;
    for (final r in records) {
      order++;
      if (r['lessonId'] != lesson.lessonId) continue;
      final sid = r['sessionInstanceId'];
      switch (r['type']) {
        case 'assessment_session_started':
          if (sid is String) session = sid;
        case 'practice_attempted':
          // Before policy 3 a session began at its first Check.
          session = sid is String ? sid : 'legacy:${legacySessions++}';
        case 'item_presented':
          final ref = r['contentRef'];
          if (ref is! String) continue;
          final key =
              r['exposureKey'] as String? ?? pack?.item(ref)?.exposureKey;
          if (key == null) continue;
          (exposures[key] ??= [])
              .add(_Exposure(true, sid is String ? sid : session ?? '', ref));
        case 'item_assistance':
          assisted.add('$sid|${r['contentRef']}');
        case 'question_answered':
          final ref = r['contentRef'];
          final result = r['result'];
          if (ref is! String || result is! String) continue;
          if (bankRefs.contains(ref)) {
            bank++;
            continue;
          }
          final item = pack?.item(ref);
          final structureId = item?.structureId;
          final key = r['exposureKey'] as String? ?? item?.exposureKey;
          if (item == null || structureId == null || key == null) continue;
          final answerSession = sid is String ? sid : session ?? 'legacy:pre';
          final prior = exposures[key] ?? const <_Exposure>[];
          final fresh = sid is String
              ? prior.length == 1 &&
                  prior.single.presented &&
                  prior.single.session == answerSession &&
                  prior.single.ref == ref
              : prior.isEmpty;
          final assistance = r['assistance'] ?? 'none';
          final unassisted =
              assistance == 'none' && !assisted.contains('$answerSession|$ref');
          final eligible = fresh &&
              unassisted &&
              r['objectiveId'] == item.objectiveId &&
              isLessonAnswerRecordSupported(r);
          if (eligible) {
            final attempt = EvidenceAttempt(
              contentRef: ref,
              objectiveId: item.objectiveId,
              structureId: structureId,
              sessionInstanceId: answerSession,
              correct: result == 'correct',
              typed: _typed(r['answerFormat'], item),
              order: order,
            );
            if (item.isActive &&
                r['itemContentVersion'] == item.contentVersion) {
              countIfSpaced(counted, attempt);
            }
            countIfSpaced(history, attempt);
          }
          (exposures[key] ??= []).add(_Exposure(false, answerSession, ref));
      }
    }
    return EvidenceLedger._(
      counted: List.unmodifiable(counted),
      history: List.unmodifiable(history),
      exposedKeys: Set.unmodifiable(exposures.keys),
      latestSessionInstanceId: session,
      bankAnswers: bank,
    );
  }

  static bool _typed(Object? answerFormat, LessonAssessmentItem item) {
    if (answerFormat is String) {
      for (final f in LessonAnswerFormat.values) {
        if (f.wireValue == answerFormat) return f.isConstructedResponse;
      }
    }
    return item.format.isConstructedResponse;
  }

  List<EvidenceAttempt> countedFor(String objectiveId) => [
        for (final a in counted)
          if (a.objectiveId == objectiveId) a
      ];

  /// Active, structured items of [objectiveId] the learner has never been
  /// exposed to, in item-id order.
  List<LessonAssessmentItem> freshItems(Lesson lesson, String objectiveId) {
    final items = [
      for (final i
          in lesson.assessment?.items ?? const <LessonAssessmentItem>[])
        if (i.objectiveId == objectiveId &&
            i.isActive &&
            i.structureId != null &&
            i.exposureKey != null &&
            !exposedKeys.contains(i.exposureKey))
          i,
    ]..sort((a, b) => a.id.compareTo(b.id));
    return items;
  }
}

/// One objective under policy 3.
class ObjectiveEvidenceV3 {
  const ObjectiveEvidenceV3({
    required this.objectiveId,
    required this.state,
    required this.availability,
    required this.check,
  });

  final String objectiveId;
  final ObjectiveEvidenceState state;

  /// Null when the threshold is met.
  final ObjectiveAvailability? availability;

  /// T1–T4 over the current counted answers.
  final ThresholdCheck check;
}

/// Contract 3.5 and 4. [currentSessionInstanceId] defaults to the ledger's
/// latest session (the one just finished on Results).
ObjectiveEvidenceV3 evaluateObjectiveV3({
  required Lesson lesson,
  required EvidenceLedger ledger,
  required String objectiveId,
  String? currentSessionInstanceId,
}) {
  final mine = ledger.countedFor(objectiveId);
  final check = ThresholdCheck.of(mine);
  final past = [
    for (final a in ledger.history)
      if (a.objectiveId == objectiveId) a,
  ];
  var everMet = false;
  for (var n = 1; n <= past.length && !everMet; n++) {
    everMet = ThresholdCheck.of(past.sublist(0, n)).met;
  }
  final ObjectiveEvidenceState state;
  if (check.met) {
    state = ObjectiveEvidenceState.thresholdMet;
  } else if (everMet) {
    state = ObjectiveEvidenceState.reassessmentRequired;
  } else if (mine.isEmpty) {
    state = ObjectiveEvidenceState.notAssessed;
  } else if (check.structuresAttempted < LessonEvidencePolicy3.minStructures) {
    state = ObjectiveEvidenceState.attempted;
  } else {
    state = ObjectiveEvidenceState.developing;
  }
  return ObjectiveEvidenceV3(
    objectiveId: objectiveId,
    state: state,
    availability: check.met
        ? null
        : _availability(lesson, ledger, objectiveId, mine,
            currentSessionInstanceId ?? ledger.latestSessionInstanceId),
    check: check,
  );
}

ObjectiveAvailability _availability(
  Lesson lesson,
  EvidenceLedger ledger,
  String objectiveId,
  List<EvidenceAttempt> mine,
  String? currentSession,
) {
  final fresh = ledger.freshItems(lesson, objectiveId);
  if (fresh.isEmpty) return ObjectiveAvailability.noneRemaining;
  // Reachability (contract 4.2): optimistically answer every remaining
  // fresh item correctly, each in a new session.
  final simulated = [
    ...mine,
    for (final (k, item) in fresh.indexed)
      EvidenceAttempt(
        contentRef: item.id,
        objectiveId: objectiveId,
        structureId: item.structureId!,
        sessionInstanceId: 'simulated:$k',
        correct: true,
        typed: item.format.isConstructedResponse,
        order: 1 << 30,
      ),
  ];
  if (!ThresholdCheck.of(simulated).met) {
    return ObjectiveAvailability.noneRemaining;
  }
  bool blocked(LessonAssessmentItem item) =>
      currentSession != null &&
      mine.any((a) =>
          a.structureId == item.structureId &&
          a.sessionInstanceId == currentSession &&
          !a.correct);
  return fresh.every(blocked)
      ? ObjectiveAvailability.availableNextSession
      : ObjectiveAvailability.availableNow;
}
