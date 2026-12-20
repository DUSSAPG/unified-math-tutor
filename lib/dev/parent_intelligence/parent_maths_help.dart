import '../../models/exact_fraction.dart';
import '../../models/lesson/algebra_assessment_contract.dart';
import '../../models/lesson/lesson_assessment.dart' show simplestRatio;

/// MI-PARENT-07: readable curriculum-stage label for parent-facing text.
/// Unknown identifiers are shown unchanged rather than guessed.
String parentStageLabel(String stage) => switch (stage) {
      'KS1' => 'Key Stage 1 (KS1)',
      'KS2' => 'Key Stage 2 (KS2)',
      'KS3' => 'Key Stage 3 (KS3)',
      'KS4' => 'Key Stage 4 (KS4)',
      'KS5' => 'Key Stage 5 (KS5)',
      _ => stage,
    };

/// A bounded authoring contract, not a question generator or approval ledger.
class ParentMathsHelp {
  ParentMathsHelp._(this._json, this.example);
  static const schema = 'mi-parent-help/v1';
  static const proposedStages = {
    'fractions': 'KS2',
    'percentages': 'KS2',
    'ratio_proportion': 'KS3',
    'algebra': 'KS3',
    // MI-PARENT-08 (ED-07-3): the rectangle area/perimeter refresher matches
    // Year 4-6 Measurement statements, so its proposed audience is KS2. It
    // is browse-only: see parent_guide_mapping.dart.
    'geometry_measures': 'KS2',
  };
  final Map<String, Object?> _json;
  final ParentHelpExample example;
  String get id => _json['id'] as String;
  String get topicId => _json['topicId'] as String;
  String get stageId => _json['stageId'] as String;
  String get title => _json['title'] as String;
  String get explanation => _json['explanation'] as String;
  String get refresher => _json['refresher'] as String;
  bool get requiresMathematicalReview =>
      example.kind == 'rectangle_measurement';
  List<String> get howToExplain =>
      List<String>.from(_json['howToExplain'] as List);
  List<String> get coaching => List<String>.from(_json['coaching'] as List);
  List<String> get misconceptions =>
      List<String>.from(_json['misconceptions'] as List);
  List<String> get prerequisites =>
      List<String>.from(_json['prerequisites'] as List);
  Map<String, Object?> get activity =>
      Map<String, Object?>.from(_json['homeActivity'] as Map);
  Map<String, Object?> toJson() => {
        ..._json,
        'example': example.toJson(),
      };

  factory ParentMathsHelp.fromJson(Map<String, Object?> json) {
    _keys(json, {
      'schemaVersion',
      'id',
      'topicId',
      'stageId',
      'title',
      'explanation',
      'howToExplain',
      'coaching',
      'misconceptions',
      'homeActivity',
      'refresher',
      'prerequisites',
      'provenance',
      'verification',
      'educatorReview',
      'stageReview',
      'distribution',
      'objectiveIds',
      'example'
    });
    if (json['schemaVersion'] != schema ||
        json['distribution'] != 'development_only' ||
        json['educatorReview'] != 'pending' ||
        json['stageReview'] != 'pending') {
      throw const FormatException(
          'Unsupported schema, distribution or review state');
    }
    final topic = json['topicId'];
    if (proposedStages[topic] != json['stageId'] ||
        !proposedStages.containsKey(topic)) {
      throw const FormatException('Unsupported proposed topic/stage');
    }
    if (json['id'] != 'MI.PARENT05.${(topic as String).toUpperCase()}.V1') {
      throw const FormatException('Unstable content identity');
    }
    for (final field in ['title', 'explanation', 'refresher']) {
      _text(json[field]);
    }
    for (final field in [
      'howToExplain',
      'coaching',
      'misconceptions',
      'prerequisites'
    ]) {
      _strings(
          json[field],
          field == 'coaching'
              ? 3
              : field == 'misconceptions'
                  ? 2
                  : 1);
    }
    if (json['objectiveIds'] is! List ||
        (json['objectiveIds'] as List).isNotEmpty) {
      throw const FormatException('No approved objective bindings in v1');
    }
    final provenance = _map(json['provenance']);
    _keys(provenance, {'origin', 'reference', 'privateBookTextIncluded'});
    if (provenance['origin'] != 'original_authored' ||
        provenance['reference'] != 'MI-PARENT-05' ||
        provenance['privateBookTextIncluded'] != false) {
      throw const FormatException('Unsupported provenance');
    }
    final home = _map(json['homeActivity']);
    _keys(home, {'materials', 'steps', 'prompt', 'boundary'});
    _strings(home['materials'], 1);
    _strings(home['steps'], 2);
    _text(home['prompt']);
    _text(home['boundary']);
    final example = ParentHelpExample.fromJson(_map(json['example']));
    if (example.topicId != topic) {
      throw const FormatException('Mismatched mathematical family');
    }
    final verification = _map(json['verification']);
    _keys(verification, {'status', 'method', 'scope'});
    if (verification['status'] !=
            (example.kind == 'rectangle_measurement'
                ? 'independent_arithmetic_only_review_pending'
                : 'exact_checks_passed') ||
        verification['method'] != example.method ||
        verification['scope'] != 'worked_example_only') {
      throw const FormatException('Unsupported verification claim');
    }
    // Deep immutable containers prevent mutation after validation or via toJson.
    return ParentMathsHelp._(_freezeMap(json), example);
  }
}

