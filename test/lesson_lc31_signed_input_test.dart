import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';
import 'package:unified_math_tutor/models/lesson/reasoning_structure.dart';

import 'support/lesson_fixture.dart';
import 'support/signed_input_fixture.dart';

/// LC-3.1 decision D-1: the additive `signed_integer` answer format, its
/// marking and sign-entry helpers, the binder contract, the versioned
/// representation list (D-2), and proof that Ratio's positive-only
/// `integer` contract and stored-record vocabulary did not change.
void main() {
  LessonTypedMark mark(String input, int expected, {String? variable}) =>
      markSignedIntegerAnswer(input, expected, variable: variable);

  void expectCorrect(String input, int expected,
      {String? detail, String? variable}) {
    final m = mark(input, expected, variable: variable);
    expect(m.outcome, LessonAnswerOutcome.correct, reason: '"$input"');
    expect(m.detail, detail, reason: '"$input"');
  }

  void expectNotMarked(String input, LessonAnswerOutcome outcome,
      {int expected = -5, String? variable}) {
    final m = mark(input, expected, variable: variable);
    expect(m.outcome, outcome, reason: '"$input"');
    expect(m.outcome.isMarked, isFalse, reason: '"$input" is never recorded');
  }

  group('markSignedIntegerAnswer', () {
    test('positive whole numbers', () {
      expectCorrect('7', 7);
      expectCorrect(' 7 ', 7);
      expectCorrect('+7', 7);
      expectCorrect('1,000', 1000, detail: 'equivalent_form');
    });

    test('negative whole numbers with every accepted minus sign', () {
      for (final input in [
        '-5',
        '${minus}5',
        '‒5', // figure dash
        '–5', // en dash (autocorrect)
        '﹣5', // small hyphen-minus
        '－5', // full-width hyphen-minus
        '- 5',
        '$minus 5',
        '  -5  ',
      ]) {
        expectCorrect(input, -5);
      }
    });

    test('zero is an ordinary answer, and -0 equals 0', () {
      expectCorrect('0', 0);
      expectCorrect('-0', 0);
      expectCorrect('${minus}0', 0);
      expectCorrect('0.0', 0, detail: 'equivalent_form');
      final wrong = mark('3', 0);
      expect(wrong.outcome, LessonAnswerOutcome.incorrect);
      expect(wrong.detail, isNull, reason: 'no opposite sign of zero');
    });

    test('equivalent forms of the value are correct', () {
      expectCorrect('-10/2', -5, detail: 'equivalent_form');
      expectCorrect('${minus}5.0', -5, detail: 'equivalent_form');
      expectCorrect('12/2', 6, detail: 'equivalent_form');
    });

    test('a valid but wrong number is marked incorrect (an attempt)', () {
      final opposite = mark('5', -5);
      expect(opposite.outcome, LessonAnswerOutcome.incorrect);
      expect(opposite.outcome.isMarked, isTrue);
      expect(opposite.detail, 'opposite_sign');
      expect(mark('${minus}6', 6).detail, 'opposite_sign');
      final other = mark('-4', -5);
      expect(other.outcome, LessonAnswerOutcome.incorrect);
      expect(other.detail, isNull);
      final decimal = mark('-5.5', -5);
      expect(decimal.outcome, LessonAnswerOutcome.incorrect);
      expect(decimal.detail, 'non_integer');
      for (final d in [opposite.detail, decimal.detail]) {
        expect(lessonTypedDetails, contains(d));
      }
    });

    test('nothing typed is empty, not marked', () {
      expectNotMarked('', LessonAnswerOutcome.empty);
      expectNotMarked('   ', LessonAnswerOutcome.empty);
    });

    test('malformed input is invalid and never recorded', () {
      for (final input in [
        'abc',
        '-',
        minus,
        '5-',
        '--5',
        '$minus${minus}5',
        '+-5',
        '-+5',
        '—5', // em dash is not a minus sign
        '5 $minus 3',
        '5${minus}3',
        '3,5',
        '1/0',
        '-5 cm',
        '£5',
        '-£5',
        'x = -5', // no variable declared
        '1234567890',
      ]) {
        expectNotMarked(input, LessonAnswerOutcome.invalid);
      }
    });

    test('a declared variable may lead the answer', () {
      expectCorrect('x = -5', -5, variable: 'x');
      expectCorrect('x=${minus}5', -5, variable: 'x');
      expectCorrect('x = 0', 0, variable: 'x');
      expectNotMarked('y = -5', LessonAnswerOutcome.invalid, variable: 'x');
      expectNotMarked('x = ', LessonAnswerOutcome.invalid, variable: 'x');
    });
  });

  group('sign entry without a minus key', () {
    test('toggleLeadingMinus adds and removes one leading minus', () {
      expect(toggleLeadingMinus(''), minus);
      expect(toggleLeadingMinus('5'), '${minus}5');
      expect(toggleLeadingMinus('  5'), '${minus}5');
      expect(toggleLeadingMinus('${minus}5'), '5');
      expect(toggleLeadingMinus('-5'), '5');
      expect(toggleLeadingMinus('–5'), '5');
      expect(toggleLeadingMinus('$minus 5'), '5');
      expect(toggleLeadingMinus('+5'), '${minus}5');
      expect(toggleLeadingMinus(toggleLeadingMinus('12')), '12');
    });

    test('the toggled text marks as the intended number', () {
      expectCorrect(toggleLeadingMinus('5'), -5);
      expectCorrect(toggleLeadingMinus(toggleLeadingMinus('5')), 5);
    });

    test('hasLeadingMinus recognises every accepted sign', () {
      for (final sign in lessonMinusSignVariants) {
        expect(hasLeadingMinus('${sign}3'), isTrue, reason: sign);
      }
      expect(hasLeadingMinus('3'), isFalse);
      expect(hasLeadingMinus('+3'), isFalse);
      expect(hasLeadingMinus('—3'), isFalse);
    });

    test('the inserted sign is the mathematical minus U+2212', () {
      expect(lessonMinusSign, '−');
      expect(lessonMinusSignVariants, contains('-'));
    });
  });

  group('binder contract', () {
    Lesson fixtureLesson() =>
        Lesson.bind(signedLessonStructure(), signedLessonText());

    LessonAssessmentPack bindPack(
        [void Function(Map<String, dynamic> s, Map<String, dynamic> t)?
            mutate]) {
      final s = signedPackStructure();
      final t = signedPackText();
      mutate?.call(s, t);
      return LessonAssessmentPack.bind(s, t, fixtureLesson());
    }

    Map<String, dynamic> item(Map<String, dynamic> s, String short) =>
        (s['items'] as List)
            .cast<Map<String, dynamic>>()
            .firstWhere((i) => i['id'] == '$signedPackId.$short');

    test('signed items accept negative and zero answers', () {
      final pack = bindPack();
      final neg = pack.item('$signedPackId.negative')!;
      final zero = pack.item('$signedPackId.zero')!;
      expect(neg.format, LessonAnswerFormat.signedInteger);
      expect(neg.format.wireValue, 'signed_integer');
      expect(neg.format.isConstructedResponse, isTrue);
      expect(neg.integerAnswer, -4);
      expect(zero.integerAnswer, 0);
      expect(neg.answerValue, '-4');
      expect(neg.markTyped('${minus}4'), LessonAnswerOutcome.correct);
      expect(neg.markTyped('n = -4'), LessonAnswerOutcome.correct,
          reason: 'the item declares its variable');
      expect(neg.markTypedDetailed('4').detail, 'opposite_sign');
      expect(zero.markTyped('0'), LessonAnswerOutcome.correct);
      expect(zero.markTyped('x = 0'), LessonAnswerOutcome.invalid,
          reason: 'no variable declared on this item');
    });

    test('the integer format still rejects zero and negatives', () {
      for (final value in [0, -4]) {
        expect(
            () => bindPack((s, _) {
                  item(s, 'negative')
                    ..['format'] = 'integer'
                    ..['answer'] = {'value': value}
                    ..['check'] = {'kind': 'fixture_type_number'};
                }),
            throwsFormatException,
            reason: 'integer $value');
      }
    });

    test('malformed signed items fail to bind', () {
      final mutations = <String, void Function(Map<String, dynamic>)>{
        'no value': (i) => i['answer'] = <String, dynamic>{},
        'non-integer value': (i) => i['answer'] = {'value': -4.5},
        'string value': (i) => i['answer'] = {'value': '-4'},
        'ten digits': (i) => i['answer'] = {'value': -1234567890},
        'currency': (i) =>
            i['check'] = {'kind': 'fixture_type_number', 'currency': '£'},
        'two-letter variable': (i) =>
            i['check'] = {'kind': 'fixture_type_number', 'variable': 'xy'},
      };
      for (final MapEntry(key: name, value: mutate) in mutations.entries) {
        expect(() => bindPack((s, _) => mutate(item(s, 'negative'))),
            throwsFormatException,
            reason: name);
      }
      expect(
          () => bindPack((_, t) {
                ((t['items'] as Map)['$signedPackId.negative'] as Map)
                  ..['acceptedUnits'] = ['cm']
                  ..['inputHint'] = 'cm'
                  ..['invalidAnswerHint'] = 'cm';
              }),
          throwsFormatException,
          reason: 'units are for the positive integer format only');
    });

    test('no item may assess a supporting objective (D-3)', () {
      expect(
          () => bindPack(
              (s, _) => item(s, 'zero')['objectiveId'] = 'fixture.supporting'),
          throwsFormatException);
    });

    test('new representations validate on items', () {
      final pack = bindPack();
      expect(
          pack.item('$signedPackId.negative')!.representation, 'balance_model');
      expect(
          pack.item('$signedPackId.zero')!.representation, 'function_machine');
      expect(
          () => bindPack(
              (s, _) => item(s, 'zero')['representation'] = 'abacus_model'),
          throwsFormatException);
    });
  });

  group('representation registry (D-2)', () {
    test('version 2 adds exactly balance_model and function_machine', () {
      final v1 = lessonItemRepresentationsByVersion[1]!;
      final v2 = lessonItemRepresentationsByVersion[2]!;
      expect(lessonItemRepresentationsVersion, 2);
      expect(v2.containsAll(v1), isTrue, reason: 'additive only');
      expect(v2.difference(v1), {'balance_model', 'function_machine'});
      expect(lessonItemRepresentations,
          lessonItemRepresentationsByVersion[lessonItemRepresentationsVersion]);
      expect(v1, {
        'bare_symbolic',
        'text_context',
        'ratio_table',
        'bar_model',
        'diagram',
        'counters_visual',
      });
    });

    Map<String, dynamic> registry(Object? version, List<String> reps) => {
          'registryVersion': 1,
          if (version != null) 'representationsVersion': version,
          'reviewStatus': 'pending_educational_review',
          'representations': reps,
          'structures': [
            {
              'structureId': 'fixture.signed.one',
              'objectiveId': 'fixture.signed',
              'method': 'Fixture method.',
              'requiredSteps': ['read_number'],
            },
          ],
        };

    test('a registry is validated against the version it declares', () {
      final ids = {'fixture.signed'};
      final v2 = ReasoningStructureRegistry.bind(
          registry(2, ['bare_symbolic', 'balance_model']), ids);
      expect(v2.representationsVersion, 2);
      expect(
          () => ReasoningStructureRegistry.bind(
              registry(null, ['balance_model']), ids),
          throwsFormatException,
          reason: 'absent means version 1, which has no balance_model');
      expect(
          () => ReasoningStructureRegistry.bind(
              registry(3, ['bare_symbolic']), ids),
          throwsFormatException,
          reason: 'unknown version');
      expect(
          () => ReasoningStructureRegistry.bind(
              registry('2', ['bare_symbolic']), ids),
          throwsFormatException);
    });

    test('the Ratio registry still validates, as version 1', () {
      final lesson = bindRatioLessonOnly();
      final reg = bindRatioRegistry(lesson);
      expect(reg.representationsVersion, 1);
      expect(readJson(ratioRegistryAsset).containsKey('representationsVersion'),
          isFalse,
          reason: 'the Ratio asset is unchanged');
      final pack = bindRatioLesson().assessment!;
      for (final i in pack.items) {
        expect(
            lessonItemRepresentationsByVersion[1], contains(i.representation),
            reason: i.id);
      }
    });
  });

  group('Ratio and stored records unchanged', () {
    test('Ratio items use only the original formats', () {
      final pack = bindRatioLesson().assessment!;
      expect(pack.items, hasLength(62));
      expect({
        for (final i in pack.items) i.format
      }, {
        LessonAnswerFormat.multipleChoice,
        LessonAnswerFormat.integer,
        LessonAnswerFormat.ratio,
      });
      for (final i in pack.items) {
        if (i.format == LessonAnswerFormat.integer) {
          expect(i.integerAnswer, greaterThan(0), reason: i.id);
        }
      }
    });

    test('integer marking is exactly as before', () {
      expect(markIntegerAnswer('12', 12).outcome, LessonAnswerOutcome.correct);
      final neg = markIntegerAnswer('-12', 12);
      expect(neg.outcome, LessonAnswerOutcome.incorrect);
      expect(neg.detail, 'negative');
      expect(markIntegerAnswer('${minus}12', 12).detail, 'negative');
      expect(markIntegerAnswer('0', 12).detail, 'zero');
      // The new dash variants belong to signed_integer only.
      expect(markIntegerAnswer('–12', 12).outcome, LessonAnswerOutcome.invalid);
      expect(markIntegerAnswer('12 g', 12, units: ['g']).outcome,
          LessonAnswerOutcome.correct);
      expect(markIntegerAnswer('£35', 35).outcome, LessonAnswerOutcome.correct);
    });

    test('ratio marking is exactly as before', () {
      expect(checkRatioAnswer('3:4', [3, 4], RatioAcceptance.simplest),
          LessonAnswerOutcome.correct);
      expect(markRatioAnswer('-3:4', [3, 4], RatioAcceptance.equivalent).detail,
          'negative_part');
    });

    test('input contract and the stored detail vocabulary are kept', () {
      expect(lessonInputContractVersion, 2);
      expect(
          lessonTypedDetails.containsAll({
            'equivalent_not_simplest',
            'non_integer',
            'negative',
            'zero',
            'equivalent_form',
            'non_whole_parts',
            'zero_part',
            'negative_part',
          }),
          isTrue);
      expect(LessonAnswerFormat.parse('integer'), LessonAnswerFormat.integer);
      expect(LessonAnswerFormat.parse('ratio'), LessonAnswerFormat.ratio);
      expect(
          LessonAnswerFormat.parse('mcq'), LessonAnswerFormat.multipleChoice);
      expect(LessonAnswerFormat.parse('signed_integer'),
          LessonAnswerFormat.signedInteger);
    });
  });

  group('lesson model (additive fields)', () {
    test('a lesson without practice binds; one with practice text does not',
        () {
      final l = Lesson.bind(signedLessonStructure(), signedLessonText());
      expect(l.practice, isNull);
      expect(l.hasQuestions, isFalse);
      expect(
          () => Lesson.bind(signedLessonStructure(),
              {...signedLessonText(), 'practiceEvidenceScope': 'Orphan.'}),
          throwsFormatException);
    });

    test('an unknown objective role or representation fails', () {
      final s = signedLessonStructure();
      ((s['objectives'] as List).first as Map)['role'] = 'optional';
      expect(() => Lesson.bind(s, signedLessonText()), throwsFormatException);
    });

    test('the Ratio lesson still binds with practice and assessed roles', () {
      final l = bindRatioLesson();
      expect(l.practice, isNotNull);
      expect(l.hasQuestions, isTrue);
      expect({for (final o in l.objectives) o.role},
          {LessonObjectiveRole.assessed});
    });
  });
}
