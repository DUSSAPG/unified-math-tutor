import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';
import 'package:unified_math_tutor/models/lesson/reasoning_structure.dart';

import 'support/lesson_fixture.dart' show bindRatioRegistry;

/// LC-2: the original KS3 ratio assessment pack. Every answer and every
/// distractor is recomputed here from the item's check data, independently
/// of the generator that wrote the pack, and every arithmetic statement in
/// every explanation is re-evaluated. Pure file reads; no widget tree.
const _lessonId = 'lc1_ks3_ratio_foundations';
const _packId = 'lc2_ks3_ratio_assessment';
const _objectives = [
  'ks3_ratio.notation',
  'ks3_ratio.simplify',
  'ks3_ratio.equivalent',
  'ks3_ratio.share',
];

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
Map<String, dynamic> _copy(Map<String, dynamic> m) =>
    jsonDecode(jsonEncode(m)) as Map<String, dynamic>;

String _r(List<int> p) => '${p[0]}:${p[1]}';
List<int> _ints(dynamic l) => (l as List).cast<int>();
List<int> _parse(String ratio) =>
    ratio.split(':').map(int.parse).toList(growable: false);
bool _equiv(List<int> a, List<int> b) => a[0] * b[1] == a[1] * b[0];
bool _simplest(List<int> p) => greatestCommonDivisor(p[0], p[1]) == 1;

/// The correct answer, recomputed from the check data.
String _expected(Map<String, dynamic> c) {
  switch (c['kind']) {
    case 'ratio_from_counts':
      final a = c['first'] as int, b = c['second'] as int;
      return c['whole'] == true ? _r([a, a + b]) : _r([a, b]);
    case 'part_part_to_fraction':
      final r = _ints(c['ratio']), p = c['part'] as int;
      return '${r[p]}/${r[0] + r[1]}';
    case 'part_part_to_part_whole':
      final r = _ints(c['ratio']), p = c['part'] as int;
      return _r([r[p], r[0] + r[1]]);
    case 'part_whole_to_part_part':
      final pw = _ints(c['partWhole']);
      return _r([pw[0], pw[1] - pw[0]]);
    case 'simplify':
      return _r(simplestRatio(_ints(c['ratio'])));
    case 'simplify_units':
      return _r(simplestRatio(_unitsConverted(c)));
    case 'missing_value':
      return '${_missing(c)}';
    case 'share_part_part':
      final r = _ints(c['ratio']), total = c['total'] as int;
      final sum = r[0] + r[1];
      expect(total % sum, 0, reason: 'a whole-number share');
      return '${total ~/ sum * r[c['ask'] as int]}';
    case 'share_from_one_share':
      final r = _ints(c['ratio']), k = c['knownIndex'] as int;
      final v = c['knownValue'] as int;
      expect(v % r[k], 0);
      return '${v ~/ r[k] * (r[0] + r[1])}';
    case 'share_from_difference':
      final r = _ints(c['ratio']), d = c['difference'] as int;
      final gap = (r[1] - r[0]).abs();
      expect(gap, isNot(0), reason: 'no division by zero');
      expect(d % gap, 0);
      return '${d ~/ gap * (r[0] + r[1])}';
    case 'share_part_whole':
      final pw = _ints(c['partWhole']), total = c['total'] as int;
      expect(total % pw[1], 0);
      return '${total ~/ pw[1] * pw[0]}';
  }
  // equivalent_choice and identify_simplest are checked by property.
  return '';
}

List<int> _unitsConverted(Map<String, dynamic> c) {
  final qs = (c['quantities'] as List).cast<Map<String, dynamic>>();
  final to = c['toUnit'] as String, factor = c['factor'] as int;
  expect(qs.where((q) => q['unit'] == to), hasLength(1),
      reason: 'exactly one quantity is already in the target unit');
  return [
    for (final q in qs) (q['value'] as int) * (q['unit'] == to ? 1 : factor),
  ];
}

int _missing(Map<String, dynamic> c) {
  final r = _ints(c['ratio']), k = c['knownIndex'] as int;
  final v = c['knownValue'] as int, o = 1 - k;
  expect(v * r[o] % r[k], 0, reason: 'a whole-number missing value');
  switch (c['method']) {
    case 'scale_up':
      expect(v % r[k], 0);
      expect(v, greaterThan(r[k]));
    case 'scale_down':
      expect(r[k] % v, 0);
      expect(v, lessThan(r[k]));
    case 'simplify_then_scale':
      expect(v % r[k], isNot(0), reason: 'no whole-number scale factor');
      expect(v % simplestRatio(r)[k], 0);
    default:
      fail('unknown method ${c['method']}');
  }
  return v * r[o] ~/ r[k];
}

