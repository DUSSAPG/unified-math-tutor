// MI-CURR-04: typed, read-only projection of the MI-CURR-03 lesson bank
// (schema mi_lesson_bank.candidate.v1, strict profile mi_curr_03.frozen_60.v1).
//
// Parsing order: strict JSON -> closed schema -> identity, binding and
// disclosure rules -> typed model. Mathematical verification is preserved
// exactly as recorded; it is never read as educator approval. Worked examples
// carry no curriculum objective in v1 and none is inferred here.
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'candidate_contract.dart';

/// The only lesson schema version this parser accepts.
const String candidateLessonSchemaVersion = 'mi_lesson_bank.candidate.v1';

/// Frozen counts of the MI-CURR-03 profile.
const int candidatePracticeCount = 40;
const int candidateWorkedExampleCount = 20;
const int candidateLessonCount = 2;

enum CandidateItemKind { practice, workedExample }

/// Recorded mathematical status. v1 records only `verified` (bounded host
/// re-verification in WSL); anything else is refused by the schema.
enum MathVerificationStatus { verified }

/// Recorded educator review. v1 records only `pending`. There is deliberately
/// no approved value: this package cannot express approval.
enum EducatorReviewStatus { pending }

/// The proposed curriculum context recorded for a practice question.
class CurriculumBinding {
  const CurriculumBinding({
    required this.objectiveId,
    required this.relation,
    required this.level,
  });

  final String objectiveId;

  /// Always `proposed_partial_context` in v1.
  final String relation;
  final String level;

  /// v1 records `formal_curriculum_coverage: false` for every question.
  bool get formalCoverage => false;

  bool get isEnrichment => level.startsWith('Beyond-GCSE');
}

/// Curriculum objectives allowed in practice context, with the only topic and
/// level each may appear with (MI-CURR-03 export validation).
const Map<String, (String topic, String level)> candidateObjectiveAllowlist = {
  'MI.ENG.KS3.ALG.07': ('algebra.linear_equation', 'KS3 candidate'),
  'MI.ENG.KS3.PRB.03': ('combinatorics.subsets', 'KS3 candidate'),
  'MI.ENG.ALEVEL.D1': (
    'combinatorics.subsets',
    'Beyond-GCSE enrichment; outside pilot formal coverage'
  ),
};

class CandidateStep {
  const CandidateStep(this.number, this.operation, this.reason);
  final int number;
  final String operation;
  final String reason;
}

class CandidateMisconception {
  const CandidateMisconception(this.label, this.claim, this.correction);
  final String label;
  final String claim;
  final String correction;
}

/// The 15 answer-object shapes declared by the v1 schema, by exact key set.
/// Each is displayed field by field; none is reduced to a single scalar.
enum CandidateAnswerShape {
  solution({'x'}),
  solutionWithInvalidStep({'x', 'invalid_step'}),
  solutionWithValidMethods({'x', 'valid_methods'}),
  solutionWithBothSidesOperation({'x', 'operation', 'on_both_sides'}),
  solutionWithNonzeroDivisor({'x', 'condition', 'divisor', 'operation'}),
  countWithSelections({'count', 'selections'}),
  orderedAndUnordered({'ordered', 'unordered'}),
  countWithOmittedSize({'count', 'omitted_size'}),
  copiesAndSelections({'copies', 'selections'}),
  countOrderedRearrangements({'count', 'ordered', 'rearrangements'}),
  favourableProbability({'favourable', 'probability'}),
  strategiesAgree({'agree', 'selections'}),
  invalidArgumentCorrection({'correct_count', 'divisor', 'valid'}),
  excludedProbability({'excluded', 'probability'}),
  markedPartition({'total', 'with_mark', 'without_mark'});

  const CandidateAnswerShape(this.keys);
  final Set<String> keys;

  static CandidateAnswerShape classify(Map<String, Object?> answer) {
    for (final s in values) {
      if (s.keys.length == answer.length && answer.keys.every(s.keys.contains)) {
        return s;
      }
    }
    throw const CandidateContractError(
        'unsupported_answer_shape', r'$', 'answer keys match no v1 shape');
  }
}

class CandidateAnswerPart {
  const CandidateAnswerPart(this.key, this.label, this.value);
  final String key;
  final String label;
  final String value;
}

class CandidateAnswer {
  CandidateAnswer._(this.shape, this.parts);

  factory CandidateAnswer.fromJson(Map<String, Object?> raw) {
    final shape = CandidateAnswerShape.classify(raw);
    final keys = raw.keys.toList()..sort(_answerKeyOrder);
    return CandidateAnswer._(shape, [
      for (final k in keys) CandidateAnswerPart(k, _answerLabel(k), _show(raw[k]))
    ]);
  }

