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
/// and lives here, not in widgets ([checkIntegerAnswer], [checkRatioAnswer],
/// [markSignedIntegerAnswer]).
library;

import 'lesson.dart';
import 'reasoning_structure.dart';

/// How a learner answers an item.
enum LessonAnswerFormat {
  multipleChoice('mcq'),

  /// A positive whole number (LC-2). The binder rejects an answer of zero
  /// or less, so Ratio's contract never changes.
  integer('integer'),
  ratio('ratio'),

  /// Any whole number: positive, negative or zero (LC-3.1, decision D-1).
  /// Additive: [integer] keeps its positive-only contract.
  signedInteger('signed_integer');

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

  /// Nothing was typed. Not marked and not recorded.
  empty,

  /// The typed input cannot be read as a number or ratio at all (letters,
  /// a comma decimal, a division by zero, two colons, ...). Not marked and
  /// not recorded.
  invalid,

  /// A readable number with a unit (or currency) this item does not accept,
  /// such as "35 ml" when the question asks for litres (LC-2R.B R-8: wrong
  /// units are explained, never marked). Not marked and not recorded.
  unitMismatch;

  bool get isCorrect => this == correct;

  /// Whether the answer is marked, recorded and can count as evidence.
  bool get isMarked =>
      this == correct || this == incorrect || this == equivalentNotSimplest;
}

/// The input contract under which typed answers are marked (LC-2R.C, C-4).
///
/// * Version 1 (LC-2 to LC-2R.B): only whole numbers were readable; a
///   decimal, sign or fraction was treated as unreadable, explained and
///   not recorded (a free retry).
/// * Version 2: any well-formed number is an attempted answer. A decimal,
///   fraction, negative or zero is marked (incorrect unless it equals the
///   answer); only genuinely unreadable input and unaccepted units are
///   explained without marking.
///
/// Records written under version 2 carry `inputContractVersion: 2`; older
/// records have no field and are read exactly as before.
const lessonInputContractVersion = 2;

/// A typed answer after marking: the outcome and, for a marked answer that
/// is not a plain whole number (or plain whole-number ratio), why. The
/// detail is stored with the record for audit; it never changes evidence.
class LessonTypedMark {
  const LessonTypedMark(this.outcome, [this.detail, this.guidance]);

  final LessonAnswerOutcome outcome;

  /// One of [lessonTypedDetails], or null.
  final String? detail;

  /// Why an [LessonAnswerOutcome.invalid] input could not be read, when a
  /// specific correction can be shown (LC-3.2 preparation, E-2). Never set
  /// on a marked answer, and never recorded.
  final LessonInputGuidance? guidance;
}

/// A specific correction for typed input that is not marked (LC-3.2
/// preparation, E-2). The input stays [LessonAnswerOutcome.invalid]: not
/// marked, not recorded and never evidence.
enum LessonInputGuidance {
  /// `y = −5` on a question whose letter is x.
  wrongVariable,

  /// `x = −5` on a question that asks for a value, not a letter.
  noVariableExpected,
}

/// Closed list of typed-answer details recorded under input contract 2.
const lessonTypedDetails = {
  'equivalent_not_simplest',
  'non_integer',
  'negative',
  'zero',
  'equivalent_form',
  'non_whole_parts',
  'zero_part',
  'negative_part',
  // LC-3.1 (signed_integer only): the right size with the wrong sign.
  'opposite_sign',
};

int greatestCommonDivisor(int a, int b) =>
    b == 0 ? a.abs() : greatestCommonDivisor(b, a % b);

/// Simplest form of a ratio of positive whole numbers.
List<int> simplestRatio(List<int> parts) {
  final g = parts.reduce(greatestCommonDivisor);
  return [for (final p in parts) p ~/ g];
}

/// An exact rational number read from typed input: [numerator] /
/// [denominator] with a positive denominator. Digit counts are capped so
/// every product below stays exact on every platform (under 2^53).
class _Rational {
  const _Rational(this.numerator, this.denominator, {required this.plain});

  final int numerator;
  final int denominator;

  /// A plain unsigned whole number with no decimal point, fraction or sign.
  final bool plain;

