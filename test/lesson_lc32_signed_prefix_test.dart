import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';

import 'support/lesson_fixture.dart';
import 'support/signed_input_fixture.dart';

/// LC-3.2 preparation, E-1/E-2: the question's letter may lead a signed
/// answer in either case; a wrong letter, or a letter on a value question,
/// is explained with a specific correction and never marked or recorded.
/// Everything LC-3.1 accepted or rejected is unchanged, and so is Ratio.
void main() {
  LessonTypedMark mark(String input, int expected, {String? variable}) =>
      markSignedIntegerAnswer(input, expected, variable: variable);

  group('variable prefix (E-1)', () {
    test('the question letter is accepted in either case', () {
      for (final input in [
        'x = -5',
        'X = -5',
        'x=${minus}5',
        'X=${minus}5',
        '  X  =  -5 ',
        'x = – 5',
      ]) {
        final m = mark(input, -5, variable: 'x');
        expect(m.outcome, LessonAnswerOutcome.correct, reason: input);
        expect(m.detail, isNull, reason: input);
        expect(m.guidance, isNull, reason: input);
      }
      expect(mark('N = 12', 12, variable: 'n').outcome,
          LessonAnswerOutcome.correct);
    });

    test('an unprefixed value is always allowed', () {
      expect(
          mark('-5', -5, variable: 'x').outcome, LessonAnswerOutcome.correct);
      expect(mark('${minus}5', -5).outcome, LessonAnswerOutcome.correct);
    });

    test('zero and negatives parse with and without the prefix', () {
      for (final (input, expected) in [
        ('x = 0', 0),
        ('X = -0', 0),
        ('0', 0),
        ('x = ${minus}17', -17),
        ('-17', -17),
      ]) {
        expect(mark(input, expected, variable: 'x').outcome,
            LessonAnswerOutcome.correct,
            reason: input);
      }
    });

    test('a valid wrong number after the prefix is a marked attempt', () {
      final opposite = mark('X = 5', -5, variable: 'x');
      expect(opposite.outcome, LessonAnswerOutcome.incorrect);
      expect(opposite.detail, 'opposite_sign');
      expect(opposite.guidance, isNull);
      final other = mark('x = 3', -5, variable: 'x');
      expect(other.outcome, LessonAnswerOutcome.incorrect);
      expect(other.outcome.isMarked, isTrue);
    });
  });

  group('specific corrections (E-2)', () {
    test('a different letter is not read, with wrongVariable guidance', () {
      for (final input in ['y = -5', 'Y = -5', 'n=-5', 'a = 0']) {
        final m = mark(input, -5, variable: 'x');
        expect(m.outcome, LessonAnswerOutcome.invalid, reason: input);
        expect(m.outcome.isMarked, isFalse, reason: input);
        expect(m.guidance, LessonInputGuidance.wrongVariable, reason: input);
        expect(m.detail, isNull, reason: input);
      }
    });

    test('a letter on a value question gets noVariableExpected', () {
      for (final input in ['x = -5', 'X=-5', 'y = 4']) {
        final m = mark(input, -5);
        expect(m.outcome, LessonAnswerOutcome.invalid, reason: input);
        expect(m.guidance, LessonInputGuidance.noVariableExpected,
            reason: input);
      }
    });

    test('other unreadable input has no specific guidance', () {
      for (final input in [
        '--4',
        '—5',
        '5−',
        'x',
        'x = ',
        'x = = 5',
        'xy = 5',
        '5 = x',
        'five',
      ]) {
        final m = mark(input, -5, variable: 'x');
        expect(m.outcome, LessonAnswerOutcome.invalid, reason: input);
        expect(m.guidance, isNull, reason: input);
      }
      expect(mark('', -5, variable: 'x').outcome, LessonAnswerOutcome.empty);
    });
  });

  test('LC-3.1 inputs keep their outcomes and details', () {
    // (input, expected, variable, outcome, detail) as LC-3.1 recorded them.
    const table = <(String, int, String?, LessonAnswerOutcome, String?)>[
      ('-5', -5, null, LessonAnswerOutcome.correct, null),
      ('$minus 5', -5, null, LessonAnswerOutcome.correct, null),
      ('+7', 7, null, LessonAnswerOutcome.correct, null),
      ('1,000', 1000, null, LessonAnswerOutcome.correct, 'equivalent_form'),
      ('-5.0', -5, null, LessonAnswerOutcome.correct, 'equivalent_form'),
      ('-10/2', -5, null, LessonAnswerOutcome.correct, 'equivalent_form'),
      ('5', -5, null, LessonAnswerOutcome.incorrect, 'opposite_sign'),
      ('2.5', -5, null, LessonAnswerOutcome.incorrect, 'non_integer'),
      ('3', 0, null, LessonAnswerOutcome.incorrect, null),
      ('x = -5', -5, 'x', LessonAnswerOutcome.correct, null),
      ('y = -5', -5, 'x', LessonAnswerOutcome.invalid, null),
      ('x = -5', -5, null, LessonAnswerOutcome.invalid, null),
      ('--4', -4, null, LessonAnswerOutcome.invalid, null),
      ('£5', 5, null, LessonAnswerOutcome.invalid, null),
    ];
    for (final (input, expected, variable, outcome, detail) in table) {
      final m = mark(input, expected, variable: variable);
      expect(m.outcome, outcome, reason: input);
      expect(m.detail, detail, reason: input);
    }
  });

  test('Ratio answer contracts are unchanged', () {
    final integer = <(String, LessonAnswerOutcome, String?)>[
      ('12', LessonAnswerOutcome.correct, null),
      ('-12', LessonAnswerOutcome.incorrect, 'negative'),
      ('0', LessonAnswerOutcome.incorrect, 'zero'),
      ('x = 12', LessonAnswerOutcome.invalid, null),
      ('12.0', LessonAnswerOutcome.correct, 'equivalent_form'),
    ];
    for (final (input, outcome, detail) in integer) {
      final m = markIntegerAnswer(input, 12);
      expect(m.outcome, outcome, reason: input);
      expect(m.detail, detail, reason: input);
      expect(m.guidance, isNull, reason: 'integer never gives guidance');
    }
    expect(markRatioAnswer('3:4', [3, 4], RatioAcceptance.simplest).outcome,
        LessonAnswerOutcome.correct);
    expect(markRatioAnswer('6:8', [3, 4], RatioAcceptance.simplest).outcome,
        LessonAnswerOutcome.equivalentNotSimplest);
    expect(
        markRatioAnswer('x = 3:4', [3, 4], RatioAcceptance.simplest).guidance,
        isNull);
    expect(
        lessonTypedDetails,
        {
          'equivalent_not_simplest',
          'non_integer',
          'negative',
          'zero',
          'equivalent_form',
          'non_whole_parts',
          'zero_part',
          'negative_part',
          'opposite_sign',
        },
        reason: 'no new recorded detail: guidance is never recorded');
  });

  group('item layout and tags (binder)', () {
    Lesson fixtureLesson() =>
        Lesson.bind(signedLessonStructure(), signedLessonText());

    LessonAssessmentPack bindPack(
        [void Function(Map<String, dynamic> item)? mutate]) {
      final s = signedPackStructure();
      final item = (s['items'] as List)
          .cast<Map<String, dynamic>>()
          .firstWhere((i) => i['id'] == '$signedPackId.negative');
      mutate?.call(item);
      return LessonAssessmentPack.bind(s, signedPackText(), fixtureLesson());
    }

    test('valid layout and tags bind; absent means empty', () {
      final plain = bindPack().item('$signedPackId.negative')!;
      expect(plain.layout, isEmpty);
      expect(plain.tags, isEmpty);
      final item = bindPack((i) => i
            ..['layout'] = {'sidesSwapped': true, 'constantFirst': false}
            ..['tags'] = ['signed_answer', 'negative_in_question'])
          .item('$signedPackId.negative')!;
      expect(item.layout, {'sidesSwapped': true, 'constantFirst': false});
      expect(item.tags, ['signed_answer', 'negative_in_question']);
    });

    test('malformed layout or tags fail to bind', () {
      final bad = <String, void Function(Map<String, dynamic>)>{
        'unknown layout key': (i) => i['layout'] = {'mirrored': true},
        'non-bool layout': (i) => i['layout'] = {'sidesSwapped': 'yes'},
        'layout not a map': (i) => i['layout'] = ['sidesSwapped'],
        'unknown tag': (i) => i['tags'] = ['hard'],
        'duplicate tag': (i) => i['tags'] = ['zero_answer', 'zero_answer'],
        'tags not a list': (i) => i['tags'] = 'zero_answer',
      };
      for (final MapEntry(key: name, value: mutate) in bad.entries) {
        expect(() => bindPack(mutate), throwsFormatException, reason: name);
      }
    });

    test('layout never enters the exposure key', () {
      final a = bindPack().item('$signedPackId.negative')!;
      final b = bindPack((i) => i['layout'] = {'sidesSwapped': true})
          .item('$signedPackId.negative')!;
      expect(b.exposureKey ?? lessonExposureKey(b.check, const []),
          a.exposureKey ?? lessonExposureKey(a.check, const []));
      expect(b.mathContentId, a.mathContentId);
    });
  });

  test('the fixture readJson helper still resolves repository files', () {
    expect(readJson('assets/lessons/index.json')['lessons'], isA<List>());
  });
}