  final CandidateAnswerShape shape;
  final List<CandidateAnswerPart> parts;

  static int _answerKeyOrder(String a, String b) {
    int rank(String k) => k == 'x' ? 0 : (k == 'count' ? 1 : 2);
    final r = rank(a).compareTo(rank(b));
    return r != 0 ? r : a.compareTo(b);
  }

  static String _answerLabel(String key) => switch (key) {
        'x' => 'x',
        'invalid_step' => 'First invalid step',
        'valid_methods' => 'Valid methods',
        'operation' => 'Operation',
        'on_both_sides' => 'Applied to both sides',
        'condition' => 'Condition',
        'divisor' => 'Divisor',
        'count' => 'Count',
        'selections' => 'Selections',
        'ordered' => 'Ordered',
        'unordered' => 'Unordered',
        'omitted_size' => 'Omitted size',
        'copies' => 'Copies',
        'rearrangements' => 'Rearrangements',
        'favourable' => 'Favourable',
        'probability' => 'Probability',
        'agree' => 'Strategies agree',
        'correct_count' => 'Correct count',
        'valid' => 'Argument valid',
        'excluded' => 'Excluded',
        'total' => 'Total',
        'with_mark' => 'With the mark',
        'without_mark' => 'Without the mark',
        _ => throw CandidateContractError(
            'unsupported_answer_shape', r'$', 'unknown answer key $key'),
      };

  static String _show(Object? v) {
    if (v is bool) return v ? 'Yes' : 'No';
    if (v is int || v is String) return '$v';
    if (v is List) {
      if (v.every((e) => e is List)) {
        return v
            .map((s) => (s as List).isEmpty ? '∅' : '{${s.join(', ')}}')
            .join(', ');
      }
      return v.join(', ');
    }
    throw const CandidateContractError(
        'unsupported_answer_shape', r'$', 'unsupported answer value');
  }
}

/// One displayable candidate (a practice question or a worked example).
class CandidateItem {
  const CandidateItem({
    required this.id,
    required this.kind,
    required this.topic,
    required this.problem,
    required this.difficulty,
    required this.statedLearningAim,
    required this.hints,
    required this.steps,
    required this.answer,
    required this.misconception,
    required this.prerequisiteIds,
    required this.mathVerification,
    required this.intermediateClaims,
    required this.educatorReview,
    required this.binding,
  });

  final String id;
  final CandidateItemKind kind;
  final String topic;
  final String problem;
  final int difficulty;

  /// The item's own free-text aim. Not a curriculum binding.
  final String statedLearningAim;
  final List<String> hints;
  final List<CandidateStep> steps;
  final CandidateAnswer answer;
  final CandidateMisconception misconception;
  final List<String> prerequisiteIds;
  final MathVerificationStatus mathVerification;
  final int intermediateClaims;
  final EducatorReviewStatus educatorReview;

  /// Present for every practice question; always null for worked examples,
  /// which have no per-item objective or stage binding in v1.
  final CurriculumBinding? binding;

  bool get hasCurriculumBinding => binding != null;

  /// Mathematical verification never implies this. v1 cannot express
  /// approval, so this is always false.
  bool get educatorApproved => false;
  bool get approvedForLearners => false;
}

class CandidateLesson {
  const CandidateLesson({
    required this.topic,
    required this.shortLesson,
    required this.educatorReview,
    required this.prerequisiteTeachingCount,
    required this.readinessCheckCount,
    required this.workedExamples,
  });

  final String topic;
  final String shortLesson;
  final EducatorReviewStatus educatorReview;
  final int prerequisiteTeachingCount;
  final int readinessCheckCount;
  final List<CandidateItem> workedExamples;
}

class CandidateLessonBank {
  const CandidateLessonBank({
    required this.schemaVersion,
    required this.generatorVersion,
    required this.lessons,
    required this.practice,
  });

  final String schemaVersion;
  final String generatorVersion;
  final List<CandidateLesson> lessons;
  final List<CandidateItem> practice;

  List<CandidateItem> get workedExamples =>
      [for (final l in lessons) ...l.workedExamples];

  List<CandidateItem> get allItems => [...practice, ...workedExamples];

  /// Linked practice counts per objective id, in first-seen order.
  Map<String, int> get practiceByObjective {
    final out = <String, int>{};
    for (final q in practice) {
      out.update(q.binding!.objectiveId, (n) => n + 1, ifAbsent: () => 1);
    }
    return out;
  }
}