  bool equalsInt(int value) => numerator == value * denominator;
  bool get isWhole => numerator % denominator == 0;
  bool get isNegative => numerator < 0;
  bool get isZero => numerator == 0;
}

final _plainNumber = RegExp(r'^\d{1,9}$');
final _thousands = RegExp(r'^\d{1,3}(?:,\d{3}){1,2}$');
final _decimalNumber = RegExp(r'^(\d{0,9})\.(\d{1,6})$');
final _fraction = RegExp(r'^(\d{1,6})/(\d{1,6})$');
final _mixedNumber = RegExp(r'^(\d{1,6}) (\d{1,6})/(\d{1,6})$');

/// Reads one unsigned-or-signed number: a whole number (optionally with
/// thousands commas, e.g. 3,000), a decimal with a point (0.5, .5, 9.80),
/// a fraction (24/2) or a mixed number (2 1/2). A comma is never a decimal
/// separator here (3,5 is unreadable, not 3.5). Returns null when [text]
/// is not one of these, or divides by zero.
_Rational? _readNumber(String text) {
  var s = text.trim().replaceAll(RegExp(r'\s+'), ' ');
  var sign = 1;
  if (s.startsWith('-') || s.startsWith('−')) {
    sign = -1;
    s = s.substring(1).trimLeft();
  } else if (s.startsWith('+')) {
    s = s.substring(1).trimLeft();
  }
  if (_plainNumber.hasMatch(s)) {
    return _Rational(sign * int.parse(s), 1, plain: sign == 1);
  }
  if (_thousands.hasMatch(s)) {
    final n = int.parse(s.replaceAll(',', ''));
    return _Rational(sign * n, 1, plain: sign == 1);
  }
  final d = _decimalNumber.firstMatch(s);
  if (d != null) {
    final whole = d[1]!.isEmpty ? 0 : int.parse(d[1]!);
    final fraction = d[2]!;
    var den = 1;
    for (var i = 0; i < fraction.length; i++) {
      den *= 10;
    }
    return _Rational(sign * (whole * den + int.parse(fraction)), den,
        plain: false);
  }
  final f = _fraction.firstMatch(s);
  if (f != null) {
    final den = int.parse(f[2]!);
    if (den == 0) return null;
    return _Rational(sign * int.parse(f[1]!), den, plain: false);
  }
  final m = _mixedNumber.firstMatch(s);
  if (m != null) {
    final den = int.parse(m[3]!);
    if (den == 0) return null;
    return _Rational(sign * (int.parse(m[1]!) * den + int.parse(m[2]!)), den,
        plain: false);
  }
  return null;
}

final _trailingWord = RegExp(r'^(.*?)\s*([A-Za-z]+)$');
final _leadingCurrency = RegExp(r'^([-−+]?)\s*([£$€])\s*(.*)$');

/// Accepted unit words in a pack's text asset: lower-case letters only, so a
/// unit can never contain or be mistaken for a digit, sign or separator.
final lessonUnitAliasPattern = RegExp(r'^[a-z]{1,16}$');

/// Marks a typed answer to a whole-number question (input contract 2).
///
/// * Empty input is [LessonAnswerOutcome.empty].
/// * A leading currency symbol is accepted only if it is the item's
///   [currency]; one trailing unit word only if it is one of the item's
///   [units] (R-8). A readable number with any other unit or currency is
///   [LessonAnswerOutcome.unitMismatch].
/// * Any readable number (see [_readNumber]) is marked: correct when its
///   value equals [expected] exactly (so 12, 12.0, +12, 24/2 and 12 g are
///   all correct for 12 g), otherwise incorrect. A decimal, fraction,
///   negative or zero is never a free retry.
/// * Anything else is [LessonAnswerOutcome.invalid].
LessonTypedMark markIntegerAnswer(
  String input,
  int expected, {
  List<String> units = const [],
  String? currency = '£',
}) {
  var s = input.trim();
  if (s.isEmpty) return const LessonTypedMark(LessonAnswerOutcome.empty);
  var wrongUnit = false;

  final c = _leadingCurrency.firstMatch(s);
  if (c != null) {
    if (c[2] != currency) wrongUnit = true;
    s = '${c[1]}${c[3]}';
  }
  final w = _trailingWord.firstMatch(s);
  if (w != null && w[1]!.trim().isNotEmpty) {
    if (!units.contains(w[2]!.toLowerCase())) wrongUnit = true;
    s = w[1]!;
  }
  final value = _readNumber(s);
  if (value == null) return const LessonTypedMark(LessonAnswerOutcome.invalid);
  if (wrongUnit) {
    return const LessonTypedMark(LessonAnswerOutcome.unitMismatch);
  }
  if (value.equalsInt(expected)) {
    return LessonTypedMark(
        LessonAnswerOutcome.correct, value.plain ? null : 'equivalent_form');
  }
  final String? detail;
  if (value.isNegative) {
    detail = 'negative';
  } else if (value.isZero) {
    detail = 'zero';
  } else if (!value.isWhole) {
    detail = 'non_integer';
  } else {
    detail = null;
  }
  return LessonTypedMark(LessonAnswerOutcome.incorrect, detail);
}

