/// Policy-3 session composition and resume (LC-2R contract 10.3, D-9).
///
/// Pure and deterministic: (records, catalogue) -> item ids. It never
/// invents questions. Fixed assessment sessions are not used under policy 3,
/// because they cannot offer a fresh question for recovery.
library;

import '../../models/lesson/lesson.dart';
import '../../models/lesson/lesson_assessment.dart';
import 'lesson_evidence_v3.dart';

enum ComposedSessionKind {
  /// Fresh, eligible original items: answers can count.
  assessment('assessment'),

  /// Nothing fresh is left: the legacy bank, labelled as practice that
  /// does not count towards any objective.
  practiceOnly('practice_only');

  const ComposedSessionKind(this.wireValue);
  final String wireValue;

  static ComposedSessionKind parse(String value) => values.firstWhere(
        (k) => k.wireValue == value,
        orElse: () => throw FormatException('Unknown session kind "$value".'),
      );
}

class ComposedSession {
  const ComposedSession({
    required this.kind,
    required this.setId,
    required this.setSessionIndex,
    required this.refs,
  });

  final ComposedSessionKind kind;
  final String setId;

  /// For bank sessions, the index in `practice.sessions`; otherwise 0.
  final int setSessionIndex;
  final List<String> refs;
}

/// Items chosen per objective (contract 10.3).
const composerItemsPerObjective = 2;

/// Composes the next session. For each objective in lesson order it picks
/// up to [composerItemsPerObjective] fresh items from different structures:
///
/// 1. structures needing recovery (counted, not demonstrated);
/// 2. then structures never counted;
/// 3. then demonstrated structures, oldest demonstration first.
///
/// Ties break by item id. Every pick for a structure in recovery prefers a
/// fresh typed item, where a typed answer recovers in one go (LC-2R.C,
/// F-1: before, only the first slot did); a multiple-choice variant is used
/// only when that structure has no fresh typed item left. Otherwise the
/// first pick prefers multiple choice and the second prefers the other
/// format from the first. No two items in a session share a
/// structure or a correct answer (A8). With no fresh items anywhere, it
/// falls back to the legacy bank as practice only (unless retired).
ComposedSession composeLessonSession({
  required Lesson lesson,
  required EvidenceLedger ledger,
  required int completedBankSessions,
}) {
  final pack = lesson.assessment;
  final refs = <String>[];
  final usedAnswers = <String>{};
  if (pack != null) {
    for (final objective in lesson.objectives) {
      refs.addAll(_pickForObjective(lesson, ledger, objective.id, usedAnswers));
    }
  }
  if (refs.isNotEmpty) {
    return ComposedSession(
      kind: ComposedSessionKind.assessment,
      setId: pack!.packId,
      setSessionIndex: 0,
      refs: List.unmodifiable(refs),
    );
  }
  final practice = lesson.practice;
  // A lesson may have no bank practice at all (a teaching-only lesson).
  if (practice == null ||
      practice.evidenceRole == LessonEvidenceRole.retired ||
      practice.sessions.isEmpty) {
    return ComposedSession(
      kind: ComposedSessionKind.practiceOnly,
      setId: practice?.setId ?? '',
      setSessionIndex: 0,
      refs: const [],
    );
  }
  final index = completedBankSessions % practice.sessions.length;
  return ComposedSession(
    kind: ComposedSessionKind.practiceOnly,
    setId: practice.setId,
    setSessionIndex: index,
    refs: practice.sessions[index],
  );
}

