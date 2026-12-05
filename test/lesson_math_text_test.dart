import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_math_text.dart';

/// GCSE-F1F: lesson maths keeps each side of an expression together when
/// it wraps, without changing any character other than spaces, and screen
/// readers still hear the original text.
const _nbsp = ' ';

String _visible(String s) => s.replaceAll(_nbsp, '·');

/// Lines of [text] laid out at [width] with [style] and [scale].
List<String> _lines(String text, double width, TextStyle style, double scale) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: TextScaler.linear(scale),
  )..layout(maxWidth: width);
  final lines = <String>[];
  var offset = 0;
  while (offset < text.length) {
    final range = painter.getLineBoundary(TextPosition(offset: offset));
    if (range.end <= offset) break;
    lines.add(text.substring(range.start, range.end));
    offset = range.end;
  }
  painter.dispose();
  return lines;
}

void main() {
  group('keepMathTogether', () {
    test('joins operators to operands and "=" to its left side', () {
      expect(_visible(keepMathTogether('17 + □ = 12 + 9')),
          '17·+·□·= 12·+·9');
      expect(_visible(keepMathTogether('3 × (−2) + 2 = −6 + 2 = −4')),
          '3·×·(−2)·+·2·= −6·+·2·= −4');
      expect(_visible(keepMathTogether('18 ÷ 6 = 3 and 24 ÷ 6 = 4')),
          '18·÷·6·= 3 and 24·÷·6·= 4');
    });

    test('keeps a coordinate pair whole', () {
      expect(_visible(keepMathTogether('Plot P at (−3, −7).')),
          'Plot P at (−3,·−7).');
    });

    test('leaves prose and ratio notation unchanged', () {
      for (final s in [
        'Write the ratio in the order the question asks.',
        '18:24 = 3:4',
        'Sam is not right.',
      ]) {
        expect(keepMathTogether(s).replaceAll(_nbsp, ' '), s);
      }
      expect(keepMathTogether('Sam is not right.'), 'Sam is not right.');
    });

    test('changes nothing but spaces in any committed worked example', () {
      for (final id in [
        'lc1_ks3_ratio_foundations',
        'lc3_ks3_linear_equations',
        'lc4_ks3_coordinates_translation',
      ]) {
        final text = jsonDecode(
                File('assets/lessons/$id.en-GB.json').readAsStringSync())
            as Map<String, dynamic>;
        for (final we in (text['workedExamples'] as Map).values) {
          final e = we as Map;
          final strings = <String>[
            e['problem'] as String,
            e['answer'] as String,
            for (final s in e['steps'] as List) ...[
              (s as Map)['working'] as String,
              s['explanation'] as String,
            ],
          ];
          for (final s in strings) {
            expect(keepMathTogether(s).replaceAll(_nbsp, ' '), s,
                reason: '$id: $s');
          }
        }
      }
    });
  });

  group('layout at 200% text', () {
    const style = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);
    const operators = ['+', '−', '×', '÷'];

    test('"17 + □ = 12 + 9" never ends a line on an operator', () {
      const problem = 'What number goes in the box? 17 + □ = 12 + 9.';
      // Narrow to wide: the landscape column observed on the Pixel 6a at
      // 2.0× is about 520 logical px; portrait about 330.
      for (final width in [240.0, 330.0, 420.0, 520.0, 700.0]) {
        final lines = _lines(keepMathTogether(problem), width, style, 2.0);
        for (final line in lines) {
          final t = line.trim();
          expect(operators.any(t.endsWith), isFalse,
              reason: 'width $width: line "${_visible(t)}"');
          expect(operators.any(t.startsWith), isFalse,
              reason: 'width $width: line "${_visible(t)}"');
        }
        // Without the helper the same text does break inside the
        // expression at some width (the defect this fixes).
      }
      final broken = [240.0, 330.0, 420.0, 520.0, 700.0].any((w) =>
          _lines(problem, w, style, 2.0)
              .any((l) => operators.any(l.trim().endsWith)));
      expect(broken, isTrue, reason: 'control: the raw text breaks badly');
    });
  });

  testWidgets('LessonMathText announces the original text', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const Directionality(
      textDirection: TextDirection.ltr,
      child: LessonMathText('17 + □ = 12 + 9', key: Key('m')),
    ));
    expect(tester.getSemantics(find.byKey(const Key('m'))).label,
        '17 + □ = 12 + 9');
    handle.dispose();
  });
}
