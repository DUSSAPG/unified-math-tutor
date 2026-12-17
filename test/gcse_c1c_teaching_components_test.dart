import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_math_text.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';

import 'support/gcse_c1a_fixture.dart';
import 'support/gcse_c1b_draft.dart';
import 'support/gcse_c1c_overlay.dart';

/// GCSE-C1C: accessible teaching components, the recap finish and the
/// worked-example slot contract.
///
/// The new lesson fields are optional and additive:
/// - every shipped lesson binds with none of them, and its content hash is
///   unchanged;
/// - every malformed use fails loudly;
/// - each diagram's reading is complete and in order;
/// - the overlay agrees with the C1B check data;
/// - the slot contract applies either profile without choosing one;
/// - GCSE Counting stays disabled with its placeholder curriculum ID.
const _historicalHashes = {
  'lc1_ks3_ratio_foundations':
      'e9c87a2bdbd9d10a484c03b33c89b87ee1e4ae8960bc5ee2eac5a4cd63fd16e8',
  'lc3_ks3_linear_equations':
      'c0fe3373ec6bab2b14b6cdc8c79f645540e9f6ccbdc563b1014fd154a1e49f6b',
  'lc4_ks3_coordinates_translation':
      'b34334030f090ee0363c48d547a139fe100db501b2a0f147aeca9e3b1982195e',
};
const _indexSha256 =
    'ac8189c8e993b89dbb5cde600b432d6065b196979fac23e3bed5fc1e23fef616';
const _configSha256 =
    '07524631a1ef8d035cc9e712a11598e2ddfe0c1472568f9122a6dea4c438c282';

Lesson _bindOverlay() => Lesson.bind(overlaidStructure(), overlaidText());

Map<String, dynamic> _exampleOf(Map<String, dynamic> structureOrText,
        String id) =>
    structureOrText['workedExamples'] is List
        ? (structureOrText['workedExamples'] as List)
            .cast<Map<String, dynamic>>()
            .firstWhere((e) => e['id'] == id)
        : (structureOrText['workedExamples'] as Map)[id]
            as Map<String, dynamic>;

Map<String, dynamic> _check(String id) =>
    _exampleOf(draftStructure(), id)['check'] as Map<String, dynamic>;

/// Binds the overlay after [mutate] has changed its structure and text.
void _expectBindFails(
    void Function(Map<String, dynamic> s, Map<String, dynamic> t) mutate,
    String messagePart) {
  final s = overlaidStructure();
  final t = overlaidText();
  mutate(s, t);
  expect(
      () => Lesson.bind(s, t),
      throwsA(isA<FormatException>()
          .having((e) => e.message, 'message', contains(messagePart))));
}

