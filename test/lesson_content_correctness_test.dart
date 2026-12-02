import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/services/lesson_practice_resolver.dart';
import 'package:unified_math_tutor/services/practice_pack_question_mapper.dart';

/// LC-1: every worked example and every practice explanation is recomputed
/// here from first principles, and the curated subset is re-derived from
/// the unchanged KS3 pack with the documented selection rule.
const _lessonId = 'lc1_ks3_ratio_foundations';
const _pack = 'assets/packs/en-GB/KS3_bank_ok_10000.jsonl';
final _stem = RegExp(
    r'^The ratio of red to blue is (\d+):(\d+)\. If there are (\d+) beads in total, how many are red\?$');

int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

/// Every correct answer value in the assessment pack, so new teaching
/// examples never give an assessed answer away.
final Set<String> _assessedAnswers = {
  for (final i
      in (_json('assets/lessons/lc2_ks3_ratio_assessment.json')['items']
              as List)
          .cast<Map<String, dynamic>>())
    switch (i['format']) {
      'mcq' => ((i['answer']['options'] as List)[i['answer']['correctIndex']]
          as Map)['value'] as String,
      'integer' => '${i['answer']['value']}',
      _ => (i['answer']['parts'] as List).join(':'),
    },
};

List<Map<String, dynamic>> _packRows() => [
      for (final line in File(_pack).readAsLinesSync())
        if (line.trim().isNotEmpty) jsonDecode(line) as Map<String, dynamic>,
    ];

