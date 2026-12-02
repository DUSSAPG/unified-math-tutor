import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// LC-2R.B independent content audit of the 62-item ratio pool.
///
/// Reads the raw pack, text and registry JSON only. It uses none of the
/// app's maths helpers (its own gcd, its own solver) and no generator
/// output, so a bug in the app's model or in the authoring script cannot
/// make an answer look right here. It also checks what the other content
/// suites do not: that the learner-facing prompt states exactly the numbers
/// the answer is computed from, and that the variants of a structure are
/// mathematically distinct rather than rescaled copies.
const _pack = 'assets/lessons/lc2_ks3_ratio_assessment.json';
const _text = 'assets/lessons/lc2_ks3_ratio_assessment.en-GB.json';
const _registry = 'assets/lessons/ks3_ratio_structures.json';
const _objectives = {
  'ks3_ratio.notation',
  'ks3_ratio.simplify',
  'ks3_ratio.equivalent',
  'ks3_ratio.share',
};

Map<String, dynamic> _json(String p) =>
    jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic>;

int _gcd(int a, int b) => b == 0 ? a.abs() : _gcd(b, a % b);
List<int> _lowest(List<int> r) {
  final g = _gcd(r[0], r[1]);
  return [r[0] ~/ g, r[1] ~/ g];
}

List<int> _ints(dynamic l) => (l as List).cast<int>();
List<int> _ratio(String s) => s.split(':').map(int.parse).toList();
bool _same(List<int> a, List<int> b) => a[0] * b[1] == a[1] * b[0];
String _r(List<int> r) => '${r[0]}:${r[1]}';

/// Units of the KS3 pool and their size in the smaller unit.
const _unitSize = {
  'g': 1,
  'kg': 1000,
  'ml': 1,
  'l': 1000,
  'litres': 1000,
  'cm': 1,
  'm': 100,
  'mm': 1,
  'min': 1,
  'minutes': 1,
  'h': 60,
  'hours': 60,
  's': 1,
  'seconds': 1,
};

/// The correct answer, solved from first principles; null where the item is
/// a choice judged by property (equivalent_choice, identify_simplest).
String? _solve(Map<String, dynamic> c) {
  switch (c['kind']) {
    case 'ratio_from_counts':
      final a = c['first'] as int, b = c['second'] as int;
      return c['whole'] == true ? _r([a, a + b]) : _r([a, b]);
    case 'part_part_to_fraction':
      final r = _ints(c['ratio']);
      return '${r[c['part'] as int]}/${r[0] + r[1]}';
    case 'part_part_to_part_whole':
      final r = _ints(c['ratio']);
      return _r([r[c['part'] as int], r[0] + r[1]]);
    case 'part_whole_to_part_part':
      final pw = _ints(c['partWhole']);
      return _r([pw[0], pw[1] - pw[0]]);
    case 'simplify':
      return _r(_lowest(_ints(c['ratio'])));
    case 'simplify_units':
      final qs = (c['quantities'] as List).cast<Map<String, dynamic>>();
      final base = [
        for (final q in qs) (q['value'] as int) * _unitSize[q['unit']]!,
      ];
      // The declared conversion factor must agree with real unit sizes.
      final sizes = [for (final q in qs) _unitSize[q['unit']]!];
      expect(
          sizes.reduce((a, b) => a > b ? a : b) ~/
              sizes.reduce((a, b) => a < b ? a : b),
          c['factor']);
      return _r(_lowest(base));
    case 'missing_value':
      final r = _ints(c['ratio']), k = c['knownIndex'] as int;
      final v = c['knownValue'] as int;
      expect(v * r[1 - k] % r[k], 0);
      return '${v * r[1 - k] ~/ r[k]}';
    case 'share_part_part':
      final r = _ints(c['ratio']), t = c['total'] as int;
      expect(t % (r[0] + r[1]), 0);
      return '${t ~/ (r[0] + r[1]) * r[c['ask'] as int]}';
    case 'share_part_whole':
      final pw = _ints(c['partWhole']), t = c['total'] as int;
      expect(t % pw[1], 0);
      return '${t ~/ pw[1] * pw[0]}';
    case 'share_from_one_share':
      final r = _ints(c['ratio']), k = c['knownIndex'] as int;
      final v = c['knownValue'] as int;
      expect(v % r[k], 0);
      return '${v ~/ r[k] * (r[0] + r[1])}';
    case 'share_from_difference':
      final r = _ints(c['ratio']), d = c['difference'] as int;
      final gap = (r[0] - r[1]).abs();
      expect(gap, greaterThan(0));
      expect(d % gap, 0);
      return '${d ~/ gap * (r[0] + r[1])}';
  }
  return null;
}

