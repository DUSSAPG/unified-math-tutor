import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/uat/gcse_c1d/gcse_c1d_assembly.dart';
import 'package:unified_math_tutor/uat/gcse_c1d/gcse_c1d_embedded_sources.g.dart'
    as embedded;

import 'support/gcse_c1a_fixture.dart';
import 'support/gcse_c1b_draft.dart';
import 'support/gcse_c1c_overlay.dart';

/// GCSE-C1G: focused teaching-accuracy corrections from the MI-P6C audit
/// (lab commit 5faa424).
///
/// - C-1: the order rule for probability holds even for identical-looking
///   objects.
/// - C-2: equally likely grid cells need fair spinners AND independent
///   spins.
/// - A-4: the terms match the verified GCSE and KS3 documents, and the
///   familiar synonyms are kept.
/// - TQ-1: "tree" names only the diagram.
/// - Example 7 keeps its total of 4.
/// - Both example profiles stay available, and every number is unchanged.
///
/// Wording here is draft text pending educator review. These tests pin the
/// corrections; they do not approve them.
void main() {
  final t = draftText();
  final sections = t['sections'] as Map<String, dynamic>;
  final examples = t['workedExamples'] as Map<String, dynamic>;
  List<String> paragraphs(String id) =>
      ((sections[id] as Map)['paragraphs'] as List).cast<String>();
  Map<String, dynamic> example(String id) =>
      examples[id] as Map<String, dynamic>;
  List<Map<String, dynamic>> steps(String id) =>
      (example(id)['steps'] as List).cast<Map<String, dynamic>>();

  group('C-1: order and probability', () {
    final p3 = paragraphs('s4_sample_spaces')[2];

    test('the old conditional wording is gone', () {
      for (final (where, text) in learnerStrings()) {
        expect(text, isNot(contains('told apart')), reason: where);
      }
      expect(jsonEncode(overlay()), isNot(contains('told apart')));
    });

    test('identical-looking objects are still labelled first and second', () {
      expect(p3, contains('(3, 2) and (2, 3) are different outcomes'));
      expect(p3, contains('even when the two things look exactly the same'));
      expect(p3, contains('two identical coins or two identical dice'));
      expect(p3, contains('call one the first and the other the second'));
    });

    test('the paragraph says why: merging breaks equal likelihood', () {
      expect(p3, contains('would no longer be equally likely'));
      expect(p3, contains('a probability found by counting them would be wrong'));
    });

    test('the spoken form says the same thing, in words', () {
      final spoken = (((overlay()['text'] as Map)['sections']
              as Map)['s4_sample_spaces'] as Map)['paragraphsSpoken'] as List;
      final s3 = spoken[2] as String;
      expect(s3, isNot(contains('(')));
      expect(s3, contains('3 then 2 and 2 then 3 are different outcomes'));
      expect(s3, contains('two identical coins or two identical dice'));
      expect(s3, contains('would no longer be equally likely'));
    });

    test('mathematics: two identical fair coins have 4 equally likely '
        'ordered outcomes, not 3 merged ones', () {
      // Ordered: HH, HT, TH, TT, each 1/4. Merged: {HH, one of each, TT},
      // whose probabilities are 1/4, 1/2, 1/4, not 1/3 each.
      const ordered = ['HH', 'HT', 'TH', 'TT'];
      final merged = <String, int>{};
      for (final o in ordered) {
        final key = (o.split('')..sort()).join();
        merged[key] = (merged[key] ?? 0) + 1;
      }
      expect(merged.length, 3);
      expect(merged.values.toSet(), {1, 2},
          reason: 'merged outcomes are not equally likely');
      // The same holds for the lesson's spinners when 1-3 pairs are merged.
      final cells = _cells();
      final unordered = <String, int>{};
      for (final (a, b) in cells) {
        final key = a <= b ? '$a$b' : '$b$a';
        unordered[key] = (unordered[key] ?? 0) + 1;
      }
      expect(unordered.values.toSet().length, greaterThan(1));
    });
  });

  group('C-2: equally likely cells need fair and independent spins', () {
    final s5p1 = paragraphs('s5_counting_probability')[0];
    final we5step1 = steps('we5_counting_probability')[0]['explanation'] as String;

    test('section 5 states both conditions and what each means', () {
      expect(s5p1, contains('only when two things are both true'));
      expect(s5p1, contains('Each spinner is fair, so each of its sections is '
          'equally likely'));
      expect(s5p1, contains('The two spins are independent, so the result of '
          'one spin does not change the result of the other'));
    });

    test('Example 6 no longer reasons from fairness alone', () {
      expect(we5step1, isNot(startsWith('Both spinners are fair, so every cell')));
      expect(we5step1, contains('Each spinner is fair'));
      expect(we5step1, contains('The two spins are independent'));
      expect(we5step1, contains('Fair spinners and independent spins together '
          'make every cell of the grid equally likely'));
    });

    test('Example 5 sets up independent spins and gives the reason', () {
      final we4 = example('we4_sample_spaces');
      expect(we4['problem'],
          contains('The spinners are spun separately, so the result of one '
              'does not affect the other.'));
      for (final k in ['answer', 'answerSpoken']) {
        expect(we4[k], contains('because each spinner is fair and one spin '
            'does not change the other'), reason: k);
      }
    });

    test('no learner string infers equal likelihood from fairness alone', () {
      for (final (where, text) in learnerStrings()) {
        if (text.contains('equally likely') &&
            RegExp(r'\bfair\b').hasMatch(text) &&
            text.contains('cell')) {
          expect(
              text.contains('independent') ||
                  text.contains('does not change') ||
                  text.contains('does not affect'),
              isTrue,
              reason: where);
        }
      }
    });

    test('mathematics: fair + independent gives 1/12 per cell; dependence '
        'breaks it', () {
      final cells = _cells();
      expect(cells.length, 12);
      // Independent fair spins: P(a, b) = P(a)·P(b) = 1/3 · 1/4 = 1/12 for
      // every cell, so counting cells is valid.
      for (final _ in cells) {
        expect((1 / 3) * (1 / 4), closeTo(1 / 12, 1e-12));
      }
      // A dependent pair: the second spinner is forced to copy the first
      // (when it can). Then only 3 cells can occur, each with probability
      // 1/3, and the other 9 have probability 0, so the cells are not
      // equally likely and counting would be wrong.
      final dependent = {
        for (final (a, b) in cells) (a, b): a == b ? 1 / 3 : 0.0,
      };
      expect(dependent.values.toSet().length, greaterThan(1));
      expect(dependent.values.fold<double>(0, (s, p) => s + p),
          closeTo(1, 1e-12));
    });
  });

  group('A-4: terminology matches the verified documents', () {
    String all() => learnerStrings().map((e) => e.$2).join('\n');

    test('official terms appear (DOC-0003 P6, P7; DOC-0002; P4)', () {
      final a = all();
      expect(a, contains('possibility space'));
      expect(a, contains('Venn diagram'));
      expect(a, contains('mutually exclusive'));
      expect(a, contains('theoretical probability'));
      expect((sections['s4_sample_spaces'] as Map)['heading'],
          'Possibility spaces');
    });

    test('familiar synonyms are kept beside them', () {
      expect(paragraphs('s4_sample_spaces')[0],
          startsWith('A possibility space, also called a sample space,'));
      expect(paragraphs('s2_lists_and_tables')[2],
          contains('a Venn diagram helps. It is also called a two-circle '
              'diagram.'));
      final objectives = t['objectives'] as Map;
      expect(objectives['gcse_counting.lists_and_tables'],
          contains('Venn diagram (a two-circle diagram)'));
      expect(objectives['gcse_counting.sample_spaces'],
          contains('possibility space (a sample space)'));
    });

    test('mutually exclusive is explained, not just named', () {
      expect(paragraphs('s4_sample_spaces')[0],
          contains('Its outcomes are mutually exclusive: no two of them can '
              'happen at the same time.'));
    });

    test('the totals reason is exact (TQ-10)', () {
      expect(paragraphs('s5_counting_probability')[2],
          contains('can make some totals in more ways than others'));
    });

    test('the key points still restate the blueprint', () {
      expect((sections['s5_counting_probability'] as Map)['keyPoint'],
          'Probability from a sample space is outcomes that match, over all '
          'outcomes: counted, not guessed.');
    });
  });

  group('TQ-1: a tree is only ever a diagram', () {
    test('no learner string in the text names a tree that is not a diagram',
        () {
      final loose = RegExp(r'\btrees?\b(?! diagrams?\b)', caseSensitive: false);
      for (final (where, text) in learnerStrings()) {
        expect(loose.hasMatch(text), isFalse, reason: '$where: "$text"');
      }
    });

    test('the garden first choice is a flower in text, overlay and specs', () {
      final everything = [
        jsonEncode(t),
        jsonEncode(overlay()),
        jsonEncode(readJson(diagramSpecsPath)),
        // The provenance revision record names the old plants on purpose;
        // the contexts it describes must not.
        jsonEncode(readJson(provenancePath)['contexts']),
      ].join();
      for (final old in ['apple', 'birch', 'cherry']) {
        expect(everything, isNot(contains(old)), reason: old);
      }
      expect(example('we1_systematic_listing')['problem'],
          contains('The flower can be aster, bluebell or crocus.'));
      expect(example('we3_tree_diagrams')['title'],
          'Example 4: A tree diagram for the garden');
      final trees = (((overlay()['text'] as Map)['workedExamples']
              as Map)['we3_tree_diagrams'] as Map)['diagrams'] as List;
      for (final d in trees.cast<Map>()) {
        expect((d['title'] as String), startsWith('Tree diagram'));
        expect(((d['levels'] as List).first as Map)['name'], 'Flower');
      }
    });

    test('codes are unchanged: A, B, C still name the first choice', () {
      final check = (draftStructure()['workedExamples'] as List)
          .cast<Map>()
          .firstWhere((e) => e['id'] == 'we1_systematic_listing')['check'] as Map;
      expect(check['first'], ['A', 'B', 'C']);
      expect(check['outcomesInOrder'], ['AH', 'AL', 'BH', 'BL', 'CH', 'CL']);
    });
  });

  group('Example 7 keeps its misconception test', () {
    final check = (draftStructure()['workedExamples'] as List)
        .cast<Map>()
        .firstWhere((e) => e['id'] == 'we5b_unequal_totals')['check'] as Map;

    test('the event is still a total of 4, checked against the 1/6 claim', () {
      expect(check['eventValue'], 4);
      expect(check['claimedProbability'], '1/6');
      expect(example('we5b_unequal_totals')['problem'],
          contains('the chance of a total of 4 is 1 out of 6'));
    });

    test('a total of 4 exposes the "6 totals" error; 3 or 6 would hide it', () {
      final perTotal = <int, int>{};
      for (final (a, b) in _cells()) {
        perTotal[a + b] = (perTotal[a + b] ?? 0) + 1;
      }
      expect(perTotal, {2: 1, 3: 2, 4: 3, 5: 3, 6: 2, 7: 1});
      final wrong = 1 / perTotal.length; // the claim: 1 out of 6 totals
      expect(perTotal[4]! / 12, isNot(closeTo(wrong, 1e-12)));
      // Guardrail: at a total of 3 or 6 the wrong method gives the right
      // answer by coincidence, so the example must not move there.
      expect(perTotal[3]! / 12, closeTo(wrong, 1e-12));
      expect(perTotal[6]! / 12, closeTo(wrong, 1e-12));
    });
  });

  group('preserved: numbers, structure, profiles, UAT-only', () {
    test('the structure file (check data) is byte-for-byte unchanged', () {
      expect(sha256OfFileLf(draftStructurePath),
          '991919806b4737e1aa94d4837771344c3de9f3a3bf76644458f9f1d9b9edae4d');
    });

    test('every answer keeps exactly its pre-C1G numbers', () {
      const before = {
        'we1_systematic_listing': ['6'],
        'we2_lists_and_tables': ['6', '6'],
        'we2b_two_circle_counting': ['7', '5', '4', '2'],
        'we3_tree_diagrams': ['6', '12'],
        'we4_sample_spaces': ['12', '3', '2'],
        'we5_counting_probability': ['5', '3', '12', '3', '12', '1', '4'],
        'we5b_unequal_totals': ['4', '3', '12', '1', '4', '1', '6'],
      };
      for (final MapEntry(key: id, value: numbers) in before.entries) {
        final answer = example(id)['answer'] as String;
        expect(RegExp(r'\d+').allMatches(answer).map((m) => m[0]).toList(),
            numbers,
            reason: id);
      }
    });

    test('both example profiles stay available; none is selected (R-3)', () {
      final contract = readJson(slotContractPath);
      final profiles = contract['profiles'] as Map;
      expect(profiles.keys.toSet(), {'c1a_five_slots', 'c1b_seven_examples'});
      expect((profiles['c1a_five_slots'] as List).length, 5);
      expect((profiles['c1b_seven_examples'] as List).length, 7);
      expect(contract['selectedProfile'], isNull);
    });

    test('the overlay is pinned to the corrected text', () {
      final applies = overlay()['appliesTo'] as Map;
      expect(applies['textSha256'], sha256OfFileLf(draftTextPath));
      expect(applies['structureSha256'], sha256OfFileLf(draftStructurePath));
    });

    test('the UAT build embeds the corrected text', () {
      expect(embedded.c1bText.sha256, sha256OfFileLf(draftTextPath));
      expect(embedded.c1bText.text, contains('two identical coins'));
      expect(embedded.c1bText.text, contains('The two spins are independent'));
    });

    test('UAT only: available in uat, refused everywhere else', () async {
      for (final env in LessonBuildEnvironment.values) {
        final (_, availability) =
            gcseC1dServices(parent: DiskBundle(const {}), environment: env);
        final d = await availability.decisionFor(gcseC1dLessonId);
        expect(d.available, env == LessonBuildEnvironment.uat, reason: env.name);
      }
      final config = readJson(configAsset);
      final prod = (config['environments'] as Map)['production'] as Map;
      expect(prod['enabledLessons'], isEmpty);
    });

    test('no P8 combined-events teaching was added', () {
      for (final (where, text) in learnerStrings()) {
        final lower = text.toLowerCase();
        for (final b in [
          'multipl',
          '×',
          'dependent events',
          'independent events',
          'without replacement',
          'along the branches',
        ]) {
          expect(lower.contains(b), isFalse, reason: '"$b" in $where');
        }
      }
    });
  });
}

/// The 12 cells of the lesson's spinner grid (first spinner 1-3, second 1-4),
/// read from the structure's check data.
List<(int, int)> _cells() {
  final check = (draftStructure()['workedExamples'] as List)
      .cast<Map>()
      .firstWhere((e) => e['id'] == 'we4_sample_spaces')['check'] as Map;
  return [
    for (final a in (check['first'] as List).cast<int>())
      for (final b in (check['second'] as List).cast<int>()) (a, b),
  ];
}
