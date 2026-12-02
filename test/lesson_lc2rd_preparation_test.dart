import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';
import 'package:unified_math_tutor/services/evidence/lesson_evidence_v3.dart';
import 'package:unified_math_tutor/services/lesson_practice_resolver.dart';

import 'support/evidence_records.dart';
import 'support/lesson_fixture.dart';

/// LC-2R.D regressions for the final educational preparation: C-5 (money
/// options), C-7 (misconception labels), C-9 (simplify structure limits)
/// and C-11 (wording). C-3c worked-example arithmetic lives in
/// lesson_content_correctness_test.
const _packPath = 'assets/lessons/lc2_ks3_ratio_assessment.json';

String _short(String id) => id.split('.').last;

/// The C-7 label vocabulary: each label names one error, and is allowed
/// only on the check kinds where that error can happen. Adding a label, or
/// reusing one on a new kind, must be a deliberate edit here.
const _vocabulary = <String, Set<String>>{
  // Notation.
  'reversed_order': {
    'ratio_from_counts',
    'part_part_to_part_whole',
    'part_whole_to_part_part',
    'simplify',
    'simplify_units',
    'equivalent_choice',
  },
  'part_whole_instead_of_part_part': {'ratio_from_counts'},
  'part_part_instead_of_part_whole': {'ratio_from_counts'},
  'part_whole_kept_for_part_part': {'part_whole_to_part_part'},
  'part_part_kept_for_part_whole': {'part_part_to_part_whole'},
  'other_part_to_whole': {'ratio_from_counts', 'part_part_to_part_whole'},
  'other_part_to_whole_for_part_part': {
    'ratio_from_counts',
    'part_whole_to_part_part',
  },
  'part_over_other_part': {'part_part_to_fraction'},
  'other_part_over_part': {'part_part_to_fraction'},
  'other_part_fraction': {'part_part_to_fraction'},
  // Simplifying.
  'common_factor_not_highest': {'simplify', 'simplify_units'},
  'no_unit_conversion': {'simplify_units'},
  'missed_common_factor': {'identify_simplest'},
  // Equivalent ratios.
  'added_same_number': {'equivalent_choice', 'missing_value'},
  'subtracted_same_number': {'equivalent_choice', 'missing_value'},
  'multiplied_one_part_only': {'equivalent_choice'},
  'divided_one_part_only': {'equivalent_choice'},
  'multiplied_instead_of_divided': {'missing_value'},
  'multiplied_by_known_value': {'missing_value'},
  'other_part_unchanged': {'missing_value'},
  'swapped_ratio_parts': {'missing_value'},
  // Sharing.
  'answered_other_part': {'share_part_part', 'share_part_whole'},
  'stopped_at_one_part': {
    'share_part_part',
    'share_part_whole',
    'share_from_one_share',
  },
  'shared_equally': {'share_part_part'},
  'added_parts_for_part_whole': {'share_part_whole'},
  'divided_by_part': {'share_part_whole'},
  'stopped_at_other_share': {'share_from_one_share'},
  'known_share_used_as_one_part': {'share_from_one_share'},
  'stopped_at_larger_share': {'share_from_difference'},
  'stopped_at_smaller_share': {'share_from_difference'},
  'difference_used_as_one_part': {'share_from_difference'},
};

/// Labels replaced in LC-2R.D. None may come back.
const _retired = {
  'reversed_part_whole', // two different errors under one name
  'rest_to_whole', // same error as reversed_part_whole on 01/07
  'other_part_whole', // same error as reversed_part_whole on 09
  'ratio_read_as_fraction', // wrong whenever the second part is asked
  'reversed_ratio_read_as_fraction', // likewise
  'not_simplest', // described the answer, not the error
  'gave_other_share', // two different errors under one name
  'gave_the_rest', // same error as gave_other_share on part:part items
  'gave_larger_share', // described the answer
  'gave_smaller_share', // described the answer
  'one_part_only', // renamed for the "stopped at" family
};

