/// Original, offline objective-assessment pack attached to a lesson (LC-2).
///
/// Same two-asset split as the lesson itself (see `lesson.dart`):
///
/// * the **structure** (`assets/lessons/<packId>.json`): item ids,
///   objective ids, evidence groups, answer format, the machine-checkable
///   answer and `check` data, option values with the misconception each
///   wrong option represents, reasoning steps (from which difficulty is
///   derived), per-item content version, review status and provenance,
///   fixed sessions, and the declared mappings for external evidence.
/// * one **text** asset per locale: prompts, explanation steps, answer
///   display text, typed-answer field labels, objective labels and the
///   per-objective statement of what the evidence covers.
///
/// [LessonAssessmentPack.bind] fails loudly on any inconsistency, so a
/// half-authored pack can never reach a learner. Marking is deterministic
/// and lives here, not in widgets ([checkIntegerAnswer], [checkRatioAnswer]).
library;

import 'lesson.dart';

/// How a learner answers an item.
enum LessonAnswerFormat {
  multipleChoice('mcq'),
  integer('integer'),
  ratio('ratio');

  const LessonAnswerFormat(this.wireValue);
  final String wireValue;

  /// Typed (constructed-response) answers, as opposed to choosing one.
  bool get isConstructedResponse => this != multipleChoice;

  static LessonAnswerFormat parse(String value) => values.firstWhere(
        (f) => f.wireValue == value,
        orElse: () => throw FormatException('Unknown answer format "$value".'),
      );
}

/// Which typed ratios count as correct.
enum RatioAcceptance {
  /// Any ratio equivalent to the answer, parts in the same order.
  equivalent('equivalent'),

  /// Only the answer's simplest form.
  simplest('simplest');

  const RatioAcceptance(this.wireValue);
  final String wireValue;

  static RatioAcceptance parse(String value) => values.firstWhere(
        (a) => a.wireValue == value,
        orElse: () =>
            throw FormatException('Unknown ratio acceptance "$value".'),
      );
}

/// The result of marking one answer.
enum LessonAnswerOutcome {
  correct,
  incorrect,

  /// A typed ratio equivalent to the answer but not in the simplest form
  /// the question asked for. Marked incorrect.
  equivalentNotSimplest,

  /// The typed input is not a well-formed answer (empty, not a whole
  /// number, a zero ratio part, ...). Not marked and not recorded.
  invalid;

  bool get isCorrect => this == correct;
  bool get isMarked => this != invalid;
}

int greatestCommonDivisor(int a, int b) =>
    b == 0 ? a.abs() : greatestCommonDivisor(b, a % b);

/// Simplest form of a ratio of positive whole numbers.
List<int> simplestRatio(List<int> parts) {
  final g = parts.reduce(greatestCommonDivisor);
  return [for (final p in parts) p ~/ g];
}

final _integerPattern = RegExp(r'^\d{1,9}$');
final _ratioPattern = RegExp(r'^(\d{1,9})\s*:\s*(\d{1,9})$');

/// Marks a typed whole-number answer. Spaces and a leading `£` are
/// ignored; anything else that is not a whole number is [invalid].
LessonAnswerOutcome checkIntegerAnswer(String input, int expected) {
  var s = input.replaceAll(RegExp(r'\s'), '');
  if (s.startsWith('£')) s = s.substring(1);
  if (!_integerPattern.hasMatch(s)) return LessonAnswerOutcome.invalid;
  return int.parse(s) == expected
      ? LessonAnswerOutcome.correct
      : LessonAnswerOutcome.incorrect;
}

