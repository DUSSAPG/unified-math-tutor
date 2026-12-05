/// Objective-level evidence for a lesson (LC-2). Pure functions: no I/O, no
/// clock, no stored state. Evidence is derived on read from the records the
/// app already stores, so changing this policy never rewrites learner data.
///
/// The rules:
///
/// * Evidence is scoped to one objective. A record only counts for the
///   objective its item actually belongs to in the current lesson, so
///   success on sharing questions can never count for notation,
///   simplifying or equivalent ratios.
/// * **Only the first answer in each evidence group counts.** An evidence
///   group is a set of items with the same structure (near-duplicates),
///   e.g. every lesson bead question is one group, and each Ratio
///   Foundations rung is one group. Repeating a question, or answering a
///   near-duplicate, is never independent evidence.
/// * An answer recorded against an older version of an item is stale. It
///   does not count towards the current state, and the group's next answer
///   counts instead.
/// * There is no whole-lesson "mastered" state, only per objective states.
library;

import '../models/lesson/lesson.dart';
import '../models/lesson/lesson_assessment.dart';
import '../models/lesson/lesson_capabilities.dart';

/// What the counted evidence says about one objective.
enum ObjectiveEvidenceState {
  /// No counted evidence yet (or the lesson has no practice for it).
  notAssessed,

  /// Some counted evidence, but fewer than
  /// [LessonEvidenceThreshold.minUnitsToJudge] groups: too few to judge.
  attempted,

  /// Enough evidence to judge, and the threshold is not met.
  developing,

  /// The evidence threshold is met. Not a claim of full mastery.
  thresholdMet,

  /// The threshold was met before, but is not met by the current evidence:
  /// later answers dropped below it, or the items were revised.
  reassessmentRequired,
}

/// The evidence threshold for one objective (LC-2).
abstract final class LessonEvidenceThreshold {
  /// Distinct evidence groups answered correctly (first answer per group).
  static const minCorrectGroups = 3;

  /// Of those, how many must be typed (constructed-response) answers.
  static const minConstructedCorrect = 1;

  /// The most recent counted answers that are checked for consistency...
  static const recentWindow = 4;

  /// ...and how many of them must be correct.
  static const minRecentCorrect = 3;

  /// Counted groups needed before the evidence is judged at all.
  static const minUnitsToJudge = 3;

  static const rule =
      '>= $minCorrectGroups distinct question types correct first time '
      '(>= $minConstructedCorrect typed), and >= $minRecentCorrect of the '
      'last $recentWindow counted answers correct';
}

/// One answer that may count as evidence.
class LessonEvidenceUnit {
  const LessonEvidenceUnit({
    required this.objectiveId,
    required this.group,
    required this.correct,
    required this.constructedResponse,
    required this.stale,
    required this.timestamp,
    required this.source,
  });

  final String objectiveId;
  final String group;
  final bool correct;
  final bool constructedResponse;
  final bool stale;

  /// ISO-8601 UTC, as stored. Used only to order units from two sources.
  final String timestamp;

  /// `lesson` or the external source id (e.g. `ratio_foundations`).
  final String source;
}

class ObjectiveEvidenceSummary {
  const ObjectiveEvidenceSummary({
    required this.state,
    required this.countedGroups,
    required this.correctGroups,
  });

  final ObjectiveEvidenceState state;

  /// Evidence groups with a counted (first, current-version) answer.
  final int countedGroups;

  /// Of those, how many were answered correctly.
  final int correctGroups;
}

