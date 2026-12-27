import 'mi_curr20_hold_selectors.g.dart';

/// One exact MI-CURR-20A hold selector: the row whose `id` is [questionId]
/// inside the bundled asset at [assetPath] (pinned to [rowSha256] at
/// [sourceLine] by `scripts/integrity_holds.py check`).
class IntegrityHoldSelector {
  const IntegrityHoldSelector(
    this.holdId,
    this.questionId,
    this.stage,
    this.assetPath,
    this.rowSha256,
    this.sourceLine, {
    required this.scored,
  });

  final String holdId;
  final String questionId;

  /// `KS4` or `KS5`.
  final String stage;
  final String assetPath;
  final String rowSha256;
  final int sourceLine;

  /// False for the unscored Tutor corpus reference copy.
  final bool scored;
}

/// MI-CURR-20B. Questions held for integrity review are never served: the
/// pack loader quarantines them by exact (asset path, question id), the
/// Continue Learning resume path keeps — never deletes or replaces — a
/// saved session that references one, and ALI ignores answers to them as
/// recommendation evidence. Stored learner history and the packs' answer
/// keys are not modified. Holds are global content state: nothing here
/// reads or writes learner data.
class QuestionIntegrityHolds {
  QuestionIntegrityHolds._();

  static final Map<String, Set<String>> _byAsset = _index(
    (s) => s.assetPath,
  );
  static final Map<String, Set<String>> _byScoredStage = _index(
    (s) => s.stage.toUpperCase(),
    scoredOnly: true,
  );

  static Map<String, Set<String>> _index(
    String Function(IntegrityHoldSelector) key, {
    bool scoredOnly = false,
  }) {
    final map = <String, Set<String>>{};
    for (final selector in miCurr20HoldSelectors) {
      if (scoredOnly && !selector.scored) continue;
      map.putIfAbsent(key(selector), () => <String>{}).add(selector.questionId);
    }
    return map;
  }

  /// Whether the row [questionId] in the bundled asset [assetPath] is held.
  static bool isHeldInAsset(String assetPath, String? questionId) =>
      questionId != null && (_byAsset[assetPath]?.contains(questionId) ?? false);

  /// Whether [questionId] is a held scored question of practice [stage]
  /// (any locale). Used where only the stage is known — saved sessions and
  /// session history, which store stage + question id, not the asset path.
  static bool isHeldQuestion(String? stage, String? questionId) =>
      stage != null &&
      questionId != null &&
      (_byScoredStage[stage.toUpperCase()]?.contains(questionId) ?? false);

  /// Held question ids for [assetPath] (empty when none).
  static Set<String> heldIdsForAsset(String assetPath) =>
      Set.unmodifiable(_byAsset[assetPath] ?? const <String>{});
}
