// Flight Path Lab 3D prototype: developer-only challenge panel
// (MI-PRODUCT-01). Lives inside the developer-only 3D lab screen, which is
// itself registered only when BuildFlags.flightPath3dDevEntry is true.
//
// Grading is deterministic (flight_math_challenges.dart). The panel moves the
// aircraft only through [onHeading], the same model setter the heading
// slider uses, so 3D orientation, path alignment and the 2D fallback are
// unchanged.
//
// MI-PRODUCT-03 (Pixel findings O-2, O-3, O-4):
// - O-2: feedback was appended below the actions and stayed off-screen until
//   the learner scrolled. After every Check the panel now scrolls just enough
//   to reveal it (never past its top, never backwards).
// - O-3: with the keyboard open, EditableText only reveals the caret, so the
//   Check button under the field stayed behind the keyboard. On focus and
//   whenever the keyboard inset grows, the panel reveals Check while keeping
//   the field's top in view. Where both cannot fit, the field wins and the
//   keyboard's Done action still runs Check.
// - O-4: the gap between the bearing chips and the outlined field now
//   scales with text size (8 px at 1x, unchanged).
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'flight_math_challenges.dart';
import 'flight_path_math.dart';

enum FlightChallengeKind { bearings, route }

class FlightMathChallengesPanel extends StatefulWidget {
  const FlightMathChallengesPanel({
    super.key,
    required this.onHeading,
    this.enabled = true,
    this.bearing = const BearingChallenge(),
    this.route = const RouteGeometryChallenge(),
  });

  /// Sets the aircraft heading (three-figure bearing, degrees).
  final ValueChanged<double> onHeading;

  /// False while a Test Flight is animating.
  final bool enabled;
  final BearingChallenge bearing;
  final RouteGeometryChallenge route;

  @override
  State<FlightMathChallengesPanel> createState() =>
      FlightMathChallengesPanelState();
}