List<String> _pickForObjective(
  Lesson lesson,
  EvidenceLedger ledger,
  String objectiveId,
  Set<String> usedAnswers,
) {
  final fresh = ledger.freshItems(lesson, objectiveId);
  if (fresh.isEmpty) return const [];
  final counted = ledger.countedFor(objectiveId);
  final byStructure = <String, List<LessonAssessmentItem>>{};
  for (final item in fresh) {
    (byStructure[item.structureId!] ??= []).add(item);
  }

  // Priority class and ordering key of each structure with fresh items.
  final klass = <String, int>{};
  final age = <String, int>{};
  for (final s in byStructure.keys) {
    final attempts = [
      for (final a in counted)
        if (a.structureId == s) a,
    ];
    if (attempts.isEmpty) {
      klass[s] = 1;
    } else if (!ThresholdCheck.isDemonstrated(attempts)) {
      klass[s] = 0;
    } else {
      klass[s] = 2;
      age[s] = attempts.last.order;
    }
  }
  String firstId(String s) => byStructure[s]!.first.id;
  final ordered = byStructure.keys.toList()
    ..sort((a, b) {
      final c = klass[a]!.compareTo(klass[b]!);
      if (c != 0) return c;
      if (klass[a] == 2) {
        final d = age[a]!.compareTo(age[b]!);
        if (d != 0) return d;
      }
      return firstId(a).compareTo(firstId(b));
    });

  LessonAssessmentItem? pickFrom(String s, bool preferTyped) {
    final candidates = [...byStructure[s]!]..sort((a, b) {
        final pa = a.format.isConstructedResponse == preferTyped ? 0 : 1;
        final pb = b.format.isConstructedResponse == preferTyped ? 0 : 1;
        return pa != pb ? pa.compareTo(pb) : a.id.compareTo(b.id);
      });
    for (final c in candidates) {
      if (!usedAnswers.contains(c.answerValue)) return c;
    }
    return null;
  }

  final picks = <LessonAssessmentItem>[];
  final usedStructures = <String>{};
  for (var slot = 0; slot < composerItemsPerObjective; slot++) {
    var candidates = [
      for (final s in ordered)
        if (!usedStructures.contains(s)) s,
    ];
    if (candidates.isEmpty) break;
    bool preferTyped(String s) {
      // F-1: recovery always prefers typed, in every slot.
      if (klass[s] == 0) return true;
      return slot == 0 ? false : !picks.first.format.isConstructedResponse;
    }

    if (slot > 0) {
      // Within the best remaining priority class, prefer a structure that
      // offers the other response format.
      final best = klass[candidates.first]!;
      bool offers(String s) => byStructure[s]!
          .any((i) => i.format.isConstructedResponse == preferTyped(s));
      candidates = [
        for (final s in candidates)
          if (klass[s] == best && offers(s)) s,
        for (final s in candidates)
          if (klass[s] == best && !offers(s)) s,
        for (final s in candidates)
          if (klass[s] != best) s,
      ];
    }
    for (final s in candidates) {
      final item = pickFrom(s, preferTyped(s));
      if (item == null) continue;
      picks.add(item);
      usedStructures.add(s);
      usedAnswers.add(item.answerValue);
      break;
    }
    if (picks.length <= slot) break;
  }
  return [for (final p in picks) p.id];
}

/// A session instance that was started and not finished: relaunching or
/// re-entering practice resumes it instead of composing a fresh one, so
/// leaving never buys a new opportunity.
class OpenLessonSession {
  const OpenLessonSession({
    required this.sessionInstanceId,
    required this.kind,
    required this.setId,
    required this.setSessionIndex,
    required this.refs,
    required this.answered,
  });

  final String sessionInstanceId;
  final ComposedSessionKind kind;
  final String setId;
  final int setSessionIndex;
  final List<String> refs;

  /// Answers already given in this session: ref -> correct.
  final Map<String, bool> answered;
}

/// The latest started session of [lessonId] if it has neither a completion
/// record nor an answer for every ref.
OpenLessonSession? findOpenLessonSession(
  String lessonId,
  Iterable<Map<String, dynamic>> records,
) {
  Map<String, dynamic>? start;
  for (final r in records) {
    if (r['lessonId'] == lessonId &&
        r['type'] == 'assessment_session_started' &&
        r['sessionInstanceId'] is String) {
      start = r;
    }
  }
  if (start == null) return null;
  final id = start['sessionInstanceId'] as String;
  final refs =
      (start['refs'] as List? ?? const []).whereType<String>().toList();
  final answered = <String, bool>{};
  for (final r in records) {
    if (r['lessonId'] != lessonId || r['sessionInstanceId'] != id) continue;
    if (r['type'] == 'practice_session_completed') return null;
    if (r['type'] == 'question_answered' && r['contentRef'] is String) {
      answered.putIfAbsent(
          r['contentRef'] as String, () => r['result'] == 'correct');
    }
  }
  if (refs.isEmpty || refs.every(answered.containsKey)) return null;
  ComposedSessionKind kind;
  try {
    kind = ComposedSessionKind.parse('${start['sessionKind']}');
  } on FormatException {
    return null;
  }
  return OpenLessonSession(
    sessionInstanceId: id,
    kind: kind,
    setId: '${start['setId']}',
    setSessionIndex: start['setSessionIndex'] as int? ?? 0,
    refs: List.unmodifiable(refs),
    answered: Map.unmodifiable(answered),
  );
}

/// Completed sessions of the legacy bank (its rotation under policy 3).
int completedBankSessionCount(
  Lesson lesson,
  Iterable<Map<String, dynamic>> records,
) {
  final setId = lesson.practice?.setId;
  if (setId == null) return 0;
  return records
      .where((r) =>
          r['lessonId'] == lesson.lessonId &&
          r['type'] == 'practice_session_completed' &&
          r['setId'] == setId)
      .length;
}
