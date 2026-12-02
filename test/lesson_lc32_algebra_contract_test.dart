import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/algebra_assessment_contract.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';
import 'package:unified_math_tutor/models/lesson/reasoning_structure.dart';
import 'package:unified_math_tutor/services/evidence/lesson_evidence_v3.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';

import 'support/lesson_fixture.dart' show readJson;

/// LC-3.2 preparation, Phase 5: the Algebra assessment data contracts.
/// No question exists; these tests pin the rules the content sprint must
/// follow (structure ids, exact forms, layout-independent identity, the
/// misconception taxonomy, deterministic option order) and prove nothing
/// was switched on.
void main() {
  final registryJson = readJson(algebraStructureRegistryAsset);
  final lesson = readJson('assets/lessons/$algebraLessonId.json');
  final objectiveIds = {
    for (final o in (lesson['objectives'] as List).cast<Map>())
      o['id'] as String
  };

  group('structure registry (PROVISIONAL)', () {
    final registry =
        ReasoningStructureRegistry.bind(registryJson, objectiveIds);

    test('binds under representations version 2, pending review', () {
      expect(registry.representationsVersion, 2);
      expect(registry.reviewStatus, 'pending_educational_review');
      expect(registryJson['approval'], contains('PROVISIONAL'));
      expect(registryJson['approval'], contains('EDUCATOR REVIEW REQUIRED'));
    });

    test('ids match the Dart contract exactly, in order', () {
      expect([for (final s in registry.structures) s.structureId],
          [for (final s in AlgebraStructures.all) s.id]);
      for (final s in AlgebraStructures.all) {
        expect(registry.structure(s.id)!.objectiveId, s.objectiveId);
      }
    });

    test('every assessed objective has exactly 3 structures, 1+ typed', () {
      for (final o in AlgebraObjectives.assessed) {
        final ours = AlgebraStructures.all.where((s) => s.objectiveId == o);
        expect(registry.forObjective(o), hasLength(3), reason: o);
        expect(ours, hasLength(3), reason: o);
        expect(ours.where((s) => s.typedCapable), isNotEmpty, reason: o);
      }
      expect(
          registry.forObjective(AlgebraObjectives.inverseOperations), isEmpty,
          reason: 'supporting objective (D-3)');
    });

    test('policy 3 thresholds are untouched', () {
      expect(LessonEvidencePolicy3Snapshot.values, (3, 1, 2, 4, 3));
    });

    test('steps come from the closed vocabulary', () {
      for (final s in registry.structures) {
        expect(algebraReasoningSteps.containsAll(s.requiredSteps), isTrue,
            reason: s.structureId);
      }
    });

    test('every structure names its educator decisions', () {
      for (final s in AlgebraStructures.all) {
        expect(s.decisions, isNotEmpty, reason: s.id);
      }
    });

    test('nothing uses the registry and the lesson has no assessment yet', () {
      expect(lesson.containsKey('assessment'), isFalse);
      expect(lesson.containsKey('practice'), isFalse);
      final packs = Directory('assets/lessons')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .where(
              (f) => f.readAsStringSync().contains('ks3_algebra_structures'));
      expect(packs, isEmpty, reason: 'no pack references the registry');
      expect(File(algebraStructureRegistryAsset).existsSync(), isTrue);
      expect(File('assets/lessons/$algebraPackId.json').existsSync(), isFalse);
    });
  });

  group('equation forms (exact)', () {
    test('every solution satisfies its equation, over a parameter grid', () {
      var checked = 0;
      for (final form in AlgebraForm.values.where((f) => f.isEquation)) {
        for (var a = 1; a <= 6; a++) {
          for (var b = -6; b <= 12; b++) {
            for (var c = -12; c <= 30; c += 3) {
              final p = {
                'a': a,
                'b': b,
                if (form.parameters.contains('c')) 'c': c
              };
              final x = form.answer(p);
              if (x == null) continue;
              checked++;
              expect(form.satisfiedBy(p, x), isTrue, reason: '$form $p');
              expect(form.satisfiedBy(p, x + 1), isFalse,
                  reason: 'unique solution: $form $p');
            }
          }
        }
      }
      expect(checked, greaterThan(1000));
    });

    test('non-whole solutions and degenerate parameters are rejected', () {
      expect(AlgebraForm.coefficient.answer({'a': 4, 'b': 10}), isNull,
          reason: 'x = 5/2 (D-7)');
      expect(AlgebraForm.coefficient.answer({'a': 1, 'b': 10}), isNull,
          reason: 'coefficient 1 is not a two-sided method');
      expect(AlgebraForm.divisor.answer({'a': 0, 'b': 3}), isNull);
      expect(
          AlgebraForm.coefficientPlus.answer({'a': 3, 'b': 0, 'c': 9}), isNull,
          reason: 'the sign lives in the form, constants are at least 1');
      expect(AlgebraForm.bracketPlus.answer({'a': 4, 'b': 2, 'c': 21}), isNull);
    });

    test('the lesson worked-example numbers recompute', () {
      expect(AlgebraForm.addConst.answer({'a': 9, 'b': 4}), -5); // WE3
      expect(AlgebraForm.coefficientMinus.answer({'a': 5, 'b': 3, 'c': 27}), 6);
      expect(AlgebraForm.coefficientPlus.answer({'a': 4, 'b': 8, 'c': 8}), 0);
      expect(AlgebraForm.bracketPlus.answer({'a': 4, 'b': 2, 'c': 20}), 3);
      expect(AlgebraForm.evalPlus.answer({'a': 3, 'b': 2, 'at': -2}), -4);
      expect(AlgebraForm.boxPlus.answer({'a': 17, 'b': 12, 'c': 9}), 4); // WE1
    });

    test('check maps carry exactly the form parameters and an allowed letter',
        () {
      final c = algebraCheck(
          AlgebraForm.bracketMinus, {'a': 4, 'b': 2, 'c': 12},
          variable: 'n');
      expect(c, {
        'kind': 'solve_two_step',
        'form': 'a(x-b)=c',
        'a': 4,
        'b': 2,
        'c': 12,
        'variable': 'n',
      });
      expect(() => algebraCheck(AlgebraForm.addConst, {'a': 1}),
          throwsArgumentError);
      expect(
          () => algebraCheck(AlgebraForm.addConst, {'a': 1, 'b': 2},
              variable: 'o'),
          throwsArgumentError,
          reason: 'D-19: never o, l, i or s');
    });
  });

  group('layout-independent identity (E-4)', () {
    final samples = <(AlgebraForm, Map<String, int>)>[
      (AlgebraForm.addConst, {'a': 9, 'b': -4}),
      (AlgebraForm.subConst, {'a': 6, 'b': 11}),
      (AlgebraForm.coefficient, {'a': 3, 'b': -21}),
      (AlgebraForm.divisor, {'a': 5, 'b': -3}),
      (AlgebraForm.coefficientPlus, {'a': 2, 'b': 7, 'c': -3}),
      (AlgebraForm.coefficientMinus, {'a': 6, 'b': 4, 'c': 20}),
      (AlgebraForm.divisorPlus, {'a': 4, 'b': 9, 'c': 6}),
      (AlgebraForm.divisorMinus, {'a': 3, 'b': 2, 'c': -5}),
      (AlgebraForm.bracketPlus, {'a': 3, 'b': 5, 'c': 6}),
      (AlgebraForm.bracketMinus, {'a': 2, 'b': 7, 'c': -4}),
    ];

    test('every layout and letter parses back to the same form and numbers',
        () {
      for (final (form, p) in samples) {
        for (final layout in AlgebraLayout.all) {
          if (layout.constantFirst && !form.supportsConstantFirst) continue;
          for (final v in algebraVariableLetters) {
            final text =
                algebraEquationText(form, p, variable: v, layout: layout);
            final parsed = parseAlgebraEquation(text);
            expect(parsed, isNotNull, reason: text);
            expect(parsed!.form, form, reason: text);
            expect(parsed.params, p, reason: text);
            expect(parsed.variable, v, reason: text);
          }
        }
      }
    });

    test('exposure key and content id ignore the letter and the layout', () {
      for (final (form, p) in samples) {
        final keys = {
          for (final v in algebraVariableLetters)
            lessonExposureKey(algebraCheck(form, p, variable: v), const []),
        };
        final ids = {
          for (final v in algebraVariableLetters)
            lessonMathContentId(algebraCheck(form, p, variable: v)),
        };
        expect(keys, hasLength(1), reason: '$form');
        expect(ids, hasLength(1), reason: '$form');
        expect(keys.single, isNot(contains('variable')));
      }
    });

    test('different numbers or options make a different key', () {
      final a = algebraCheck(AlgebraForm.addConst, {'a': 9, 'b': -4});
      final b = algebraCheck(AlgebraForm.addConst, {'a': 9, 'b': -3});
      expect(lessonExposureKey(a, const []),
          isNot(lessonExposureKey(b, const [])));
      expect(lessonExposureKey(a, ['−13', '−5', '5']),
          isNot(lessonExposureKey(a, const [])));
      expect(lessonMathContentId(a), lessonMathContentId(a));
      expect(lessonMathContentId(a), isNot(lessonMathContentId(b)));
    });

    test('Ratio exposure keys are unchanged', () {
      final pack = readJson('assets/lessons/lc2_ks3_ratio_assessment.json');
      final items = (pack['items'] as List).cast<Map<String, dynamic>>();
      expect(items, hasLength(62));
      for (final i in items) {
        final options = [
          for (final o
              in ((i['answer'] as Map)['options'] as List? ?? const []))
            (o as Map)['value'] as String
        ];
        final check = (i['check'] as Map).cast<String, dynamic>();
        expect(check.keys.toSet().intersection(lessonPresentationCheckKeys),
            isEmpty);
        expect(lessonExposureKey(check, options), i['exposureKey'],
            reason: i['id'] as String);
      }
    });

    test('displayed text follows the notation (D-8)', () {
      final text = algebraEquationText(
          AlgebraForm.coefficientMinus, {'a': 6, 'b': 4, 'c': -20});
      expect(text, '6x − 4 = ${lessonMinusSign}20');
      expect(text, isNot(contains('-')), reason: 'U+2212 only');
      expect(
          algebraEquationText(AlgebraForm.divisor, {'a': 5, 'b': 3},
              variable: 'n', layout: const AlgebraLayout(sidesSwapped: true)),
          '3 = n ÷ 5');
      expect(
          algebraEquationSpoken(
              AlgebraForm.bracketMinus, {'a': 2, 'b': 7, 'c': -4}),
          '2 times, open bracket, x minus 7, close bracket equals negative 4');
      expect(
          algebraEquationSpoken(
              AlgebraForm.coefficientPlus, {'a': 5, 'b': 3, 'c': 27}),
          '5 x plus 3 equals 27');
      expect(
          () => algebraEquationText(AlgebraForm.subConst, {'a': 1, 'b': 2},
              layout: const AlgebraLayout(constantFirst: true)),
          throwsArgumentError,
          reason: 'x − a does not commute');
    });
  });

  group('misconception taxonomy', () {
    test('labels are unique and closed', () {
      final wires = [for (final m in AlgebraMisconception.values) m.wireValue];
      expect(wires.toSet(), hasLength(wires.length));
      for (final w in wires) {
        expect(AlgebraMisconception.tryParse(w)!.wireValue, w);
      }
      expect(AlgebraMisconception.tryParse('answer_plus_one'), isNull);
    });

    test('computed labels give a wrong whole number, or nothing', () {
      final grid = <(AlgebraForm, Map<String, int>)>[
        for (final form in AlgebraForm.values)
          for (var a = 2; a <= 5; a++)
            for (var b = 1; b <= 9; b += 2)
              for (final x in [-7, 0, 3, 8])
                (
                  form,
                  {
                    'a': a,
                    'b': b,
                    if (form.parameters.contains('c')) 'c': x * 6,
                    if (form.parameters.contains('at')) 'at': x,
                  }
                ),
      ];
      var used = 0;
      for (final (form, p) in grid) {
        final answer = form.answer(p);
        if (answer == null) continue;
        for (final m in AlgebraMisconception.values) {
          final v = m.formula(form, p);
          if (!m.isComputed) {
            expect(v, isNull, reason: '${m.wireValue} is choice-only');
          }
          if (v == null || v == answer) continue;
          used++;
        }
      }
      expect(used, greaterThan(500));
    });

    test('the formulas match the planned errors', () {
      int? f(AlgebraMisconception m, AlgebraForm form, Map<String, int> p) =>
          m.formula(form, p);
      // 2x + 5 = 17 style.
      const two = {'a': 2, 'b': 5, 'c': 17};
      expect(AlgebraForm.coefficientPlus.answer(two), 6);
      expect(
          f(AlgebraMisconception.stoppedAfterOneStep,
              AlgebraForm.coefficientPlus, two),
          12);
      expect(
          f(AlgebraMisconception.wrongInverseForConstant,
              AlgebraForm.coefficientPlus, two),
          11);
      expect(
          f(AlgebraMisconception.undidInWrongOrder, AlgebraForm.coefficientPlus,
              two),
          isNull,
          reason: '17 ÷ 2');
      // x + 9 = 4.
      expect(
          f(AlgebraMisconception.sameOperationNotInverse, AlgebraForm.addConst,
              {'a': 9, 'b': 4}),
          13);
      expect(
          f(AlgebraMisconception.signError, AlgebraForm.addConst,
              {'a': 9, 'b': 4}),
          5);
      expect(
          f(AlgebraMisconception.signError, AlgebraForm.addConst,
              {'a': 4, 'b': 4}),
          isNull,
          reason: 'zero has no opposite');
      // 3x + 2 at x = 4 and x = −2.
      expect(
          f(AlgebraMisconception.substitutedAsDigits, AlgebraForm.evalPlus,
              {'a': 3, 'b': 2, 'at': 4}),
          36);
      expect(
          f(AlgebraMisconception.negativeSubstitutionSign, AlgebraForm.evalPlus,
              {'a': 3, 'b': 2, 'at': -2}),
          8);
      // 17 + □ = 12 + 9.
      expect(
          f(AlgebraMisconception.equalsMeansAnswer, AlgebraForm.boxPlus,
              {'a': 17, 'b': 12, 'c': 9}),
          21);
      expect(
          f(AlgebraMisconception.runningTotal, AlgebraForm.boxPlus,
              {'a': 17, 'b': 12, 'c': 9}),
          29);
    });

    test('the bracket has one label for "divide one term / wrong order"', () {
      const p = {'a': 3, 'b': 2, 'c': 21};
      expect(
          AlgebraMisconception.undidInWrongOrder
              .formula(AlgebraForm.bracketPlus, p),
          isNull);
      expect(
          AlgebraMisconception.dividedOneTermOnly
              .formula(AlgebraForm.bracketPlus, p),
          isNull,
          reason: '(21 − 2) ÷ 3 is not whole');
      expect(
          AlgebraMisconception.dividedOneTermOnly
              .formula(AlgebraForm.bracketPlus, {'a': 3, 'b': 3, 'c': 21}),
          6);
    });
  });

  group('option order (E-5)', () {
    final items = <AlgebraOrderItem>[
      for (var i = 0; i < 36; i++)
        (
          id: 'synthetic.item_$i',
          exposureKey: 'synthetic:{n=$i}',
          optionCount: i % 5 == 0 ? 3 : 4,
          correctIndex: i % 3,
        ),
    ];

    test('salt search is deterministic and finds a balanced salt', () {
      final salt = algebraFirstBalancedSalt(items);
      expect(salt, isNotNull);
      expect(salt, startsWith(algebraOptionOrderSaltPrefix));
      expect(algebraFirstBalancedSalt(items), salt);
      final counts = algebraCorrectPositionCounts(salt!, items);
      expect(algebraOptionOrderBalanced(counts), isTrue);
      expect(counts.values.expand((c) => c).fold(0, (a, b) => a + b), 36);
    });

    test('order uses the existing seeded_shuffle_v1 method', () {
      final i = items.first;
      expect(lessonSeededOptionOrder('s', i.id, i.exposureKey, i.optionCount),
          lessonSeededOptionOrder('s', i.id, i.exposureKey, i.optionCount));
      expect(LessonOptionOrderMethod.parse('seeded_shuffle_v1'),
          LessonOptionOrderMethod.seededShuffleV1);
    });
  });

  test('bracket items need a bracket worked example first (Phase 6)', () {
    // Never assess untaught content: an item on the bracket structure may
    // exist only once the lesson has a worked example of a(x ± b) = c.
    final text = readJson('assets/lessons/$algebraLessonId.en-GB.json');
    final examples = (text['workedExamples'] as Map).values.cast<Map>();
    final hasBracketExample = examples.any(
        (e) => RegExp(r'\d\([a-z] [+−] \d+\)').hasMatch('${e['problem']}'));
    final usesBracket = Directory('assets/lessons')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .where((f) => !f.path.endsWith('ks3_algebra_structures.json'))
        .any(
            (f) => f.readAsStringSync().contains(AlgebraStructures.bracket.id));
    expect(hasBracketExample, isFalse,
        reason: 'LC-3.1 teaches the bracket in section text only (D-12d)');
    expect(usesBracket, isFalse,
        reason: 'no bracket item until a bracket worked example exists');
  });

  group('lesson gating', () {
    test('production allows no lesson; Algebra is dev/UAT only', () {
      final config = readJson('assets/config/lesson_availability.json');
      final envs = config['environments'] as Map;
      expect((envs['production'] as Map)['enabledLessons'], isEmpty);
      expect((envs['production'] as Map)['allowPendingReview'], isFalse);
      for (final e in ['development', 'uat']) {
        expect((envs[e] as Map)['enabledLessons'], contains(algebraLessonId));
      }
      final approvals =
          jsonDecode(File('assets/lessons/approvals.json').readAsStringSync());
      expect(jsonEncode(approvals), isNot(contains(algebraLessonId)));
    });

    test('production denies the Algebra lesson', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final production = LessonAvailabilityService(
          environment: LessonBuildEnvironment.production);
      expect(
          (await production.decisionFor(algebraLessonId)).available, isFalse);
      final loaded = await LessonCatalogService.instance
          .load(algebraLessonId, const Locale('en', 'GB'));
      expect(loaded.hasQuestions, isFalse);
      expect(loaded, isA<Lesson>());
    });
  });
}

/// The policy-3 thresholds, read from the engine, as one tuple.
abstract final class LessonEvidencePolicy3Snapshot {
  static (int, int, int, int, int) get values => (
        LessonEvidencePolicy3.minStructures,
        LessonEvidencePolicy3.minTypedStructures,
        LessonEvidencePolicy3.minSessions,
        LessonEvidencePolicy3.recentWindow,
        LessonEvidencePolicy3.minRecentCorrect,
      );
}