Map<String, dynamic> _textDiagram(Map<String, dynamic> t, String id, int i) =>
    (_exampleOf(t, id)['diagrams'] as List)[i] as Map<String, dynamic>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('optional fields leave shipped lessons unchanged', () {
    for (final id in _historicalHashes.keys) {
      test('$id binds with no diagrams, recap or spoken Learn text', () {
        final lesson = Lesson.bind(
          readJson('assets/lessons/$id.json'),
          readJson('assets/lessons/$id.en-GB.json'),
        );
        expect(lesson.recap, isNull);
        expect(lesson.usesRecap, isFalse);
        for (final e in lesson.workedExamples) {
          expect(e.diagrams, isEmpty);
          for (final st in e.steps) {
            expect(st.explanationSpoken, isNull);
          }
        }
        for (final s in lesson.sections) {
          expect(s.paragraphsSpoken, isNull);
          expect(s.keyPointSpoken, isNull);
        }
      });
    }

    test('the C1B draft alone binds exactly as before', () {
      final lesson = Lesson.bind(draftStructure(), draftText());
      expect(lesson.recap, isNull);
      expect(lesson.workedExamples, hasLength(7));
      expect(lesson.workedExamples.every((e) => e.diagrams.isEmpty), isTrue);
    });

    final (catalog, development) =
        overlayServices(environment: LessonBuildEnvironment.development);
    for (final MapEntry(key: id, value: hash) in _historicalHashes.entries) {
      test('$id: content hash unchanged and loads', () async {
        expect((await development.identityFor(id))!.contentHash, hash);
        expect((await catalog.load(id, const Locale('en', 'GB'))).lessonId,
            id);
      });
    }

    test('index, configuration and C1B draft bytes unchanged', () {
      expect(sha256OfFileLf(indexAsset), _indexSha256);
      expect(sha256OfFileLf(configAsset), _configSha256);
      final applies = overlay()['appliesTo'] as Map;
      expect(sha256OfFileLf(applies['structure'] as String),
          applies['structureSha256']);
      expect(sha256OfFileLf(applies['text'] as String), applies['textSha256']);
    });
  });

  group('GCSE Counting stays disabled and unmapped', () {
    for (final env in LessonBuildEnvironment.values) {
      test('${env.name}: not enabled with the committed configuration',
          () async {
        final (_, availability) = overlayServices(environment: env);
        expect((await availability.decisionFor(proposedLessonId())).reason,
            LessonAvailabilityReason.notEnabled);
      });
    }

    test('placeholder curriculum ID kept; nothing in assets/', () {
      final lesson = _bindOverlay();
      expect(lesson.curriculumObjectiveIds, [draftCurriculumMarker]);
      expect(lesson.objectives.map((o) => o.curriculumObjectiveId).toSet(),
          {draftCurriculumMarker});
      expect(lesson.hasQuestions, isFalse);
      final named = Directory('assets')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .where((f) =>
              f.readAsStringSync().contains('gcse_ks4_counting_foundations'));
      expect(named, isEmpty);
      expect(File(overlayPath).readAsStringSync(),
          isNot(contains('MI.ENG.')));
    });
  });

  group('overlay binds and agrees with the C1B check data', () {
    test('recap, diagrams and spoken Learn text bind', () {
      final lesson = _bindOverlay();
      expect(lesson.usesRecap, isTrue);
      expect(lesson.recap!.continueLabel, 'Continue to recap');
      final counts = {
        for (final e in lesson.workedExamples) e.id: e.diagrams.length
      };
      expect(counts, {
        'we1_systematic_listing': 0,
        'we2_lists_and_tables': 1,
        'we2b_two_circle_counting': 1,
        'we3_tree_diagrams': 2,
        'we4_sample_spaces': 1,
        'we5_counting_probability': 1,
        'we5b_unequal_totals': 1,
      });
      final s4 =
          lesson.sections.firstWhere((s) => s.id == 's4_sample_spaces');
      expect(s4.paragraphSpoken(0), isNull);
      expect(s4.paragraphSpoken(1), contains('3 then 2'));
    });

    test('table of plantings matches the C1B table and list', () {
      final g = _bindOverlay()
          .workedExamples
          .firstWhere((e) => e.id == 'we2_lists_and_tables')
          .diagrams
          .single as LessonOutcomeGrid;
      expect(g.cells, _check('we2_lists_and_tables')['cellsByRow']);
      expect(g.cells.expand((r) => r).toList(),
          _check('we1_systematic_listing')['outcomesInOrder']);
    });

    test('two circles match the C1B region counts', () {
      final c = _bindOverlay()
          .workedExamples
          .firstWhere((e) => e.id == 'we2b_two_circle_counting')
          .diagrams
          .single as LessonTwoCircle;
      final k = _check('we2b_two_circle_counting');
      expect((c.firstOnly, c.secondOnly, c.both, c.neither),
          (k['firstOnly'], k['secondOnly'], k['both'], k['neither']));
      expect(c.whole, k['whole']);
    });

    test('trees: leaves and branches match the C1B counts', () {
      final trees = _bindOverlay()
          .workedExamples
          .firstWhere((e) => e.id == 'we3_tree_diagrams')
          .diagrams
          .cast<LessonTree>();
      final k = _check('we3_tree_diagrams');
      String code(LessonTree t, List<int> p) =>
          [for (var d = 0; d < p.length; d++) t.levels[d].options[p[d]]]
              .join();
      expect([for (final p in trees[0].paths) code(trees[0], p)],
          k['twoLevelLeaves']);
      expect(trees[0].branchCount, k['twoLevelBranches']);
      expect([for (final p in trees[1].paths) code(trees[1], p)],
          k['threeLevelLeaves']);
      expect(trees[1].branchCount, k['threeLevelBranches']);
    });

    test('spinner grids: pairs, marked cells and totals', () {
      final lesson = _bindOverlay();
      LessonOutcomeGrid grid(String id) => lesson.workedExamples
          .firstWhere((e) => e.id == id)
          .diagrams
          .single as LessonOutcomeGrid;
      final space = _check('we4_sample_spaces');
      final first = (space['first'] as List).cast<int>();
      final second = (space['second'] as List).cast<int>();
      expect(grid('we4_sample_spaces').cells, [
        for (final a in first) [for (final b in second) '($a, $b)']
      ]);
      for (final id in ['we5_counting_probability', 'we5b_unequal_totals']) {
        final g = grid(id);
        final fav = (_check(id)['favourable'] as List).cast<List>();
        expect(g.marked, {for (final p in fav) (p[0] as int, p[1] as int)},
            reason: id);
      }
      expect(grid('we5b_unequal_totals').cells, [
        for (final a in first) [for (final b in second) '${a + b}']
      ]);
    });
  });

  group('screen-reader readings', () {
    test('grid: title, description, columns, then rows in order', () {
      final g = _bindOverlay()
          .workedExamples
          .firstWhere((e) => e.id == 'we5_counting_probability')
          .diagrams
          .single as LessonOutcomeGrid;
      final r = g.reading;
      expect(r, startsWith('Cells with a total of 5. The same outcome grid'));
      final order = [
        'Second spinner: 1, 2, 3, 4.',
        'First spinner 1: 1 then 1; 1 then 2; 1 then 3; 1 then 4, marked.',
        'First spinner 2: 2 then 1; 2 then 2; 2 then 3, marked; 2 then 4.',
        'First spinner 3: 3 then 1; 3 then 2, marked; 3 then 3; 3 then 4.',
      ];
      var at = 0;
      for (final part in order) {
        final i = r.indexOf(part, at);
        expect(i, isNot(-1), reason: part);
        at = i + part.length;
      }
      expect(r, isNot(contains('(')));
    });

    test('tree: levels, then every leaf numbered in reading order', () {
      final t = _bindOverlay()
          .workedExamples
          .firstWhere((e) => e.id == 'we3_tree_diagrams')
          .diagrams
          .first as LessonTree;
      // GCSE-C1G: the garden's first choice is a flower, so "tree" only
      // ever names the diagram.
      expect(t.reading, contains('1. Flower: aster, bluebell, crocus.'));
      expect(t.reading, contains('Leaf 1: aster then holly.'));
      expect(t.reading, endsWith('Leaf 6: crocus then laurel.'));
    });

    test('two circles: outside, each circle, then the overlap', () {
      final c = _bindOverlay()
          .workedExamples
          .firstWhere((e) => e.id == 'we2b_two_circle_counting')
          .diagrams
          .single as LessonTwoCircle;
      expect(
          c.reading,
          endsWith('Whole club: 18. Outside both circles, neither: 2. '
              'Indoors only: 7. Outdoors only: 5. In the overlap, both: 4.'));
    });

    test('every overlay description starts with the blueprint description',
        () {
      final contract = contractDescriptions();
      for (final e in _bindOverlay().workedExamples) {
        for (final d in e.diagrams) {
          expect(
              contract.any((c) =>
                  d.description.toLowerCase().startsWith(c.toLowerCase())),
              isTrue,
              reason: '${e.id}: ${d.description}');
        }
      }
    });

    test('spoken Learn text replaces symbols, one entry per paragraph', () {
      final t = overlaidText();
      for (final s in (t['sections'] as Map).values.cast<Map>()) {
        final spoken = s['paragraphsSpoken'] as List?;
        if (spoken == null) continue;
        final paragraphs = s['paragraphs'] as List;
        expect(spoken, hasLength(paragraphs.length));
        for (var i = 0; i < spoken.length; i++) {
          final p = paragraphs[i] as String;
          final symbolic = p.contains('(') && p.contains(',') ||
              RegExp(r'\d/\d').hasMatch(p);
          expect(spoken[i] != null, symbolic, reason: p);
          if (spoken[i] != null) {
            expect(spoken[i], isNot(contains('/')));
            expect(spoken[i], isNot(contains('(3')));
          }
        }
      }
    });

    test('Learn text now keeps maths together (display only)', () {
      expect(keepMathTogether('so 2 + 3 = 5 here'),
          'so 2 + 3 = 5 here');
    });
  });

  group('malformed teaching fields fail loudly', () {
    test('unknown diagram kind', () {
      _expectBindFails((s, t) {
        (_exampleOf(s, 'we2_lists_and_tables')['diagrams'] as List)[0]
            ['kind'] = 'venn';
      }, 'unknown kind');
    });
    test('afterStep outside the steps', () {
      _expectBindFails((s, t) {
        (_exampleOf(s, 'we2_lists_and_tables')['diagrams'] as List)[0]
            ['afterStep'] = 9;
      }, 'afterStep');
    });
    test('structure and text diagram counts differ', () {
      _expectBindFails((s, t) {
        (_exampleOf(t, 'we3_tree_diagrams')['diagrams'] as List).removeLast();
      }, 'one text entry per structure entry');
    });
    test('diagram text kind differs', () {
      _expectBindFails((s, t) {
        _textDiagram(t, 'we2_lists_and_tables', 0)['kind'] = 'tree';
      }, 'text kind');
    });
    test('grid row with a missing cell', () {
      _expectBindFails((s, t) {
        ((_textDiagram(t, 'we2_lists_and_tables', 0)['cells'] as List)[1]
                as List)
            .removeLast();
      }, 'one cell per column');
    });
    test('marked cell outside the grid', () {
      _expectBindFails((s, t) {
        _textDiagram(t, 'we5_counting_probability', 0)['marked'] = [
          [4, 1]
        ];
      }, 'outside the grid');
    });
    test('marked cells without a marked label', () {
      _expectBindFails((s, t) {
        _textDiagram(t, 'we5_counting_probability', 0).remove('markedLabel');
      }, 'markedLabel');
    });
    test('tree with too many leaves', () {
      _expectBindFails((s, t) {
        final levels =
            _textDiagram(t, 'we3_tree_diagrams', 1)['levels'] as List;
        levels.add({
          'name': 'Gate',
          'options': ['X', 'Y', 'Z']
        });
      }, 'more than $lessonTreeMaxLeaves');
    });
    test('two-circle negative count', () {
      _expectBindFails((s, t) {
        _textDiagram(t, 'we2b_two_circle_counting', 0)['neither'] = -1;
      }, 'whole number');
    });
    test('paragraphsSpoken of the wrong length', () {
      _expectBindFails((s, t) {
        (((t['sections'] as Map)['s4_sample_spaces'] as Map)['paragraphsSpoken']
                as List)
            .removeLast();
      }, 'paragraphsSpoken');
    });
    test('recap text without finish, and finish without recap text', () {
      _expectBindFails((s, t) => s.remove('finish'), 'recap text without');
      _expectBindFails((s, t) => t.remove('recap'), 'missing recap text');
    });
    test('a recap finish on a lesson with practice', () {
      final s = readJson('assets/lessons/lc1_ks3_ratio_foundations.json');
      final t =
          readJson('assets/lessons/lc1_ks3_ratio_foundations.en-GB.json');
      s['finish'] = {'kind': 'recap'};
      t['recap'] = overlay()['text']['recap'];
      expect(
          () => Lesson.bind(s, t),
          throwsA(isA<FormatException>().having(
              (e) => e.message, 'message', contains('teaching-only'))));
    });
  });

  group('worked-example slot contract', () {
    final contract =
        WorkedExampleSlotContract.fromJson(readJson(slotContractPath));

    test('keeps the C1A slot ids and objectives; selects nothing', () {
      final c1a = (contract_()['workedExamples'] as List).cast<Map>();
      expect([for (final s in contract.slots) s.slotId],
          [for (final s in c1a) s['slotId']]);
      expect([for (final s in contract.slots) s.objectiveIds],
          [for (final s in c1a) s['objectiveIds']]);
      expect(contract.selectedProfile, isNull);
      expect(contract.profiles.keys,
          containsAll(['c1a_five_slots', 'c1b_seven_examples']));
    });

    test('both profiles apply to the C1B draft, in order', () {
      final lesson = Lesson.bind(draftStructure(), draftText());
      final five = lesson.selectWorkedExamples(contract, 'c1a_five_slots');
      expect(five.workedExamples.map((e) => e.id).toList(),
          contract.profiles['c1a_five_slots']);
      final seven =
          lesson.selectWorkedExamples(contract, 'c1b_seven_examples');
      expect(seven.workedExamples.map((e) => e.id).toList(),
          lesson.workedExamples.map((e) => e.id).toList());
      expect(five.sections, same(lesson.sections));
      expect(() => lesson.selectWorkedExamples(contract, 'nope'),
          throwsArgumentError);
    });

    test('applying a profile keeps the recap and diagrams', () {
      final five = _bindOverlay().selectWorkedExamples(contract, 'c1a_five_slots');
      expect(five.usesRecap, isTrue);
      expect(
          five.workedExamples
              .firstWhere((e) => e.id == 'we3_tree_diagrams')
              .diagrams,
          hasLength(2));
    });

    Map<String, dynamic> mutated(void Function(Map<String, dynamic>) f) {
      final j = jsonDecode(File(slotContractPath).readAsStringSync())
          as Map<String, dynamic>;
      f(j);
      return j;
    }

    for (final (name, change, why) in [
      (
        'profile leaves a slot empty',
        (Map<String, dynamic> j) => (j['profiles'] as Map)['bad'] = [
              'we1_systematic_listing',
              'we3_tree_diagrams',
            ],
        'empty',
      ),
      (
        'profile out of order',
        (Map<String, dynamic> j) => (j['profiles'] as Map)['bad'] = [
              'we2_lists_and_tables',
              'we1_systematic_listing',
              'we3_tree_diagrams',
              'we4_sample_spaces',
              'we5_counting_probability',
            ],
        'out of slot order',
      ),
      (
        'example in two slots',
        (Map<String, dynamic> j) =>
            (((j['slots'] as List)[2] as Map)['exampleIds'] as List)
                .add('we2b_two_circle_counting'),
        'more than one slot',
      ),
      (
        'selected profile unknown',
        (Map<String, dynamic> j) => j['selectedProfile'] = 'nope',
        'selectedProfile',
      ),
    ]) {
      test('rejects: $name', () {
        expect(
            () => WorkedExampleSlotContract.fromJson(mutated(change)),
            throwsA(isA<FormatException>()
                .having((e) => e.message, 'message', contains(why))));
      });
    }

    test('rejects a contract that does not match the lesson', () {
      final lesson = Lesson.bind(draftStructure(), draftText());
      final swapped = WorkedExampleSlotContract.fromJson(mutated((j) {
        final slots = j['slots'] as List;
        (slots[0] as Map)['objectiveIds'] = ['gcse_counting.tree_diagrams'];
      }));
      expect(() => lesson.selectWorkedExamples(swapped, 'c1a_five_slots'),
          throwsFormatException);
      final missing = WorkedExampleSlotContract.fromJson(mutated((j) {
        final slots = j['slots'] as List;
        ((slots[1] as Map)['exampleIds'] as List)
            .remove('we2b_two_circle_counting');
        (j['profiles'] as Map)
            .remove('c1b_seven_examples');
      }));
      expect(() => lesson.selectWorkedExamples(missing, 'c1a_five_slots'),
          throwsFormatException);
    });
  });

  test('C1C document exists', () {
    expect(File(c1cDocPath).existsSync(), isTrue);
  });
}

/// The C1A contract (alias to avoid clashing with local names).
Map<String, dynamic> contract_() => contract();

/// The blueprint accessible descriptions recorded in the C1A contract.
List<String> contractDescriptions() => [
      for (final s in (contract()['sections'] as List).cast<Map>())
        ...((s['representation'] as Map)['blueprintAccessibleDescription']
                as String)
            .split(' / ')
            .map((d) => d.replaceAll(RegExp(r'\.$'), '')),
    ];
