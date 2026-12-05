/// KS3 Algebra assessment contract foundations (LC-3.2 preparation).
///
/// Data contracts only: stable structure ids, equation forms with exact
/// solving, layout and variable metadata, mathematical content ids, the
/// misconception taxonomy with recomputable formulas, and deterministic
/// option-order salt selection. **No assessment question exists yet**:
/// these are the rules the approved content sprint (LC-3.2B) must follow
/// and its tests will apply.
///
/// Status: the structure taxonomy is PROVISIONAL — EDUCATOR REVIEW
/// REQUIRED (decisions D-4, D-12a, D-12b, D-16 in
/// docs/content/LC32A_ENGINEERING_DECISIONS.md). Evidence policy 3 is not
/// changed: every assessed objective has exactly 3 structures.
library;

import 'lesson_assessment.dart';

/// The lesson these contracts belong to.
const algebraLessonId = 'lc3_ks3_linear_equations';

/// The planned pack id (no pack exists yet).
const algebraPackId = 'lc3_ks3_algebra_assessment';

/// Assessed objectives, in lesson order. `ks3_algebra.inverse_operations`
/// is supporting (D-3) and has no structures.
abstract final class AlgebraObjectives {
  static const equality = 'ks3_algebra.equality';
  static const oneStep = 'ks3_algebra.one_step';
  static const twoStep = 'ks3_algebra.two_step';
  static const substituteVerify = 'ks3_algebra.substitute_verify';
  static const inverseOperations = 'ks3_algebra.inverse_operations';

  static const assessed = [equality, oneStep, twoStep, substituteVerify];
}

/// One proposed reasoning structure. Ids are stable: once a pack uses one
/// it is never renamed (a changed method gets a new id).
class AlgebraStructure {
  const AlgebraStructure(this.id, this.objectiveId,
      {required this.typedCapable, required this.decisions});

  final String id;
  final String objectiveId;

  /// Whether items of this structure may use the `signed_integer` format.
  final bool typedCapable;

  /// The educator decisions this structure depends on.
  final List<String> decisions;
}

/// The 12 proposed structures (LC-3.2A contract section 3.2).
abstract final class AlgebraStructures {
  static const trueStatement = AlgebraStructure(
      'ks3_algebra.equality.true_statement', AlgebraObjectives.equality,
      typedCapable: false, decisions: ['D-4']);
  static const missingNumberRelational = AlgebraStructure(
      'ks3_algebra.equality.missing_number_relational',
      AlgebraObjectives.equality,
      typedCapable: true,
      decisions: ['D-4']);
  static const preservingChange = AlgebraStructure(
      'ks3_algebra.equality.preserving_change', AlgebraObjectives.equality,
      typedCapable: false, decisions: ['D-4']);
  static const additive = AlgebraStructure(
      'ks3_algebra.one_step.additive', AlgebraObjectives.oneStep,
      typedCapable: true, decisions: ['D-12a']);
  static const multiplicative = AlgebraStructure(
      'ks3_algebra.one_step.multiplicative', AlgebraObjectives.oneStep,
      typedCapable: true, decisions: ['D-12a']);
  static const divisive = AlgebraStructure(
      'ks3_algebra.one_step.divisive', AlgebraObjectives.oneStep,
      typedCapable: true, decisions: ['D-12a']);
  static const coefficientThenConstant = AlgebraStructure(
      'ks3_algebra.two_step.coefficient_then_constant',
      AlgebraObjectives.twoStep,
      typedCapable: true,
      decisions: ['D-12b']);
  static const dividedThenConstant = AlgebraStructure(
      'ks3_algebra.two_step.divided_then_constant', AlgebraObjectives.twoStep,
      typedCapable: true, decisions: ['D-12b']);
  static const bracket = AlgebraStructure(
      'ks3_algebra.two_step.bracket', AlgebraObjectives.twoStep,
      typedCapable: true, decisions: ['D-12b', 'D-12d']);
  static const evaluateLinear = AlgebraStructure(
      'ks3_algebra.substitute_verify.evaluate_linear',
      AlgebraObjectives.substituteVerify,
      typedCapable: true,
      decisions: ['D-15']);
  static const testCandidates = AlgebraStructure(
      'ks3_algebra.substitute_verify.test_candidates',
      AlgebraObjectives.substituteVerify,
      typedCapable: false,
      decisions: ['D-16']);
  static const locateError = AlgebraStructure(
      'ks3_algebra.substitute_verify.locate_error',
      AlgebraObjectives.substituteVerify,
      typedCapable: false,
      decisions: ['D-16']);