class ParentHelpExample {
  ParentHelpExample._(this.kind, this.values, this.claims, this.problem,
      this.steps, this.answer, this.method, this.topicId);
  final String kind, problem, answer, method, topicId;
  final Map<String, int> values, claims;
  final List<String> steps;
  Map<String, Object?> toJson() =>
      {'kind': kind, 'values': values, 'claims': claims};
  factory ParentHelpExample.fromJson(Map<String, Object?> json) {
    _keys(json, {'kind', 'values', 'claims'});
    final kind = json['kind'];
    final values = _ints(json['values']);
    final claims = _ints(json['claims']);
    int v(String key) =>
        values[key] ?? (throw const FormatException('Missing parameter'));
    int c(String key) =>
        claims[key] ?? (throw const FormatException('Missing claim'));
    late String problem, answer, method, topic;
    late List<String> steps;
    switch (kind) {
      case 'fraction_of_quantity':
        _keys(values, {'numerator', 'denominator', 'whole'});
        _keys(claims, {'group', 'answer'});
        final n = v('numerator'),
            d = v('denominator'),
            w = v('whole'),
            g = c('group'),
            a = c('answer');
        if (w % d != 0 ||
            w ~/ d != g ||
            g * n != a ||
            ExactFraction(a, w) != ExactFraction(n, d)) {
          throw const FormatException('Fraction claims failed');
        }
        problem = 'Find $n/$d of $w counters.';
        steps = [
          'The denominator $d tells us to make $d equal groups: $w ÷ $d = $g in each group.',
          'The numerator $n tells us to take $n groups: $n × $g = $a counters.',
          'Check the part against the whole: $a/$w = $n/$d.'
        ];
        answer = '$a counters';
        method = 'existing_exact_fraction_and_equal_group_check';
        topic = 'fractions';
      case 'percentage_of_quantity':
        _keys(values, {'percent', 'whole'});
        _keys(claims, {'answer'});
        final p = v('percent'), w = v('whole'), a = c('answer');
        final fraction = ExactFraction(p, 100);
        if (p > 100 ||
            w * p != 100 * a ||
            ExactFraction(a, w) != fraction ||
            w % fraction.denominator != 0) {
          throw const FormatException('Percentage claims failed');
        }
        final group = w ~/ fraction.denominator;
        problem = 'Find $p% of $w counters.';
        steps = [
          'Percent means out of 100: $p% = $p/100 = $fraction.',
          'Split the whole into ${fraction.denominator} equal groups: $w ÷ ${fraction.denominator} = $group.',
          'Take ${fraction.numerator} ${fraction.numerator == 1 ? 'group' : 'groups'}: ${fraction.numerator} × $group = $a. Check: $a × 100 = $w × $p.'
        ];
        answer = '$a counters';
        method = 'existing_exact_fraction_and_cross_product';
        topic = 'percentages';
      case 'ratio_share':
        _keys(values, {'first', 'second', 'total'});
        _keys(claims, {'unit', 'firstShare', 'secondShare'});
        final a = v('first'),
            b = v('second'),
            total = v('total'),
            unit = c('unit'),
            x = c('firstShare'),
            y = c('secondShare');
        final ratio = simplestRatio([x, y]);
        final source = simplestRatio([a, b]);
        if (total % (a + b) != 0 ||
            unit * (a + b) != total ||
            x != a * unit ||
            y != b * unit ||
            ratio[0] != source[0] ||
            ratio[1] != source[1] ||
            x + y != total) {
          throw const FormatException('Ratio claims failed');
        }
        problem = 'Share $total counters in the ratio $a:$b.';
        steps = [
          'The ratio describes two parts: $a + $b = ${a + b} equal units altogether.',
          'One unit is $total ÷ ${a + b} = $unit counters.',
          'The first share is $a × $unit = $x; the second is $b × $unit = $y.',
          'Check both conditions: $x + $y = $total and $x:$y simplifies to ${source.join(':')}.'
        ];
        answer = '$x counters and $y counters';
        method = 'existing_simplest_ratio_and_total_check';
        topic = 'ratio_proportion';
      case 'linear_equation':
        _keys(values, {'a', 'b', 'c'});
        _keys(claims, {'remaining', 'answer'});
        final a = v('a'),
            b = v('b'),
            rhs = v('c'),
            remaining = c('remaining'),
            x = c('answer');
        if (rhs - b != remaining ||
            remaining != a * x ||
            AlgebraForm.coefficientPlus.answer(values) != x ||
            !AlgebraForm.coefficientPlus.satisfiedBy(values, x)) {
          throw const FormatException('Algebra claims failed');
        }
        problem = 'Solve ${a}x + $b = $rhs.';
        steps = [
          'The equals sign means both sides have the same value. Subtract $b from both sides: ${a}x = $rhs − $b = $remaining.',
          'Divide both sides by $a: x = $remaining ÷ $a = $x.',
          'Substitute to check: $a × $x + $b = ${a * x} + $b = $rhs.'
        ];
        answer = 'x = $x';
        method = 'existing_algebra_form_and_independent_substitution';
        topic = 'algebra';
      case 'rectangle_measurement':
        _keys(values, {'length', 'width'});
        _keys(claims, {'area', 'perimeter'});
        final l = v('length'),
            w = v('width'),
            area = c('area'),
            perimeter = c('perimeter');
        var cells = 0;
        for (var row = 0; row < w; row++) {
          for (var col = 0; col < l; col++) {
            cells++;
          }
        }
        final boundary = [l, w, l, w].fold<int>(0, (a, b) => a + b);
        if (cells != area ||
            l * w != area ||
            boundary != perimeter ||
            2 * (l + w) != perimeter) {
          throw const FormatException('Geometry checks failed');
        }
        problem =
            'A rectangle is $l cm long and $w cm wide. Find its area and perimeter.';
        steps = [
          'Area counts 1 cm by 1 cm squares inside: $w rows of $l squares give $l × $w = $area cm².',
          'Perimeter is the length around the edge: $l + $w + $l + $w = $perimeter cm.',
          'Check independently by counting $cells unit squares and adding all four side lengths. Square centimetres measure area; centimetres measure length.'
        ];
        answer = 'Area $area cm²; perimeter $perimeter cm';
        method = 'independent_unit_grid_and_boundary_enumeration';
        topic = 'geometry_measures';
      default:
        throw const FormatException('Unsupported mathematical family');
    }
    return ParentHelpExample._(
        kind as String,
        Map.unmodifiable(values),
        Map.unmodifiable(claims),
        problem,
        List.unmodifiable(steps),
        answer,
        method,
        topic);
  }
}