void main() {
  late Lesson lesson;
  late LessonAssessmentPack pack;
  late List<Map<String, dynamic>> raw;

  setUpAll(() {
    lesson = bindRatioLesson();
    pack = lesson.assessment!;
    raw = ((jsonDecode(File(_packPath).readAsStringSync())
            as Map<String, dynamic>)['items'] as List)
        .cast<Map<String, dynamic>>();
  });

  LessonAssessmentItem item(String short) =>
      pack.item('lc2_ks3_ratio_assessment.$short')!;

  group('identity is unchanged by LC-2R.D', () {
    test('ids, checks, option values, correct indices and exposure keys', () {
      // SHA-256 over every item's id, exposure key, check data, option
      // values (or typed answer) and correct index, computed at fa1729b
      // (LC-2R.C) before any LC-2R.D edit. Labels, wording and display text
      // are deliberately outside it.
      final lines = [
        for (final i in raw)
          [
            i['id'],
            i['exposureKey'],
            jsonEncode(i['check']),
            jsonEncode(i['answer']['options'] == null
                ? i['answer']
                : [for (final o in i['answer']['options']) o['value']]),
            i['answer']['correctIndex'] ?? '',
          ].join('|'),
      ];
      expect(sha256.convert(utf8.encode(lines.join('\n'))).toString(),
          'dda681f0b7463babad1726e1ad281257747891b79300a7a0867b270bf99754fa');
      expect(pack.items, hasLength(62));
    });

    test('display order is unchanged (the salt input is unchanged)', () {
      final shown = List.filled(4, 0);
      for (final i in pack.items.where((i) => i.options.isNotEmpty)) {
        shown[i.displayCorrectIndex!]++;
      }
      expect(shown, [8, 10, 8, 9]);
    });
  });

  group('C-5 money options', () {
    test('every option on a money item shows £; nothing else does', () {
      final money = <String>[];
      for (final i in pack.items.where((i) => i.options.isNotEmpty)) {
        final e = LessonPracticeEntry.assessment(i);
        if (i.currency != null) {
          money.add(_short(i.id));
          expect(i.currency, '£');
          for (var p = 0; p < e.options.length; p++) {
            expect(e.options[p], '£${i.displayOptions[p].value}', reason: i.id);
          }
          // Feedback names the same amount the option shows.
          expect(e.answerText, e.options[e.correctIndex!], reason: i.id);
        } else {
          expect(e.options.any((o) => o.contains('£')), isFalse, reason: i.id);
          expect(e.options, [for (final o in i.displayOptions) o.value]);
        }
      }
      expect(money, ['share_07', 'share_13']);
    });

    test('every money item, typed or not, is in pounds and says so', () {
      for (final i in pack.items) {
        final mentionsPounds = i.prompt.contains('£');
        expect(i.currency != null, mentionsPounds, reason: i.id);
        if (i.currency != null) {
          expect(i.answerText, startsWith('£'), reason: i.id);
        }
      }
    });

    test('marking, exposure and the answer value use the plain amount', () {
      final i = item('share_07');
      expect(i.answerValue, '48');
      expect(i.exposureKey, endsWith('|12,36,42,48'));
      final e = LessonPracticeEntry.assessment(i);
      final at = e.options.indexOf('£48');
      expect(at, e.correctIndex);
      expect(e.markChoice(at).isCorrect, isTrue);
      for (var p = 0; p < 4; p++) {
        if (p != at) expect(e.markChoice(p).isCorrect, isFalse);
      }
    });

    test('a currency on ratio options fails bind (no £ on a ratio)', () {
      final structure = jsonDecode(File(_packPath).readAsStringSync())
          as Map<String, dynamic>;
      final text = jsonDecode(
          File('assets/lessons/lc2_ks3_ratio_assessment.en-GB.json')
              .readAsStringSync()) as Map<String, dynamic>;
      final n1 = (structure['items'] as List)
          .cast<Map<String, dynamic>>()
          .singleWhere(
              (i) => i['id'] == 'lc2_ks3_ratio_assessment.notation_01');
      (n1['check'] as Map<String, dynamic>)['currency'] = '£';
      expect(
          () => LessonAssessmentPack.bind(structure, text, lesson,
              registry: bindRatioRegistry(lesson)),
          throwsA(isA<FormatException>().having((e) => e.message, 'message',
              contains('only allowed when every option is a plain amount'))));
    });
  });

  group('C-7 misconception labels', () {
    Iterable<(String, String, String)> labelled() sync* {
      for (final i in raw) {
        final kind = i['check']['kind'] as String;
        for (final o in (i['answer']['options'] as List?) ?? const []) {
          final m = o['misconception'] as String?;
          if (m != null) yield (_short(i['id'] as String), kind, m);
        }
        for (final m in ((i['targetMisconceptions'] as List?) ?? const [])
            .cast<String>()) {
          yield (_short(i['id'] as String), kind, m);
        }
      }
    }

    test('every label is in the vocabulary and allowed for its check kind', () {
      for (final (id, kind, m) in labelled()) {
        expect(_vocabulary.keys, contains(m), reason: '$id: $m');
        expect(_vocabulary[m], contains(kind), reason: '$id: $m on $kind');
      }
    });

    test('no retired label is used anywhere in the pack', () {
      final text = File(_packPath).readAsStringSync();
      for (final old in _retired) {
        expect(text.contains('"$old"'), isFalse, reason: old);
      }
      for (final (id, _, m) in labelled()) {
        expect(_retired, isNot(contains(m)), reason: id);
      }
    });

    test('no two options in an item claim the same error', () {
      for (final i in pack.items.where((i) => i.options.isNotEmpty)) {
        final seen = <String>{};
        for (final o in i.options.where((o) => o.misconception != null)) {
          final key = '${o.misconception}${jsonEncode(o.params)}';
          expect(seen.add(key), isTrue,
              reason: '${i.id}: two options are "$key"');
        }
      }
    });

    test('the vocabulary has no unused labels (each one is exercised)', () {
      final used = {for (final (_, _, m) in labelled()) m};
      expect(used, _vocabulary.keys.toSet());
    });

    test('fraction labels follow the asked part, not the ratio order', () {
      // notation_11 asks for the second part (tulips in roses:tulips 5:6).
      final n11 = item('notation_11');
      String label(String value) =>
          n11.options.singleWhere((o) => o.value == value).misconception!;
      expect(label('6/5'), 'part_over_other_part');
      expect(label('5/6'), 'other_part_over_part');
      expect(label('5/11'), 'other_part_fraction');
    });

    test('"the other part to the whole" has one label per question type', () {
      String label(String short, String value) => item(short)
          .options
          .singleWhere((o) => o.value == value)
          .misconception!;
      // Asked part:part: 01, 07 (from counts), 14, 16 (from part:whole).
      for (final (s, v) in [
        ('notation_01', '4:13'),
        ('notation_07', '11:17'),
        ('notation_14', '7:10'),
        ('notation_16', '3:4'),
      ]) {
        expect(label(s, v), 'other_part_to_whole_for_part_part', reason: s);
      }
      // Asked part:whole: 05 (from a ratio), 09 (from counts).
      expect(label('notation_05', '3:5'), 'other_part_to_whole');
      expect(label('notation_09', '7:11'), 'other_part_to_whole');
    });

    test('sharing: a wrong share and an early stop are different errors', () {
      String label(String short, String value) => item(short)
          .options
          .singleWhere((o) => o.value == value)
          .misconception!;
      // Asked for one share, gave the other part's share.
      expect(label('share_02', '27'), 'answered_other_part');
      expect(label('share_06', '168'), 'answered_other_part');
      // Asked for the total, stopped at a share.
      expect(label('share_11', '15'), 'stopped_at_other_share');
      expect(label('share_04', '42'), 'stopped_at_larger_share');
      expect(label('share_04', '24'), 'stopped_at_smaller_share');
    });

    test('labels are review metadata only: never in records or keys', () {
      for (final i in pack.items) {
        for (final o in i.options.where((o) => o.misconception != null)) {
          expect(i.exposureKey, isNot(contains(o.misconception!)));
        }
      }
      final r = EvidenceRecords(lesson);
      final s = r.session(refs: ['notation_01']);
      r.answer(s, 'notation_01', false);
      for (final rec in r.records) {
        expect(jsonEncode(rec), isNot(contains('misconception')));
      }
    });
  });

  group('C-9 simplify structure limits (no new structure)', () {
    test('simplify keeps exactly three structures; thresholds unchanged', () {
      final structures = {
        for (final i in pack.items)
          if (i.objectiveId == 'ks3_ratio.simplify') i.structureId!,
      };
      expect(structures, {
        'ks3_ratio.simplify.hcf_divide',
        'ks3_ratio.simplify.units_then_simplify',
        'ks3_ratio.simplify.identify_simplest',
      });
      expect(LessonEvidencePolicy3.minStructures, 3);
      expect(LessonEvidencePolicy3.minTypedStructures, 1);
      expect(LessonEvidencePolicy3.minSessions, 2);
      expect(LessonEvidencePolicy3.recentWindow, 4);
      // The proposed fourth structure is documented, not built.
      expect(structures.any((s) => s.contains('non_integer')), isFalse);
    });

    test('identify_simplest: two wrong answers can use up all four variants',
        () {
      final variants = pack.items
          .where((i) => i.structureId == 'ks3_ratio.simplify.identify_simplest')
          .toList();
      expect(variants, hasLength(4));
      expect(variants.every((i) => !i.format.isConstructedResponse), isTrue,
          reason: 'choice only: recovery needs two correct in a row (D-3)');
      // Every right/wrong sequence over the four variants, answered in turn
      // until the structure is demonstrated or none are left.
      var exhausted = 0;
      var fewestWrong = 99;
      for (var mask = 0; mask < 16; mask++) {
        final attempts = <EvidenceAttempt>[];
        var demonstrated = false;
        for (var k = 0; k < 4 && !demonstrated; k++) {
          attempts.add(EvidenceAttempt(
            contentRef: variants[k].id,
            objectiveId: 'ks3_ratio.simplify',
            structureId: variants[k].structureId!,
            sessionInstanceId: 's$k',
            correct: mask & (1 << k) != 0,
            typed: false,
            order: k,
          ));
          demonstrated = ThresholdCheck.isDemonstrated(attempts);
        }
        if (!demonstrated) {
          exhausted++;
          final wrong = attempts.where((a) => !a.correct).length;
          if (wrong < fewestWrong) fewestWrong = wrong;
        }
      }
      // FCFC, FCFF, FFCF, FFFC and FFFF: 5 of the 16 sequences.
      expect(exhausted, 5);
      expect(fewestWrong, 2);
    });
  });

  group('C-11 wording', () {
    test('the three revised prompts, with the same exposure keys (D-11)', () {
      final s05 = item('simplify_05'), s10 = item('simplify_10');
      final s11 = item('share_11');
      for (final i in [s05, s10, s11]) {
        expect(i.contentVersion, 2, reason: i.id);
        expect(i.reviewStatus, LessonReviewStatus.pendingEducationalReview);
      }
      expect(s05.prompt, contains('train journey'));
      expect(s05.prompt, isNot(contains('advert')));
      expect(
          s05.exposureKey,
          'simplify_units:{factor=60;quantities=[{unit=min;value=45},'
          '{unit=h;value=2}];toUnit=min}');
      expect(s10.prompt, isNot(contains('of juice')));
      expect(s10.prompt, contains('capacity'));
      expect(
          s10.exposureKey,
          'simplify_units:{factor=1000;quantities=[{unit=ml;value=300},'
          '{unit=l;value=2}];toUnit=ml}|150:1,20:3,3:20,6:40');
      expect(s11.prompt, contains('does the cook make'));
      expect(
          s11.exposureKey,
          'share_from_one_share:{knownIndex=1;knownValue=25;ratio=[3,5]}'
          '|15,200,40,5');
    });

    test('no gendered pronoun for an unnamed person in any prompt', () {
      final pronoun = RegExp(r'\b(she|he|her|his|him)\b', caseSensitive: false);
      // Reviewed list: a gendered pronoun is used only for a named person,
      // never for an unnamed role ("a cook"). A new pronoun prompt must be
      // reviewed and added here with the name it refers to.
      const allowed = {'share_03': 'Ella'};
      final found = <String, String>{};
      for (final i in pack.items) {
        if (pronoun.hasMatch(i.prompt)) found[_short(i.id)] = i.prompt;
      }
      expect(found.keys.toSet(), allowed.keys.toSet());
      for (final e in allowed.entries) {
        expect(found[e.key], contains(e.value));
      }
      expect(item('share_11').prompt, isNot(matches(pronoun)));
    });

    test('every sharing explanation ends its working with a check', () {
      for (final i
          in pack.items.where((i) => i.objectiveId == 'ks3_ratio.share')) {
        expect(i.steps.join(' '), contains('Check:'), reason: i.id);
      }
    });

    test('an answer to an older wording stays in history and does not count',
        () {
      final r = EvidenceRecords(lesson);
      final s = r.session(refs: ['share_11']);
      r.answer(s, 'share_11', true, itemContentVersion: 1);
      r.complete(s);
      final ledger = EvidenceLedger.build(lesson, r.records);
      expect(
          r.records.where((x) =>
              x['type'] == 'question_answered' &&
              x['contentRef'] == 'lc2_ks3_ratio_assessment.share_11'),
          hasLength(1));
      expect(
          ledger
              .countedFor('ks3_ratio.share')
              .where((a) => a.contentRef.endsWith('share_11')),
          isEmpty);
    });
  });
}