/// a, b, total from a ratio-sharing stem.
(int, int, int) _parse(String stem) {
  final m = _stem.firstMatch(stem)!;
  return (int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
}

bool _validRecord(Map<String, dynamic> r) {
  final m = _stem.firstMatch(r['stem'] as String);
  if (m == null) return false;
  final (a, b, t) = _parse(r['stem'] as String);
  if (t % (a + b) != 0) return false;
  final red = '${t ~/ (a + b) * a}';
  final options = (r['options'] as List).cast<String>();
  return options.toSet().length == options.length &&
      options[r['answer_index'] as int] == red &&
      r['answer_value'] == red &&
      r['check_answer'] == red;
}

void main() {
  late Lesson lesson;
  late List<Map<String, dynamic>> rows;
  late Map<String, Map<String, dynamic>> byId;

  setUpAll(() {
    lesson = Lesson.bind(_json('assets/lessons/$_lessonId.json'),
        _json('assets/lessons/$_lessonId.en-GB.json'));
    rows = _packRows();
    byId = {for (final r in rows) r['id'] as String: r};
  });

  group('worked examples are mathematically correct', () {
    WorkedExample ex(String id) =>
        lesson.workedExamples.singleWhere((e) => e.id == id);
    String allText(WorkedExample e) => [
          e.problem,
          for (final s in e.steps) ...[s.explanation, s.working],
          e.answer,
        ].join('\n');

    test('seven examples, every objective covered', () {
      // LC-2R.C added WE4 (part:whole to part:part) and WE5 (units);
      // LC-2R.D added WE6 (total from one share) and WE7 (from a difference).
      expect(lesson.workedExamples, hasLength(7));
      final covered = {
        for (final e in lesson.workedExamples) ...e.objectiveIds
      };
      expect(covered, containsAll(lesson.objectives.map((o) => o.id)));
    });

    test('WE1 simplest form: 18:24 -> 3:4 via HCF 6', () {
      final e = ex('we1_simplify');
      final c = e.check;
      expect(c['kind'], 'simplify');
      final ratio = (c['ratio'] as List).cast<int>();
      final hcf = _gcd(ratio[0], ratio[1]);
      expect(hcf, c['commonFactor']);
      final result = [ratio[0] ~/ hcf, ratio[1] ~/ hcf];
      expect(result, c['result']);
      expect(_gcd(result[0], result[1]), 1);
      final text = allText(e);
      expect(text, contains('${ratio[0]}:${ratio[1]}'));
      expect(text, contains('HCF = $hcf'));
      expect(text, contains('${ratio[0]} ÷ $hcf = ${result[0]}'));
      expect(text, contains('${ratio[1]} ÷ $hcf = ${result[1]}'));
      expect(e.answer, contains('${result[0]}:${result[1]}'));
    });

    test('WE2 missing value: 2:7 = 10:35 via scale factor 5', () {
      final e = ex('we2_equivalent');
      final c = e.check;
      expect(c['kind'], 'missing_value');
      final ratio = (c['ratio'] as List).cast<int>();
      final known = c['knownValue'] as int;
      final index = c['knownPartIndex'] as int;
      expect(known % ratio[index], 0);
      final k = known ~/ ratio[index];
      expect(k, c['scaleFactor']);
      final result = [ratio[0] * k, ratio[1] * k];
      expect(result, c['result']);
      // Equivalent: dividing back by k returns the original ratio.
      expect([result[0] ~/ k, result[1] ~/ k], ratio);
      final text = allText(e);
      expect(text, contains('$known ÷ ${ratio[index]} = $k'));
      expect(text, contains('${ratio[1 - index]} × $k = ${result[1 - index]}'));
      expect(e.answer, contains('${result[1 - index]} litres'));
    });

    test('WE3 sharing: £96 in 5:3 -> £60 and £36', () {
      final e = ex('we3_share');
      final c = e.check;
      expect(c['kind'], 'share');
      final ratio = (c['ratio'] as List).cast<int>();
      final total = c['total'] as int;
      final parts = ratio[0] + ratio[1];
      expect(total % parts, 0);
      final one = total ~/ parts;
      expect(one, c['onePart']);
      final result = [ratio[0] * one, ratio[1] * one];
      expect(result, c['result']);
      expect(result[0] + result[1], total);
      final text = allText(e);
      expect(text, contains('${ratio[0]} + ${ratio[1]} = $parts'));
      expect(text, contains('£$total ÷ $parts = £$one'));
      expect(text, contains('£${result[0]} + £${result[1]} = £$total'));
      expect(e.answer, contains('£${result[0]}'));
      expect(e.answer, contains('£${result[1]}'));
    });

    test('WE4 part:whole to part:part: 7:12 -> 7:5 by subtraction, checked',
        () {
      final e = ex('we4_part_whole_to_part_part');
      final c = e.check;
      expect(c['kind'], 'part_whole_to_part_part');
      expect(e.objectiveIds, ['ks3_ratio.notation']);
      final pw = (c['partWhole'] as List).cast<int>();
      expect(pw[0], lessThan(pw[1]), reason: 'a part is less than the whole');
      final other = pw[1] - pw[0];
      expect(c['result'], [pw[0], other]);
      expect(pw[0] + other, pw[1]);
      final text = allText(e);
      expect(text, contains('part:whole'));
      expect(text, contains('${pw[1]} − ${pw[0]} = $other'));
      expect(text, contains('${pw[0]} + $other = ${pw[1]}'),
          reason: 'the check step adds back to the whole');
      expect(e.answer, contains('${pw[0]}:$other'));
      // The worked numbers are not any assessed item's answer.
      expect(_assessedAnswers, isNot(contains('${pw[0]}:$other')));
    });

    test('WE5 units: 250 g : 4 kg -> 250:4000 -> 1:16 via HCF 250', () {
      final e = ex('we5_units');
      final c = e.check;
      expect(c['kind'], 'simplify_units');
      expect(e.objectiveIds, ['ks3_ratio.simplify']);
      final q = (c['quantities'] as List).cast<Map<String, dynamic>>();
      expect([q[0]['unit'], q[1]['unit'], c['toUnit']], ['g', 'kg', 'g']);
      final factor = c['factor'] as int;
      expect(factor, 1000, reason: '1 kg = 1000 g');
      final converted = [q[0]['value'] as int, (q[1]['value'] as int) * factor];
      expect(c['ratio'], converted);
      final hcf = _gcd(converted[0], converted[1]);
      expect(hcf, c['commonFactor']);
      final result = [converted[0] ~/ hcf, converted[1] ~/ hcf];
      expect(c['result'], result);
      expect(_gcd(result[0], result[1]), 1);
      final text = allText(e);
      expect(text, contains('1 kg = 1000 g'));
      expect(text, contains('${q[1]['value']} × $factor = ${converted[1]}'));
      expect(text, contains('${converted[0]}:${converted[1]}'));
      expect(text, contains('${converted[1]} ÷ $hcf = ${result[1]}'));
      expect(e.answer, contains('${result[0]}:${result[1]}'));
      expect(_assessedAnswers, isNot(contains('${result[0]}:${result[1]}')));
    });

    /// Every number in any assessed item's check data, and every two-part
    /// ratio there, so a worked example never reuses an assessed question's
    /// numbers (LC-2R.D C-3c).
    final packItems =
        (_json('assets/lessons/lc2_ks3_ratio_assessment.json')['items'] as List)
            .cast<Map<String, dynamic>>();
    Set<int> checkNumbers() {
      final out = <int>{};
      void walk(Object? v) {
        if (v is int) out.add(v);
        if (v is List) v.forEach(walk);
        if (v is Map) v.values.forEach(walk);
      }

      for (final i in packItems) {
        walk(i['check']);
      }
      return out;
    }

    Set<String> checkRatios() => {
          for (final i in packItems)
            for (final key in ['ratio', 'partWhole'])
              if (i['check'][key] is List) (i['check'][key] as List).join(':'),
        };

    test('WE6 total from one share: 7:8, 184 g of peanuts -> 345 g, checked',
        () {
      final e = ex('we6_total_from_one_share');
      final c = e.check;
      expect(c['kind'], 'share_from_one_share');
      expect(e.objectiveIds, ['ks3_ratio.share']);
      final r = (c['ratio'] as List).cast<int>();
      final k = c['knownIndex'] as int, known = c['knownValue'] as int;
      expect(known % r[k], 0, reason: 'a whole-number part');
      final one = known ~/ r[k];
      expect(one, c['onePart']);
      final parts = r[0] + r[1];
      expect(parts * one, c['total']);
      final shares = [r[0] * one, r[1] * one];
      expect(shares, c['result']);
      expect(shares[k], known);
      expect(shares[0] + shares[1], c['total'], reason: 'shares add up');
      expect(_gcd(shares[0], shares[1]), one,
          reason: 'the shares simplify back to the ratio');
      final text = allText(e);
      final unit = c['unit'] as String;
      // Parts identified, then each step in order, with units.
      expect(text, contains('part:part'));
      expect(text, contains('${r[0]}:${r[1]}'));
      expect(text, contains('$known $unit ÷ ${r[k]} = $one $unit'));
      expect(text, contains('${r[0]} + ${r[1]} = $parts parts'));
      expect(text, contains('$parts × $one $unit = ${parts * one} $unit'));
      // The check step adds the shares back to the total.
      expect(
          text,
          contains('${shares[0]} $unit + ${shares[1]} $unit = '
              '${parts * one} $unit'));
      expect(text, contains('${shares[0]}:${shares[1]} = ${r[0]}:${r[1]}'));
      // Why it works, and the trap the assessment's distractors target.
      expect(text, contains('Every part of the ratio has the same mass'));
      expect(text, contains('Do not divide by $parts'));
      expect(e.answer, contains('${parts * one} $unit'));
      // No assessed question's answer, ratio or numbers.
      expect(_assessedAnswers, isNot(contains('${parts * one}')));
      expect(checkRatios(), isNot(contains('${r[0]}:${r[1]}')));
      expect(checkRatios(), isNot(contains('${r[1]}:${r[0]}')));
      expect(checkNumbers().intersection({known, one, parts * one, shares[0]}),
          isEmpty);
    });

    test('WE7 total from a difference: 9:5, 76 cm longer -> 266 cm, checked',
        () {
      final e = ex('we7_total_from_difference');
      final c = e.check;
      expect(c['kind'], 'share_from_difference');
      expect(e.objectiveIds, ['ks3_ratio.share']);
      final r = (c['ratio'] as List).cast<int>();
      final d = c['difference'] as int;
      final gap = (r[0] - r[1]).abs();
      expect(gap, greaterThan(1), reason: 'the difference is several parts');
      expect(d % gap, 0, reason: 'a whole-number part');
      final one = d ~/ gap;
      expect(one, c['onePart']);
      final parts = r[0] + r[1];
      expect(parts * one, c['total']);
      final shares = [r[0] * one, r[1] * one];
      expect(shares, c['result']);
      expect(shares[0] - shares[1], d, reason: 'the pieces differ by d');
      expect(shares[0] + shares[1], c['total']);
      final text = allText(e);
      final unit = c['unit'] as String;
      expect(text, contains('part:part'));
      expect(text, contains('${r[0]}:${r[1]}'));
      expect(text, contains('${r[0]} − ${r[1]} = $gap parts'));
      expect(text, contains('$d $unit ÷ $gap = $one $unit'));
      expect(text, contains('${r[0]} + ${r[1]} = $parts parts'));
      expect(text, contains('$parts × $one $unit = ${parts * one} $unit'));
      // The check step recovers both the difference and the total.
      expect(text, contains('${r[0]} × $one = ${shares[0]} $unit'));
      expect(text, contains('${r[1]} × $one = ${shares[1]} $unit'));
      expect(text, contains('${shares[0]} − ${shares[1]} = $d'));
      expect(text, contains('${shares[0]} + ${shares[1]} = ${parts * one}'));
      // Why it works, and the trap ("difference used as one part").
      expect(
          text,
          contains('the longer piece is longer only because it has '
              'more parts'));
      expect(text, contains('Do not use $d $unit as one part'));
      expect(e.answer, contains('${parts * one} $unit'));
      expect(_assessedAnswers, isNot(contains('${parts * one}')));
      expect(checkRatios(), isNot(contains('${r[0]}:${r[1]}')));
      expect(checkRatios(), isNot(contains('${r[1]}:${r[0]}')));
      expect(
          checkNumbers()
              .intersection({d, one, parts * one, shares[0], shares[1]}),
          isEmpty);
    });

    test('C-3c: every assessed sharing method has a worked example', () {
      final kinds = {for (final e in lesson.workedExamples) e.check['kind']};
      // The lesson's WE3 uses the older kind name 'share' (part:part).
      expect(
          kinds,
          containsAll(
              ['share', 'share_from_one_share', 'share_from_difference']));
      final assessed = {
        for (final i in packItems)
          if ((i['check']['kind'] as String).startsWith('share_'))
            i['check']['kind'],
      };
      expect(assessed, {
        'share_part_part',
        'share_part_whole',
        'share_from_one_share',
        'share_from_difference',
      });
      // share_part_whole is taught by the Learn paragraph with 3:8 of 40.
      final share = lesson.sections
          .singleWhere((s) => s.id == 'share')
          .paragraphs
          .join('\n');
      expect(share, contains('one part is 40 ÷ 8 = 5'));
    });

    test(
        'C-3a/C-3b/C-3d/C-3e Learn text: both directions, units, either '
        'part known', () {
      String all(String id) {
        final s = lesson.sections.singleWhere((s) => s.id == id);
        return [...s.paragraphs, s.keyPoint].join('\n');
      }

      final notation = all('notation');
      // C-3a: part:whole -> part:part by subtraction, with a check step.
      expect(notation, contains('subtract the part from the whole'));
      expect(8 - 3, 5);
      expect(notation, contains('8 − 3 = 5, so red to blue is 3:5'));
      expect(notation, contains('Check: 3 + 5 = 8'));
      // C-3e: part:part -> part:whole by adding.
      expect(5 + 4, 9);
      expect(notation, contains('cats to all the animals is 5:9'));
      // C-3b: every unit conversion the assessment uses is stated.
      final simplify = all('simplify');
      for (final fact in [
        '1 m = 100 cm',
        '1 kg = 1000 g',
        '1 litre = 1000 ml',
        '1 hour = 60 minutes',
        '1 minute = 60 seconds',
      ]) {
        expect(simplify, contains(fact));
      }
      expect(_gcd(35, 60), 5);
      expect(simplify, contains('35:60, which simplifies to 7:12'));
      expect(lesson.prerequisites.map((p) => p.id),
          contains('measures.metric_and_time_units'));
      // C-3d: a missing value when the known value is the second part.
      expect(28 ~/ 7 * 2, 8);
      expect(all('equivalent'), contains('If 2:7 = ?:28'));
    });

    test('every unit conversion used by an assessed item is taught (C-3b)', () {
      final simplify = lesson.sections
          .singleWhere((s) => s.id == 'simplify')
          .paragraphs
          .join('\n');
      const facts = {
        'm': '1 m = 100 cm',
        'kg': '1 kg = 1000 g',
        'l': '1 litre = 1000 ml',
        'h': '1 hour = 60 minutes',
      };
      final items =
          (_json('assets/lessons/lc2_ks3_ratio_assessment.json')['items']
                  as List)
              .cast<Map<String, dynamic>>();
      final used = <String>{};
      for (final i in items) {
        final c = i['check'] as Map<String, dynamic>;
        if (c['kind'] != 'simplify_units') continue;
        final larger = ((c['quantities'] as List).cast<Map>())
            .map((q) => q['unit'] as String)
            .firstWhere((u) => u != c['toUnit']);
        used.add(larger);
        expect(facts.keys, contains(larger), reason: '${i['id']}: $larger');
        expect(simplify, contains(facts[larger]!), reason: i['id'] as String);
      }
      expect(used, {'m', 'kg', 'l', 'h'});
    });

    test('section examples in the Learn text are correct too', () {
      final text = lesson.sections.expand((s) => s.paragraphs).join('\n');
      // 3 red + 5 blue: 3:5, 8 in total, red is 3/8.
      expect(text, contains('3 + 5 = 8'));
      expect(text, contains('3/8'));
      // 10:15 -> 2:3 dividing by 5; 50 cm : 2 m -> 50:200 -> 1:4.
      expect(_gcd(10, 15), 5);
      expect(text, contains('10:15 becomes 2:3'));
      expect(200 ~/ 50, 4);
      expect(text, contains('50:200 simplifies to 1:4'));
      // 2:3 = 8:? -> factor 4 -> 12.
      expect(text, contains('3 × 4 = 12'));
    });
  });

  group('LC-1R mathematical wording (C-1, C-2, C-3)', () {
    LessonSection section(String id) =>
        lesson.sections.singleWhere((s) => s.id == id);
    String all(LessonSection s) => [...s.paragraphs, s.keyPoint].join('\n');

    test('no general claim that every ratio compares part with part', () {
      final text = lesson.sections.map(all).join('\n');
      expect(text, isNot(contains('A ratio compares part with part')));
      // The part:part label is attached to the example, not to all ratios.
      expect(section('notation').paragraphs,
          contains(startsWith('Here, 3:5 compares one part')));
    });

    test('the ratio 3:5 is distinguished from the fraction 3/5', () {
      final text = all(section('notation'));
      expect(text, contains('The ratio 3:5 is not the fraction 3/5'));
      // Red's fraction of the bag is 3 / (3 + 5) = 3/8, which is not 3/5.
      const red = 3, blue = 5;
      expect(red + blue, 8);
      expect(red / (red + blue), isNot(red / blue));
      expect(red / (red + blue), 3 / 8);
      expect(text, contains('3 + 5 = 8'));
      expect(text, contains('3/8 of the bag, not 3/5'));
    });

    test('part:part and part:whole are both named, with 3:8 as part:whole', () {
      final text = all(section('notation'));
      expect(text, contains('This is a part:part ratio'));
      expect(text, contains('Red to all the counters is 3:8'));
      expect(text, contains('This is a part:whole ratio'));
      expect(text, contains('it matches the fraction 3/8'));
      // part:whole uses the whole: 3 red out of 3 + 5 = 8 counters.
      expect(3 + 5, 8);
    });

    test('part:part vs part:whole sharing illustration is correct', () {
      final text = all(section('share'));
      // LC-2R.B R-6: "add the parts" is conditional on a part:part ratio.
      expect(
          text,
          contains('When the ratio compares one share with another, add the '
              'parts to find how many equal parts there are altogether'));
      expect(text, contains('A part:whole ratio already gives the total'));
      expect(text, contains('so do not add the parts'));
      // Red to all is 3:8 with 40 counters: one part 40 / 8 = 5, red 15.
      const part = 3, whole = 8, total = 40;
      expect(total % whole, 0);
      const one = total ~/ whole;
      expect(one, 5);
      expect(part * one, 15);
      expect(text, contains('40 ÷ 8 = 5'));
      expect(text, contains('3 × 5 = 15'));
      // Wrongly adding the parts of a part:whole ratio (3 + 8 = 11) would
      // not even share 40 into equal whole parts, so the two readings
      // genuinely differ.
      expect(total % (part + whole), isNot(0));
      // Same bag read part:part (3:5): 40 / 8 = 5 again, red 15. Consistent.
      expect(total ~/ (3 + 5) * 3, 15);
    });

    test('scaling both parts always says the number must be non-zero', () {
      for (final id in ['simplify', 'equivalent']) {
        for (final p in section(id).paragraphs) {
          if (p.contains('same number')) {
            expect(p, anyOf(contains('not zero'), contains('non-zero')),
                reason: '$id: "$p"');
          }
        }
      }
      expect(section('equivalent').keyPoint, contains('non-zero'));
      final eq = all(section('equivalent'));
      expect(eq, contains('The number cannot be zero'));
      expect([2 * 0, 3 * 0], [0, 0]);
      expect(eq, contains('gives 0:0'));
    });

    test(
        'R-6: the lesson teaches every method the assessment uses, and never '
        'tells learners to add the parts unconditionally', () {
      final share = all(section('share'));
      final equivalent = all(section('equivalent'));
      // The old unconditional instructions are gone.
      expect(section('share').keyPoint,
          isNot('Add the parts, find one part, then multiply.'));
      expect(share, isNot(contains('first add the parts to find')));
      expect(section('share').keyPoint, contains('part:whole ratio already'));

      // Total from one known share: 4:5, 12 litres of red.
      expect(12 % 4, 0);
      expect(12 ~/ 4 * (4 + 5), 27);
      for (final s in ['12 ÷ 4 = 3', '4 + 5 = 9', '9 × 3 = 27']) {
        expect(share, contains(s));
      }
      // Total from a difference: 3:7, Ben has 20 more.
      expect(20 % (7 - 3), 0);
      expect(20 ~/ (7 - 3) * (3 + 7), 50);
      for (final s in ['7 − 3 = 4', '20 ÷ 4 = 5', '10 × 5 = 50']) {
        expect(share, contains(s));
      }
      // Scaling down: 24:40 = 3:? -> 5.
      expect(24 % 3, 0);
      expect(40 % (24 ~/ 3), 0);
      expect(equivalent, contains('24 ÷ 3 = 8'));
      expect(equivalent, contains('40 ÷ 8 = 5'));
      // A non-whole-number scale factor: 10:4 = 15:? -> simplify to 5:2.
      expect(15 % 10, isNot(0), reason: 'no whole-number scale factor');
      expect(15 % 5, 0);
      expect(15 * 4 % 10, 0);
      expect(15 * 4 ~/ 10, 6);
      expect(equivalent, contains('10:4 = 5:2'));
      expect(equivalent, contains('2 × 3 = 6'));
      expect(section('equivalent').keyPoint, contains('simplify the ratio'));
    });

    test('every arithmetic statement in the lesson sections is true', () {
      final op = RegExp(r'(\d+)\s*([×÷+−])\s*(\d+)\s*=\s*(\d+)');
      var checked = 0;
      for (final s in lesson.sections) {
        for (final m in op.allMatches(all(s))) {
          final a = int.parse(m[1]!), b = int.parse(m[3]!);
          final want = int.parse(m[4]!);
          final got = switch (m[2]) {
            '+' => a + b,
            '−' => a - b,
            '×' => a * b,
            _ => b != 0 && a % b == 0 ? a ~/ b : -1,
          };
          expect(got, want, reason: '${s.id}: "${m[0]}"');
          checked++;
        }
      }
      expect(checked, greaterThan(12));
    });

    test('the lesson states it works with whole-number ratio parts', () {
      final text = all(section('simplify'));
      expect(text, contains('every ratio has whole-number parts'));
      expect(
          text, contains('A ratio of whole numbers is in its simplest form'));
    });

    test('every factor and ratio part the lesson uses is a positive integer',
        () {
      for (final e in lesson.workedExamples) {
        final c = e.check;
        for (final key in ['ratio', 'partWhole', 'result']) {
          for (final v in ((c[key] as List?) ?? const []).cast<int>()) {
            expect(v, greaterThan(0), reason: '${e.id} $key');
          }
        }
        if (c['commonFactor'] != null) {
          expect(c['commonFactor'] as int, greaterThan(1), reason: e.id);
        }
        if (c['scaleFactor'] != null) {
          expect(c['scaleFactor'] as int, greaterThan(0), reason: e.id);
        }
      }
      for (final item in lesson.practice!.items) {
        final (a, b, t) =
            _parse(byId[item.sourceQuestionId]!['stem'] as String);
        expect([a, b, t].every((v) => v > 0), isTrue, reason: item.contentRef);
      }
    });
  });

  group('curated practice subset', () {
    test('the KS3 ratio source records are present and unchanged in number',
        () {
      final ratio = rows.where((r) => r['topicId'] == 'ratio_proportion');
      expect(ratio.length, 1748);
      expect(ratio.every(_validRecord), isTrue);
    });

    test('every item points at a valid KS3 ratio record', () {
      expect(lesson.practice!.items, hasLength(10));
      for (final item in lesson.practice!.items) {
        final r = byId[item.sourceQuestionId];
        expect(r, isNotNull, reason: item.sourceQuestionId);
        expect(r!['stage'], 'KS3');
        expect(r['topicId'], 'ratio_proportion');
        expect(r['lang'], 'en-GB');
        expect(_validRecord(r), isTrue, reason: item.sourceQuestionId);
      }
    });

    test('deduplicated: distinct stems, simplified ratios and totals', () {
      final records = [
        for (final i in lesson.practice!.items) byId[i.sourceQuestionId]!,
      ];
      expect({for (final r in records) r['stem']}.length, records.length);
      final simplified = {
        for (final r in records)
          () {
            final (a, b, _) = _parse(r['stem'] as String);
            final g = _gcd(a, b);
            return '${a ~/ g}:${b ~/ g}';
          }(),
      };
      expect(simplified.length, records.length);
      final totals = {for (final r in records) _parse(r['stem'] as String).$3};
      expect(totals.length, records.length);
      final difficulty = <int, int>{};
      for (final r in records) {
        difficulty.update(r['difficulty'] as int, (n) => n + 1,
            ifAbsent: () => 1);
      }
      expect(difficulty, {1: 3, 2: 4, 3: 3});
    });

    test('the documented selection rule reproduces exactly this subset', () {
      final candidates = rows
          .where((r) => r['topicId'] == 'ratio_proportion' && _validRecord(r))
          .toList()
        ..sort((x, y) => (x['id'] as String).compareTo(y['id'] as String));
      final byStem = <String, Map<String, dynamic>>{};
      for (final r in candidates) {
        byStem.putIfAbsent(r['stem'] as String, () => r);
      }
      final byRatio = <String, Map<String, dynamic>>{};
      final stemWinners = byStem.values.toList()
        ..sort((x, y) => (x['id'] as String).compareTo(y['id'] as String));
      for (final r in stemWinners) {
        final (a, b, _) = _parse(r['stem'] as String);
        final g = _gcd(a, b);
        byRatio.putIfAbsent('${a ~/ g}:${b ~/ g}', () => r);
      }
      final pool = byRatio.values.toList()
        ..sort((x, y) => (x['id'] as String).compareTo(y['id'] as String));
      const quota = {1: 3, 2: 4, 3: 3};
      final picked = <String>[];
      final totals = <int>{};
      for (final d in [1, 2, 3]) {
        var n = 0;
        for (final r in pool) {
          final t = _parse(r['stem'] as String).$3;
          if (r['difficulty'] != d || totals.contains(t)) continue;
          picked.add(r['id'] as String);
          totals.add(t);
          if (++n == quota[d]) break;
        }
      }
      expect(lesson.practice!.items.map((i) => i.sourceQuestionId), picked);
      expect(byStem.length, 637);
      expect(byRatio.length, 43);
    });

    test('sessions: no repeats, no near-duplicates, every item used once', () {
      final sessions = lesson.practice!.sessions;
      expect(sessions, hasLength(2));
      final seen = <String>[];
      for (final s in sessions) {
        expect(s, hasLength(5));
        expect(s.toSet().length, s.length);
        final ratios = {
          for (final ref in s)
            () {
              final r = byId[lesson.practice!.itemFor(ref).sourceQuestionId]!;
              final (a, b, _) = _parse(r['stem'] as String);
              final g = _gcd(a, b);
              return '${a ~/ g}:${b ~/ g}';
            }(),
        };
        expect(ratios.length, s.length, reason: 'near-duplicate in a session');
        seen.addAll(s);
      }
      expect(
          seen.toSet(), lesson.practice!.items.map((i) => i.contentRef).toSet());
      expect(seen.length, lesson.practice!.items.length);
    });

    test('marking is unchanged: same mapper, same correct index', () {
      for (final item in lesson.practice!.items) {
        final r = byId[item.sourceQuestionId]!;
        final q = questionFromPackJson(r);
        expect(q.correctIndex, r['answer_index']);
        final (a, b, t) = _parse(r['stem'] as String);
        expect(q.options[q.correctIndex], '${t ~/ (a + b) * a}');
        for (var i = 0; i < q.options.length; i++) {
          expect(isLessonAnswerCorrect(q, i), i == q.correctIndex);
        }
        expect(q.topic, r['skill'], reason: 'stored topic unchanged');
      }
    });
  });

  group('step-by-step explanations', () {
    test('every selected question has an explanation (10/10)', () {
      for (final item in lesson.practice!.items) {
        expect(item.explanationSteps.length, greaterThanOrEqualTo(4));
      }
    });

    test('every arithmetic step is correct for its own question', () {
      for (final item in lesson.practice!.items) {
        final r = byId[item.sourceQuestionId]!;
        final (a, b, t) = _parse(r['stem'] as String);
        final n = a + b;
        final p = t ~/ n;
        final red = a * p;
        final blue = b * p;
        final steps = item.explanationSteps;
        expect(steps[0], contains('$a + $b = $n'));
        expect(steps[1], contains('$t ÷ $n = $p'));
        expect(steps[2], contains('$a × $p = $red'));
        expect(steps[3], contains('$b × $p = $blue'));
        expect(steps[3], contains('$red + $blue = $t'));
        expect(red + blue, t);
        final g = _gcd(a, b);
        if (g > 1) {
          final sa = a ~/ g, sb = b ~/ g;
          final sp = t ~/ (sa + sb);
          expect(steps, hasLength(5), reason: item.contentRef);
          expect(steps[4], contains('$a:$b simplifies to $sa:$sb'));
          expect(steps[4], contains('$t ÷ ${sa + sb} = $sp'));
          expect(steps[4], contains('$sa × $sp = $red'));
        } else {
          expect(steps, hasLength(4), reason: item.contentRef);
        }
        // The explanation never states a different final answer.
        expect(steps.join(' '), isNot(contains('red has ${red + 1} ')));
      }
    });
  });
}
