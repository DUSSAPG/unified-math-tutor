import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/lesson/lesson.dart';
import '../../shared/theme/app_theme.dart';
import 'lesson_math_text.dart';

/// Accessible teaching diagrams for worked examples (GCSE-C1C).
///
/// Every diagram is one screen-reader node: it announces
/// [LessonDiagram.reading] (title, accessible description, then the
/// contents in reading order) and hides the drawn parts, so the order
/// never depends on layout. Text is never scaled down: a grid scrolls
/// sideways, a tree is an indented outline that reflows, and the two-circle
/// drawing shows only counts while its legend names every region. Meaning
/// is never carried by colour alone (marked cells also have a tick and a
/// heavier border; circles are named by position in the legend). Colours
/// come from the theme, so light and dark modes both work.
class LessonDiagramView extends StatelessWidget {
  const LessonDiagramView({super.key, required this.diagram});

  final LessonDiagram diagram;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      container: true,
      label: diagram.reading,
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.cardSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              diagram.title,
              style: TextStyle(
                color: colors.primaryText,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            switch (diagram) {
              final LessonOutcomeGrid g => _GridView(grid: g),
              final LessonTree t => _TreeView(tree: t),
              final LessonTwoCircle c => _TwoCircleView(diagram: c),
            },
          ],
        ),
      ),
    );
  }
}

class _GridView extends StatelessWidget {
  const _GridView({required this.grid});

  final LessonOutcomeGrid grid;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textStyle = TextStyle(color: colors.primaryText, fontSize: 14);
    final headStyle = textStyle.copyWith(fontWeight: FontWeight.w700);
    Widget cell(Widget child, {bool marked = false, bool head = false}) =>
        Container(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: marked
                ? colors.accent.withValues(alpha: 0.16)
                : head
                    ? colors.divider.withValues(alpha: 0.35)
                    : null,
            border: Border.all(
              color: marked ? colors.accent : colors.divider,
              width: marked ? 2.5 : 1,
            ),
          ),
          alignment: Alignment.centerLeft,
          child: child,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${grid.rowHeading} ↓   ${grid.columnHeading} →',
            style: textStyle.copyWith(color: colors.secondaryText)),
        const SizedBox(height: 6),
        SingleChildScrollView(
          key: const Key('lessonDiagramGridScroll'),
          scrollDirection: Axis.horizontal,
          child: Table(
            defaultColumnWidth: const IntrinsicColumnWidth(),
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(children: [
                cell(const SizedBox.shrink(), head: true),
                for (final c in grid.columns)
                  cell(Text(c, style: headStyle), head: true),
              ]),
              for (var r = 0; r < grid.rows.length; r++)
                TableRow(children: [
                  cell(Text(grid.rows[r], style: headStyle), head: true),
                  for (var c = 0; c < grid.columns.length; c++)
                    cell(
                      grid.isMarked(r, c)
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle,
                                    size: 16, color: colors.accent),
                                const SizedBox(width: 4),
                                LessonMathText(grid.cells[r][c],
                                    style: headStyle),
                              ],
                            )
                          : LessonMathText(grid.cells[r][c],
                              style: textStyle),
                      marked: grid.isMarked(r, c),
                    ),
                ]),
            ],
          ),
        ),
      ],
    );
  }
}

class _TreeView extends StatelessWidget {
  const _TreeView({required this.tree});

  final LessonTree tree;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final style = TextStyle(color: colors.primaryText, fontSize: 14);
    final rows = <Widget>[];
    var leaf = 0;
    void visit(List<int> path) {
      final depth = path.length;
      if (depth > 0) {
        final isLeaf = depth == tree.levels.length;
        final label = tree.levels[depth - 1].options[path.last];
        rows.add(Padding(
          padding: EdgeInsets.only(left: 14.0 * (depth - 1), top: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.subdirectory_arrow_right,
                  size: 16, color: colors.secondaryText),
              const SizedBox(width: 4),
              Flexible(child: Text(label, style: style)),
              if (isLeaf) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.accent),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('${tree.leafLabel} ${++leaf}',
                      style: style.copyWith(
                          fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ],
            ],
          ),
        ));
        if (isLeaf) return;
      }
      for (var i = 0; i < tree.levels[depth].options.length; i++) {
        visit([...path, i]);
      }
    }

    visit(const []);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, level) in tree.levels.indexed)
          Text('${i + 1}. ${level.name}',
              style: style.copyWith(color: colors.secondaryText)),
        const SizedBox(height: 6),
        ...rows,
      ],
    );
  }
}

class _TwoCircleView extends StatelessWidget {
  const _TwoCircleView({required this.diagram});

  final LessonTwoCircle diagram;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final style = TextStyle(color: colors.primaryText, fontSize: 14);
    final countStyle = style.copyWith(fontSize: 16, fontWeight: FontWeight.w800);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(builder: (context, constraints) {
          final w = math.min(constraints.maxWidth, 360.0);
          final h = w * 0.62;
          Widget count(int n, double x, double y, Key key) => Align(
                alignment: Alignment(x * 2 - 1, y * 2 - 1),
                child: Container(
                  key: key,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  color: colors.cardSurface,
                  child: Text('$n', style: countStyle),
                ),
              );
          return SizedBox(
            width: w,
            height: h,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _TwoCirclePainter(
                    outline: colors.secondaryText,
                    first: colors.accent,
                    second: colors.primaryAction,
                  ),
                ),
                count(diagram.firstOnly, 0.30, 0.5,
                    const Key('lessonTwoCircleFirstOnly')),
                count(diagram.both, 0.5, 0.5,
                    const Key('lessonTwoCircleBoth')),
                count(diagram.secondOnly, 0.70, 0.5,
                    const Key('lessonTwoCircleSecondOnly')),
                count(diagram.neither, 0.06, 0.92,
                    const Key('lessonTwoCircleNeither')),
              ],
            ),
          );
        }),
        const SizedBox(height: 8),
        Text(diagram.firstLabel,
            style: style.copyWith(color: colors.secondaryText)),
        Text(diagram.secondLabel,
            style: style.copyWith(color: colors.secondaryText)),
        const SizedBox(height: 4),
        for (final (label, n) in diagram.regions)
          Text('$label: $n', style: style),
      ],
    );
  }
}

class _TwoCirclePainter extends CustomPainter {
  _TwoCirclePainter({
    required this.outline,
    required this.first,
    required this.second,
  });

  final Color outline;
  final Color first;
  final Color second;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
        Offset.zero & size, const Radius.circular(8));
    canvas.drawRRect(
        box,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = outline);
    final r = size.height * 0.36;
    final c1 = Offset(size.width * 0.5 - r * 0.62, size.height * 0.48);
    final c2 = Offset(size.width * 0.5 + r * 0.62, size.height * 0.48);
    for (final (c, color) in [(c1, first), (c2, second)]) {
      canvas.drawCircle(c, r, Paint()..color = color.withValues(alpha: 0.12));
      canvas.drawCircle(
          c,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = color);
    }
  }

  @override
  bool shouldRepaint(_TwoCirclePainter old) =>
      old.outline != outline || old.first != first || old.second != second;
}