/// Parses and checks a lesson bank. [schema] must be the pinned contract
/// schema (see candidate_package.dart, which also pins the bank bytes).
CandidateLessonBank parseCandidateLessonBank(
    Uint8List bytes, CandidateSchema schema) {
  final raw = decodeStrictJson(bytes);
  schema.validate(raw);
  final root = raw as Map<String, Object?>;
  _disclosure(root, r'$');
  if (root['schema_version'] != candidateLessonSchemaVersion) {
    throw const CandidateContractError('schema_version');
  }

  Never meta(String detail, [String path = r'$']) =>
      throw CandidateContractError('metadata', path, detail);

  final questions = (root['questions'] as List).cast<Map<String, Object?>>();
  final lessons = (root['lessons'] as List).cast<Map<String, Object?>>();
  final workedRaw = [
    for (final l in lessons)
      ...(l['worked_examples'] as List).cast<Map<String, Object?>>()
  ];
  if (questions.length != candidatePracticeCount ||
      workedRaw.length != candidateWorkedExampleCount ||
      lessons.length != candidateLessonCount) {
    meta('frozen candidate count');
  }

  final ids = <String>{};
  for (final id in [
    for (final q in questions) q['id'] as String,
    for (final w in workedRaw) w['id'] as String,
  ]) {
    if (!ids.add(id)) {
      throw CandidateContractError('duplicate_id', r'$', id);
    }
  }
  if ({for (final l in lessons) l['id']}.length != lessons.length) {
    throw const CandidateContractError('duplicate_id', r'$', 'lesson id');
  }

  final seenProblems = <String, String>{};
  void checkItem(Map<String, Object?> item, String path) {
    final id = item['id'] as String;
    final g = item['generation'] as Map<String, Object?>;
    final expectedId = '${item['topic']}.seed${g['seed']}.${item['role']}.'
        '${g['case_id']}.attempt${g['attempt']}';
    if (id != expectedId ||
        item['template'] != 'reasoning.${g['case_id']}.v1.5') {
      throw CandidateContractError('stable_id', path, id);
    }
    final steps = (item['solution_steps'] as List).cast<Map<String, Object?>>();
    for (var k = 0; k < steps.length; k++) {
      if (steps[k]['number'] != k + 1) meta('noncontiguous steps', path);
    }
    final stages = [
      for (final h in (item['hint_evidence'] as List).cast<Map>()) h['stage']
    ];
    if (stages.isEmpty ||
        stages.first != 'conceptual' ||
        stages.last != 'check' ||
        stages.length != (item['hints'] as List).length ||
        stages.sublist(1, stages.length - 1).any((s) => s != 'guided_reasoning')) {
      meta('hint-stage order', path);
    }
    final v = item['verification'] as Map<String, Object?>;
    if (v['id'] != id) meta('verification identity', path);
    // Exact repeats after whitespace normalisation are refused. (NFC
    // equivalence is covered by the pinned bank hash, not re-derived here.)
    final norm = (item['problem'] as String).split(RegExp(r'\s+')).join(' ');
    final other = seenProblems[norm];
    if (other != null) {
      throw CandidateContractError('duplicate_content', path, '$other / $id');
    }
    seenProblems[norm] = id;
  }

  CandidateItem build(Map<String, Object?> item, CandidateItemKind kind,
      EducatorReviewStatus review, CurriculumBinding? binding) {
    final v = item['verification'] as Map<String, Object?>;
    final m = item['misconception'] as Map<String, Object?>;
    return CandidateItem(
      id: item['id'] as String,
      kind: kind,
      topic: item['topic'] as String,
      problem: item['problem'] as String,
      difficulty: item['difficulty'] as int,
      statedLearningAim: item['learning_objective'] as String,
      hints: List.unmodifiable((item['hints'] as List).cast<String>()),
      steps: List.unmodifiable([
        for (final s in (item['solution_steps'] as List).cast<Map>())
          CandidateStep(
              s['number'] as int, s['operation'] as String, s['reason'] as String)
      ]),
      answer: CandidateAnswer.fromJson(item['answer'] as Map<String, Object?>),
      misconception: CandidateMisconception(m['label'] as String,
          m['claim'] as String, m['correction'] as String),
      prerequisiteIds:
          List.unmodifiable((item['prerequisite_ids'] as List).cast<String>()),
      mathVerification: v['status'] == 'verified'
          ? MathVerificationStatus.verified
          : throw CandidateContractError('mathematics', r'$', '${item['id']}'),
      intermediateClaims: v['intermediate_claims'] as int,
      educatorReview: review,
      binding: binding,
    );
  }

  EducatorReviewStatus review(Object? raw, String path) => raw == 'pending'
      ? EducatorReviewStatus.pending
      : throw CandidateContractError('review_status', path, '$raw');

  final practice = <CandidateItem>[];
  for (var n = 0; n < questions.length; n++) {
    final q = questions[n];
    final path = r'$.questions' '[$n]';
    final native = q['verified_item'] as Map<String, Object?>;
    final id = q['id'] as String;
    if (native['role'] != 'practice' || native['id'] != id) {
      meta('question identity/role', path);
    }
    for (final (display, nativeKey) in const [
      ('answer', 'answer'),
      ('problem', 'problem'),
      ('hints', 'hints'),
      ('solution_steps', 'solution_steps'),
      ('difficulty', 'difficulty'),
      ('misconception', 'misconception'),
      ('prerequisites', 'prerequisite_ids'),
      ('topic', 'topic'),
    ]) {
      if (!CandidateSchema.jsonEquals(q[display], native[nativeKey])) {
        meta('display/evidence contradiction ($display)', path);
      }
    }
    if (!CandidateSchema.jsonEquals(
        q['mathematical_verification'], native['verification'])) {
      throw CandidateContractError(
          'mathematics', path, 'conflicting verification evidence');
    }
    if (q['provenance_id'] != sha256.convert(utf8.encode(id)).toString()) {
      throw CandidateContractError(
          'disclosure', path, 'invalid opaque provenance identifier');
    }
    final objective = q['objective_id'] as String;
    final context = candidateObjectiveAllowlist[objective];
    if (context == null) {
      throw CandidateContractError('objective_binding', path,
          'objective $objective is not in the reviewed allowlist');
    }
    if (q['topic'] != context.$1 || q['level'] != context.$2) {
      throw CandidateContractError('objective_binding', path,
          'objective $objective recorded with an unreviewed topic or level');
    }
    if (q['next_objective_id'] != null ||
        q['formal_curriculum_coverage'] != false) {
      meta('coverage or sequencing claim', path);
    }
    checkItem(native, '$path.verified_item');
    practice.add(build(
      native,
      CandidateItemKind.practice,
      review(q['educator_review'], path),
      CurriculumBinding(
        objectiveId: objective,
        relation: q['objective_relation'] as String,
        level: q['level'] as String,
      ),
    ));
  }

  final parsedLessons = <CandidateLesson>[];
  for (var n = 0; n < lessons.length; n++) {
    final l = lessons[n];
    final path = r'$.lessons' '[$n]';
    if (l['id'] != l['topic']) meta('lesson identity/topic', path);
    final lessonReview = review(l['educator_review'], path);
    final worked = <CandidateItem>[];
    final rawWorked =
        (l['worked_examples'] as List).cast<Map<String, Object?>>();
    for (var k = 0; k < rawWorked.length; k++) {
      final w = rawWorked[k];
      final wPath = '$path.worked_examples[$k]';
      if (w['role'] != 'worked_example' || w['topic'] != l['topic']) {
        meta('worked-example role/topic', wPath);
      }
      checkItem(w, wPath);
      // v1 worked examples have no objective binding; none is inferred.
      worked.add(build(w, CandidateItemKind.workedExample, lessonReview, null));
    }
    parsedLessons.add(CandidateLesson(
      topic: l['topic'] as String,
      shortLesson: l['short_lesson'] as String,
      educatorReview: lessonReview,
      prerequisiteTeachingCount: (l['prerequisite_teaching'] as List).length,
      readinessCheckCount: (l['readiness_checks'] as List).length,
      workedExamples: List.unmodifiable(worked),
    ));
  }

  return CandidateLessonBank(
    schemaVersion: root['schema_version'] as String,
    generatorVersion: root['generator_version'] as String,
    lessons: List.unmodifiable(parsedLessons),
    practice: List.unmodifiable(practice),
  );
}

/// Refuses host paths, private research markers and NUL characters anywhere
/// in the bank (keys and values), as the reference validator does.
final RegExp _blocked = RegExp(
  r'(?:[A-Za-z]:[\\/]|/(?:home|mnt|Users|research_private)/|\\\\wsl|'
  r'\b(?:cleaned_file|original_filename|source_references|chunk_id|raw_chunk)\b|'
  r'z-library|1lib\.sk)',
  caseSensitive: false,
);

void _disclosure(Object? value, String path) {
  if (value is String) {
    if (value.contains('\u0000') || _blocked.hasMatch(value)) {
      throw CandidateContractError(
          'disclosure', path, 'private-source metadata or path');
    }
  } else if (value is Map) {
    for (final e in value.entries) {
      _disclosure(e.key, path);
      _disclosure(e.value, '$path.${e.key}');
    }
  } else if (value is List) {
    for (var k = 0; k < value.length; k++) {
      _disclosure(value[k], '$path[$k]');
    }
  }
}