/// The ratio that characterises a variant's mathematics, in lowest terms.
/// Two variants of one structure with the same core are rescaled copies.
List<int> _core(Map<String, dynamic> item) {
  final c = item['check'] as Map<String, dynamic>;
  final kind = c['kind'] as String;
  if (kind == 'identify_simplest') {
    final a = item['answer'] as Map<String, dynamic>;
    return _ratio((a['options'] as List)[a['correctIndex'] as int]['value']);
  }
  if (kind == 'ratio_from_counts') {
    return _lowest([c['first'] as int, c['second'] as int]);
  }
  if (kind == 'simplify_units') {
    return _ratio(_solve(c)!);
  }
  if (c['partWhole'] != null) return _lowest(_ints(c['partWhole']));
  return _lowest(_ints(c['ratio']));
}

/// Every number in the check data a learner needs to see in the prompt
/// (indices and the unit factor are structure, not given values).
List<int> _given(dynamic v, [String? key]) {
  if (const {'knownIndex', 'part', 'ask', 'factor'}.contains(key)) return [];
  if (v is int) return [v];
  if (v is List) return [for (final x in v) ..._given(x)];
  if (v is Map) {
    return [for (final e in v.entries) ..._given(e.value, e.key as String)];
  }
  return [];
}

void main() {
  final pack = _json(_pack);
  final text = _json(_text)['items'] as Map<String, dynamic>;
  final registry = _json(_registry);
  final items = (pack['items'] as List).cast<Map<String, dynamic>>();
  final structures = {
    for (final s in (registry['structures'] as List).cast<Map>())
      s['structureId'] as String: s['objectiveId'] as String,
  };
  String short(Map i) => (i['id'] as String).split('.').last;

  test('62 items, unique ids and exposure keys, valid objectives', () {
    expect(items, hasLength(62));
    expect(items.map((i) => i['id']).toSet(), hasLength(62));
    expect(items.map((i) => i['exposureKey']).toSet(), hasLength(62),
        reason: 'no two items are the same opportunity');
    for (final i in items) {
      expect(_objectives, contains(i['objectiveId']), reason: short(i));
      expect(text.keys, contains(i['id']), reason: 'text for ${short(i)}');
    }
    expect(text.keys.toSet(), items.map((i) => i['id']).toSet());
  });

  test('every item maps to a registered structure of its own objective', () {
    for (final i in items) {
      expect(structures[i['structureId']], i['objectiveId'], reason: short(i));
    }
    expect(items.map((i) => i['structureId']).toSet(), structures.keys.toSet(),
        reason: 'every registered structure has items');
  });

  test(
      'each structure has at least 3 mathematically distinct variants, not '
      'rescaled copies or changed story nouns', () {
    final by = <String, List<Map<String, dynamic>>>{};
    for (final i in items) {
      by.putIfAbsent(i['structureId'] as String, () => []).add(i);
    }
    for (final e in by.entries) {
      expect(e.value.length, greaterThanOrEqualTo(3), reason: e.key);
      final cores = {for (final i in e.value) _r(_core(i))};
      expect(cores.length, greaterThanOrEqualTo(3),
          reason: '${e.key}: distinct ratios in lowest terms $cores');
      final checks = {
        for (final i in e.value) jsonEncode([i['check'], i['answer']])
      };
      expect(checks, hasLength(e.value.length),
          reason: '${e.key}: identical check and answer data');
    }
  });

  test('response formats: choice and typed coverage per objective', () {
    for (final o in _objectives) {
      final mine = items.where((i) => i['objectiveId'] == o).toList();
      final typed = mine.where((i) => i['format'] != 'mcq').toList();
      final choice = mine.where((i) => i['format'] == 'mcq').toList();
      expect(typed.length, greaterThanOrEqualTo(6), reason: o);
      expect(choice.length, greaterThanOrEqualTo(6), reason: o);
      expect(typed.map((i) => i['structureId']).toSet().length,
          greaterThanOrEqualTo(2),
          reason: '$o: typed recovery in more than one structure');
    }
  });

  test('the prompt states exactly the numbers the answer is computed from', () {
    for (final i in items) {
      final prompt = text[i['id']]['prompt'] as String;
      final shown =
          RegExp(r'\d+').allMatches(prompt).map((m) => int.parse(m[0]!));
      final given = _given(i['check']);
      expect(shown.toSet(), given.toSet(),
          reason: '${short(i)}: "$prompt" vs $given');
    }
  });

  test('every answer, solved independently, matches the marked answer', () {
    var solved = 0, judged = 0;
    for (final i in items) {
      final c = i['check'] as Map<String, dynamic>;
      final a = i['answer'] as Map<String, dynamic>;
      final marked = switch (i['format']) {
        'mcq' => (a['options'] as List)[a['correctIndex'] as int]['value'],
        'integer' => '${a['value']}',
        _ => _r(_ints(a['parts'])),
      } as String;
      final want = _solve(c);
      if (want != null) {
        expect(marked, want, reason: short(i));
        solved++;
        continue;
      }
      judged++;
      final options = (a['options'] as List).cast<Map>();
      final given = c['kind'] == 'equivalent_choice' ? _ints(c['ratio']) : null;
      for (var k = 0; k < options.length; k++) {
        final v = _ratio(options[k]['value'] as String);
        final right = given != null
            ? _same(v, given) && _r(v) != _r(given)
            : _gcd(v[0], v[1]) == 1;
        expect(right, k == a['correctIndex'],
            reason: '${short(i)} option ${options[k]['value']}');
      }
    }
    expect(solved + judged, 62);
    expect(judged, greaterThanOrEqualTo(8));
  });

  test(
      'multiple choice: four distinct options, one correct, every wrong '
      'option names the misconception that produces it', () {
    for (final i in items.where((i) => i['format'] == 'mcq')) {
      final a = i['answer'] as Map<String, dynamic>;
      final options = (a['options'] as List).cast<Map>();
      expect(options, hasLength(4), reason: short(i));
      expect(options.map((o) => o['value']).toSet(), hasLength(4),
          reason: short(i));
      final ci = a['correctIndex'] as int;
      expect(ci, inInclusiveRange(0, 3));
      for (var k = 0; k < 4; k++) {
        expect(options[k]['misconception'] == null, k == ci,
            reason: '${short(i)} option $k');
      }
    }
  });

  test('explanations are step by step and reach the marked answer', () {
    for (final i in items) {
      final t = text[i['id']] as Map<String, dynamic>;
      final steps = (t['steps'] as List).cast<String>();
      expect(steps.length, greaterThanOrEqualTo(2), reason: short(i));
      expect(steps.every((s) => s.trim().isNotEmpty), isTrue);
      final a = i['answer'] as Map<String, dynamic>;
      final marked = switch (i['format']) {
        'mcq' => (a['options'] as List)[a['correctIndex'] as int]['value'],
        'integer' => '${a['value']}',
        _ => _r(_ints(a['parts'])),
      } as String;
      expect(steps.join(' '), contains(marked),
          reason: '${short(i)}: the working reaches $marked');
      expect(t['answerText'] as String, contains(marked), reason: short(i));
    }
  });

  test(
      'original provenance and pending educational review on the pack, the '
      'registry and every item', () {
    expect(pack['reviewStatus'], 'pending_educational_review');
    expect(registry['reviewStatus'], 'pending_educational_review');
    expect(pack['provenance']['authorship'], 'original');
    expect(pack['provenance']['sources'], isEmpty);
    for (final i in items) {
      expect(i['reviewStatus'], 'pending_educational_review', reason: short(i));
      expect(i['provenance']['authorship'], 'original', reason: short(i));
      expect(i['provenance']['sources'], isEmpty, reason: short(i));
      // 01-06 shipped in LC-2 (no sprint tag, or 'LC-2' when revised in
      // LC-2R.B); 07-16 are new in LC-2R.B.
      final n = int.parse(short(i).split('_').last);
      expect(
          i['provenance']['sprint'], n <= 6 ? anyOf(isNull, 'LC-2') : 'LC-2R.B',
          reason: short(i));
      if (i['provenance']['revision'] != null) {
        expect(i['contentVersion'], 2, reason: short(i));
        // LC-2R.C C-1 revised notation_14, and LC-2R.D C-11 three more
        // items (all wording only).
        expect(
            i['provenance']['revision'],
            anyOf(startsWith('LC-2R.B R-'), startsWith('LC-2R.C C-'),
                startsWith('LC-2R.D C-')));
      }
      expect(i['status'], 'active');
    }
    // Nothing anywhere claims an approval.
    final raw = File(_pack).readAsStringSync() + File(_text).readAsStringSync();
    expect(raw.contains('"approved"'), isFalse);
    expect(raw.toLowerCase().contains('educator approved'), isFalse);
  });

  test('simplify_09 is a fresh typed units-then-simplify variant', () {
    final i = items.firstWhere((i) => short(i) == 'simplify_09');
    expect(i['format'], 'ratio');
    expect(i['structureId'], 'ks3_ratio.simplify.units_then_simplify');
    expect(i['answer']['accept'], 'simplest');
    expect(_solve(i['check']), '2:15');
    expect(i['provenance']['sprint'], 'LC-2R.B');
    // It is not a rescaled copy of the structure's LC-2 variants.
    final lc2 = items.where((x) =>
        x['structureId'] == i['structureId'] &&
        int.parse(short(x).split('_').last) <= 6);
    expect(lc2, isNotEmpty);
    for (final x in lc2) {
      expect(_same(_core(x), _core(i)), isFalse, reason: short(x));
    }
  });
}