/// Marks a typed two-part ratio such as `3:4`. Both parts must be whole
/// numbers above zero, so no ratio ever needs a division by zero. Order
/// matters. Equivalence is tested by cross-multiplication, never division.
LessonAnswerOutcome checkRatioAnswer(
  String input,
  List<int> expected,
  RatioAcceptance acceptance,
) {
  final m = _ratioPattern.firstMatch(input.trim());
  if (m == null) return LessonAnswerOutcome.invalid;
  final a = int.parse(m[1]!);
  final b = int.parse(m[2]!);
  if (a == 0 || b == 0) return LessonAnswerOutcome.invalid;
  final equivalent = a * expected[1] == b * expected[0];
  if (!equivalent) return LessonAnswerOutcome.incorrect;
  if (acceptance == RatioAcceptance.equivalent) {
    return LessonAnswerOutcome.correct;
  }
  final simplest = simplestRatio(expected);
  return a == simplest[0] && b == simplest[1]
      ? LessonAnswerOutcome.correct
      : LessonAnswerOutcome.equivalentNotSimplest;
}

/// One multiple-choice option: its value and, for a wrong option, the
/// misconception it represents (with any parameters, e.g. the common
/// factor a not-quite-simplified ratio was divided by).
class LessonAssessmentOption {
  const LessonAssessmentOption({
    required this.value,
    this.misconception,
    this.params = const {},
  });

  final String value;
  final String? misconception;
  final Map<String, dynamic> params;
}

class LessonItemProvenance {
  const LessonItemProvenance({required this.authorship, required this.sources});

  final String authorship;
  final List<String> sources;
}

class LessonAssessmentItem {
  const LessonAssessmentItem({
    required this.id,
    required this.objectiveId,
    required this.contentVersion,
    required this.reviewStatus,
    required this.provenance,
    required this.evidenceGroup,
    required this.format,
    required this.reasoning,
    required this.difficulty,
    required this.check,
    required this.options,
    required this.correctIndex,
    required this.integerAnswer,
    required this.ratioAnswer,
    required this.ratioAcceptance,
    required this.prompt,
    required this.steps,
    required this.answerText,
    required this.inputLabel,
  });

  final String id;
  final String objectiveId;
  final int contentVersion;
  final LessonReviewStatus reviewStatus;
  final LessonItemProvenance provenance;

  /// Items in the same group test the same structure with different
  /// numbers or format. Only the first answer in a group counts as
  /// evidence, so near-duplicates are never independent evidence.
  final String evidenceGroup;
  final LessonAnswerFormat format;

  /// The reasoning steps a learner must take, from a closed vocabulary.
  /// [difficulty] is derived from their number (see [difficultyFor]).
  final List<String> reasoning;
  final int difficulty;

  /// Machine-checkable inputs behind the item, recomputed by tests.
  final Map<String, dynamic> check;

  final List<LessonAssessmentOption> options;
  final int? correctIndex;
  final int? integerAnswer;
  final List<int>? ratioAnswer;
  final RatioAcceptance? ratioAcceptance;

  final String prompt;
  final List<String> steps;

  /// The correct answer as shown after Check (e.g. "£35", "2:3").
  final String answerText;

  /// Accessible label of the typed-answer field; null for multiple choice.
  final String? inputLabel;

  /// Difficulty from reasoning-step count: 1–2 steps → 1, 3 → 2, 4+ → 3.
  static int difficultyFor(int reasoningSteps) =>
      reasoningSteps <= 2 ? 1 : (reasoningSteps == 3 ? 2 : 3);

  LessonAnswerOutcome markChoice(int index) => index == correctIndex
      ? LessonAnswerOutcome.correct
      : LessonAnswerOutcome.incorrect;

  LessonAnswerOutcome markTyped(String input) => switch (format) {
        LessonAnswerFormat.integer => checkIntegerAnswer(input, integerAnswer!),
        LessonAnswerFormat.ratio =>
          checkRatioAnswer(input, ratioAnswer!, ratioAcceptance!),
        LessonAnswerFormat.multipleChoice => LessonAnswerOutcome.invalid,
      };
}