class FlightMathChallengesPanelState extends State<FlightMathChallengesPanel>
    with WidgetsBindingObserver {
  FlightChallengeKind? active;
  ChallengeOutcome? outcome;
  int attempts = 0;
  final _input = TextEditingController();
  final _focus = FocusNode(debugLabel: 'flight3d-challenge-input');
  final _fieldKey = GlobalKey(debugLabel: 'flight3d-field');
  final _checkKey = GlobalKey(debugLabel: 'flight3d-check');
  final _feedbackKey = GlobalKey(debugLabel: 'flight3d-feedback');
  double _keyboardInset = 0;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChange);
    WidgetsBinding.instance.addObserver(this);
  }

  // The Scaffold consumes the keyboard inset before it reaches the body's
  // MediaQuery, so read it from the view when the window metrics change.
  @override
  void didChangeMetrics() {
    if (!mounted) return;
    final inset = View.of(context).viewInsets.bottom;
    final grew = inset > _keyboardInset;
    _keyboardInset = inset;
    // The keyboard opened (or is still animating open) while answering.
    if (grew && _focus.hasFocus) _revealCheck();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focus
      ..removeListener(_onFocusChange)
      ..dispose();
    _input.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focus.hasFocus) _revealCheck();
  }

  /// O-3: bring Check above the keyboard without hiding the field.
  void _revealCheck() =>
      _revealBelow(target: _checkKey, keepTopVisible: _fieldKey, animate: false);

  /// O-2: bring the feedback into view after a Check.
  void _revealFeedback() => _revealBelow(
      target: _feedbackKey, keepTopVisible: _feedbackKey, animate: true);

  /// Scrolls the nearest scrollable forward just enough for [target]'s
  /// bottom edge to be visible, but never so far that [keepTopVisible]'s top
  /// edge leaves the viewport. Never scrolls backwards, so content the
  /// learner is already reading does not jump.
  void _revealBelow({
    required GlobalKey target,
    required GlobalKey keepTopVisible,
    required bool animate,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final targetContext = target.currentContext;
      final t = targetContext?.findRenderObject();
      final a = keepTopVisible.currentContext?.findRenderObject();
      if (targetContext == null || t == null || a == null) return;
      if (!t.attached || !a.attached) return;
      final scrollable = Scrollable.maybeOf(targetContext);
      final viewport = RenderAbstractViewport.maybeOf(t);
      if (scrollable == null || viewport == null) return;
      final position = scrollable.position;
      if (!position.hasContentDimensions || !position.hasPixels) return;
      final showBottom = viewport.getOffsetToReveal(t, 1.0).offset;
      final keepTop = viewport.getOffsetToReveal(a, 0.0).offset;
      final goal = math
          .min(showBottom, keepTop)
          .clamp(position.minScrollExtent, position.maxScrollExtent)
          .toDouble();
      if (goal <= position.pixels + 0.5) return;
      if (animate && !MediaQuery.disableAnimationsOf(context)) {
        position.animateTo(goal,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic);
      } else {
        position.jumpTo(goal);
      }
    });
  }

  void start(FlightChallengeKind kind) {
    setState(() {
      active = kind;
      outcome = null;
      attempts = 0;
      _input.clear();
    });
    if (kind == FlightChallengeKind.bearings) {
      widget.onHeading(widget.bearing.startBearing);
    }
  }

  void check([String? typed]) {
    final kind = active;
    if (kind == null) return;
    final raw = typed ?? _input.text;
    if (typed != null) _input.text = typed;
    final o = switch (kind) {
      FlightChallengeKind.bearings => widget.bearing.grade(raw),
      FlightChallengeKind.route => widget.route.grade(raw),
    };
    setState(() {
      outcome = o;
      if (o.verdict != ChallengeVerdict.unreadable) attempts++;
    });
    if (kind == FlightChallengeKind.bearings && o.isCorrect) {
      widget.onHeading(widget.bearing.targetBearing);
    }
    _revealFeedback();
  }

  void retry() => start(active!);

  void close() => setState(() {
        active = null;
        outcome = null;
        _input.clear();
      });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      key: const ValueKey('flight3d-challenges'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Maths challenges (developer preview)',
                style: text.titleMedium),
            const SizedBox(height: 4),
            Text('Not learner content. Answers are checked by fixed rules.',
                style: text.bodySmall),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              OutlinedButton(
                key: const ValueKey('flight3d-challenge-a'),
                onPressed: widget.enabled
                    ? () => start(FlightChallengeKind.bearings)
                    : null,
                child: const Text('A: Bearings'),
              ),
              OutlinedButton(
                key: const ValueKey('flight3d-challenge-b'),
                onPressed: widget.enabled
                    ? () => start(FlightChallengeKind.route)
                    : null,
                child: const Text('B: Route distance'),
              ),
            ]),
            if (active != null) ...[
              const SizedBox(height: 12),
              _body(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final kind = active!;
    final o = outcome;
    final solved = o?.isCorrect ?? false;
    final isBearing = kind == FlightChallengeKind.bearings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          isBearing ? widget.bearing.prompt : widget.route.prompt,
          key: const ValueKey('flight3d-challenge-prompt'),
          style: text.bodyLarge,
        ),
        if (!isBearing) ...[
          const SizedBox(height: 8),
          Semantics(
            label: 'Route diagram: ${widget.route.eastKm} kilometres east, '
                'then ${widget.route.northKm} kilometres north. A dashed line '
                'joins the start to the end.',
            child: ExcludeSemantics(
              child: SizedBox(
                height: 160,
                child: CustomPaint(
                  key: const ValueKey('flight3d-route-diagram'),
                  painter: RouteDiagramPainter(widget.route,
                      Theme.of(context).colorScheme, showAnswer: solved),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        if (isBearing)
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final b in const [0.0, 90.0, 180.0, 270.0])
              ActionChip(
                key: ValueKey('flight3d-bearing-option-${b.round()}'),
                label: Text('${FlightPathMath.threeFigureBearing(b)}°'),
                onPressed: solved || !widget.enabled
                    ? null
                    : () => check(FlightPathMath.threeFigureBearing(b)),
              ),
          ]),
        // O-4: the outlined field's floating label straddles its top border
        // and rises about 5 px above it at 1x but about 11 px at 2x, so the
        // fixed 8 px gap let it overlap the chips at large text. Grow the gap
        // by the extra label height; 1x keeps the original 8 px.
        SizedBox(
          key: const ValueKey('flight3d-challenge-field-gap'),
          height: isBearing
              ? 8 +
                  (MediaQuery.textScalerOf(context).scale(12) - 12)
                      .clamp(0.0, 24.0)
              : 8,
        ),
        KeyedSubtree(
          key: _fieldKey,
          child: TextField(
            key: const ValueKey('flight3d-challenge-input'),
            controller: _input,
            focusNode: _focus,
            enabled: !solved && widget.enabled,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => check(),
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: isBearing ? 'Bearing (degrees)' : 'Distance (km)',
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          KeyedSubtree(
            key: _checkKey,
            child: FilledButton(
              key: const ValueKey('flight3d-challenge-check'),
              onPressed: solved || !widget.enabled ? null : check,
              child: const Text('Check'),
            ),
          ),
          if (o != null && !o.isCorrect)
            TextButton(
              key: const ValueKey('flight3d-challenge-retry'),
              onPressed: retry,
              child: const Text('Retry'),
            ),
          if (solved)
            TextButton(
              key: const ValueKey('flight3d-challenge-continue'),
              onPressed: isBearing
                  ? () => start(FlightChallengeKind.route)
                  : close,
              child: Text(isBearing ? 'Continue to B' : 'Continue'),
            ),
          if (solved)
            TextButton(
              key: const ValueKey('flight3d-challenge-again'),
              onPressed: retry,
              child: const Text('Try again'),
            ),
        ]),
        if (o != null)
          Semantics(
            liveRegion: true,
            child: Padding(
              key: _feedbackKey,
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                key: const ValueKey('flight3d-challenge-feedback'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(o.feedback,
                      style: text.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600)),
                  if (solved && !isBearing)
                    for (final line in widget.route.explanation)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(line, style: text.bodyLarge),
                      ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Plan view of the two-leg route (north up). The dashed direct line is
/// always drawn; its length label appears only after a correct answer.
class RouteDiagramPainter extends CustomPainter {
  RouteDiagramPainter(this.route, this.scheme, {this.showAnswer = false});
  final RouteGeometryChallenge route;
  final ColorScheme scheme;
  final bool showAnswer;

  @override
  void paint(Canvas canvas, Size size) {
    final legs = route.legs;
    const pad = 28.0;
    final spanE = legs.end.eastKm, spanN = legs.end.northKm;
    final k = [
      (size.width - 2 * pad) / spanE,
      (size.height - 2 * pad) / spanN,
    ].reduce((a, b) => a < b ? a : b);
    final origin = Offset(
        (size.width - spanE * k) / 2, size.height - (size.height - spanN * k) / 2);
    Offset at(EastNorth p) => origin + Offset(p.eastKm * k, -p.northKm * k);
    final a = at(EastNorth.zero), b = at(legs.turn), c = at(legs.end);
    final leg = Paint()
      ..color = scheme.primary
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(a, b, leg)
      ..drawLine(b, c, leg);
    final dash = Paint()
      ..color = const Color(0xFFE0A800)
      ..strokeWidth = 3;
    const n = 12;
    for (var i = 0; i < n; i += 2) {
      canvas.drawLine(Offset.lerp(a, c, i / n)!, Offset.lerp(a, c, (i + 1) / n)!,
          dash);
    }
    // Right-angle mark at the turn.
    const m = 8.0;
    final ra = Paint()
      ..color = scheme.onSurface
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
        Path()
          ..moveTo(b.dx - m, b.dy)
          ..lineTo(b.dx - m, b.dy - m)
          ..lineTo(b.dx, b.dy - m),
        ra);
    void label(String s, Offset p) {
      final tp = TextPainter(
        text: TextSpan(
            text: s,
            style: TextStyle(
                color: scheme.onSurface,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }

    label('${route.eastKm} km E', Offset.lerp(a, b, .5)! + const Offset(0, 12));
    label('${route.northKm} km N', Offset.lerp(b, c, .5)! + const Offset(26, 0));
    label(showAnswer ? '${route.verifiedAnswerKm.round()} km' : '?',
        Offset.lerp(a, c, .5)! + const Offset(-18, -10));
    canvas.drawCircle(a, 5, Paint()..color = const Color(0xFF1F5AE6));
    canvas.drawCircle(c, 5, Paint()..color = const Color(0xFFE0A800));
  }

  @override
  bool shouldRepaint(RouteDiagramPainter old) =>
      old.showAnswer != showAnswer || old.scheme != scheme;
}