/// What each named misconception produces, recomputed from the check data.
/// Returns null when the value is checked by property instead.
String? _distractor(Map<String, dynamic> c, String misconception,
    Map<String, dynamic> p, String answer) {
  final kind = c['kind'] as String;
  List<int> ratio() => _ints(c['ratio']);
  switch (misconception) {
    case 'reversed_order':
      if (kind == 'equivalent_choice') return _r(ratio().reversed.toList());
      final a = _parse(answer);
      return _r([a[1], a[0]]);
    case 'part_whole_instead_of_part_part':
      final a = c['first'] as int, b = c['second'] as int;
      return _r([a, a + b]);
    // LC-2R.D C-7: one label per error. "The other part compared with the
    // whole" is the same mistake whether the whole came from counts or from
    // a given ratio; asking for part:part makes it a different mistake.
    case 'other_part_to_whole_for_part_part':
      if (kind == 'part_whole_to_part_part') {
        final pw = _ints(c['partWhole']);
        return _r([pw[1] - pw[0], pw[1]]);
      }
      expect(c['whole'], isFalse, reason: 'only for a part:part question');
      final a = c['first'] as int, b = c['second'] as int;
      return _r([b, a + b]);
    case 'other_part_to_whole':
      if (kind == 'part_part_to_part_whole') {
        final r = ratio(), k = c['part'] as int;
        return _r([r[1 - k], r[0] + r[1]]);
      }
      expect(c['whole'], isTrue, reason: 'only for a part:whole question');
      final a = c['first'] as int, b = c['second'] as int;
      return _r([b, a + b]);
    case 'part_part_instead_of_part_whole':
      expect(c['whole'], isTrue, reason: 'only for a part:whole question');
      return _r([c['first'] as int, c['second'] as int]);
    case 'part_whole_kept_for_part_part':
      return _r(_ints(c['partWhole']));
    case 'multiplied_one_part_only':
      final r = ratio(), f = p['factor'] as int;
      expect(f, greaterThan(1));
      return _r([r[0] * f, r[1]]);
    case 'divided_one_part_only':
      final r = ratio(), d = p['divisor'] as int;
      expect(r[0] % d, 0);
      return _r([r[0] ~/ d, r[1]]);
    case 'shared_equally':
      final total = c['total'] as int;
      expect(total % 2, 0);
      return '${total ~/ 2}';
    case 'known_share_used_as_one_part':
      final r = ratio();
      return '${(c['knownValue'] as int) * (r[0] + r[1])}';
    // C-7: named for the asked part, so the label is right whichever part
    // is asked (the old "ratio read as fraction" name was wrong whenever
    // the second part was asked).
    case 'part_over_other_part':
      final r = ratio(), k = c['part'] as int;
      return '${r[k]}/${r[1 - k]}';
    case 'other_part_fraction':
      final r = ratio(), k = c['part'] as int;
      return '${r[1 - k]}/${r[0] + r[1]}';
    case 'other_part_over_part':
      final r = ratio(), k = c['part'] as int;
      return '${r[1 - k]}/${r[k]}';
    case 'part_part_kept_for_part_whole':
      return _r(ratio());
    case 'common_factor_not_highest':
      final f = p['factor'] as int;
      final r = kind == 'simplify_units' ? _unitsConverted(c) : ratio();
      expect(r[0] % f == 0 && r[1] % f == 0, isTrue);
      expect(f, lessThan(greatestCommonDivisor(r[0], r[1])),
          reason: 'a common factor, but not the highest');
      return _r([r[0] ~/ f, r[1] ~/ f]);
    case 'no_unit_conversion':
      final qs = (c['quantities'] as List).cast<Map<String, dynamic>>();
      return _r(simplestRatio([for (final q in qs) q['value'] as int]));
    case 'missed_common_factor':
      // Checked by property: params.factor is the highest common factor
      // the learner missed (see "wrong options are genuinely wrong").
      expect(kind, 'identify_simplest');
      return null;
    case 'added_same_number':
      final a = p['add'] as int;
      if (kind == 'missing_value') {
        final r = ratio(), k = c['knownIndex'] as int;
        expect(a, (c['knownValue'] as int) - r[k]);
        return '${r[1 - k] + a}';
      }
      return _r([for (final x in ratio()) x + a]);
    case 'subtracted_same_number':
      if (kind == 'equivalent_choice') {
        final s = p['subtract'] as int;
        return _r([for (final x in ratio()) x - s]);
      }
      final s = p['subtract'] as int, r = ratio(), k = c['knownIndex'] as int;
      expect(s, r[k] - (c['knownValue'] as int));
      return '${r[1 - k] - s}';
    case 'multiplied_instead_of_divided':
      final r = ratio(), k = c['knownIndex'] as int;
      return '${r[1 - k] * (r[k] ~/ (c['knownValue'] as int))}';
    case 'other_part_unchanged':
      return '${ratio()[1 - (c['knownIndex'] as int)]}';
    case 'swapped_ratio_parts':
      final r = ratio(), k = c['knownIndex'] as int;
      return '${(c['knownValue'] as int) * r[k] ~/ r[1 - k]}';
    case 'multiplied_by_known_value':
      final r = ratio(), k = c['knownIndex'] as int;
      return '${r[1 - k] * (c['knownValue'] as int)}';
    // C-7: asked for one part's share, found the other part's share. In a
    // part:whole ratio the other part is the rest of the whole.
    case 'answered_other_part':
      if (kind == 'share_part_whole') {
        final pw = _ints(c['partWhole']), total = c['total'] as int;
        return '${total - total ~/ pw[1] * pw[0]}';
      }
      expect(kind, 'share_part_part');
      final r = ratio(), total = c['total'] as int, a = c['ask'] as int;
      return '${total ~/ (r[0] + r[1]) * r[1 - a]}';
    // C-7: asked for the total, stopped at the share that was not given.
    case 'stopped_at_other_share':
      expect(kind, 'share_from_one_share');
      final r = ratio(), k = c['knownIndex'] as int;
      return '${(c['knownValue'] as int) ~/ r[k] * r[1 - k]}';
    case 'stopped_at_one_part':
      if (kind == 'share_part_whole') {
        return '${(c['total'] as int) ~/ _ints(c['partWhole'])[1]}';
      }
      if (kind == 'share_from_one_share') {
        return '${(c['knownValue'] as int) ~/ ratio()[c['knownIndex'] as int]}';
      }
      final r = ratio();
      return '${(c['total'] as int) ~/ (r[0] + r[1])}';
    case 'used_other_part_as_whole':
      final r = ratio(), total = c['total'] as int, a = c['ask'] as int;
      return '${total ~/ r[1 - a] * r[a]}';
    case 'difference_used_as_one_part':
      final r = ratio();
      return '${(c['difference'] as int) * (r[0] + r[1])}';
    case 'stopped_at_larger_share':
    case 'stopped_at_smaller_share':
      final r = ratio(), d = c['difference'] as int;
      final one = d ~/ (r[1] - r[0]).abs();
      final big = misconception == 'stopped_at_larger_share';
      final part =
          big ? (r[0] > r[1] ? r[0] : r[1]) : (r[0] < r[1] ? r[0] : r[1]);
      return '${part * one}';
    case 'divided_by_part':
      final pw = _ints(c['partWhole']), total = c['total'] as int;
      expect(total % pw[0], 0);
      return '${total ~/ pw[0]}';
  }
  fail('unrecognised misconception "$misconception" ($kind)');
}

