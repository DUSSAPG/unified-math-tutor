/// Reasoning-structure registry (LC-2R.A, decision D-1).
///
/// A reasoning structure is the mathematical *method* an assessment item
/// requires, e.g. `ks3_ratio.share.part_whole_share`. Policy-3 objective
/// evidence counts distinct structures, never distinct items: items that
/// differ only in numbers, story context, representation or response
/// format are variants of one structure (fresh opportunities, not new
/// evidence of breadth).
///
/// The registry is a separate asset (`assets/lessons/<topic>_structures.json`)
/// so the structure definitions can be reviewed on their own. Its mapping
/// is engineering-approved and still pending educational review.
library;

/// The current version of the closed representation list.
///
/// * Version 1 (LC-2R.A): the six Ratio representations.
/// * Version 2 (LC-3.1, decision D-2): version 1 plus `balance_model` and
///   `function_machine`, for Algebra. Additive only: nothing is removed or
///   renamed, so every version-1 value stays valid.
const lessonItemRepresentationsVersion = 2;

/// Every published version of the closed representation list. A registry
/// asset names the version it was written against
/// (`representationsVersion`; absent means 1) and is validated against
/// exactly that list.
const lessonItemRepresentationsByVersion = <int, Set<String>>{
  1: {
    'bare_symbolic',
    'text_context',
    'ratio_table',
    'bar_model',
    'diagram',
    'counters_visual',
  },
  2: {
    'bare_symbolic',
    'text_context',
    'ratio_table',
    'bar_model',
    'diagram',
    'counters_visual',
    'balance_model',
    'function_machine',
  },
};

/// The closed list of item representations (current version). A
/// representation is recorded on every item but never makes a new
/// structure.
const lessonItemRepresentations = {
  'bare_symbolic',
  'text_context',
  'ratio_table',
  'bar_model',
  'diagram',
  'counters_visual',
  'balance_model',
  'function_machine',
};

class ReasoningStructure {
  const ReasoningStructure({
    required this.structureId,
    required this.objectiveId,
    required this.method,
    required this.requiredSteps,
    required this.notTheSameAs,
  });

  final String structureId;
  final String objectiveId;

  /// Plain statement of the method, for reviewers.
  final String method;

  /// Reasoning steps every item of this structure must contain, in order.
  final List<String> requiredSteps;

  /// Structures a reviewer has explicitly judged to be different methods.
  final List<String> notTheSameAs;

  /// Whether [reasoning] contains [requiredSteps] as an ordered
  /// subsequence (audit rule A2).
  bool isSatisfiedBy(List<String> reasoning) {
    var next = 0;
    for (final step in reasoning) {
      if (next < requiredSteps.length && step == requiredSteps[next]) next++;
    }
    return next == requiredSteps.length;
  }
}

class ReasoningStructureRegistry {
  const ReasoningStructureRegistry({
    required this.registryVersion,
    required this.reviewStatus,
    required this.structures,
    this.representationsVersion = 1,
  });

  final int registryVersion;

  /// The representation-list version the registry was validated against.
  final int representationsVersion;
  final String reviewStatus;
  final List<ReasoningStructure> structures;

  ReasoningStructure? structure(String id) {
    for (final s in structures) {
      if (s.structureId == id) return s;
    }
    return null;
  }

  /// Structures of one objective, in registry order.
  List<ReasoningStructure> forObjective(String objectiveId) => [
        for (final s in structures)
          if (s.objectiveId == objectiveId) s,
      ];

  /// Fails loudly on a malformed registry or one that names objectives
  /// outside [objectiveIds].
  static ReasoningStructureRegistry bind(
    Map<String, dynamic> json,
    Set<String> objectiveIds,
  ) {
    Never fail(String why) =>
        throw FormatException('Reasoning-structure registry: $why');
    final version = json['registryVersion'];
    if (version is! int || version < 1) fail('registryVersion must be >= 1.');
    final repsVersion = json['representationsVersion'] ?? 1;
    final allowed = repsVersion is int
        ? lessonItemRepresentationsByVersion[repsVersion]
        : null;
    if (allowed == null) {
      fail('unknown representationsVersion $repsVersion.');
    }
    final reps = json['representations'];
    if (reps is! List ||
        reps.cast<String>().toSet().difference(allowed).isNotEmpty) {
      fail('representations must come from the closed list '
          '(version $repsVersion).');
    }
    final raw = json['structures'];
    if (raw is! List || raw.isEmpty) fail('has no structures.');
    final structures = <ReasoningStructure>[];
    final ids = <String>{};
    for (final s in raw.cast<Map<String, dynamic>>()) {
      final id = s['structureId'];
      final objectiveId = s['objectiveId'];
      final method = s['method'];
      final steps = s['requiredSteps'];
      if (id is! String || id.isEmpty) fail('a structure has no id.');
      if (!ids.add(id)) fail('duplicate structure "$id".');
      if (objectiveId is! String || !objectiveIds.contains(objectiveId)) {
        fail('structure $id names unknown objective "$objectiveId".');
      }
      if (!id.startsWith('$objectiveId.')) {
        fail('structure $id is not namespaced by its objective.');
      }
      if (method is! String || method.trim().isEmpty) {
        fail('structure $id has no method statement.');
      }
      if (steps is! List || steps.isEmpty) {
        fail('structure $id has no required steps.');
      }
      structures.add(ReasoningStructure(
        structureId: id,
        objectiveId: objectiveId,
        method: method,
        requiredSteps: List.unmodifiable(steps.cast<String>()),
        notTheSameAs: List.unmodifiable(
            (s['notTheSameAs'] as List? ?? const []).cast<String>()),
      ));
    }
    for (final s in structures) {
      for (final other in s.notTheSameAs) {
        if (!ids.contains(other)) {
          fail('structure ${s.structureId} names unknown "$other".');
        }
      }
    }
    final review = json['reviewStatus'];
    if (review is! String || review.isEmpty) fail('has no reviewStatus.');
    return ReasoningStructureRegistry(
      registryVersion: version,
      reviewStatus: review,
      structures: List.unmodifiable(structures),
      representationsVersion: repsVersion as int,
    );
  }
}