/// A declared, read-only mapping from another activity's recorded attempts
/// to one lesson objective. Only attempts matching every field count.
class LessonExternalEvidenceMapping {
  const LessonExternalEvidenceMapping({
    required this.source,
    required this.taskFamilyId,
    required this.taskFamilyVersion,
    required this.sourceObjectiveId,
    required this.rungs,
    required this.objectiveId,
    required this.format,
  });

  final String source;
  final String taskFamilyId;
  final int taskFamilyVersion;
  final String sourceObjectiveId;
  final List<int> rungs;
  final String objectiveId;
  final LessonAnswerFormat format;

  /// Each rung is one evidence group: its items share one template.
  String groupFor(int rung) =>
      '$source:$taskFamilyId:v$taskFamilyVersion:rung$rung';
}

class LessonAssessmentPack {
  const LessonAssessmentPack({
    required this.packId,
    required this.lessonId,
    required this.contentVersion,
    required this.reviewStatus,
    required this.provenance,
    required this.locale,
    required this.items,
    required this.sessions,
    required this.externalEvidence,
    required this.objectiveLabels,
    required this.objectiveEvidenceScopes,
  });

  final String packId;
  final String lessonId;
  final int contentVersion;
  final LessonReviewStatus reviewStatus;
  final LessonProvenance provenance;
  final String locale;
  final List<LessonAssessmentItem> items;

  /// Fixed sessions (lists of item ids). No session repeats an item or an
  /// evidence group.
  final List<List<String>> sessions;
  final List<LessonExternalEvidenceMapping> externalEvidence;
  final Map<String, String> objectiveLabels;
  final Map<String, String> objectiveEvidenceScopes;

  static const supportedSchemaVersion = 1;