/// [markIntegerAnswer] without the detail.
LessonAnswerOutcome checkIntegerAnswer(
  String input,
  int expected, {
  List<String> units = const [],
  String? currency = '£',
}) =>
    markIntegerAnswer(input, expected, units: units, currency: currency)
        .outcome;

/// The mathematical minus sign (U+2212). The app writes negative numbers
/// with it, and inserts it from the sign button, because screen readers
/// announce it as "minus" (a hyphen may be read as "dash").
const lessonMinusSign = '−';

/// Characters accepted as a leading minus sign in a signed whole-number
/// answer, all read as U+002D: the hyphen-minus every keyboard has, the
/// mathematical minus (U+2212, from the sign button or a maths keyboard),
/// and the dashes some keyboards and autocorrect substitute for it: figure
/// dash U+2012, en dash U+2013, small hyphen-minus U+FE63 and full-width
/// hyphen-minus U+FF0D. Only the sign position is affected: a dash anywhere
/// else is still unreadable. The em dash (U+2014) is not a minus sign.
const lessonMinusSignVariants = {
  '-',
  '−',
  '‒',
  '–',
  '﹣',
  '－',
};

final _signedPlain = RegExp(r'^[+-]?\d{1,9}$');

/// One ASCII letter, then `=`, at the start of a signed answer (E-1, E-2).
final _letterPrefix = RegExp(r'^([A-Za-z])\s*=\s*');

/// Marks a typed answer to a signed whole-number question (LC-3.1, D-1;
/// input contract 2 applies unchanged).
///
/// * Empty input is [LessonAnswerOutcome.empty]: not marked or recorded.
/// * One leading sign is read: `+`, or any of [lessonMinusSignVariants]
///   (so `-5`, `−5` and `– 5` are all minus five). Zero is an ordinary
///   answer, and `-0` equals `0`.
/// * When [variable] is given, a leading `<variable> =` is accepted in
///   either case, so `x = −5` and `X = −5` answer −5 (LC-3.2 preparation,
///   E-1), and so is the number on its own: the question contract always
///   allows an unprefixed value. Nothing else may come before the number.
/// * A leading `<letter> =` with any other letter, or any letter when the
///   question has no [variable], is [LessonAnswerOutcome.invalid] with a
///   [LessonInputGuidance] (E-2): explained, not marked, not recorded.
/// * Any readable number is marked: correct when its value equals
///   [expected] exactly (so `−10/2` and `-5.0` are correct for −5, with the
///   `equivalent_form` detail). An incorrect whole number with the right
///   size and the wrong sign has the `opposite_sign` detail; a value that
///   is not a whole number has `non_integer`.
/// * Units, currency, two signs, letters and every other form are
///   [LessonAnswerOutcome.invalid]: explained, not marked, not recorded.
LessonTypedMark markSignedIntegerAnswer(
  String input,
  int expected, {
  String? variable,
}) {
  var s = input.trim();
  if (s.isEmpty) return const LessonTypedMark(LessonAnswerOutcome.empty);
  final prefix = _letterPrefix.firstMatch(s);
  if (prefix != null) {
    if (variable == null) {
      return const LessonTypedMark(LessonAnswerOutcome.invalid, null,
          LessonInputGuidance.noVariableExpected);
    }
    if (prefix[1]!.toLowerCase() != variable.toLowerCase()) {
      return const LessonTypedMark(
          LessonAnswerOutcome.invalid, null, LessonInputGuidance.wrongVariable);
    }
    s = s.substring(prefix.end);
  }
  if (s.isNotEmpty && lessonMinusSignVariants.contains(s[0])) {
    s = '-${s.substring(1)}';
  }
  final value = _readNumber(s);
  if (value == null) return const LessonTypedMark(LessonAnswerOutcome.invalid);
  final plain = _signedPlain.hasMatch(s.replaceAll(' ', ''));
  if (value.equalsInt(expected)) {
    return LessonTypedMark(
        LessonAnswerOutcome.correct, plain ? null : 'equivalent_form');
  }
  final String? detail;
  if (!value.isWhole) {
    detail = 'non_integer';
  } else if (expected != 0 && value.equalsInt(-expected)) {
    detail = 'opposite_sign';
  } else {
    detail = null;
  }
  return LessonTypedMark(LessonAnswerOutcome.incorrect, detail);
}