  static const all = [
    trueStatement,
    missingNumberRelational,
    preservingChange,
    additive,
    multiplicative,
    divisive,
    coefficientThenConstant,
    dividedThenConstant,
    bracket,
    evaluateLinear,
    testCandidates,
    locateError,
  ];

  static AlgebraStructure? byId(String id) {
    for (final s in all) {
      if (s.id == id) return s;
    }
    return null;
  }
}

/// Letters an item may use for its unknown (D-19, provisional). Never o,
/// l, i or s (read as digits), and never x as a times sign.
const algebraVariableLetters = {'x', 'n', 'y', 't'};

/// The item `check` kinds with an exact answer computed from parameters.
abstract final class AlgebraCheckKinds {
  static const solveOneStep = 'solve_one_step';
  static const solveTwoStep = 'solve_two_step';
  static const evaluateLinear = 'evaluate_linear';
  static const missingNumber = 'missing_number_relational';
}

/// An exact rational, enough for checking linear forms.
class _Q {
  factory _Q(int n, [int d = 1]) {
    if (d == 0) throw ArgumentError('division by zero');
    if (d < 0) {
      n = -n;
      d = -d;
    }
    final g = greatestCommonDivisor(n, d);
    return _Q._(n ~/ g, d ~/ g);
  }

  const _Q._(this.n, this.d);

  final int n;
  final int d;

  _Q operator +(_Q o) => _Q(n * o.d + o.n * d, d * o.d);
  _Q operator -(_Q o) => _Q(n * o.d - o.n * d, d * o.d);
  _Q operator *(_Q o) => _Q(n * o.n, d * o.d);
  _Q operator /(_Q o) => _Q(n * o.d, d * o.n);

  int? get whole => d == 1 ? n : null;
}

_Q _q(int v) => _Q(v);

/// The equation and expression forms the lesson teaches (LC-3.1 sections
/// one_step, two_step, substitute_verify and WE1). Parameters are named
/// `a`, `b`, `c` (and `at` for evaluation); signs are carried by the form,
/// so `a` is always at least 1 and coefficients/divisors at least 2.
enum AlgebraForm {
  // One step.
  addConst('x+a=b', AlgebraCheckKinds.solveOneStep, AlgebraStructures.additive),
  subConst('x-a=b', AlgebraCheckKinds.solveOneStep, AlgebraStructures.additive),
  coefficient(
      'ax=b', AlgebraCheckKinds.solveOneStep, AlgebraStructures.multiplicative),
  divisor('x/a=b', AlgebraCheckKinds.solveOneStep, AlgebraStructures.divisive),
  // Two step.
  coefficientPlus('ax+b=c', AlgebraCheckKinds.solveTwoStep,
      AlgebraStructures.coefficientThenConstant),
  coefficientMinus('ax-b=c', AlgebraCheckKinds.solveTwoStep,
      AlgebraStructures.coefficientThenConstant),
  divisorPlus('x/a+b=c', AlgebraCheckKinds.solveTwoStep,
      AlgebraStructures.dividedThenConstant),
  divisorMinus('x/a-b=c', AlgebraCheckKinds.solveTwoStep,
      AlgebraStructures.dividedThenConstant),
  bracketPlus(
      'a(x+b)=c', AlgebraCheckKinds.solveTwoStep, AlgebraStructures.bracket),
  bracketMinus(
      'a(x-b)=c', AlgebraCheckKinds.solveTwoStep, AlgebraStructures.bracket),
  // Evaluate (substitute `at`).
  evalPlus('ax+b', AlgebraCheckKinds.evaluateLinear,
      AlgebraStructures.evaluateLinear),
  evalMinus('ax-b', AlgebraCheckKinds.evaluateLinear,
      AlgebraStructures.evaluateLinear),
  evalConstMinus('b-ax', AlgebraCheckKinds.evaluateLinear,
      AlgebraStructures.evaluateLinear),
  evalBracket('a(x+b)', AlgebraCheckKinds.evaluateLinear,
      AlgebraStructures.evaluateLinear),
  evalDivisorPlus('x/a+b', AlgebraCheckKinds.evaluateLinear,
      AlgebraStructures.evaluateLinear),
  // Relational missing number (□ is a number, not a letter).
  boxPlus('a+box=b+c', AlgebraCheckKinds.missingNumber,
      AlgebraStructures.missingNumberRelational),
  boxMinus('a-box=b+c', AlgebraCheckKinds.missingNumber,
      AlgebraStructures.missingNumberRelational),
  boxFirstTimes('box+a=b*c', AlgebraCheckKinds.missingNumber,
      AlgebraStructures.missingNumberRelational);

