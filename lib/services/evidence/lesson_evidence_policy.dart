/// Versioned objective-evidence policies and the one-time recalculation
/// notice (LC-2R contract section 5, decisions D-6 and D-14).
///
/// * Policy 1: LC-1R (`lesson_evidence_v1.dart`).
/// * Policy 2: LC-2 at `b3f8e5b` (`lesson_objective_evidence.dart`,
///   unchanged; it still reads Ratio Foundations and the bank as it did).
/// * Policy 3: LC-2R (`lesson_evidence_v3.dart`).
///
/// Implementations are immutable once released; a behaviour change is a new
/// version. Nothing derived is stored: the store gains only an
/// `evidence_policy_seen` acknowledgement.
library;

import '../../models/lesson/lesson.dart';
import '../../models/lesson/lesson_capabilities.dart';
import '../lesson_objective_evidence.dart';
import 'lesson_evidence_v1.dart';
import 'lesson_evidence_v3.dart';

/// [lesson]'s objective state under [policyVersion].
ObjectiveEvidenceState objectiveStateUnder({
  required int policyVersion,
  required Lesson lesson,
  required String objectiveId,
  required List<Map<String, dynamic>> records,
  Iterable<Map<String, dynamic>> ratioFoundationsRecords = const [],
  EvidenceLedger? ledger,
}) {
  switch (policyVersion) {
    case 1:
      return LessonEvidencePolicy1.evaluate(
          lesson: lesson, objectiveId: objectiveId, records: records);
    case 2:
      return evaluateObjectiveEvidence(
        objectiveId,
        collectLessonEvidenceUnits(
          lesson: lesson,
          lessonRecords: records,
          ratioFoundationsRecords: ratioFoundationsRecords,
        ),
      ).state;
    case 3:
      return evaluateObjectiveV3(
        lesson: lesson,
        ledger: ledger ?? EvidenceLedger.build(lesson, records),
        objectiveId: objectiveId,
      ).state;
  }
  throw ArgumentError('Unknown evidence policy $policyVersion.');
}

/// The policy version whose results the learner last saw for this lesson
/// (contract section 5): the latest `evidence_policy_seen`, otherwise
/// inferred from the latest answer recorded before [currentVersion]:
///
/// * an `evidencePolicyVersion` field: that version;
/// * an `itemContentVersion` field (only LC-2 wrote it): 2;
/// * a bank answer under lesson content version 3 or later (LC-2 shipped
///   lesson v3): 2;
/// * otherwise: 1 (LC-1 and LC-1R answers).
///
/// Null when the learner has no such answers (nothing to recalculate).
///
/// GCSE-F1B: a version that names neither a policy this build evaluates nor
/// one at or after [currentVersion] (0, negative, non-int) is unreadable.
/// An unreadable acknowledgement is ignored, exactly as a non-int one
/// always was, and an unreadable `evidencePolicyVersion` on an answer falls
/// through to the inference below. Records are never changed.
int? previousEvidencePolicyVersion(
  List<Map<String, dynamic>> records,
  int currentVersion,
) {
  int? seen;
  for (final r in records) {
    final v = r['policyVersion'];
    if (r['type'] == 'evidence_policy_seen' &&
        v is int &&
        (v >= currentVersion || _evaluable(v))) {
      seen = v;
    }
  }
  if (seen != null) return seen;
  Map<String, dynamic>? last;
  for (final r in records) {
    if (r['type'] != 'question_answered') continue;
    final v = r['evidencePolicyVersion'];
    if (v is! int || v < currentVersion) last = r;
  }
  if (last == null) return null;
  final declared = last['evidencePolicyVersion'];
  if (declared is int && _evaluable(declared)) return declared;
  if (last['itemContentVersion'] is int) return 2;
  final lessonVersion = last['contentVersion'];
  if (lessonVersion is int && lessonVersion >= 3) return 2;
  return 1;
}

/// Whether this build can compute objective states under policy [v].
bool _evaluable(int v) =>
    LessonBuildCapabilities.current.evidencePolicyVersions.contains(v);

class ObjectiveStateChange {
  const ObjectiveStateChange({
    required this.objectiveId,
    required this.before,
    required this.after,
  });

  final String objectiveId;
  final ObjectiveEvidenceState before;
  final ObjectiveEvidenceState after;
}

/// An acknowledgement the Results screen owes for the current policy.
class PolicyAcknowledgement {
  const PolicyAcknowledgement({
    required this.fromVersion,
    required this.toVersion,
    required this.changes,
  });

  /// Null when the learner had no earlier answers.
  final int? fromVersion;
  final int toVersion;

  /// Objectives whose state differs. Empty: acknowledge silently.
  final List<ObjectiveStateChange> changes;

  bool get showNotice => changes.isNotEmpty;
}

/// Null when the learner has already acknowledged [lesson]'s policy (or a
/// later one). Otherwise each objective's state under the previous policy
/// and under the current one; the recalculated state is shown as it is
/// (D-6): a threshold lost through a policy change is explained by the
/// notice, never turned into "Check again".
///
/// Both states are computed over the records written before the current
/// policy (records the current policy wrote carry its
/// `evidencePolicyVersion`), so the notice reports only what the rule
/// change did to existing evidence, never the effect of new answers.
PolicyAcknowledgement? pendingPolicyAcknowledgement({
  required Lesson lesson,
  required List<Map<String, dynamic>> records,
  Iterable<Map<String, dynamic>> ratioFoundationsRecords = const [],
}) {
  final current = lesson.evidencePolicyVersion;
  final previous = previousEvidencePolicyVersion(records, current);
  if (previous != null && previous >= current) return null;
  final changes = <ObjectiveStateChange>[];
  if (previous != null) {
    final earlier = [
      for (final r in records)
        if (r['type'] != 'evidence_policy_seen' &&
            !(r['evidencePolicyVersion'] is int &&
                (r['evidencePolicyVersion'] as int) >= current))
          r,
    ];
    final ledger = current >= 3 ? EvidenceLedger.build(lesson, earlier) : null;
    for (final o in lesson.objectives) {
      ObjectiveEvidenceState under(int v) => objectiveStateUnder(
            policyVersion: v,
            lesson: lesson,
            objectiveId: o.id,
            records: earlier,
            ratioFoundationsRecords: ratioFoundationsRecords,
            ledger: ledger,
          );
      final before = under(previous);
      final after = under(current);
      if (before != after) {
        changes.add(ObjectiveStateChange(
            objectiveId: o.id, before: before, after: after));
      }
    }
  }
  return PolicyAcknowledgement(
    fromVersion: previous,
    toVersion: current,
    changes: List.unmodifiable(changes),
  );
}