/// Adds or removes the leading minus sign of a typed answer (the sign
/// button, for keyboards that show no minus key). Removes any leading
/// [lessonMinusSignVariants] character, replaces a leading `+`, and
/// otherwise inserts [lessonMinusSign]. Leading spaces are dropped; the
/// rest of the text is kept exactly.
String toggleLeadingMinus(String text) {
  final s = text.trimLeft();
  if (s.isNotEmpty && lessonMinusSignVariants.contains(s[0])) {
    return s.substring(1).trimLeft();
  }
  if (s.startsWith('+')) return '$lessonMinusSign${s.substring(1).trimLeft()}';
  return '$lessonMinusSign$s';
}

/// Whether [text] currently starts with a minus sign (any accepted form).
bool hasLeadingMinus(String text) {
  final s = text.trimLeft();
  return s.isNotEmpty && lessonMinusSignVariants.contains(s[0]);
}

final _ratioParts = RegExp(r'^([^:]+):([^:]+)$');

/// Marks a typed two-part ratio such as `3:4` (input contract 2). Order
/// matters. Equivalence is tested by cross-multiplication, never division.
///
/// * Each part may be any readable number. A ratio with a zero or negative
///   part, or with non-whole parts (2.5:1), is marked incorrect, even when
///   it is equivalent to the answer: this lesson writes ratios with
///   positive whole-number parts.
/// * Input that is not two readable numbers either side of one colon is
///   [LessonAnswerOutcome.invalid]; nothing typed is
///   [LessonAnswerOutcome.empty].
LessonTypedMark markRatioAnswer(
  String input,
  List<int> expected,
  RatioAcceptance acceptance,
) {
  final s = input.trim();
  if (s.isEmpty) return const LessonTypedMark(LessonAnswerOutcome.empty);
  final m = _ratioParts.firstMatch(s);
  if (m == null) return const LessonTypedMark(LessonAnswerOutcome.invalid);
  final a = _readNumber(m[1]!);
  final b = _readNumber(m[2]!);
  if (a == null || b == null) {
    return const LessonTypedMark(LessonAnswerOutcome.invalid);
  }
  if (a.isZero || b.isZero) {
    return const LessonTypedMark(LessonAnswerOutcome.incorrect, 'zero_part');
  }
  if (a.isNegative || b.isNegative) {
    return const LessonTypedMark(
        LessonAnswerOutcome.incorrect, 'negative_part');
  }
  // a/b == e0/e1  <=>  a.n * b.d * e1 == b.n * a.d * e0 (all positive).
  // BigInt keeps the products exact whatever the digit counts.
  BigInt big(int v) => BigInt.from(v);
  final equivalent = big(a.numerator) * big(b.denominator) * big(expected[1]) ==
      big(b.numerator) * big(a.denominator) * big(expected[0]);
  if (!a.isWhole || !b.isWhole) {
    return LessonTypedMark(LessonAnswerOutcome.incorrect,
        equivalent ? 'non_whole_parts' : 'non_integer');
  }
  final x = a.numerator ~/ a.denominator;
  final y = b.numerator ~/ b.denominator;
  final plain = a.plain && b.plain;
  if (!equivalent) {
    return const LessonTypedMark(LessonAnswerOutcome.incorrect);
  }
  if (acceptance == RatioAcceptance.equivalent) {
    return LessonTypedMark(
        LessonAnswerOutcome.correct, plain ? null : 'equivalent_form');
  }
  final simplest = simplestRatio(expected);
  return x == simplest[0] && y == simplest[1]
      ? LessonTypedMark(
          LessonAnswerOutcome.correct, plain ? null : 'equivalent_form')
      : const LessonTypedMark(
          LessonAnswerOutcome.equivalentNotSimplest, 'equivalent_not_simplest');
}