  const AlgebraForm(this.wireValue, this.kind, this.structure);

  final String wireValue;
  final String kind;
  final AlgebraStructure structure;

  static AlgebraForm? tryParse(String value) {
    for (final f in values) {
      if (f.wireValue == value) return f;
    }
    return null;
  }

  bool get isEquation =>
      kind == AlgebraCheckKinds.solveOneStep ||
      kind == AlgebraCheckKinds.solveTwoStep;

  /// Parameter names this form's `check` must carry.
  List<String> get parameters => switch (this) {
        addConst || subConst || coefficient || divisor => ['a', 'b'],
        evalPlus ||
        evalMinus ||
        evalConstMinus ||
        evalBracket ||
        evalDivisorPlus =>
          ['a', 'b', 'at'],
        _ => ['a', 'b', 'c'],
      };

  /// Whether `a` is a coefficient or divisor (so it must be at least 2).
  bool get aIsMultiplier => switch (this) {
        addConst || subConst => false,
        boxPlus || boxMinus || boxFirstTimes => false,
        _ => true,
      };

  /// Whether the "constant first" layout applies (a `+` that commutes).
  bool get supportsConstantFirst =>
      this == addConst || this == coefficientPlus || this == divisorPlus;

  /// The exact answer: the solution, the value, or the missing number.
  /// Null when it is not a whole number (D-7) or the parameters are
  /// degenerate (no unique solution).
  int? answer(Map<String, int> p) {
    final a = p['a']!, b = p['b']!;
    if (a < 1 || (aIsMultiplier && a < 2)) return null;
    // Constants written with their sign in the form are at least 1.
    if ((parameters.contains('c') ||
            kind == AlgebraCheckKinds.evaluateLinear) &&
        b < 1) {
      return null;
    }
    final c = p['c'];
    final at = p['at'];
    final _Q r = switch (this) {
      addConst => _q(b) - _q(a),
      subConst => _q(b) + _q(a),
      coefficient => _q(b) / _q(a),
      divisor => _q(b) * _q(a),
      coefficientPlus => (_q(c!) - _q(b)) / _q(a),
      coefficientMinus => (_q(c!) + _q(b)) / _q(a),
      divisorPlus => (_q(c!) - _q(b)) * _q(a),
      divisorMinus => (_q(c!) + _q(b)) * _q(a),
      bracketPlus => _q(c!) / _q(a) - _q(b),
      bracketMinus => _q(c!) / _q(a) + _q(b),
      evalPlus => _q(a) * _q(at!) + _q(b),
      evalMinus => _q(a) * _q(at!) - _q(b),
      evalConstMinus => _q(b) - _q(a) * _q(at!),
      evalBracket => _q(a) * (_q(at!) + _q(b)),
      evalDivisorPlus => _q(at!) / _q(a) + _q(b),
      boxPlus => _q(b) + _q(c!) - _q(a),
      boxMinus => _q(a) - (_q(b) + _q(c!)),
      boxFirstTimes => _q(b) * _q(c!) - _q(a),
    };
    return r.whole;
  }

  /// Substitutes [x] into the equation: whether both sides are equal.
  /// Used to verify a solution independently of [answer].
  bool satisfiedBy(Map<String, int> p, int x) {
    if (!isEquation) {
      throw StateError('$wireValue is not an equation.');
    }
    final a = _q(p['a']!), b = _q(p['b']!), xs = _q(x);
    final (_Q lhs, _Q rhs) = switch (this) {
      addConst => (xs + a, b),
      subConst => (xs - a, b),
      coefficient => (a * xs, b),
      divisor => (xs / a, b),
      coefficientPlus => (a * xs + b, _q(p['c']!)),
      coefficientMinus => (a * xs - b, _q(p['c']!)),
      divisorPlus => (xs / a + b, _q(p['c']!)),
      divisorMinus => (xs / a - b, _q(p['c']!)),
      bracketPlus => (a * (xs + b), _q(p['c']!)),
      bracketMinus => (a * (xs - b), _q(p['c']!)),
      _ => throw StateError('unreachable'),
    };
    return lhs.n == rhs.n && lhs.d == rhs.d;
  }
}

