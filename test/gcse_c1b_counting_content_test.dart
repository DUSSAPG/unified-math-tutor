import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_math_text.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';

import 'support/gcse_c1a_fixture.dart';
import 'support/gcse_c1b_draft.dart';

/// GCSE-C1B: original draft content for the teaching-only GCSE Counting
/// lesson.
///
/// Pins the draft in `docs/learning_architecture/gcse_c1b/`. It binds with
/// the real lesson binder, follows the C1A contract, and is disabled
/// everywhere. It has no Practice, questions, formats or evidence. Every
/// count and probability in it is recomputed here from first principles.
/// It avoids the excluded Higher-only and beyond-GCSE content and set
/// notation. It gives spoken forms for its symbolic maths and keeps
/// expressions short enough not to break badly at 2.0× text. It leaves the
/// Ratio, Algebra and Coordinates lessons unchanged.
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
const _blueprintSha256 =
    '2ec274fc124217763e9281152c1b5b6e643e73f816f606c942cc74323e9516dd';

/// Longest run of characters that may not break across lines, after
/// [keepMathTogether]. About 14 characters of bold 32 px text (16 px at
/// 2.0×) fit comfortably in the narrowest worked-example card on a
/// Pixel 6a in portrait.
const _unbreakableBudget = 14;

Map<String, dynamic> _example(String id) =>
    (draftText()['workedExamples'] as Map<String, dynamic>)[id]
        as Map<String, dynamic>;

Map<String, dynamic> _check(String id) =>
    ((draftStructure()['workedExamples'] as List)
            .cast<Map<String, dynamic>>()
            .firstWhere((e) => e['id'] == id))['check']
        as Map<String, dynamic>;

List<Map<String, dynamic>> _steps(String id) =>
    (_example(id)['steps'] as List).cast<Map<String, dynamic>>();

String _allText(String id) {
  final x = _example(id);
  return [
    x['problem'],
    for (final s in _steps(id)) ...[s['explanation'], s['working']],
    x['answer'],
  ].join('\n');
}

String _pair(List p) => '(${p[0]}, ${p[1]})';
String _spokenPair(List p) => '${p[0]} then ${p[1]}';