  LessonAssessmentItem? item(String id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  static LessonAssessmentPack bind(
    Map<String, dynamic> structure,
    Map<String, dynamic> text,
    Lesson lesson,
  ) {
    final packId = _str(structure, 'packId');
    Never fail(String why) =>
        throw FormatException('Assessment pack $packId: $why');

    if (structure['schemaVersion'] != supportedSchemaVersion) {
      fail('unsupported schemaVersion ${structure['schemaVersion']}.');
    }
    if (structure['lessonId'] != lesson.lessonId) {
      fail('belongs to lesson "${structure['lessonId']}", '
          'not "${lesson.lessonId}".');
    }
    if (text['packId'] != packId) {
      fail('text asset belongs to "${text['packId']}".');
    }
    final contentVersion = structure['contentVersion'];
    if (contentVersion is! int || text['contentVersion'] != contentVersion) {
      fail('text contentVersion ${text['contentVersion']} does not match '
          'structure $contentVersion.');
    }
    final objectiveIds = {for (final o in lesson.objectives) o.id};
    final itemText = _map(text, 'items', fail);

    String need(Map<String, dynamic> m, String key, String what) {
      final v = m[key];
      if (v is! String || v.trim().isEmpty) fail('missing $what.');
      return v;
    }

    final items = <LessonAssessmentItem>[];
    final ids = <String>{};
    for (final raw in _list(structure, 'items', fail)) {
      final id = _str(raw, 'id');
      if (!ids.add(id)) fail('duplicate item id "$id".');
      final objectiveId = _str(raw, 'objectiveId');
      if (!objectiveIds.contains(objectiveId)) {
        fail('item $id references unknown objective "$objectiveId".');
      }
      final itemVersion = raw['contentVersion'];
      if (itemVersion is! int || itemVersion < 1) {
        fail('item $id contentVersion must be an integer >= 1.');
      }
      final prov = raw['provenance'];
      if (prov is! Map<String, dynamic>) fail('item $id has no provenance.');
      final format = LessonAnswerFormat.parse(_str(raw, 'format'));
      final reasoning = _strings(raw, 'reasoning');
      if (reasoning.isEmpty) fail('item $id has no reasoning steps.');
      final difficulty = raw['difficulty'];
      if (difficulty != LessonAssessmentItem.difficultyFor(reasoning.length)) {
        fail('item $id difficulty $difficulty does not match its '
            '${reasoning.length} reasoning steps.');
      }
      final check = raw['check'];
      if (check is! Map<String, dynamic> || check['kind'] is! String) {
        fail('item $id has no check data.');
      }

      var options = const <LessonAssessmentOption>[];
      int? correctIndex;
      int? integerAnswer;
      List<int>? ratioAnswer;
      RatioAcceptance? acceptance;
      final answer = raw['answer'];
      if (answer is! Map<String, dynamic>) fail('item $id has no answer.');
      switch (format) {
        case LessonAnswerFormat.multipleChoice:
          options = [
            for (final o in _list(answer, 'options', fail))
              LessonAssessmentOption(
                value: _str(o, 'value'),
                misconception: o['misconception'] as String?,
                params: Map<String, dynamic>.unmodifiable(
                    (o['params'] as Map<String, dynamic>?) ?? const {}),
              ),
          ];
          correctIndex = answer['correctIndex'] as int?;
          final values = {for (final o in options) o.value};
          if (options.length < 3 || values.length != options.length) {
            fail('item $id needs at least 3 distinct options.');
          }
          if (correctIndex == null ||
              correctIndex < 0 ||
              correctIndex >= options.length) {
            fail('item $id has no valid correctIndex.');
          }
          for (var i = 0; i < options.length; i++) {
            final wrong = options[i].misconception != null;
            if (wrong == (i == correctIndex)) {
              fail('item $id: every wrong option, and only those, must '
                  'name a misconception.');
            }
          }
        case LessonAnswerFormat.integer:
          integerAnswer = answer['value'] as int?;
          if (integerAnswer == null || integerAnswer <= 0) {
            fail('item $id needs a positive whole-number answer.');
          }
        case LessonAnswerFormat.ratio:
          ratioAnswer = (answer['parts'] as List?)?.cast<int>();
          if (ratioAnswer == null ||
              ratioAnswer.length != 2 ||
              ratioAnswer.any((p) => p <= 0)) {
            fail('item $id needs a two-part ratio of positive parts.');
          }
          acceptance = RatioAcceptance.parse(_str(answer, 'accept'));
      }

      final t = itemText[id];
      if (t is! Map<String, dynamic>) fail('missing text for item $id.');
      final steps = _strings(t, 'steps');
      if (steps.isEmpty) fail('item $id has no explanation steps.');
      final inputLabel = t['inputLabel'] as String?;
      if (format.isConstructedResponse &&
          (inputLabel == null || inputLabel.trim().isEmpty)) {
        fail('typed item $id has no input label.');
      }

      items.add(LessonAssessmentItem(
        id: id,
        objectiveId: objectiveId,
        contentVersion: itemVersion,
        reviewStatus: LessonReviewStatus.parse(_str(raw, 'reviewStatus')),
        provenance: LessonItemProvenance(
          authorship: _str(prov, 'authorship'),
          sources: _strings(prov, 'sources'),
        ),
        evidenceGroup: _str(raw, 'evidenceGroup'),
        format: format,
        reasoning: reasoning,
        difficulty: difficulty as int,
        check: Map<String, dynamic>.unmodifiable(check),
        options: List.unmodifiable(options),
        correctIndex: correctIndex,
        integerAnswer: integerAnswer,
        ratioAnswer:
            ratioAnswer == null ? null : List.unmodifiable(ratioAnswer),
        ratioAcceptance: acceptance,
        prompt: need(t, 'prompt', 'prompt for item $id'),
        steps: steps,
        answerText: need(t, 'answerText', 'answer text for item $id'),
        inputLabel: inputLabel,
      ));
    }
    if (items.isEmpty) fail('has no items.');
    final byId = {for (final i in items) i.id: i};

    final rawSessions = structure['sessions'];
    if (rawSessions is! List || rawSessions.isEmpty) fail('has no sessions.');
    final sessions = <List<String>>[];
    for (final s in rawSessions) {
      if (s is! List || s.isEmpty) fail('has an empty or malformed session.');
      final refs = s.cast<String>();
      final groups = <String>{};
      for (final ref in refs) {
        final item = byId[ref];
        if (item == null) fail('session references unknown item "$ref".');
        if (!groups.add(item.evidenceGroup)) {
          fail('a session repeats evidence group "${item.evidenceGroup}".');
        }
      }
      if (refs.toSet().length != refs.length) {
        fail('a session repeats an item.');
      }
      sessions.add(List.unmodifiable(refs));
    }

    final external = <LessonExternalEvidenceMapping>[];
    for (final e in (structure['externalEvidence'] as List? ?? const [])
        .cast<Map<String, dynamic>>()) {
      final objectiveId = _str(e, 'objectiveId');
      if (!objectiveIds.contains(objectiveId)) {
        fail('external evidence maps to unknown objective "$objectiveId".');
      }
      final version = e['taskFamilyVersion'];
      if (version is! int) fail('external evidence needs a version.');
      external.add(LessonExternalEvidenceMapping(
        source: _str(e, 'source'),
        taskFamilyId: _str(e, 'taskFamilyId'),
        taskFamilyVersion: version,
        sourceObjectiveId: _str(e, 'sourceObjectiveId'),
        rungs: List.unmodifiable((e['rungs'] as List).cast<int>()),
        objectiveId: objectiveId,
        format: LessonAnswerFormat.parse(_str(e, 'format')),
      ));
    }

    final labels = _map(text, 'objectiveLabels', fail);
    final scopes = _map(text, 'objectiveEvidenceScopes', fail);
    for (final id in objectiveIds) {
      if (labels[id] is! String) fail('missing objective label for "$id".');
      if (scopes[id] is! String) fail('missing evidence scope for "$id".');
    }

    final prov = structure['provenance'];
    if (prov is! Map<String, dynamic>) fail('has no provenance.');
    return LessonAssessmentPack(
      packId: packId,
      lessonId: lesson.lessonId,
      contentVersion: contentVersion,
      reviewStatus: LessonReviewStatus.parse(_str(structure, 'reviewStatus')),
      provenance: LessonProvenance(
        authorship: _str(prov, 'authorship'),
        sources: _strings(prov, 'sources'),
        note: _str(prov, 'note'),
      ),
      locale: _str(text, 'locale'),
      items: List.unmodifiable(items),
      sessions: List.unmodifiable(sessions),
      externalEvidence: List.unmodifiable(external),
      objectiveLabels: Map.unmodifiable(labels.cast<String, String>()),
      objectiveEvidenceScopes: Map.unmodifiable(scopes.cast<String, String>()),
    );
  }

  static String _str(Map<String, dynamic> m, String key) {
    final value = m[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException(
          'Assessment field "$key" must be a non-empty string.');
    }
    return value;
  }

  static List<String> _strings(Map<String, dynamic> m, String key) {
    final value = m[key];
    if (value is! List) {
      throw FormatException('Assessment field "$key" must be a list.');
    }
    return List.unmodifiable(value.cast<String>());
  }

  static List<Map<String, dynamic>> _list(
    Map<String, dynamic> m,
    String key,
    Never Function(String) fail,
  ) {
    final value = m[key];
    if (value is! List) fail('field "$key" must be a list.');
    return [
      for (final v in value)
        if (v is Map<String, dynamic>) v else fail('malformed "$key" entry.'),
    ];
  }

  static Map<String, dynamic> _map(
    Map<String, dynamic> m,
    String key,
    Never Function(String) fail,
  ) {
    final value = m[key];
    if (value is! Map<String, dynamic>) fail('field "$key" must be an object.');
    return value;
  }
}