/// Presentation-only layout of an equation item (E-4). Stored at item
/// level, outside `check`, so it never changes the exposure key: a
/// reordered equation is the same question.
class AlgebraLayout {
  const AlgebraLayout({this.sidesSwapped = false, this.constantFirst = false});

  final bool sidesSwapped;
  final bool constantFirst;

  static const keys = {'sidesSwapped', 'constantFirst'};

  static AlgebraLayout fromJson(Map<String, bool> json) => AlgebraLayout(
        sidesSwapped: json['sidesSwapped'] ?? false,
        constantFirst: json['constantFirst'] ?? false,
      );

  static const all = [
    AlgebraLayout(),
    AlgebraLayout(sidesSwapped: true),
    AlgebraLayout(constantFirst: true),
    AlgebraLayout(sidesSwapped: true, constantFirst: true),
  ];
}

String _num(int v) => v < 0 ? '$lessonMinusSign${-v}' : '$v';

/// The displayed text of an equation form (D-8 notation: U+2212 minus,
/// `×` never written as x, `÷` for division, coefficient next to the
/// letter). Throws on a layout the form does not support.
String algebraEquationText(
  AlgebraForm form,
  Map<String, int> p, {
  String variable = 'x',
  AlgebraLayout layout = const AlgebraLayout(),
}) {
  if (!form.isEquation) throw ArgumentError('${form.wireValue} is not solved.');
  if (layout.constantFirst && !form.supportsConstantFirst) {
    throw ArgumentError('${form.wireValue} has no constant-first layout.');
  }
  final v = variable;
  final a = p['a']!, b = p['b']!;
  final c = p['c'];
  final cf = layout.constantFirst;
  final (String lhs, String rhs) = switch (form) {
    AlgebraForm.addConst => (cf ? '$a + $v' : '$v + $a', _num(b)),
    AlgebraForm.subConst => ('$v − $a', _num(b)),
    AlgebraForm.coefficient => ('$a$v', _num(b)),
    AlgebraForm.divisor => ('$v ÷ $a', _num(b)),
    AlgebraForm.coefficientPlus => (cf ? '$b + $a$v' : '$a$v + $b', _num(c!)),
    AlgebraForm.coefficientMinus => ('$a$v − $b', _num(c!)),
    AlgebraForm.divisorPlus => (cf ? '$b + $v ÷ $a' : '$v ÷ $a + $b', _num(c!)),
    AlgebraForm.divisorMinus => ('$v ÷ $a − $b', _num(c!)),
    AlgebraForm.bracketPlus => ('$a($v + $b)', _num(c!)),
    AlgebraForm.bracketMinus => ('$a($v − $b)', _num(c!)),
    _ => throw StateError('unreachable'),
  };
  return layout.sidesSwapped ? '$rhs = $lhs' : '$lhs = $rhs';
}

/// The spoken form of [algebraEquationText] (D-8: "negative" for a value,
/// "minus" for subtraction, "times" for multiplication).
String algebraEquationSpoken(
  AlgebraForm form,
  Map<String, int> p, {
  String variable = 'x',
  AlgebraLayout layout = const AlgebraLayout(),
}) {
  final text = algebraEquationText(form, p, variable: variable, layout: layout);
  return text
      .replaceAllMapped(
          RegExp('$lessonMinusSign(\\d+)'), (m) => 'negative ${m[1]}')
      .replaceAll(' − ', ' minus ')
      .replaceAll(' + ', ' plus ')
      .replaceAll(' ÷ ', ' divided by ')
      .replaceAll(' = ', ' equals ')
      .replaceAllMapped(
          RegExp(r'(\d+)\('), (m) => '${m[1]} times, open bracket, ')
      .replaceAll(')', ', close bracket')
      .replaceAllMapped(
          RegExp('(\\d+)($variable)\\b'), (m) => '${m[1]} ${m[2]}');
}

