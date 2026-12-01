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
import 'reasoning_structure.dart';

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

/// Accepted unit words in a pack's text asset: lower-case letters only, so a
/// unit can never contain or be mistaken for a digit, sign or separator.
final lessonUnitAliasPattern = RegExp(r'^[a-z]{1,16}$');

/// Marks a typed whole-number answer. Spaces are ignored. A leading
/// [currency] symbol (money items only) and one trailing unit from [units]
/// (LC-2R.B, R-8: only the units the item itself declares) are accepted.
/// Anything else that is not a whole number is [invalid]: for example a
/// decimal, a sign, a different unit, a unit on an item without one, or
/// two units.
LessonAnswerOutcome checkIntegerAnswer(
  String input,
  int expected, {
  List<String> units = const [],
  String? currency = '£',
}) {
  var s = input.replaceAll(RegExp(r'\s'), '');
  if (currency != null && s.startsWith(currency)) {
    s = s.substring(currency.length);
  }
  int? value;
  if (_integerPattern.hasMatch(s)) {
    value = int.parse(s);
  } else {
    final lower = s.toLowerCase();
    for (final unit in units) {
      if (lower.length <= unit.length || !lower.endsWith(unit)) continue;
      final number = s.substring(0, s.length - unit.length);
      if (_integerPattern.hasMatch(number)) {
        value = int.parse(number);
        break;
      }
    }
  }
  if (value == null) return LessonAnswerOutcome.invalid;
  return value == expected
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

/// Whether an item is offered and counted (LC-2R.A). A retired item stays in
/// the catalogue, so its answers remain readable history, but it is never
/// offered and never counts.
enum LessonItemStatus {
  active('active'),
  retired('retired');

  const LessonItemStatus(this.wireValue);
  final String wireValue;

  static LessonItemStatus parse(String value) => values.firstWhere(
        (s) => s.wireValue == value,
        orElse: () => throw FormatException('Unknown item status "$value".'),
      );
}

/// The exposure key of an item (LC-2R decision D-11): the check kind, every
/// check value and the (sorted) option values. Story wording is not part of
/// it, so a wording-only revision keeps the key (the learner has still seen
/// it) and a change of numbers or options makes a new one (a fresh
/// question). Generated, never hand-typed; [LessonAssessmentPack.bind]
/// compares the stored key with this.
String lessonExposureKey(
  Map<String, dynamic> check,
  List<String> optionValues,
) {
  final rest = <String, dynamic>{
    for (final e in check.entries)
      if (e.key != 'kind') e.key: e.value,
  };
  final options = [...optionValues]..sort();
  return '${check['kind']}:${_canonical(rest)}'
      '${options.isEmpty ? '' : '|${options.join(',')}'}';
}

String _canonical(Object? v) {
  if (v is Map) {
    final keys = [for (final k in v.keys) '$k']..sort();
    return '{${keys.map((k) => '$k=${_canonical(v[k])}').join(';')}}';
  }
  if (v is List) return '[${v.map(_canonical).join(',')}]';
  return '$v';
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
    this.structureId,
    this.representation,
    this.contextTag,
    this.exposureKey,
    this.status = LessonItemStatus.active,
    this.retiredReason,
    this.acceptedUnits = const [],
    this.inputHint,
    this.invalidAnswerHint,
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

  /// The registry reasoning structure (method) this item tests. Required
  /// under evidence policy 3; policy 2 reads [evidenceGroup] instead.
  final String? structureId;

  /// How the item is presented (closed list `lessonItemRepresentations`).
  /// Never makes a new structure.
  final String? representation;

  /// Free story-context tag, for audits only.
  final String? contextTag;

  /// Generated by [lessonExposureKey]; see there.
  final String? exposureKey;
  final LessonItemStatus status;
  final String? retiredReason;

  /// Unit words a typed whole-number answer may end with (LC-2R.B, R-8),
  /// from the locale text asset; the first is the one shown to learners.
  /// Empty for items without a unit.
  final List<String> acceptedUnits;

  /// Item-specific helper and error text for the typed field, from the
  /// locale text asset. Null means the app's generic copy.
  final String? inputHint;
  final String? invalidAnswerHint;

  bool get isActive => status == LessonItemStatus.active;

  /// The currency symbol a typed money answer may start with.
  String? get currency => check['currency'] as String?;

  /// The correct answer as a value, not display text (audit rules A5 and
  /// A8 compare these): the correct option, the whole number, or the ratio.
  String get answerValue => switch (format) {
        LessonAnswerFormat.multipleChoice => options[correctIndex!].value,
        LessonAnswerFormat.integer => '$integerAnswer',
        LessonAnswerFormat.ratio => '${ratioAnswer![0]}:${ratioAnswer![1]}',
      };

  /// Difficulty from reasoning-step count: 1–2 steps → 1, 3 → 2, 4+ → 3.
  static int difficultyFor(int reasoningSteps) =>
      reasoningSteps <= 2 ? 1 : (reasoningSteps == 3 ? 2 : 3);

  LessonAnswerOutcome markChoice(int index) => index == correctIndex
      ? LessonAnswerOutcome.correct
      : LessonAnswerOutcome.incorrect;

  LessonAnswerOutcome markTyped(String input) => switch (format) {
        LessonAnswerFormat.integer => checkIntegerAnswer(
            input,
            integerAnswer!,
            units: acceptedUnits,
            currency: currency,
          ),
        LessonAnswerFormat.ratio =>
          checkRatioAnswer(input, ratioAnswer!, ratioAcceptance!),
        LessonAnswerFormat.multipleChoice => LessonAnswerOutcome.invalid,
      };
}

enum LessonExternalEvidenceStatus {
  counted('counted'),
  excluded('excluded');

  const LessonExternalEvidenceStatus(this.wireValue);
  final String wireValue;

  static LessonExternalEvidenceStatus parse(String value) => values.firstWhere(
        (s) => s.wireValue == value,
        orElse: () =>
            throw FormatException('Unknown external evidence status "$value".'),
      );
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
    this.status = LessonExternalEvidenceStatus.counted,
    this.reentryConditions = const [],
  });

  final String source;
  final String taskFamilyId;
  final int taskFamilyVersion;
  final String sourceObjectiveId;
  final List<int> rungs;
  final String objectiveId;
  final LessonAnswerFormat format;

  /// Policy 3 counts nothing from an `excluded` mapping (LC-2R section 7).
  /// Policy 2 ignores this field, so its historical results are unchanged.
  final LessonExternalEvidenceStatus status;

  /// What must hold before an excluded mapping may count again.
  final List<String> reentryConditions;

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
    this.evidencePolicyVersion = 2,
    this.structureRegistryAsset,
    this.structureRegistry,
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

  /// The objective-evidence policy this pack declares (LC-2R section 5).
  /// Packs without a declaration are policy 2 (LC-2).
  final int evidencePolicyVersion;

  /// Asset path of the reasoning-structure registry (policy 3).
  final String? structureRegistryAsset;
  final ReasoningStructureRegistry? structureRegistry;

  static const supportedSchemaVersion = 1;
  static const evidencePolicyId = 'lesson_objective_evidence';
  static const supportedEvidencePolicies = {2, 3};

  /// The registry asset a pack structure names, if any (read before bind).
  static String? registryAssetOf(Map<String, dynamic> structure) =>
      structure['structureRegistry'] as String?;

  LessonAssessmentItem? item(String id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  static LessonAssessmentPack bind(
    Map<String, dynamic> structure,
    Map<String, dynamic> text,
    Lesson lesson, {
    ReasoningStructureRegistry? registry,
  }) {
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

    var policyVersion = 2;
    final policy = structure['evidencePolicy'];
    if (policy != null) {
      if (policy is! Map<String, dynamic> ||
          policy['id'] != evidencePolicyId ||
          policy['version'] is! int) {
        fail('evidencePolicy must be {id: $evidencePolicyId, version: int}.');
      }
      policyVersion = policy['version'] as int;
      if (!supportedEvidencePolicies.contains(policyVersion)) {
        fail('unsupported evidence policy version $policyVersion.');
      }
    }
    final registryAsset = registryAssetOf(structure);
    final usesStructures = policyVersion >= 3;
    if (usesStructures && (registryAsset == null || registry == null)) {
      fail('evidence policy $policyVersion needs a structure registry.');
    }
    final exposureKeys = <String, String>{};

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
      // R-8: units are declared per item, with their own instructions.
      final units = t['acceptedUnits'] == null
          ? const <String>[]
          : _strings(t, 'acceptedUnits');
      final inputHint = t['inputHint'] as String?;
      final invalidHint = t['invalidAnswerHint'] as String?;
      if (units.isNotEmpty) {
        if (format != LessonAnswerFormat.integer) {
          fail('only whole-number items may accept units ($id).');
        }
        if (units.toSet().length != units.length ||
            units.any((u) => !lessonUnitAliasPattern.hasMatch(u))) {
          fail('item $id units must be distinct lower-case words.');
        }
        for (final hint in [inputHint, invalidHint]) {
          if (hint == null || !hint.contains(units.first)) {
            fail('item $id needs input and error hints naming '
                '"${units.first}".');
          }
        }
      }
      if ((inputHint != null || invalidHint != null) &&
          (!format.isConstructedResponse ||
              inputHint == null ||
              invalidHint == null ||
              inputHint.trim().isEmpty ||
              invalidHint.trim().isEmpty)) {
        fail('item $id: typed hints come as a non-empty pair, on typed '
            'items only.');
      }

      final optionValues = [for (final o in options) o.value];
      final structureId = raw['structureId'] as String?;
      final representation = raw['representation'] as String?;
      final storedKey = raw['exposureKey'] as String?;
      final status = LessonItemStatus.parse(
          raw['status'] as String? ?? LessonItemStatus.active.wireValue);
      final retiredReason = raw['retiredReason'] as String?;
      if (status == LessonItemStatus.retired &&
          (retiredReason == null || retiredReason.trim().isEmpty)) {
        fail('retired item $id needs a retiredReason.');
      }
      if (representation != null &&
          !lessonItemRepresentations.contains(representation)) {
        fail('item $id has unknown representation "$representation".');
      }
      if (storedKey != null &&
          storedKey != lessonExposureKey(check, optionValues)) {
        fail('item $id exposureKey is not the generated value (A4).');
      }
      if (usesStructures) {
        // A1: the structure exists, under the item's own objective.
        final s = structureId == null ? null : registry!.structure(structureId);
        if (s == null || s.objectiveId != objectiveId) {
          fail('item $id structure "$structureId" is not a registry '
              'structure of $objectiveId (A1).');
        }
        // A2: the item's reasoning contains the structure's steps, in order.
        if (!s.isSatisfiedBy(reasoning)) {
          fail('item $id reasoning does not contain the required steps of '
              '$structureId (A2).');
        }
        if (representation == null || storedKey == null) {
          fail('item $id needs a representation and an exposureKey.');
        }
        // A4: one exposure key belongs to one item id.
        final owner = exposureKeys[storedKey];
        if (owner != null) {
          fail('items $owner and $id share an exposure key (A4).');
        }
        exposureKeys[storedKey] = id;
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
        structureId: structureId,
        representation: representation,
        contextTag: raw['contextTag'] as String?,
        exposureKey: storedKey,
        status: status,
        retiredReason: retiredReason,
        acceptedUnits: List.unmodifiable(units),
        inputHint: inputHint,
        invalidAnswerHint: invalidHint,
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
        status: LessonExternalEvidenceStatus.parse(e['status'] as String? ??
            LessonExternalEvidenceStatus.counted.wireValue),
        reentryConditions: List.unmodifiable(
            (e['reentryConditions'] as List? ?? const []).cast<String>()),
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
      evidencePolicyVersion: policyVersion,
      structureRegistryAsset: registryAsset,
      structureRegistry: usesStructures ? registry : null,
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