int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final s = draftStructure();
  final t = draftText();
  final c = contract();

  group('draft binds and follows the C1A contract', () {
    test('binds with the real lesson binder', () {
      final lesson = Lesson.bind(s, t);
      expect(lesson.lessonId, proposedLessonId());
      expect(lesson.locale, 'en-GB');
      expect(lesson.reviewStatus, LessonReviewStatus.pendingEducationalReview);
      expect(lesson.hasQuestions, isFalse);
      expect(lesson.practice, isNull);
      expect(lesson.studioLinks, isEmpty);
      expect(lesson.sections, hasLength(5));
      expect(lesson.workedExamples, hasLength(7));
    });

    test('topic, stage and objectives match the contract, in order', () {
      final lesson = c['lesson'] as Map<String, dynamic>;
      expect(s['topicId'], lesson['topicId']);
      expect(s['stage'], lesson['stage']);
      expect(s['reviewStatus'], lesson['reviewStatus']);
      expect(
          [for (final o in (s['objectives'] as List)) o['id']],
          [
            for (final o in (c['objectives'] as List))
              (o as Map)['lessonObjectiveId']
          ]);
    });

    test('sections fill the five contract slots, one objective each', () {
      expect(
          [for (final x in s['sections'] as List) x['id']],
          [for (final x in c['sections'] as List) (x as Map)['slotId']]);
      for (final (i, x) in (s['sections'] as List).indexed) {
        expect(x['objectiveIds'],
            ((c['sections'] as List)[i] as Map)['objectiveIds']);
      }
    });

    test('every contract worked-example slot is filled, in order', () {
      final ids = [for (final x in s['workedExamples'] as List) x['id']];
      final slots = [
        for (final x in c['workedExamples'] as List) (x as Map)['slotId']
      ];
      expect(ids.where(slots.contains).toList(), slots);
      // Two short second examples called for by blueprint 4.2 and 4.5,
      // each straight after its slot (review item R-3).
      expect(ids.where((i) => !slots.contains(i)).toList(),
          ['we2b_two_circle_counting', 'we5b_unequal_totals']);
      expect(ids.indexOf('we2b_two_circle_counting'),
          ids.indexOf('we2_lists_and_tables') + 1);
      expect(ids.indexOf('we5b_unequal_totals'),
          ids.indexOf('we5_counting_probability') + 1);
    });

    test('key points restate blueprint section 4 key points', () {
      final keyPoints = [
        for (final x in (t['sections'] as Map).values) (x as Map)['keyPoint']
      ];
      expect(keyPoints, [
        'A fixed order means nothing is missed and nothing is counted twice.',
        'Putting two choices on the two sides of a grid turns listing into '
            'counting cells.',
        'Count the leaves (the ends of the branches), not the branches '
            'themselves.',
        'Label the first thing and the second thing separately, then every '
            'outcome is a labelled pair.',
        'Probability from a sample space is outcomes that match, over all '
            'outcomes: counted, not guessed.',
      ]);
    });

    test('no curriculum mapping is claimed (draft marker only, G-2)', () {
      expect(s['curriculumObjectiveIds'], [draftCurriculumMarker]);
      expect(s['curriculumCoverage'], {draftCurriculumMarker: 'partial'});
      for (final o in s['objectives'] as List) {
        expect(o['curriculumObjectiveId'], draftCurriculumMarker);
      }
      final raw = File(draftStructurePath).readAsStringSync();
      expect(raw.contains('MI.ENG.'), isFalse,
          reason: 'registry IDs stay in the contract, never in an asset');
      expect(RegExp('approved', caseSensitive: false).hasMatch(raw),
          isTrue); // only as "not educationally approved"
      expect(raw.contains('"reviewStatus": "approved"'), isFalse);
    });
  });

  group('disabled everywhere; nothing shipped', () {
    test('the draft is outside assets/ and named nowhere in assets/', () {
      expect(draftStructurePath.startsWith('assets/'), isFalse);
      final hits = Directory('assets')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .where((f) =>
              f.readAsStringSync().contains('gcse_ks4_counting_foundations'))
          .map((f) => f.path)
          .toList();
      expect(hits, isEmpty);
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec.contains('docs/'), isFalse);
    });

    for (final env in LessonBuildEnvironment.values) {
      test('${env.name}: not enabled with the committed configuration',
          () async {
        final (_, availability) = draftServices(environment: env);
        expect((await availability.decisionFor(proposedLessonId())).reason,
            LessonAvailabilityReason.notEnabled);
      });
    }

    test('no Practice, questions, formats, evidence or policy-v4', () async {
      expect(s.containsKey('practice'), isFalse);
      expect(t.containsKey('practiceExplanations'), isFalse);
      expect(t.containsKey('practiceEvidenceScope'), isFalse);
      expect(proposedDeclaration(), {
        'inputContractVersion': 2,
        'answerFormats': <String>[],
        'evidencePolicyVersion': 1,
      });
      final raw = File(draftStructurePath).readAsStringSync() +
          File(draftTextPath).readAsStringSync();
      for (final banned in [
        'question',
        'assessment',
        'evidence',
        'unordered_list',
        '"fraction"',
        'evidencePolicyVersion',
        'answerFormat',
      ]) {
        expect(raw.contains(banned), isFalse, reason: banned);
      }
      final (catalog, availability) =
          draftServices(environment: LessonBuildEnvironment.development);
      final identity = await availability.identityFor(proposedLessonId());
      expect(identity!.packId, isNull);
      final lesson =
          await catalog.load(proposedLessonId(), const Locale('en', 'GB'));
      expect(lesson.hasQuestions, isFalse);
    });
  });

  group('every count is right (recomputed from first principles)', () {
    test('Example 1: fix-and-vary list', () {
      final k = _check('we1_systematic_listing');
      final first = (k['first'] as List).cast<String>();
      final second = (k['second'] as List).cast<String>();
      final listed = [
        for (final a in first)
          for (final b in second) '$a$b'
      ];
      expect(k['outcomesInOrder'], listed);
      expect(k['count'], listed.length);
      expect(listed.toSet().length, listed.length, reason: 'no duplicates');
      expect(_example('we1_systematic_listing')['answer'],
          '${listed.length} plantings: ${listed.join(', ')}');
      final workings = _steps('we1_systematic_listing')
          .map((x) => x['working'] as String)
          .join('\n');
      for (final a in first) {
        expect(
            workings,
            contains(
                'Block $a: ${[for (final b in second) '$a$b'].join(', ')}'));
      }
      expect(workings,
          contains('${List.filled(first.length, second.length).join(' + ')} '
              '= ${listed.length}'));
    });

    test('Example 2: table cells match the Example 1 list', () {
      final k = _check('we2_lists_and_tables');
      final rows = (k['rows'] as List).cast<String>();
      final cols = (k['columns'] as List).cast<String>();
      final cells = [
        for (final r in rows) [for (final col in cols) '$r$col']
      ];
      expect(k['cellsByRow'], cells);
      expect(cells.expand((r) => r).toList(),
          _check('we1_systematic_listing')['outcomesInOrder']);
      expect(k['count'], cells.expand((r) => r).length);
      final text = _allText('we2_lists_and_tables');
      for (final (i, r) in rows.indexed) {
        expect(text, contains('Row $r: ${cells[i].join(', ')}'));
      }
      expect(text, contains('2 + 2 + 2 = 6 cells'));
    });

    test('Example 3: two-circle regions add up to the whole', () {
      final k = _check('we2b_two_circle_counting');
      final whole = k['whole'] as int,
          first = k['first'] as int,
          second = k['second'] as int,
          both = k['both'] as int;
      expect(k['firstOnly'], first - both);
      expect(k['secondOnly'], second - both);
      final either = (first - both) + both + (second - both);
      expect(k['either'], either);
      expect(k['neither'], whole - either);
      expect((first - both) + (second - both) + both + (whole - either),
          whole);
      expect(first + second, greaterThan(whole),
          reason: 'adding the circles double-counts the overlap');
      final text = _allText('we2b_two_circle_counting');
      for (final line in [
        'In both: $both',
        'Indoors only: $first − $both = ${first - both}',
        'Outdoors only: $second − $both = ${second - both}',
        'In either: ${first - both} + $both + ${second - both} = $either',
        'In neither: $whole − $either = ${whole - either}',
        '$either + ${whole - either} = $whole',
        'Adding $first and $second would give ${first + second}',
      ]) {
        expect(text, contains(line));
      }
      expect(_example('we2b_two_circle_counting')['problem'],
          allOf(contains('$whole members'), contains('$first members'),
              contains('$second members'), contains('$both of them')));
    });

    test('Example 4: leaves, not branches, at two and three levels', () {
      final k = _check('we3_tree_diagrams');
      final levels = [
        for (final l in k['levels'] as List) (l as List).cast<String>()
      ];
      var paths = [''];
      var branches = 0;
      final leavesAt = <List<String>>[];
      final branchesAt = <int>[];
      for (final level in levels) {
        paths = [
          for (final p in paths)
            for (final v in level) '$p$v'
        ];
        branches += paths.length;
        leavesAt.add(paths);
        branchesAt.add(branches);
      }
      expect(k['twoLevelLeaves'], leavesAt[1]);
      expect(k['twoLevelBranches'], branchesAt[1]);
      expect(k['threeLevelLeaves'], leavesAt[2]);
      expect(k['threeLevelBranches'], branchesAt[2]);
      final text = _allText('we3_tree_diagrams');
      expect(
          text,
          contains('Leaves: ${[
            for (final (i, l) in leavesAt[1].indexed) '${i + 1} $l'
          ].join(', ')}'));
      expect(text,
          contains('Branches: ${levels[0].length} + ${leavesAt[1].length} = '
              '${branchesAt[1]}, not the count'));
      expect(text, contains(leavesAt[2].join(', ')));
      expect(text, contains('In twos: 2, 4, 6, 8, 10, 12'));
      expect(leavesAt[2], hasLength(12));
      expect(_example('we3_tree_diagrams')['answer'],
          allOf(contains('${leavesAt[1].length} outcomes'),
              contains('${leavesAt[2].length} outcomes')));
    });

    test('Example 5: the spinner sample space and order contrast', () {
      final k = _check('we4_sample_spaces');
      final first = (k['first'] as List).cast<int>();
      final second = (k['second'] as List).cast<int>();
      final pairs = [
        for (final a in first)
          for (final b in second) [a, b]
      ];
      expect(k['count'], pairs.length);
      final steps = _steps('we4_sample_spaces');
      final grid = steps[1];
      expect(
          grid['working'],
          [
            for (final a in first)
              'Row $a: ${[for (final b in second) _pair([a, b])].join(', ')}'
          ].join('\n'));
      expect(
          grid['workingSpoken'],
          [
            for (final a in first)
              'Row $a: ${[for (final b in second) _spokenPair([a, b])].join(', ')}.'
          ].join(' '));
      final contrast = (k['orderContrast'] as List).cast<List>();
      expect(contrast[0], [contrast[1][1], contrast[1][0]]);
      for (final p in contrast) {
        expect(pairs.any((q) => q[0] == p[0] && q[1] == p[1]), isTrue);
      }
      final impossible = k['impossiblePair'] as List;
      expect(first.contains(impossible[0]), isFalse);
      expect(
          pairs.any((q) => q[0] == impossible[0] && q[1] == impossible[1]),
          isFalse);
      expect(_allText('we4_sample_spaces'),
          contains('4 + 4 + 4 = ${pairs.length} outcomes'));
    });

    test('Examples 6 and 7: probabilities by counting', () {
      final space = _check('we4_sample_spaces');
      final pairs = [
        for (final a in (space['first'] as List).cast<int>())
          for (final b in (space['second'] as List).cast<int>()) [a, b]
      ];
      String simplest(int n, int m) {
        final g = _gcd(n, m);
        return '${n ~/ g}/${m ~/ g}';
      }

      for (final id in ['we5_counting_probability', 'we5b_unequal_totals']) {
        final k = _check(id);
        final v = k['eventValue'] as int;
        final fav = pairs.where((p) => p[0] + p[1] == v).toList();
        expect(k['favourable'], fav, reason: id);
        expect(k['total'], pairs.length);
        expect(k['asFraction'], '${fav.length}/${pairs.length}');
        expect(k['simplest'], simplest(fav.length, pairs.length));
        final text = _allText(id);
        expect(text, contains('${fav.length}/${pairs.length}'));
        // Every favourable cell is shown, in grid (reading) order.
        var from = 0;
        for (final p in fav) {
          final at = text.indexOf(_pair(p), from);
          expect(at, isNot(-1), reason: '$id shows ${_pair(p)} in order');
          from = at + 1;
        }
      }

      final counts = <String, int>{};
      for (final p in pairs) {
        counts.update('${p[0] + p[1]}', (n) => n + 1, ifAbsent: () => 1);
      }
      final k = _check('we5b_unequal_totals');
      expect(k['cellsPerTotal'], counts);
      expect(counts.values.toSet().length, greaterThan(1),
          reason: 'totals are not equally likely');
      expect(k['claimedProbability'], '1/${counts.length}');
      expect(k['claimedAsTwelfths'],
          '${pairs.length ~/ counts.length}/${pairs.length}');
      final text = _allText('we5b_unequal_totals');
      for (final e in counts.entries) {
        expect(text,
            contains('Total ${e.key}: ${e.value} cell${e.value == 1 ? '' : 's'}'));
      }
      expect(text, contains('Claim: 1/6 = 2/12'));
      expect(text, contains('P(event) = 3/12 = 1/4'));
      expect(_allText('we5_counting_probability'), contains('3/12 = 1/4'));
    });
  });

  group('curriculum boundaries (E-1, E-8 pending)', () {
    test('no product rule, conditional probability, arrangements or '
        'set notation in any learner-facing text', () {
      final banned = [
        '×',
        '∩',
        '∪',
        'multipl',
        ' times',
        'product',
        'given that',
        'conditional',
        'permutation',
        'combination',
        'arrangement',
        'selection',
        'factorial',
        'ncr',
        'npr',
        'complement',
        'without replacement',
        'dependent events',
        'higher tier',
        'foundation tier',
        'grade ',
      ];
      // GCSE-C1G (MI-P6C C-2): "independent" may appear only where the lesson
      // states the assumption behind equally likely grid cells, and always
      // with its plain-language meaning. Combined-event probability (P8)
      // stays out: the multiplication and "product" bans above still apply.
      const independenceAllowed = {
        's5_counting_probability paragraph',
        'we5_counting_probability step explanation',
      };
      for (final (where, text) in learnerStrings()) {
        final lower = text.toLowerCase();
        for (final b in banned) {
          expect(lower.contains(b), isFalse, reason: '"$b" in $where');
        }
        if (lower.contains('independent')) {
          expect(independenceAllowed, contains(where), reason: where);
          expect(lower, contains('does not change'), reason: where);
        }
        expect(RegExp(r'\d!').hasMatch(text), isFalse, reason: where);
        expect(RegExp(r"\b[A-Z]'").hasMatch(text), isFalse,
            reason: 'complement prime in $where');
      }
    });

    test('names no exam board, paper, textbook or tier alignment', () {
      for (final (where, text) in learnerStrings()) {
        for (final b in [
          'AQA',
          'Pearson',
          'Edexcel',
          'OCR',
          'WJEC',
          'Eduqas',
          'past paper',
          'mark scheme',
          'GCSE',
          'textbook',
        ]) {
          expect(text.contains(b), isFalse, reason: '"$b" in $where');
        }
        expect(RegExp(r'\bexam(s|ination)?\b', caseSensitive: false)
                .hasMatch(text),
            isFalse,
            reason: where);
      }
    });
  });

  group('accessible mathematical language', () {
    test('symbolic workings, problems and answers have spoken forms', () {
      bool symbolic(String x) =>
          RegExp(r'\(\d+, \d+\)').hasMatch(x) ||
          x.contains('/') ||
          x.contains('−') ||
          RegExp(r'\b[A-Z]{2,3}\b').hasMatch(x);
      final examples = t['workedExamples'] as Map<String, dynamic>;
      for (final e in examples.entries) {
        final x = e.value as Map<String, dynamic>;
        if (symbolic(x['problem'] as String)) {
          expect(x['problemSpoken'], isNotNull, reason: '${e.key} problem');
        }
        if (symbolic(x['answer'] as String)) {
          expect(x['answerSpoken'], isNotNull, reason: '${e.key} answer');
        }
        for (final (i, step) in _steps(e.key).indexed) {
          if (symbolic(step['working'] as String)) {
            expect(step['workingSpoken'], isNotNull,
                reason: '${e.key} step ${i + 1}');
          }
        }
      }
    });

    test('spoken pairs read "a then b", in the same order as written', () {
      final pairRe = RegExp(r'\((\d+), (\d+)\)');
      for (final id in (t['workedExamples'] as Map).keys) {
        final x = _example(id as String);
        final items = [
          (x['answer'], x['answerSpoken']),
          for (final st in _steps(id)) (st['working'], st['workingSpoken']),
        ];
        for (final (written, spoken) in items) {
          final pairs = pairRe.allMatches(written as String).toList();
          if (pairs.isEmpty) continue;
          var from = 0;
          for (final m in pairs) {
            final at =
                (spoken as String).indexOf('${m[1]} then ${m[2]}', from);
            expect(at, isNot(-1), reason: '$id: ${m[0]} in "$spoken"');
            from = at + 1;
          }
          expect(spoken, isNot(contains('(')), reason: id);
        }
      }
    });

    test('spoken probabilities follow "the probability of … is n out of m"',
        () {
      final re = RegExp(r'probability of a total of \d+ is \d+ out of \d+');
      for (final (where, text) in learnerStrings()) {
        if (!where.contains('Spoken')) continue;
        if (text.contains('probability')) {
          expect(re.hasMatch(text), isTrue, reason: where);
        }
      }
    });

    test('probability is in words before it is a fraction', () {
      for (final id in ['we5_counting_probability', 'we5b_unequal_totals']) {
        final answer = _example(id)['answer'] as String;
        expect(answer.indexOf('3 out of 12'),
            lessThan(answer.contains('3/12')
                ? answer.indexOf('3/12')
                : answer.indexOf('1/4')),
            reason: id);
      }
      final steps = _steps('we5_counting_probability');
      final w = steps[3]['working'] as String;
      expect(w.indexOf('3 out of 12'), lessThan(w.indexOf('3/12')));
    });

    test('no mathematical run is too long to wrap safely at 2.0× text', () {
      final examples = t['workedExamples'] as Map<String, dynamic>;
      for (final e in examples.entries) {
        final x = e.value as Map<String, dynamic>;
        final shown = [
          x['problem'] as String,
          x['answer'] as String,
          for (final st in _steps(e.key)) ...[
            st['explanation'] as String,
            st['working'] as String,
          ],
        ];
        for (final text in shown) {
          for (final token in keepMathTogether(text).split(RegExp('[ \n]'))) {
            expect(token.length, lessThanOrEqualTo(_unbreakableBudget),
                reason: '${e.key}: "$token"');
          }
        }
      }
    });

    test('Learn text keeps pairs whole without the maths layout helper', () {
      // Paragraphs and key points are plain Text (no keepMathTogether), so
      // any ordered pair in them must already use a no-break space.
      for (final (where, text) in learnerStrings()) {
        if (!where.contains('paragraph') && !where.contains('keyPoint')) {
          continue;
        }
        expect(RegExp(r'\(\S+, \S+\)').hasMatch(text), isFalse, reason: where);
        expect(text.contains('−'), isFalse, reason: where);
        expect(text.contains('='), isFalse, reason: where);
      }
      final s4 = (t['sections'] as Map)['s4_sample_spaces'] as Map;
      expect((s4['paragraphs'] as List).join(), contains('(3, 2)'));
    });

    test('every diagram has a spec with the blueprint description', () {
      final specs = readJson(diagramSpecsPath);
      final diagrams = (specs['diagrams'] as List).cast<Map>();
      final contractDescriptions = {
        for (final x in (c['sections'] as List).cast<Map>())
          ...((x['representation'] as Map)['blueprintAccessibleDescription']
                  as String)
              .split(' / '),
      };
      final covered = <String>{};
      for (final d in diagrams) {
        expect(contractDescriptions, contains(d['blueprintDescription']),
            reason: d['id'] as String);
        expect((d['instanceDescription'] as String).length, greaterThan(40));
        expect(d['readingOrder'], isNotEmpty);
        expect(d['linearTextIn'], isNotEmpty);
        covered.add(d['workedExampleId'] as String);
      }
      expect(covered, {
        for (final e in s['workedExamples'] as List)
          if (e['representation'] == 'diagram') e['id'],
        'we1_systematic_listing',
      });
      expect(
          diagrams.map((d) => d['blueprintDescription']).toSet(),
          contractDescriptions,
          reason: 'every blueprint description is used');
      final rules = specs['globalRules'] as Map;
      expect(rules['themes'], contains('No meaning is carried by colour alone'));
      expect(rules['largeText'], contains('2.0x'));
    });
  });

  group('originality and provenance', () {
    test('provenance records the blueprint and the AI-draft policy flag', () {
      final p = readJson(provenancePath);
      expect((p['blueprint'] as Map)['sha256'], _blueprintSha256);
      expect(((c['provenance'] as Map)['blueprint'] as Map)['sha256'],
          _blueprintSha256);
      expect((p['authoring'] as Map)['policyFlag'],
          contains('section 6 rule 3'));
      final ids = [
        for (final w in (p['workedExamples'] as List).cast<Map>()) w['id']
      ];
      expect(ids, [for (final e in s['workedExamples'] as List) e['id']]);
      for (final w in (p['workedExamples'] as List).cast<Map>()) {
        expect(w['author'], isNotEmpty);
        expect(w['date'], '2026-12-06');
        expect(w['original'], isTrue);
      }
      expect((s['provenance'] as Map)['sources'], isEmpty);
    });

    test('shares no sentence with any shipped lesson', () {
      List<String> sentences(String raw) => raw
          .split(RegExp(r'(?<=[.:;?!])\s+|\n|"'))
          .map((x) => x.trim().toLowerCase())
          .where((x) => x.split(' ').length >= 6)
          .toList();
      final ours = sentences(File(draftTextPath).readAsStringSync()).toSet();
      final shipped = Directory('assets/lessons')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.en-GB.json'));
      expect(shipped, isNotEmpty);
      for (final f in shipped) {
        final theirs = sentences(f.readAsStringSync()).toSet();
        expect(ours.intersection(theirs), isEmpty, reason: f.path);
      }
    });

    test('carries no C1A placeholder text', () {
      expect(File(draftTextPath).readAsStringSync(),
          isNot(contains(placeholder)));
    });
  });

  group('review pack keeps educator decisions blank', () {
    test('E-1, E-6 and E-8 are unticked and the reviewer record is empty',
        () {
      final pack = File(reviewPackPath).readAsStringSync();
      for (final e in ['E-1', 'E-6', 'E-8']) {
        final row = pack
            .split('\n')
            .firstWhere((l) => l.startsWith('| $e |'), orElse: () => '');
        expect(row, isNotEmpty, reason: e);
        expect('☐'.allMatches(row).length, 3, reason: e);
        expect(row.contains('☑') || row.contains('☒') || row.contains('[x]'),
            isFalse,
            reason: e);
      }
      expect(pack, contains('BLANK — NO DECISION RECORDED'));
      for (final field in [
        'Reviewer name',
        'Role and qualification',
        'Date',
        'Overall decision',
        'Signature',
      ]) {
        expect(pack, contains('| $field | |'), reason: field);
      }
      expect(pack, contains('Educational acceptance: **NO-GO**'));
      expect(pack, contains('Public release: **NO-GO**'));
    });

    test('the pack names the exact draft files under review', () async {
      final pack = File(reviewPackPath).readAsStringSync();
      final (_, availability) =
          draftServices(environment: LessonBuildEnvironment.development);
      final identity = await availability.identityFor(proposedLessonId());
      expect(pack, contains('`${identity!.contentHash}`'),
          reason: 'lesson content hash');
      for (final path in [
        draftStructurePath,
        draftTextPath,
        diagramSpecsPath,
        provenancePath,
      ]) {
        expect(pack, contains(sha256OfFileLf(path)), reason: path);
      }
    });

    test('docs exist', () {
      for (final p in [contentDocPath, accessibilityNotesPath]) {
        expect(File(p).existsSync(), isTrue, reason: p);
      }
    });
  });

  group('historical lessons are unchanged', () {
    final (catalog, development) =
        draftServices(environment: LessonBuildEnvironment.development);
    for (final MapEntry(key: lessonId, value: hash)
        in _historicalHashes.entries) {
      test('$lessonId: same content hash and binds', () async {
        expect((await development.identityFor(lessonId))!.contentHash, hash);
        final lesson = await catalog.load(lessonId, const Locale('en', 'GB'));
        expect(lesson.lessonId, lessonId);
      });
    }

    test('lesson index and availability config bytes unchanged', () {
      expect(sha256OfFileLf(indexAsset), _indexSha256);
      expect(sha256OfFileLf(configAsset), _configSha256);
      expect(jsonDecode(File(indexAsset).readAsStringSync()), isA<Map>());
    });
  });
}