/// Reads a displayed equation back to its canonical form and parameters,
/// whatever its layout or letter. Returns null for text that is not one
/// of the taught forms. Used to prove that display never changes identity.
({AlgebraForm form, Map<String, int> params, String variable})?
    parseAlgebraEquation(String text) {
  final t = text
      .replaceAll(lessonMinusSign, '-')
      .replaceAll(' ', '')
      .replaceAll('÷', '/');
  final sides = t.split('=');
  if (sides.length != 2) return null;
  final letter = RegExp('[a-z]');
  final String lhs, rhsText;
  if (letter.hasMatch(sides[0]) && !letter.hasMatch(sides[1])) {
    (lhs, rhsText) = (sides[0], sides[1]);
  } else if (letter.hasMatch(sides[1]) && !letter.hasMatch(sides[0])) {
    (lhs, rhsText) = (sides[1], sides[0]);
  } else {
    return null;
  }
  final rhs = int.tryParse(rhsText);
  if (rhs == null) return null;
  final patterns = <(AlgebraForm, RegExp, List<String>)>[
    (AlgebraForm.addConst, RegExp(r'^([a-z])\+(\d+)$'), ['v', 'a']),
    (AlgebraForm.addConst, RegExp(r'^(\d+)\+([a-z])$'), ['a', 'v']),
    (AlgebraForm.subConst, RegExp(r'^([a-z])-(\d+)$'), ['v', 'a']),
    (AlgebraForm.coefficient, RegExp(r'^(\d+)([a-z])$'), ['a', 'v']),
    (AlgebraForm.divisor, RegExp(r'^([a-z])/(\d+)$'), ['v', 'a']),
    (
      AlgebraForm.coefficientPlus,
      RegExp(r'^(\d+)([a-z])\+(\d+)$'),
      ['a', 'v', 'b']
    ),
    (
      AlgebraForm.coefficientPlus,
      RegExp(r'^(\d+)\+(\d+)([a-z])$'),
      ['b', 'a', 'v']
    ),
    (
      AlgebraForm.coefficientMinus,
      RegExp(r'^(\d+)([a-z])-(\d+)$'),
      ['a', 'v', 'b']
    ),
    (
      AlgebraForm.divisorPlus,
      RegExp(r'^([a-z])/(\d+)\+(\d+)$'),
      ['v', 'a', 'b']
    ),
    (
      AlgebraForm.divisorPlus,
      RegExp(r'^(\d+)\+([a-z])/(\d+)$'),
      ['b', 'v', 'a']
    ),
    (
      AlgebraForm.divisorMinus,
      RegExp(r'^([a-z])/(\d+)-(\d+)$'),
      ['v', 'a', 'b']
    ),
    (
      AlgebraForm.bracketPlus,
      RegExp(r'^(\d+)\(([a-z])\+(\d+)\)$'),
      ['a', 'v', 'b']
    ),
    (
      AlgebraForm.bracketMinus,
      RegExp(r'^(\d+)\(([a-z])-(\d+)\)$'),
      ['a', 'v', 'b']
    ),
  ];
  for (final (form, re, names) in patterns) {
    final m = re.firstMatch(lhs);
    if (m == null) continue;
    final params = <String, int>{};
    String? v;
    for (var i = 0; i < names.length; i++) {
      if (names[i] == 'v') {
        v = m[i + 1];
      } else {
        params[names[i]] = int.parse(m[i + 1]!);
      }
    }
    params[form.parameters.contains('c') ? 'c' : 'b'] = rhs;
    return (form: form, params: params, variable: v!);
  }
  return null;
}

/// A closed misconception label for Algebra distractors. Labels with a
/// [formula] are recomputed by tests from the item's parameters; the rest
/// (statement, change and step choices) are checked by their own rules in
/// the content sprint. No "answer ± 1" filler exists in this list.
enum AlgebraMisconception {
  equalsMeansAnswer('equals_means_answer'),
  runningTotal('running_total'),
  signError('sign_error'),
  sameOperationNotInverse('same_operation_not_inverse'),
  subtractedInsteadOfDivided('subtracted_instead_of_divided'),
  multipliedInsteadOfDivided('multiplied_instead_of_divided'),
  dividedInsteadOfMultiplied('divided_instead_of_multiplied'),
  addedInsteadOfMultiplied('added_instead_of_multiplied'),
  undidInWrongOrder('undid_in_wrong_order'),
  stoppedAfterOneStep('stopped_after_one_step'),
  wrongInverseForConstant('wrong_inverse_for_constant'),
  dividedOneTermOnly('divided_one_term_only'),
  substitutedAsDigits('substituted_as_digits'),
  negativeSubstitutionSign('negative_substitution_sign'),
  addedBeforeMultiplying('added_before_multiplying'),
  ignoredBracket('ignored_bracket'),
  // Choice-only labels (no numeric formula).
  evaluatedOneSideOnly('evaluated_one_side_only'),
  orderOfOperationsSlip('order_of_operations_slip'),
  changedOneSideOnly('changed_one_side_only'),
  differentChangesEachSide('different_changes_each_side'),
  multipliedByZero('multiplied_by_zero'),
  validStepChosen('valid_step_chosen');