/// Turns stored records into evidence units for [lesson].
///
/// [lessonRecords] are this lesson's `question_answered` records (others
/// are ignored). [ratioFoundationsRecords] are Ratio Foundations attempt
/// records; they count only through the pack's declared mappings.
/// Records that refer to unknown items, or whose objective does not match
/// the item's objective, are skipped.
List<LessonEvidenceUnit> collectLessonEvidenceUnits({
  required Lesson lesson,
  required Iterable<Map<String, dynamic>> lessonRecords,
  Iterable<Map<String, dynamic>> ratioFoundationsRecords = const [],
}) {
  final units = <LessonEvidenceUnit>[];
  final practice = lesson.practice;
  final bankRefs = {
    for (final i in practice?.items ?? const <LessonPracticeItem>[])
      i.contentRef,
  };
  final pack = lesson.assessment;
  for (final r in lessonRecords) {
    if (r['type'] != 'question_answered' || r['lessonId'] != lesson.lessonId) {
      continue;
    }
    // GCSE-F1A (CG-2): records written under contracts this build does not
    // understand are kept but never counted.
    if (!isLessonAnswerRecordSupported(r)) continue;
    final ref = r['contentRef'];
    final objectiveId = r['objectiveId'];
    final result = r['result'];
    if (ref is! String || result is! String) continue;
    final timestamp = '${r['timestamp'] ?? ''}';
    if (practice != null && bankRefs.contains(ref)) {
      if (objectiveId != practice.objectiveId) continue;
      units.add(LessonEvidenceUnit(
        objectiveId: practice.objectiveId,
        // Every referenced bank question shares one template, so the whole
        // set is one evidence group.
        group: 'bank:${practice.setId}',
        correct: result == 'correct',
        constructedResponse: false,
        stale: false,
        timestamp: timestamp,
        source: 'lesson',
      ));
      continue;
    }
    final item = pack?.item(ref);
    if (item == null || objectiveId != item.objectiveId) continue;
    units.add(LessonEvidenceUnit(
      objectiveId: item.objectiveId,
      group: item.evidenceGroup,
      correct: result == 'correct',
      constructedResponse: item.format.isConstructedResponse,
      // An answer without the item version it was given under, or with an
      // older one, is not evidence for the current item.
      stale: r['itemContentVersion'] != item.contentVersion,
      timestamp: timestamp,
      source: 'lesson',
    ));
  }

  for (final mapping
      in pack?.externalEvidence ?? const <LessonExternalEvidenceMapping>[]) {
    for (final r in ratioFoundationsRecords) {
      if (mapping.source != 'ratio_foundations') continue;
      if (r['taskFamilyId'] != mapping.taskFamilyId ||
          r['taskFamilyVersion'] != mapping.taskFamilyVersion ||
          r['objectiveId'] != mapping.sourceObjectiveId) {
        continue;
      }
      final rung = r['rung'];
      final result = r['result'];
      if (rung is! int || !mapping.rungs.contains(rung) || result is! String) {
        continue;
      }
      units.add(LessonEvidenceUnit(
        objectiveId: mapping.objectiveId,
        group: mapping.groupFor(rung),
        correct: result == 'correct',
        constructedResponse: mapping.format.isConstructedResponse,
        stale: false,
        timestamp: '${r['timestamp'] ?? ''}',
        source: mapping.source,
      ));
    }
  }

  // Stable merge by timestamp: units from one source keep their stored
  // order, and ties keep lesson units first.
  final indexed = units.indexed.toList()
    ..sort((a, b) {
      final t = a.$2.timestamp.compareTo(b.$2.timestamp);
      return t != 0 ? t : a.$1.compareTo(b.$1);
    });
  return [for (final e in indexed) e.$2];
}

List<LessonEvidenceUnit> _firstPerGroup(Iterable<LessonEvidenceUnit> units) {
  final seen = <String>{};
  return [
    for (final u in units)
      if (seen.add(u.group)) u,
  ];
}

bool _meetsThreshold(List<LessonEvidenceUnit> counted) {
  final correct = counted.where((u) => u.correct).toList();
  final recent = counted.length <= LessonEvidenceThreshold.recentWindow
      ? counted
      : counted.sublist(counted.length - LessonEvidenceThreshold.recentWindow);
  return correct.length >= LessonEvidenceThreshold.minCorrectGroups &&
      correct.where((u) => u.constructedResponse).length >=
          LessonEvidenceThreshold.minConstructedCorrect &&
      recent.where((u) => u.correct).length >=
          LessonEvidenceThreshold.minRecentCorrect;
}

/// The evidence state of [objectiveId], from units in chronological order.
ObjectiveEvidenceSummary evaluateObjectiveEvidence(
  String objectiveId,
  List<LessonEvidenceUnit> units,
) {
  final mine = units.where((u) => u.objectiveId == objectiveId).toList();
  final current = _firstPerGroup(mine.where((u) => !u.stale));

  // Was the threshold ever met, counting stale answers as they were then?
  final history = _firstPerGroup(mine);
  var everMet = false;
  for (var n = 1; n <= history.length && !everMet; n++) {
    everMet = _meetsThreshold(history.sublist(0, n));
  }

  final correctGroups = current.where((u) => u.correct).length;
  final ObjectiveEvidenceState state;
  if (current.isNotEmpty && _meetsThreshold(current)) {
    state = ObjectiveEvidenceState.thresholdMet;
  } else if (everMet) {
    state = ObjectiveEvidenceState.reassessmentRequired;
  } else if (current.isEmpty) {
    state = ObjectiveEvidenceState.notAssessed;
  } else if (current.length < LessonEvidenceThreshold.minUnitsToJudge) {
    state = ObjectiveEvidenceState.attempted;
  } else {
    state = ObjectiveEvidenceState.developing;
  }
  return ObjectiveEvidenceSummary(
    state: state,
    countedGroups: current.length,
    correctGroups: correctGroups,
  );
}
