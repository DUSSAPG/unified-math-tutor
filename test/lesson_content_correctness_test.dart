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

    test('three examples, one per objective group', () {
      expect(lesson.workedExamples, hasLength(3));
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

  group('curated practice subset', () {
    test('the KS3 ratio source records are present and unchanged in number',
        () {
      final ratio = rows.where((r) => r['topicId'] == 'ratio_proportion');
      expect(ratio.length, 1748);
      expect(ratio.every(_validRecord), isTrue);
    });

    test('every item points at a valid KS3 ratio record', () {
      expect(lesson.practice.items, hasLength(10));
      for (final item in lesson.practice.items) {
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
        for (final i in lesson.practice.items) byId[i.sourceQuestionId]!,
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
      expect(lesson.practice.items.map((i) => i.sourceQuestionId), picked);
      expect(byStem.length, 637);
      expect(byRatio.length, 43);
    });

    test('sessions: no repeats, no near-duplicates, every item used once', () {
      final sessions = lesson.practice.sessions;
      expect(sessions, hasLength(2));
      final seen = <String>[];
      for (final s in sessions) {
        expect(s, hasLength(5));
        expect(s.toSet().length, s.length);
        final ratios = {
          for (final ref in s)
            () {
              final r = byId[lesson.practice.itemFor(ref).sourceQuestionId]!;
              final (a, b, _) = _parse(r['stem'] as String);
              final g = _gcd(a, b);
              return '${a ~/ g}:${b ~/ g}';
            }(),
        };
        expect(ratios.length, s.length, reason: 'near-duplicate in a session');
        seen.addAll(s);
      }
      expect(
          seen.toSet(), lesson.practice.items.map((i) => i.contentRef).toSet());
      expect(seen.length, lesson.practice.items.length);
    });

    test('marking is unchanged: same mapper, same correct index', () {
      for (final item in lesson.practice.items) {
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
      for (final item in lesson.practice.items) {
        expect(item.explanationSteps.length, greaterThanOrEqualTo(4));
      }
    });

    test('every arithmetic step is correct for its own question', () {
      for (final item in lesson.practice.items) {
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