  const AlgebraMisconception(this.wireValue);
  final String wireValue;

  static AlgebraMisconception? tryParse(String value) {
    for (final m in values) {
      if (m.wireValue == value) return m;
    }
    return null;
  }

  /// The wrong value this misconception produces for [form] and [p], or
  /// null when it does not apply or is not a whole number (then the label
  /// cannot be used on that item: pick other numbers, never filler).
  int? formula(AlgebraForm form, Map<String, int> p) {
    final a = p['a']!, b = p['b']!;
    final c = p['c'];
    final at = p['at'];
    int? div(int x, int y) => y != 0 && x % y == 0 ? x ~/ y : null;
    int? neg(int? v) => v == null || v == 0 ? null : -v;
    return switch ((this, form)) {
      (signError, _) => neg(form.answer(p)),
      (sameOperationNotInverse, AlgebraForm.addConst) => b + a,
      (sameOperationNotInverse, AlgebraForm.subConst) => b - a,
      (subtractedInsteadOfDivided, AlgebraForm.coefficient) => b - a,
      (multipliedInsteadOfDivided, AlgebraForm.coefficient) => a * b,
      (dividedInsteadOfMultiplied, AlgebraForm.divisor) => div(b, a),
      (addedInsteadOfMultiplied, AlgebraForm.divisor) => a + b,
      (undidInWrongOrder, AlgebraForm.coefficientPlus) =>
        div(c!, a) == null ? null : div(c, a)! - b,
      (undidInWrongOrder, AlgebraForm.coefficientMinus) =>
        div(c!, a) == null ? null : div(c, a)! + b,
      (undidInWrongOrder, AlgebraForm.divisorPlus) => c! * a - b,
      (undidInWrongOrder, AlgebraForm.divisorMinus) => c! * a + b,
      (stoppedAfterOneStep, AlgebraForm.coefficientPlus) => c! - b,
      (stoppedAfterOneStep, AlgebraForm.coefficientMinus) => c! + b,
      (stoppedAfterOneStep, AlgebraForm.divisorPlus) => c! - b,
      (stoppedAfterOneStep, AlgebraForm.divisorMinus) => c! + b,
      (stoppedAfterOneStep, AlgebraForm.bracketPlus) => div(c!, a),
      (stoppedAfterOneStep, AlgebraForm.bracketMinus) => div(c!, a),
      (wrongInverseForConstant, AlgebraForm.coefficientPlus) => div(c! + b, a),
      (wrongInverseForConstant, AlgebraForm.coefficientMinus) => div(c! - b, a),
      (dividedInsteadOfMultiplied, AlgebraForm.divisorPlus) => div(c! - b, a),
      (dividedInsteadOfMultiplied, AlgebraForm.divisorMinus) => div(c! + b, a),
      // a(x + b) = c read as ax + b = c. "Undo b first, then divide" gives
      // the same number, so the bracket uses this one label only.
      (dividedOneTermOnly, AlgebraForm.bracketPlus) => div(c! - b, a),
      (dividedOneTermOnly, AlgebraForm.bracketMinus) => div(c! + b, a),
      (substitutedAsDigits, AlgebraForm.evalPlus) =>
        at! >= 0 && at <= 9 ? a * 10 + at + b : null,
      (substitutedAsDigits, AlgebraForm.evalMinus) =>
        at! >= 0 && at <= 9 ? a * 10 + at - b : null,
      (negativeSubstitutionSign, _)
          when form.kind == AlgebraCheckKinds.evaluateLinear && at! < 0 =>
        form.answer({...p, 'at': -at}),
      (addedBeforeMultiplying, AlgebraForm.evalPlus) => a * (at! + b),
      (addedBeforeMultiplying, AlgebraForm.evalMinus) => a * (at! - b),
      (addedBeforeMultiplying, AlgebraForm.evalConstMinus) => (b - a) * at!,
      (ignoredBracket, AlgebraForm.evalBracket) => a * at! + b,
      (equalsMeansAnswer, AlgebraForm.boxPlus || AlgebraForm.boxMinus) =>
        b + c!,
      (equalsMeansAnswer, AlgebraForm.boxFirstTimes) => b * c!,
      (runningTotal, AlgebraForm.boxPlus) => a + b,
      (runningTotal, AlgebraForm.boxMinus) => a - b,
      _ => null,
    };
  }