int? _eval(int a, String op, int b) => switch (op) {
      '+' => a + b,
      '−' || '-' => a - b,
      '×' => a * b,
      '÷' => b == 0 || a % b != 0 ? null : a ~/ b,
      _ => null,
    };

void main() {
  late Lesson lesson;
  late LessonAssessmentPack pack;
  late Map<String, dynamic> structure;
  late Map<String, dynamic> text;
  late ReasoningStructureRegistry registry;

  setUpAll(() {
    lesson = Lesson.bind(_json('assets/lessons/$_lessonId.json'),
        _json('assets/lessons/$_lessonId.en-GB.json'));
    structure = _json('assets/lessons/$_packId.json');
    text = _json('assets/lessons/$_packId.en-GB.json');
    registry = bindRatioRegistry(lesson);
    pack =
        LessonAssessmentPack.bind(structure, text, lesson, registry: registry);
  });

  group('identity, distribution and provenance', () {
    test('62 items with unique, stable ids under the pack namespace', () {
      // LC-2: 24 items (_01 to _06). LC-2R.B: 38 more (_07 onwards).
      expect(pack.packId, _packId);
      expect(pack.items, hasLength(62));
      final ids = pack.items.map((i) => i.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
      final pattern = RegExp(
          r'^lc2_ks3_ratio_assessment\.(notation|simplify|equivalent|share)_(0[1-9]|1[0-6])$');
      for (final i in pack.items) {
        expect(pattern.hasMatch(i.id), isTrue, reason: i.id);
        expect(i.objectiveId, 'ks3_ratio.${i.id.split('.')[1].split('_')[0]}',
            reason: 'the id names its objective');
      }
    });

    test('items per objective, with both response formats', () {
      // objective: (items, typed). LC-2 had 6 per objective, 3 typed.
      const counts = {
        'ks3_ratio.notation': (16, 6),
        'ks3_ratio.simplify': (14, 6),
        'ks3_ratio.equivalent': (16, 7),
        'ks3_ratio.share': (16, 8),
      };
      for (final o in _objectives) {
        final mine = pack.items.where((i) => i.objectiveId == o).toList();
        expect(mine, hasLength(counts[o]!.$1), reason: o);
        expect(mine.where((i) => i.format.isConstructedResponse),
            hasLength(counts[o]!.$2),
            reason: o);
      }
      expect(lesson.objectives.map((o) => o.id), _objectives);
    });

    test('versions, pending review and original provenance on every item', () {
      // LC-2R.A: pack 2 (metadata only). LC-2R.B: pack 3 (new items and the
      // five corrected LC-2 items at item version 2). LC-2R.C: pack 4
      // (notation_14 wording, C-1; option display order, C-2). LC-2R.D:
      // pack 5 (misconception labels, C-7; three wording revisions, C-11).
      const revised = {
        'notation_03': 'LC-2R.B R-7',
        'notation_06': 'LC-2R.B R-7',
        'simplify_03': 'LC-2R.B R-7',
        'equivalent_04': 'LC-2R.B R-1',
        'share_02': 'LC-2R.B R-2',
        'notation_14': 'LC-2R.C C-1',
        'simplify_05': 'LC-2R.D C-11',
        'simplify_10': 'LC-2R.D C-11',
        'share_11': 'LC-2R.D C-11',
      };
      expect(pack.contentVersion, 5);
      expect(pack.reviewStatus, LessonReviewStatus.pendingEducationalReview);
      expect(pack.provenance.authorship, 'original');
      expect(pack.provenance.sources, isEmpty);
      expect(pack.provenance.note, contains('No book'));
      expect(pack.provenance.note, contains('LC-2R.B'));
      final raw = {
        for (final i in (structure['items'] as List).cast<Map>()) i['id']: i,
      };
      for (final i in pack.items) {
        final short = i.id.split('.').last;
        final number = int.parse(short.split('_').last);
        final prov = raw[i.id]!['provenance'] as Map;
        expect(i.reviewStatus, LessonReviewStatus.pendingEducationalReview,
            reason: 'never declared reviewed: ${i.id}');
        expect(i.provenance.authorship, 'original', reason: i.id);
        expect(i.provenance.sources, isEmpty, reason: i.id);
        expect(i.isActive, isTrue, reason: i.id);
        if (revised.containsKey(short)) {
          expect(i.contentVersion, 2, reason: i.id);
          expect(prov['revision'], startsWith(revised[short]!), reason: i.id);
        } else {
          expect(i.contentVersion, 1, reason: i.id);
          expect(prov['revision'], isNull, reason: i.id);
        }
        if (number >= 7) {
          expect(prov['sprint'], 'LC-2R.B', reason: i.id);
        }
      }
    });

    test('every item names the misconceptions it can reveal', () {
      final known = <String>{};
      for (final i in pack.items) {
        known.addAll(i.options.map((o) => o.misconception).whereType<String>());
      }
      // Typed items cannot carry option labels, so the structure lists the
      // misconceptions each one is designed to expose (review metadata).
      known.add('added_parts_for_part_whole');
      for (final raw in (structure['items'] as List).cast<Map>()) {
        final targets = (raw['targetMisconceptions'] as List?)?.cast<String>();
        if (raw['format'] == 'mcq') {
          expect(targets, isNull, reason: '${raw['id']} uses option labels');
        } else {
          expect(targets, isNotEmpty, reason: '${raw['id']}');
          expect(known.containsAll(targets!), isTrue,
              reason: '${raw['id']}: $targets');
        }
      }
    });

    test('no bank question is reused or referenced by the pack', () {
      final bankRefs = {for (final q in lesson.practice!.items) q.contentRef};
      final bankSources = {
        for (final q in lesson.practice!.items) q.sourceQuestionId,
      };
      final raw = jsonEncode(structure) + jsonEncode(text);
      for (final ref in [...bankRefs, ...bankSources]) {
        expect(raw.contains(ref), isFalse, reason: ref);
      }
      for (final s in pack.sessions.expand((s) => s)) {
        expect(bankRefs.contains(s), isFalse);
      }
    });

    test('every objective has a label and an evidence scope', () {
      for (final o in _objectives) {
        expect(pack.objectiveLabels[o], isNotEmpty);
        expect(pack.objectiveEvidenceScopes[o], isNotEmpty);
      }
      // Policy 3: Ratio Foundations and the bank never count (LC-2R.A).
      expect(pack.objectiveEvidenceScopes['ks3_ratio.equivalent'],
          contains('Ratio Foundations activity does not count here yet'));
      expect(pack.objectiveEvidenceScopes['ks3_ratio.share'],
          contains('practice only'));
    });
  });

  group('difficulty and reasoning', () {
    const vocabulary = {
      'identify_quantities',
      'order_parts',
      'interpret_part_part',
      'interpret_part_whole',
      'add_parts',
      'form_fraction',
      'find_whole',
      'find_other_part',
      'find_hcf',
      'divide_both',
      'convert_units',
      'check_common_factors',
      'compare_options',
      'find_scale_factor',
      'check_both_parts',
      'identify_known_part',
      'multiply_part',
      'divide_part',
      'find_one_part',
      'multiply_total',
      'find_part_difference',
    };

    test('difficulty follows the reasoning step count rule', () {
      expect(LessonAssessmentItem.difficultyFor(1), 1);
      expect(LessonAssessmentItem.difficultyFor(2), 1);
      expect(LessonAssessmentItem.difficultyFor(3), 2);
      expect(LessonAssessmentItem.difficultyFor(4), 3);
      expect(LessonAssessmentItem.difficultyFor(6), 3);
      for (final i in pack.items) {
        expect(i.difficulty,
            LessonAssessmentItem.difficultyFor(i.reasoning.length),
            reason: i.id);
        expect(vocabulary.containsAll(i.reasoning), isTrue,
            reason: '${i.id}: ${i.reasoning}');
        expect(i.reasoning.toSet(), hasLength(i.reasoning.length),
            reason: 'no padded steps: ${i.id}');
      }
      expect(
          structure['difficultyRule'], startsWith('reasoning_step_count_v1'));
    });

    test('every objective has more than one difficulty and structure', () {
      for (final o in _objectives) {
        final mine = pack.items.where((i) => i.objectiveId == o);
        expect(mine.map((i) => i.difficulty).toSet().length,
            greaterThanOrEqualTo(2),
            reason: o);
        expect(mine.map((i) => i.evidenceGroup).toSet().length,
            greaterThanOrEqualTo(4),
            reason: o);
        expect(mine.map((i) => i.check['kind']).toSet().length,
            greaterThanOrEqualTo(2),
            reason: o);
      }
    });

    test('evidence groups are namespaced by objective', () {
      for (final i in pack.items) {
        expect(i.evidenceGroup.split('.').first, i.objectiveId.split('.')[1],
            reason: i.id);
      }
    });
  });

  group('mathematical verification', () {
    test('every answer equals the value recomputed from its check data', () {
      for (final i in pack.items) {
        final want = _expected(i.check);
        final kind = i.check['kind'];
        final String got = switch (i.format) {
          LessonAnswerFormat.multipleChoice => i.options[i.correctIndex!].value,
          LessonAnswerFormat.integer => '${i.integerAnswer}',
          LessonAnswerFormat.signedInteger => '${i.integerAnswer}',
          LessonAnswerFormat.ratio => _r(i.ratioAnswer!),
        };
        if (kind == 'equivalent_choice') {
          final given = _ints(i.check['ratio']);
          expect(_equiv(_parse(got), given), isTrue, reason: i.id);
          expect(got, isNot(_r(given)), reason: 'not the given ratio itself');
        } else if (kind == 'identify_simplest') {
          expect(_simplest(_parse(got)), isTrue, reason: i.id);
        } else {
          expect(got, want, reason: i.id);
        }
      }
    });

    test('every distractor is what its named misconception produces', () {
      for (final i in pack.items.where((i) => i.options.isNotEmpty)) {
        final answer = i.options[i.correctIndex!].value;
        for (final o in i.options) {
          if (o.misconception == null) continue;
          final want = _distractor(i.check, o.misconception!, o.params, answer);
          if (want != null) {
            expect(o.value, want, reason: '${i.id} ${o.misconception}');
          }
          expect(o.value, isNot(answer));
        }
      }
    });

    test('wrong options are genuinely wrong for the question asked', () {
      for (final i in pack.items.where((i) => i.options.isNotEmpty)) {
        final answer = i.options[i.correctIndex!].value;
        final kind = i.check['kind'] as String;
        for (final o in i.options) {
          if (o.misconception == null) continue;
          if (!answer.contains(':') || !o.value.contains(':')) continue;
          final a = _parse(answer), v = _parse(o.value);
          if (kind == 'simplify' || kind == 'simplify_units') {
            // Equivalent but not simplest is the only allowed overlap.
            if (_equiv(a, v)) {
              expect(o.misconception, 'common_factor_not_highest',
                  reason: '${i.id} ${o.value}');
              expect(_simplest(v), isFalse);
            }
          } else if (kind == 'identify_simplest') {
            expect(_simplest(v), isFalse, reason: '${i.id} ${o.value}');
            expect(greatestCommonDivisor(v[0], v[1]), o.params['factor'],
                reason: 'the explanation names the right factor');
          } else {
            expect(_equiv(a, v), isFalse,
                reason: '${i.id}: ${o.value} must not be accepted as $answer');
          }
        }
      }
    });

    test('simplest-form items: answers simplest, inputs need simplifying', () {
      for (final i in pack.items) {
        final kind = i.check['kind'];
        if (kind != 'simplify' && kind != 'simplify_units') continue;
        final input = kind == 'simplify'
            ? _ints(i.check['ratio'])
            : _unitsConverted(i.check);
        expect(_simplest(input), isFalse, reason: '${i.id} is not trivial');
        final answer =
            i.ratioAnswer ?? _parse(i.options[i.correctIndex!].value);
        expect(_simplest(answer), isTrue, reason: i.id);
        expect(_equiv(answer, input), isTrue, reason: i.id);
        if (i.format == LessonAnswerFormat.ratio) {
          expect(i.ratioAcceptance, RatioAcceptance.simplest,
              reason: 'a simplify item must require the simplest form');
        }
      }
      // Notation items accept any equivalent form.
      for (final i in pack.items.where((i) =>
          i.objectiveId == 'ks3_ratio.notation' &&
          i.format == LessonAnswerFormat.ratio)) {
        expect(i.ratioAcceptance, RatioAcceptance.equivalent, reason: i.id);
      }
    });

    test('equivalent transforms scale both parts by the same non-zero factor',
        () {
      for (final i
          in pack.items.where((i) => i.check['kind'] == 'missing_value')) {
        final r = _ints(i.check['ratio']), k = i.check['knownIndex'] as int;
        final v = i.check['knownValue'] as int;
        final missing = _missing(i.check);
        final completed = k == 0 ? [v, missing] : [missing, v];
        expect(_equiv(completed, r), isTrue, reason: i.id);
        expect(missing, greaterThan(0), reason: 'non-zero: ${i.id}');
      }
    });

    test('part:whole sharing differs from adding the parts', () {
      final pw = pack.items.where((i) => i.check['kind'] == 'share_part_whole');
      expect(pw, hasLength(4));
      for (final i in pw) {
        final p = _ints(i.check['partWhole']), total = i.check['total'] as int;
        expect(p[0], lessThan(p[1]), reason: 'a part is less than the whole');
        expect(total % (p[0] + p[1]), isNot(0),
            reason:
                'wrongly adding the parts cannot give a whole share: ${i.id}');
      }
      final notation =
          pack.items.where((i) => i.check['kind'] == 'part_whole_to_part_part');
      expect(notation, hasLength(4));
      for (final i in notation) {
        final p = _ints(i.check['partWhole']);
        expect(p[1] - p[0], greaterThan(0), reason: i.id);
      }
    });

    test('no check can divide by zero or produce a non-positive value', () {
      for (final i in pack.items) {
        final c = i.check;
        for (final key in ['ratio', 'partWhole']) {
          if (c[key] != null) {
            expect(_ints(c[key]).every((x) => x > 0), isTrue, reason: i.id);
          }
        }
        for (final key in ['total', 'knownValue', 'difference', 'factor']) {
          if (c[key] != null) {
            expect(c[key] as int, greaterThan(0), reason: i.id);
          }
        }
        if (i.integerAnswer != null) expect(i.integerAnswer, greaterThan(0));
      }
    });

    test('each answer text shows the marked answer', () {
      for (final i in pack.items) {
        final value = switch (i.format) {
          LessonAnswerFormat.multipleChoice => i.options[i.correctIndex!].value,
          LessonAnswerFormat.integer => '${i.integerAnswer}',
          LessonAnswerFormat.signedInteger => '${i.integerAnswer}',
          LessonAnswerFormat.ratio => _r(i.ratioAnswer!),
        };
        expect(i.answerText, contains(value), reason: i.id);
      }
      final money = pack.items.where((i) => i.check['currency'] != null);
      expect(money.map((i) => i.id.split('.').last),
          ['share_01', 'share_07', 'share_13', 'share_16']);
      for (final i in money) {
        expect(i.check['currency'], '£');
        expect(i.answerText, '£${i.answerValue}', reason: i.id);
      }
    });

    test('every arithmetic statement in every explanation is true', () {
      final op = RegExp(r'£?(\d+)\s*([×÷+−-])\s*£?(\d+)\s*=\s*£?(\d+)');
      final ratioEq = RegExp(r'(\d+):(\d+)\s*=\s*(\d+):(\d+)');
      var checked = 0;
      for (final i in pack.items) {
        for (final step in i.steps) {
          for (final m in op.allMatches(step)) {
            final v = _eval(int.parse(m[1]!), m[2]!, int.parse(m[3]!));
            expect(v, int.parse(m[4]!), reason: '${i.id}: "${m[0]}"');
            checked++;
          }
          for (final m in ratioEq.allMatches(step)) {
            final a = [int.parse(m[1]!), int.parse(m[2]!)];
            final b = [int.parse(m[3]!), int.parse(m[4]!)];
            expect(_equiv(a, b), isTrue, reason: '${i.id}: "${m[0]}"');
            checked++;
          }
        }
      }
      expect(checked, greaterThan(50), reason: 'the checker found the maths');
    });

    test('explanations name the highest common factor correctly', () {
      final hcf = RegExp(r'highest common factor of (\d+) and (\d+) is (\d+)');
      for (final i in pack.items) {
        for (final m in hcf.allMatches(i.steps.join(' '))) {
          expect(greatestCommonDivisor(int.parse(m[1]!), int.parse(m[2]!)),
              int.parse(m[3]!),
              reason: i.id);
        }
      }
    });
  });

  group('typed answer acceptance', () {
    LessonAssessmentItem item(String suffix) => pack.item('$_packId.$suffix')!;

    test(
        'integer answers (input contract 2, C-4): any readable number is '
        'marked; only unreadable input and unaccepted units are not; the '
        'item\'s own unit, or £ on money items, is tolerated (R-8)', () {
      final e2 = item('equivalent_02'); // 20 g
      expect(e2.acceptedUnits, ['g', 'gram', 'grams']);
      // Correct, including equivalent forms of the same value.
      for (final ok in [
        '20',
        ' 20 ',
        '20g',
        '20 g',
        '20 G',
        '20 grams',
        '+20',
        '20.0',
        '20.00 g',
        '40/2',
        '19 2/2',
      ]) {
        expect(e2.markTyped(ok), LessonAnswerOutcome.correct, reason: ok);
      }
      expect(e2.markTypedDetailed('20').detail, isNull);
      expect(e2.markTypedDetailed('20.0').detail, 'equivalent_form');
      // Readable but wrong: marked incorrect, never a free retry.
      for (final (wrong, detail) in [
        ('21', null),
        ('21 g', null),
        ('20.5', 'non_integer'),
        ('20.5 g', 'non_integer'),
        ('.5', 'non_integer'),
        ('1/2', 'non_integer'),
        ('2 1/2', 'non_integer'),
        ('-20', 'negative'),
        ('−20 g', 'negative'),
        ('0', 'zero'),
        ('1,000', null),
      ]) {
        final m = e2.markTypedDetailed(wrong);
        expect(m.outcome, LessonAnswerOutcome.incorrect, reason: wrong);
        expect(m.outcome.isMarked, isTrue, reason: wrong);
        expect(m.detail, detail, reason: wrong);
      }
      // A readable number with a unit this item does not accept.
      for (final unit in ['20kg', '20 cm', '£20', '20.5 cm', '€20']) {
        expect(e2.markTyped(unit), LessonAnswerOutcome.unitMismatch,
            reason: unit);
        expect(e2.markTyped(unit).isMarked, isFalse, reason: unit);
      }
      // Empty, and genuinely unreadable input: not marked.
      for (final empty in ['', ' ']) {
        expect(e2.markTyped(empty), LessonAnswerOutcome.empty, reason: empty);
      }
      for (final bad in [
        'g',
        '20 g g',
        'g20',
        '20 g 5',
        '2 0x',
        'twenty',
        '20,5',
        '20.',
        '1/0',
        '2/',
        '--20',
        '1234567890',
      ]) {
        expect(e2.markTyped(bad), LessonAnswerOutcome.invalid, reason: bad);
        expect(e2.markTyped(bad).isMarked, isFalse, reason: bad);
      }
      final h1 = item('share_01'); // £35
      expect(h1.acceptedUnits, isEmpty);
      expect(h1.markTyped('£35'), LessonAnswerOutcome.correct);
      expect(h1.markTyped('£ 35'), LessonAnswerOutcome.correct);
      expect(h1.markTyped('35'), LessonAnswerOutcome.correct);
      expect(h1.markTyped('£35.00'), LessonAnswerOutcome.correct);
      expect(h1.markTyped('£34.50'), LessonAnswerOutcome.incorrect);
      expect(h1.markTyped('35£'), LessonAnswerOutcome.invalid);
      expect(h1.markTyped('35 g'), LessonAnswerOutcome.unitMismatch);
      expect(h1.markTyped('10'), LessonAnswerOutcome.incorrect,
          reason: "Amir's share is not Bea's");
      // Litres and millilitres: a shorter unit never swallows a longer one.
      final e3 = item('equivalent_03'); // 12 litres, accepts "l"
      expect(e3.markTyped('12 l'), LessonAnswerOutcome.correct);
      expect(e3.markTyped('12 litres'), LessonAnswerOutcome.correct);
      expect(e3.markTyped('12ml'), LessonAnswerOutcome.unitMismatch);
      final e15 = item('equivalent_15'); // 75 ml
      expect(e15.markTyped('75 ml'), LessonAnswerOutcome.correct);
      expect(e15.markTyped('75 l'), LessonAnswerOutcome.unitMismatch);
      // An item without a unit: a bare number; a unit is explained.
      final h5 = item('share_05'); // 12 counters
      expect(h5.acceptedUnits, isEmpty);
      expect(h5.markTyped('12'), LessonAnswerOutcome.correct);
      expect(h5.markTyped('12 g'), LessonAnswerOutcome.unitMismatch);
      expect(h5.markTyped('£12'), LessonAnswerOutcome.unitMismatch);
      // The audit's case: adding the parts of 2:9 gives 54 / 11 x 2, a
      // decimal. It is now a marked, recorded wrong answer.
      expect(h5.markTyped('9.82'), LessonAnswerOutcome.incorrect);
      expect(h5.markTypedDetailed('9.82').detail, 'non_integer');
    });

    test(
        'R-8: every unit-labelled typed answer declares its units and says '
        'so in its helper and error text', () {
      final unitWord = RegExp(r'^£?\d+(?: (\w+))?$');
      for (final i in pack.items.where((i) => i.format.isConstructedResponse)) {
        if (i.format == LessonAnswerFormat.ratio) {
          expect(i.acceptedUnits, isEmpty, reason: i.id);
          continue;
        }
        final m = unitWord.firstMatch(i.answerText);
        expect(m, isNotNull, reason: '${i.id}: "${i.answerText}"');
        final unit = m![1];
        if (unit == null) {
          expect(i.acceptedUnits, isEmpty, reason: i.id);
          if (i.currency != null) {
            expect(i.inputHint, contains('£'), reason: i.id);
            expect(i.invalidAnswerHint, contains('£'), reason: i.id);
          }
          continue;
        }
        expect(i.acceptedUnits, contains(unit), reason: i.id);
        expect(i.inputHint, contains(i.acceptedUnits.first), reason: i.id);
        expect(i.invalidAnswerHint, contains(i.acceptedUnits.first),
            reason: i.id);
        expect(i.inputHint, contains('leave it out'), reason: i.id);
        // The shown answer is itself accepted as typed.
        expect(i.markTyped(i.answerText), LessonAnswerOutcome.correct,
            reason: i.id);
      }
    });

    test('unit declarations fail bind loudly when malformed', () {
      void bad(void Function(Map<String, dynamic> t) mutate) {
        final s = _copy(structure), t = _copy(text);
        mutate((t['items'] as Map)['$_packId.equivalent_02']
            as Map<String, dynamic>);
        expect(
            () => LessonAssessmentPack.bind(s, t, lesson, registry: registry),
            throwsFormatException);
      }

      bad((t) => t['acceptedUnits'] = ['G']);
      bad((t) => t['acceptedUnits'] = ['g', 'g']);
      bad((t) => t['acceptedUnits'] = ['5g']);
      bad((t) => t.remove('inputHint'));
      bad((t) => t['invalidAnswerHint'] = 'Enter a whole number.');
      final s = _copy(structure), t = _copy(text);
      ((t['items'] as Map)['$_packId.notation_02'] as Map)['acceptedUnits'] = [
        'g'
      ];
      expect(() => LessonAssessmentPack.bind(s, t, lesson, registry: registry),
          throwsFormatException,
          reason: 'ratio items take no units');
    });

    test('R-7: no item reuses the numbers of a lesson example', () {
      // Every worked example and section example of the lesson, by the
      // objective it teaches: the numbers a learner has already seen worked
      // through. [a, b] matches any item of that objective using a:b;
      // [a, b, n] only when n is also its total, known value or difference.
      const examples = {
        'ks3_ratio.notation': [
          [3, 5], [3, 8], [5, 3], [8, 3], //
        ],
        'ks3_ratio.simplify': [
          [18, 24], [10, 15], [50, 2], [50, 200], //
        ],
        'ks3_ratio.equivalent': [
          [2, 7, 10], [2, 3, 8], [24, 40, 3], [10, 4, 15], //
        ],
        'ks3_ratio.share': [
          [5, 3, 96], [3, 8, 40], [4, 5, 12], [3, 7, 20], //
        ],
      };
      for (final i in pack.items) {
        final c = i.check;
        final parts = [
          ...?(c['ratio'] as List?)?.cast<int>(),
          ...?(c['partWhole'] as List?)?.cast<int>(),
          if (c['first'] != null) ...[c['first'] as int, c['second'] as int],
          for (final q in (c['quantities'] as List? ?? const []).cast<Map>())
            q['value'] as int,
        ];
        final extra = [
          for (final k in ['total', 'knownValue', 'difference'])
            if (c[k] != null) c[k] as int,
        ];
        for (final e in examples[i.objectiveId]!) {
          final sameParts = parts.length == 2 &&
              parts[0] == e[0] &&
              parts[1] == e[1] &&
              (e.length == 2 || extra.contains(e[2]));
          expect(sameParts, isFalse, reason: '${i.id} reuses $e');
        }
      }
    });

    test('notation ratios accept any equivalent form in the right order', () {
      final n4 = item('notation_04'); // 12:27
      for (final ok in ['12:27', '4:9', '24:54', ' 4 : 9 ']) {
        expect(n4.markTyped(ok), LessonAnswerOutcome.correct, reason: ok);
      }
      expect(n4.markTyped('27:12'), LessonAnswerOutcome.incorrect);
      expect(n4.markTyped('12:15'), LessonAnswerOutcome.incorrect,
          reason: 'part:part is not part:whole');
    });

    test('simplify ratios: equivalent but not simplest is its own outcome', () {
      final s2 = item('simplify_02'); // 3:5 simplest
      expect(s2.markTyped('3:5'), LessonAnswerOutcome.correct);
      expect(s2.markTyped('6:10'), LessonAnswerOutcome.equivalentNotSimplest);
      expect(s2.markTyped('15:25'), LessonAnswerOutcome.equivalentNotSimplest);
      expect(LessonAnswerOutcome.equivalentNotSimplest.isCorrect, isFalse);
      expect(LessonAnswerOutcome.equivalentNotSimplest.isMarked, isTrue);
      expect(s2.markTyped('5:3'), LessonAnswerOutcome.incorrect);
    });

    test(
        'ratios (input contract 2, C-4): malformed input is unreadable and '
        'not marked; zero, negative and non-whole parts are marked incorrect',
        () {
      final s2 = item('simplify_02'); // 3:5, simplest form
      expect(s2.markTyped(''), LessonAnswerOutcome.empty);
      for (final bad in [
        '3',
        '3:',
        ':5',
        '3:5:1',
        '3/5',
        '3 to 5',
        '0:5 or so',
        '3:x',
        '3:1/0',
      ]) {
        expect(s2.markTyped(bad), LessonAnswerOutcome.invalid, reason: bad);
        expect(s2.markTyped(bad).isMarked, isFalse);
      }
      for (final (wrong, detail) in [
        ('0:5', 'zero_part'),
        ('3:0', 'zero_part'),
        ('0:0', 'zero_part'),
        ('-3:5', 'negative_part'),
        ('1.5:2.5', 'non_whole_parts'), // equivalent, but not whole parts
        ('1.5:2', 'non_integer'),
        ('5:3', null),
      ]) {
        final m = s2.markTypedDetailed(wrong);
        expect(m.outcome, LessonAnswerOutcome.incorrect, reason: wrong);
        expect(m.detail, detail, reason: wrong);
      }
      expect(s2.markTyped(' 3 : 5 '), LessonAnswerOutcome.correct);
      expect(s2.markTyped('3.0:5'), LessonAnswerOutcome.correct);
      expect(s2.markTyped('6:10'), LessonAnswerOutcome.equivalentNotSimplest);
      // Exact for large inputs (no overflow).
      expect(s2.markTyped('300000000:500000000'),
          LessonAnswerOutcome.equivalentNotSimplest);
      expect(s2.markTyped('300000.000001:5'), LessonAnswerOutcome.incorrect);
      expect(checkRatioAnswer('2:4', const [1, 2], RatioAcceptance.equivalent),
          LessonAnswerOutcome.correct);
    });

    test('every typed item accepts its own answer and rejects a near miss', () {
      for (final i in pack.items.where((i) => i.format.isConstructedResponse)) {
        if (i.format == LessonAnswerFormat.integer) {
          expect(
              i.markTyped('${i.integerAnswer}'), LessonAnswerOutcome.correct);
          expect(i.markTyped('${i.integerAnswer! + 1}'),
              LessonAnswerOutcome.incorrect);
        } else {
          final a = i.ratioAnswer!;
          expect(i.markTyped(_r(a)), LessonAnswerOutcome.correct, reason: i.id);
          expect(i.markTyped('${a[1]}:${a[0]}'), LessonAnswerOutcome.incorrect,
              reason: i.id);
        }
        expect(i.inputLabel, isNotEmpty);
      }
    });
  });

  group('sessions', () {
    test('three sessions, each 2 items per objective: 1 choice and 1 typed',
        () {
      expect(pack.sessions, hasLength(3));
      final seen = <String>{};
      for (final s in pack.sessions) {
        expect(s, hasLength(8));
        for (final o in _objectives) {
          final mine =
              s.map(pack.item).where((i) => i!.objectiveId == o).toList();
          expect(mine, hasLength(2), reason: o);
          expect(
              mine.where((i) => i!.format.isConstructedResponse), hasLength(1),
              reason: o);
        }
        expect(s.map((r) => pack.item(r)!.evidenceGroup).toSet(), hasLength(8),
            reason: 'no session repeats an evidence group');
        seen.addAll(s);
      }
      // The fixed sessions are the LC-2 (policy 2) rotation, kept so its
      // historical results are unchanged: each LC-2 item exactly once.
      // Policy 3 composes sessions instead (lesson_session_composer.dart),
      // so the LC-2R.B items are offered without being listed here.
      expect(seen, {
        for (final i in pack.items)
          if (int.parse(i.id.split('_').last) <= 6) i.id,
      });
    });

    test('the lesson rotates 3 assessment sessions then the 2 bank sessions',
        () {
      final bound = lesson.withAssessment(pack);
      final sessions = bound.practiceSessions;
      expect(sessions, hasLength(5));
      expect(sessions.take(3).every((s) => s.isAssessment), isTrue);
      expect(sessions.skip(3).every((s) => !s.isAssessment), isTrue);
      expect(sessions.first.setId, _packId);
      expect(sessions.last.setId, lesson.practice!.setId);
      for (final o in _objectives) {
        expect(bound.objectiveHasPractice(o), isTrue, reason: o);
      }
    });

    test('Ratio Foundations maps rungs 2 and 3 only, to equivalent ratios', () {
      final m = pack.externalEvidence.single;
      expect(m.source, 'ratio_foundations');
      expect(m.taskFamilyId, 'ratio_scaling_foundations');
      expect(m.taskFamilyVersion, 1);
      expect(m.sourceObjectiveId, 'ratio_scaling_and_equivalence');
      expect(m.rungs, [2, 3]);
      expect(m.objectiveId, 'ks3_ratio.equivalent');
      expect(m.format, LessonAnswerFormat.multipleChoice);
      expect(m.groupFor(2), isNot(m.groupFor(3)));
    });
  });

  group('bind fails loudly', () {
    void expectBindError(
        void Function(Map<String, dynamic> s, Map<String, dynamic> t) mutate) {
      final s = _copy(structure), t = _copy(text);
      mutate(s, t);
      expect(() => LessonAssessmentPack.bind(s, t, lesson, registry: registry),
          throwsFormatException);
    }

    Map<String, dynamic> first(Map<String, dynamic> s) =>
        (s['items'] as List).first as Map<String, dynamic>;

    test(
        'duplicate item id',
        () => expectBindError((s, t) {
              (s['items'] as List)[1]['id'] = first(s)['id'];
            }));
    test('unknown objective',
        () => expectBindError((s, t) => first(s)['objectiveId'] = 'ks3_x'));
    test('difficulty not matching reasoning',
        () => expectBindError((s, t) => first(s)['difficulty'] = 3));
    test('missing provenance',
        () => expectBindError((s, t) => first(s).remove('provenance')));
    test(
        'wrong option without a misconception',
        () => expectBindError((s, t) {
              ((first(s)['answer'] as Map)['options'] as List)[0]
                  .remove('misconception');
            }));
    test(
        'correct option with a misconception',
        () => expectBindError((s, t) {
              ((first(s)['answer'] as Map)['options'] as List)[1]
                  ['misconception'] = 'x';
            }));
    test(
        'zero-part ratio answer',
        () => expectBindError((s, t) {
              ((s['items'] as List)[1]['answer'] as Map)['parts'] = [0, 3];
            }));
    test(
        'typed item without an input label',
        () => expectBindError((s, t) {
              ((t['items'] as Map)['$_packId.notation_02'] as Map)
                  .remove('inputLabel');
            }));
    test(
        'session repeating an evidence group',
        () => expectBindError((s, t) {
              (s['sessions'] as List)[0] = [
                '$_packId.notation_01',
                '$_packId.notation_02',
              ];
            }));
    test(
        'session referencing an unknown item',
        () => expectBindError((s, t) {
              ((s['sessions'] as List)[0] as List).add('$_packId.nope');
            }));
    test('text for another content version',
        () => expectBindError((s, t) => t['contentVersion'] = 99));
    test(
        'missing objective evidence scope',
        () => expectBindError((s, t) {
              (t['objectiveEvidenceScopes'] as Map).remove('ks3_ratio.share');
            }));
    test('pack for another lesson',
        () => expectBindError((s, t) => s['lessonId'] = 'other'));
  });
}
