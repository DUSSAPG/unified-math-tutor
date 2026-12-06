import 'package:flutter/widgets.dart';

/// No-break space: joins two words so a line never breaks between them.
const _nbsp = ' ';

final _binaryOperator = RegExp(r'(\S) ([+−×÷]) (?=\S)');
final _relation = RegExp(r'(\S) (=)(?= )');
final _pair = RegExp(r'\(([^()\s,]+), ([^()\s,]+)\)');

/// The display form of lesson maths, for line breaking only (GCSE-F1F).
///
/// At large text sizes a worked example such as "17 + □ = 12 + 9" could
/// wrap as "17 + □ = 12 +" / "9". This keeps each side of an expression
/// together: a binary operator (+ − × ÷) is joined to both of its
/// operands, "=" is joined to what comes before it, and a coordinate pair
/// "(−4, 3)" is kept whole. A line may still break after "=", the
/// conventional place to break a long equation, and ordinary prose breaks
/// as before. Only spaces change; every other character is preserved, and
/// the original string remains the text that screen readers announce
/// (see [LessonMathText]). Content assets are never modified.
String keepMathTogether(String text) => text
    .replaceAllMapped(_binaryOperator, (m) => '${m[1]}$_nbsp${m[2]}$_nbsp')
    .replaceAllMapped(_relation, (m) => '${m[1]}$_nbsp${m[2]}')
    .replaceAllMapped(_pair, (m) => '(${m[1]},$_nbsp${m[2]})');

/// A [Text] that lays [text] out with [keepMathTogether] but announces
/// [text] itself, unchanged, to screen readers.
class LessonMathText extends StatelessWidget {
  const LessonMathText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final display = keepMathTogether(text);
    return Text(
      display,
      style: style,
      semanticsLabel: display == text ? null : text,
    );
  }
}

/// Announces [spoken] instead of [child]'s own text when it is given
/// (`workingSpoken`, `paragraphsSpoken` and the other spoken forms).
class LessonSpoken extends StatelessWidget {
  const LessonSpoken({super.key, required this.spoken, required this.child});

  final String? spoken;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final label = spoken;
    if (label == null) return child;
    return Semantics(label: label, excludeSemantics: true, child: child);
  }
}