  /// Whether this label has a numeric formula for any form.
  bool get isComputed => switch (this) {
        evaluatedOneSideOnly ||
        orderOfOperationsSlip ||
        changedOneSideOnly ||
        differentChangesEachSide ||
        multipliedByZero ||
        validStepChosen =>
          false,
        _ => true,
      };
}

/// Builds an algebra item's `check` map. `variable` is kept for marking
/// (`x = −5`) but is presentation-only: [lessonExposureKey] and
/// [lessonMathContentId] ignore it (E-4).
Map<String, dynamic> algebraCheck(
  AlgebraForm form,
  Map<String, int> params, {
  String? variable,
}) {
  final missing = form.parameters.where((k) => !params.containsKey(k));
  if (missing.isNotEmpty || params.length != form.parameters.length) {
    throw ArgumentError('${form.wireValue} needs exactly ${form.parameters}.');
  }
  if (variable != null && !algebraVariableLetters.contains(variable)) {
    throw ArgumentError('letter "$variable" is not allowed (D-19).');
  }
  return {
    'kind': form.kind,
    'form': form.wireValue,
    ...params,
    if (variable != null) 'variable': variable,
  };
}

/// Option-order salts for the Algebra pack (E-5): the first of
/// `lc32.algebra.option_order.v1.1`, `.2`, ... whose correct-answer
/// positions meet [algebraOptionOrderBalanced]. Chosen in the content
/// sprint, once items exist; the method is the existing seeded_shuffle_v1.
const algebraOptionOrderSaltPrefix = 'lc32.algebra.option_order.v1.';

/// One multiple-choice item, as the salt search sees it.
typedef AlgebraOrderItem = ({
  String id,
  String exposureKey,
  int optionCount,
  int correctIndex,
});

/// How often the correct option is shown at each position, per option
/// count, under [salt].
Map<int, List<int>> algebraCorrectPositionCounts(
    String salt, List<AlgebraOrderItem> items) {
  final counts = <int, List<int>>{};
  for (final i in items) {
    final order =
        lessonSeededOptionOrder(salt, i.id, i.exposureKey, i.optionCount);
    final shown = order.indexOf(i.correctIndex);
    (counts[i.optionCount] ??= List.filled(i.optionCount, 0))[shown]++;
  }
  return counts;
}

/// Balanced: for each option count, the most and least used correct
/// positions differ by at most [maxSpread].
bool algebraOptionOrderBalanced(Map<int, List<int>> counts,
        {int maxSpread = 2}) =>
    counts.values.every((c) =>
        c.reduce((x, y) => x > y ? x : y) - c.reduce((x, y) => x < y ? x : y) <=
        maxSpread);

/// The first balanced salt (deterministic), or null within [maxTries].
String? algebraFirstBalancedSalt(List<AlgebraOrderItem> items,
    {int maxSpread = 2, int maxTries = 10000}) {
  for (var n = 1; n <= maxTries; n++) {
    final salt = '$algebraOptionOrderSaltPrefix$n';
    if (algebraOptionOrderBalanced(algebraCorrectPositionCounts(salt, items),
        maxSpread: maxSpread)) {
      return salt;
    }
  }
  return null;
}

/// Closed reasoning-step vocabulary for Algebra items (contract 3.4, plus
/// `find_missing_value` for the relational missing number). Difficulty is
/// derived from the step count by `reasoning_step_count_v1`, as in Ratio.
const algebraReasoningSteps = {
  'evaluate_side',
  'compare_sides',
  'find_missing_value',
  'apply_same_change',
  'identify_last_operation',
  'apply_inverse_both_sides',
  'undo_second_operation',
  'substitute_value',
  'apply_order_of_operations',
  'check_solution',
  'locate_invalid_step',
};

/// The registry asset (PROVISIONAL — EDUCATOR REVIEW REQUIRED).
const algebraStructureRegistryAsset =
    'assets/lessons/ks3_algebra_structures.json';