Map<String, Object?> _map(Object? raw) {
  if (raw is! Map<String, Object?>) {
    throw const FormatException('Expected object');
  }
  return raw;
}

Map<String, int> _ints(Object? raw) {
  final map = _map(raw);
  final result = <String, int>{};
  for (final entry in map.entries) {
    final v = entry.value;
    if (v is! int || v < 1 || v > 1000) {
      throw const FormatException('Positive bounded integer required');
    }
    result[entry.key] = v;
  }
  return result;
}

void _keys(Map<String, Object?> map, Set<String> keys) {
  if (map.length != keys.length || !map.keys.every(keys.contains)) {
    throw const FormatException('Missing or unsupported fields');
  }
}

void _text(Object? value) {
  if (value is! String || value.trim().isEmpty || value.length > 4000) {
    throw const FormatException('Nonempty bounded text required');
  }
}

void _strings(Object? value, int minimum) {
  if (value is! List || value.length < minimum || value.length > 20) {
    throw const FormatException('Invalid text collection');
  }
  for (final entry in value) {
    _text(entry);
  }
  if (value.toSet().length != value.length) {
    throw const FormatException('Repeated text entry');
  }
}

Object? _freeze(Object? value) => value is Map<String, Object?>
    ? _freezeMap(value)
    : value is List
        ? List<Object?>.unmodifiable(value.map(_freeze))
        : value;
Map<String, Object?> _freezeMap(Map<String, Object?> value) =>
    Map.unmodifiable(value.map((k, v) => MapEntry(k, _freeze(v))));