/// [markRatioAnswer] without the detail.
LessonAnswerOutcome checkRatioAnswer(
  String input,
  List<int> expected,
  RatioAcceptance acceptance,
) =>
    markRatioAnswer(input, expected, acceptance).outcome;

/// How a pack orders multiple-choice options on screen (LC-2R.C, C-2).
///
/// The authored option order stays the source of truth for data, labels
/// and the exposure key (which sorts option values, so it never depends on
/// order). [seededShuffleV1] derives one fixed display order per item from
/// the pack's salt, the item id and its exposure key: deterministic (the
/// same on every device, launch and resumed session), independent of other
/// items, and not tied to authoring order.
enum LessonOptionOrderMethod {
  authored('authored'),
  seededShuffleV1('seeded_shuffle_v1');

  const LessonOptionOrderMethod(this.wireValue);
  final String wireValue;

  static LessonOptionOrderMethod parse(String value) => values.firstWhere(
        (m) => m.wireValue == value,
        orElse: () =>
            throw FormatException('Unknown option order method "$value".'),
      );
}

/// Display order of [optionCount] options: element `p` is the authored
/// index of the option shown at position `p`. Pure integer arithmetic that
/// stays exact on every platform: a polynomial string hash modulo the prime
/// 67108859, then a Park–Miller (MINSTD) generator driving a Fisher–Yates
/// shuffle.
List<int> lessonSeededOptionOrder(
  String salt,
  String itemId,
  String exposureKey,
  int optionCount,
) {
  var h = 0;
  for (final rune in '$salt|$itemId|$exposureKey'.runes) {
    h = (h * 31 + rune) % 67108859;
  }
  var x = h % 2147483646 + 1;
  final order = [for (var i = 0; i < optionCount; i++) i];
  for (var i = optionCount - 1; i > 0; i--) {
    x = (x * 48271) % 2147483647;
    final j = x % (i + 1);
    final t = order[i];
    order[i] = order[j];
    order[j] = t;
  }
  return order;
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
///
/// Presentation-only check entries ([lessonPresentationCheckKeys], e.g. the
/// letter of an Algebra unknown) are not part of the key (LC-3.2
/// preparation, E-4): `n + 4 = 9` is the same question as `x + 4 = 9`.
/// No Ratio check has such an entry, so every Ratio key is unchanged.
String lessonExposureKey(
  Map<String, dynamic> check,
  List<String> optionValues,
) {
  final rest = _identityEntries(check);
  final options = [...optionValues]..sort();
  return '${check['kind']}:${_canonical(rest)}'
      '${options.isEmpty ? '' : '|${options.join(',')}'}';
}

/// Check entries that change how an item is shown or answered but not the
/// mathematics it asks (E-4).
const lessonPresentationCheckKeys = {'variable'};

Map<String, dynamic> _identityEntries(Map<String, dynamic> check) => {
      for (final e in check.entries)
        if (e.key != 'kind' && !lessonPresentationCheckKeys.contains(e.key))
          e.key: e.value,
    };

/// The mathematical content id of an item (LC-3.2 preparation): the check
/// kind and its identity entries, without options, wording, layout or
/// letter. A multiple-choice item and a typed item that ask the same
/// mathematics share it, which pool rules use to keep them apart.
String lessonMathContentId(Map<String, dynamic> check) =>
    '${check['kind']}:${_canonical(_identityEntries(check))}';

/// Closed list of item-level layout entries (presentation only, outside
/// `check`, so never part of the exposure key; E-4).
const lessonItemLayoutKeys = {'sidesSwapped', 'constantFirst'};

/// Closed list of item coverage tags (LC-3.2 preparation). Tags support
/// coverage tests and reviewers; they are never evidence.
const lessonItemTags = {'signed_answer', 'zero_answer', 'negative_in_question'};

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
    this.displayOrder,
    this.layout = const {},
    this.tags = const [],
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

  /// The answer of an [LessonAnswerFormat.integer] item (positive) or a
  /// [LessonAnswerFormat.signedInteger] item (any whole number).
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

  /// Multiple choice only: display position -> authored option index
  /// (C-2). Null means the authored order.
  final List<int>? displayOrder;

  /// Presentation-only layout ([lessonItemLayoutKeys]); empty for none.
  final Map<String, bool> layout;

  /// Coverage tags ([lessonItemTags]).
  final List<String> tags;

  /// See [lessonMathContentId].
  String get mathContentId => lessonMathContentId(check);

  bool get isActive => status == LessonItemStatus.active;

  /// The options in the order they are shown, each still carrying its own
  /// misconception label.
  List<LessonAssessmentOption> get displayOptions => [
        for (final i
            in displayOrder ?? [for (var k = 0; k < options.length; k++) k])
          options[i],
      ];

  /// Display position of the correct option.
  int? get displayCorrectIndex => correctIndex == null
      ? null
      : (displayOrder?.indexOf(correctIndex!) ?? correctIndex);

  /// Marks the option shown at display position [position].
  LessonAnswerOutcome markDisplayedChoice(int position) =>
      markChoice(displayOrder?[position] ?? position);

  /// The currency symbol a typed money answer may start with, and that
  /// money options are shown with (C-5).
  String? get currency => check['currency'] as String?;

  /// The text shown for [option] (C-5). A money item shows its currency
  /// before each amount ("£48"); every other option shows its value as
  /// authored. Display only: marking, exposure keys and records use
  /// [LessonAssessmentOption.value], which never changes.
  String optionLabel(LessonAssessmentOption option) {
    final symbol = currency;
    return symbol == null ? option.value : '$symbol${option.value}';
  }

  /// [displayOptions] as shown to the learner.
  List<String> get displayOptionLabels =>
      [for (final o in displayOptions) optionLabel(o)];

  /// The correct answer as a value, not display text (audit rules A5 and
  /// A8 compare these): the correct option, the whole number, or the ratio.
  String get answerValue => switch (format) {
        LessonAnswerFormat.multipleChoice => options[correctIndex!].value,
        LessonAnswerFormat.integer => '$integerAnswer',
        LessonAnswerFormat.ratio => '${ratioAnswer![0]}:${ratioAnswer![1]}',
        LessonAnswerFormat.signedInteger => '$integerAnswer',
      };

  /// Difficulty from reasoning-step count: 1–2 steps → 1, 3 → 2, 4+ → 3.
  static int difficultyFor(int reasoningSteps) =>
      reasoningSteps <= 2 ? 1 : (reasoningSteps == 3 ? 2 : 3);

  LessonAnswerOutcome markChoice(int index) => index == correctIndex
      ? LessonAnswerOutcome.correct
      : LessonAnswerOutcome.incorrect;

  LessonAnswerOutcome markTyped(String input) =>
      markTypedDetailed(input).outcome;

  /// [markTyped] with the input-contract-2 detail (C-4).
  LessonTypedMark markTypedDetailed(String input) => switch (format) {
        LessonAnswerFormat.integer => markIntegerAnswer(
            input,
            integerAnswer!,
            units: acceptedUnits,
            currency: currency,
          ),
        LessonAnswerFormat.ratio =>
          markRatioAnswer(input, ratioAnswer!, ratioAcceptance!),
        LessonAnswerFormat.signedInteger => markSignedIntegerAnswer(
            input,
            integerAnswer!,
            variable: check['variable'] as String?,
          ),
        LessonAnswerFormat.multipleChoice =>
          const LessonTypedMark(LessonAnswerOutcome.invalid),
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
    this.optionOrderMethod = LessonOptionOrderMethod.authored,
    this.optionOrderSalt,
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

  /// How multiple-choice options are ordered on screen (C-2). Packs that
  /// declare nothing keep the authored order.
  final LessonOptionOrderMethod optionOrderMethod;
  final String? optionOrderSalt;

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
    final supportingObjectiveIds = {
      for (final o in lesson.objectives)
        if (o.role == LessonObjectiveRole.supporting) o.id,
    };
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

    var orderMethod = LessonOptionOrderMethod.authored;
    String? orderSalt;
    final rawOrder = structure['optionOrder'];
    if (rawOrder != null) {
      if (rawOrder is! Map<String, dynamic> || rawOrder['method'] is! String) {
        fail('optionOrder must be {method: string, salt?: string}.');
      }
      orderMethod = LessonOptionOrderMethod.parse(rawOrder['method'] as String);
      orderSalt = rawOrder['salt'] as String?;
      if (orderMethod == LessonOptionOrderMethod.seededShuffleV1 &&
          (orderSalt == null || orderSalt.trim().isEmpty)) {
        fail('optionOrder ${orderMethod.wireValue} needs a salt.');
      }
    }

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
      if (supportingObjectiveIds.contains(objectiveId)) {
        fail('item $id assesses supporting objective "$objectiveId", which '
            'the lesson teaches as a supporting idea and does not assess.');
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
          // C-5: a currency symbol is shown only on plain amounts, never
          // on a ratio or a fraction (which has no unit).
          if (check['currency'] != null &&
              options.any((o) => !_plainNumber.hasMatch(o.value))) {
            fail('item $id: a currency is only allowed when every option is '
                'a plain amount.');
          }
        case LessonAnswerFormat.integer:
          integerAnswer = answer['value'] as int?;
          if (integerAnswer == null || integerAnswer <= 0) {
            fail('item $id needs a positive whole-number answer.');
          }
        case LessonAnswerFormat.signedInteger:
          // D-1: zero and negatives allowed; 9 digits at most, so every
          // correct answer can be typed and read back exactly.
          final v = answer['value'];
          if (v is! int || v.abs() > 999999999) {
            fail('item $id needs a whole-number answer of at most 9 digits.');
          }
          integerAnswer = v;
          if (check['currency'] != null) {
            fail('signed whole-number item $id cannot take a currency.');
          }
          final variable = check['variable'];
          if (variable != null &&
              (variable is! String || !RegExp(r'^[a-z]$').hasMatch(variable))) {
            fail('item $id variable must be one lower-case letter.');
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
      final rawLayout = raw['layout'];
      if (rawLayout != null &&
          (rawLayout is! Map ||
              rawLayout.keys.any((k) => !lessonItemLayoutKeys.contains(k)) ||
              rawLayout.values.any((v) => v is! bool))) {
        fail('item $id layout must map ${lessonItemLayoutKeys.join('/')} '
            'to true or false.');
      }
      final rawTags = raw['tags'];
      if (rawTags != null &&
          (rawTags is! List ||
              rawTags.any((t) => !lessonItemTags.contains(t)) ||
              rawTags.toSet().length != rawTags.length)) {
        fail('item $id tags must be distinct values of '
            '${lessonItemTags.join('/')}.');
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
        displayOrder: format == LessonAnswerFormat.multipleChoice &&
                orderMethod == LessonOptionOrderMethod.seededShuffleV1
            ? List.unmodifiable(lessonSeededOptionOrder(
                orderSalt!,
                id,
                // The exposure key ignores order and wording, so a
                // wording-only revision keeps the item's display order.
                storedKey ?? lessonExposureKey(check, optionValues),
                options.length,
              ))
            : null,
        layout: rawLayout == null
            ? const {}
            : Map.unmodifiable((rawLayout as Map).cast<String, bool>()),
        tags: rawTags == null
            ? const []
            : List.unmodifiable((rawTags as List).cast<String>()),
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
      // LC-4.1: a supporting objective is never assessed, so no evidence
      // source may count towards it (restored by GCSE-F1E acceptance).
      if (supportingObjectiveIds.contains(objectiveId)) {
        fail('external evidence maps to supporting objective "$objectiveId".');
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
      optionOrderMethod: orderMethod,
      optionOrderSalt: orderSalt,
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
