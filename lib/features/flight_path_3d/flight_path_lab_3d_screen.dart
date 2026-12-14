// Flight Path Lab 3D prototype screen.
//
// Prototype behind --dart-define=FLIGHT_PATH_3D_PROTOTYPE=true, reachable
// only in debug or profile builds through the developer entry in the
// Interactive Labs hub (BuildFlags.flightPath3dDevEntry). It does not replace
// the existing Flight Path Lab. English only (see the assessment
// report, blockers).
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'flight_math_challenges_panel.dart';
import 'flight_path_lab_model.dart';
import 'flight_path_math.dart';
import 'flight_scene_layout.dart';
import 'flight_scene_renderer.dart';
import 'scene_flight_renderer.dart';

/// Route segment under `/math-studio/interactive-labs`, registered only when
/// `BuildFlags.flightPath3dDevEntry` is true.
const flightPathLab3dSegment = 'flight-path-lab-3d';
const flightPathLab3dLocation =
    '/math-studio/interactive-labs/$flightPathLab3dSegment';
const _labsHubLocation = '/math-studio/interactive-labs';

class FlightPathLab3DScreen extends StatefulWidget {
  const FlightPathLab3DScreen({
    super.key,
    this.rendererFactory,
    this.enable3D = true,
    this.flightDuration = const Duration(milliseconds: 2400),
    this.startTimeout = defaultStartTimeout,
  });

  /// Longest wait for the 3D view before the 2D plan is shown instead.
  static const defaultStartTimeout = Duration(seconds: 20);

  /// Null uses the flutter_scene renderer. Tests inject a fake.
  final FlightSceneRendererFactory? rendererFactory;

  /// False shows only the 2D plan (also the automatic fallback).
  final bool enable3D;
  final Duration flightDuration;

  /// After this, a renderer that has not finished starting is abandoned and
  /// the 2D plan is shown, so the loading indicator can never stay forever.
  final Duration startTimeout;

  @override
  State<FlightPathLab3DScreen> createState() => FlightPathLab3DScreenState();
}

class FlightPathLab3DScreenState extends State<FlightPathLab3DScreen>
    with SingleTickerProviderStateMixin {
  final model = FlightPathLabModel();
  final probe = FlightPerfProbe(
      log: const bool.fromEnvironment('FLIGHT_PATH_3D_PERF_LOG'));
  late final AnimationController _flight =
      AnimationController(vsync: this, duration: widget.flightDuration)
        ..addListener(_applyScene)
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) {
            setState(() {});
            probe.report('flight_completed');
          }
        });

  FlightSceneRenderer? renderer;
  bool loading = false;
  String? fallbackReason;
  int _generation = 0;

  /// Renderers created by this screen. A failure never triggers another
  /// attempt on its own; only the learner's "Try 3D again" does.
  int rendererAttempts = 0;

  /// True after 3D start-up failed in this screen.
  bool get startFailed => fallbackReason == failureMessage;

  /// Learner-facing failure text. No exception text or stack trace.
  static const failureMessage =
      'The 3D view could not start on this device, so the 2D plan is shown. '
      'Your heading, speed and target are kept.';
  static const offMessage = '3D view is off. Showing the 2D plan.';

  FlightSceneLayout get layout =>
      FlightSceneLayout.of(model, flightFraction: _flight.value);

  @override
  void initState() {
    super.initState();
    if (widget.enable3D) {
      _initialize();
    } else {
      fallbackReason = offMessage;
    }
  }

  /// Starts the 3D view once. Every failure stage (construction, GPU context,
  /// static resources, asset and scene loading, warm-up, first apply, or a
  /// start that never finishes) ends in the 2D plan with [failureMessage].
  Future<void> _initialize() async {
    final token = ++_generation;
    rendererAttempts++;
    setState(() {
      loading = true;
      fallbackReason = null;
    });
    final FlightSceneRenderer r;
    try {
      // Construction can throw: SceneFlightRenderer creates its Scene, and so
      // the Flutter GPU context, in a field initialiser (MI-INT-02D, D-2).
      r = (widget.rendererFactory ?? SceneFlightRenderer.new)();
    } catch (e) {
      _startFailed('renderer_construction', e, token);
      return;
    }
    renderer = r;
    try {
      await probe
          .phase('total_initialization', () => r.initialize(probe))
          .timeout(widget.startTimeout);
      if (!mounted || token != _generation) {
        r.dispose();
        return;
      }
      if (!r.ready) throw StateError('renderer not ready after initialize');
      r.apply(layout);
      probe.startFrameTimings();
      setState(() => loading = false);
      probe.report('initialized');
    } on TimeoutException catch (e) {
      _startFailed('renderer_start_timeout', e, token);
    } catch (e) {
      _startFailed('renderer_initialization', e, token);
    }
  }

  /// Records the failure for developers (debug log and perf probe only) and
  /// shows the 2D plan. Ignored when this attempt is no longer current.
  void _startFailed(String stage, Object error, int token) {
    probe.assetFailure(stage, error);
    probe.report('renderer_failure');
    debugPrint('FLIGHT3D renderer failure at $stage: $error');
    if (!mounted || token != _generation) return;
    _use2D(failureMessage);
  }

  /// The learner asked to try the 3D view again (never automatic).
  void retry3D() {
    if (!widget.enable3D || loading) return;
    _initialize();
  }

  void _use2D(String reason) {
    _generation++;
    final old = renderer;
    renderer = null;
    old?.dispose();
    setState(() {
      loading = false;
      fallbackReason = reason;
    });
  }

  void _applyScene() {
    final r = renderer;
    if (r == null || !r.ready) return;
    try {
      r.apply(layout);
    } catch (e) {
      // A scene that breaks after starting also falls back to the 2D plan.
      _startFailed('renderer_apply', e, _generation);
    }
  }

  void _changed(VoidCallback change) {
    _flight
      ..stop()
      ..value = 0;
    setState(change);
    _applyScene();
  }

  bool get _motion => !MediaQuery.disableAnimationsOf(context);

  void testFlight() {
    _flight.stop();
    setState(() => model.testFlight());
    if (_motion) {
      _flight.forward(from: 0);
    } else {
      _flight.value = 1;
      setState(() {});
    }
    _applyScene();
  }

  @override
  void dispose() {
    _generation++;
    probe
      ..stopFrameTimings()
      ..report('closed');
    _flight.dispose();
    renderer?.dispose();
    super.dispose();
  }

  /// Leaves the lab: back to the previous page, or to the Interactive Labs
  /// hub when there is nothing to pop.
  void _exit() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      GoRouter.maybeOf(context)?.go(_labsHubLocation);
    }
  }

  bool get _flying => _flight.isAnimating;
  bool get _landed => model.result != null && !_flying;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Explicit exit (MI-INT-02C): works even with nothing to pop.
        leading: IconButton(
          key: const Key('flightPath3dExit'),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back),
          onPressed: _exit,
        ),
        title: const Text('Flight Path Lab 3D (prototype)'),
      ),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, c) {
          final wide = c.maxWidth >= 840;
          final view = _view(context);
          final panel = _panel(context);
          if (wide) {
            return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(flex: 3, child: view),
              SizedBox(
                width: math.min(420, c.maxWidth * .4),
                child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16), child: panel),
              ),
            ]);
          }
          return SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(height: math.max(260, c.maxHeight * .45), child: view),
              Padding(padding: const EdgeInsets.all(16), child: panel),
            ]),
          );
        }),
      ),
    );
  }

  String _sceneDescription() {
    final t = model.target;
    final p = model.result?.prediction ?? model.prediction;
    final b = FlightPathMath.threeFigureBearing(p.bearingDegrees);
    return 'Map. Target pin on bearing '
        '${FlightPathMath.threeFigureBearing(t.bearingDegrees)} degrees, '
        '${_fmt(t.distanceKm)} kilometres from the start. Dashed flight path '
        'on bearing $b degrees, ${_fmt(p.distanceKm)} kilometres long.';
  }

  Widget _view(BuildContext context) {
    final r = renderer;
    final scheme = Theme.of(context).colorScheme;
    Widget content;
    if (loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (r != null && r.ready) {
      content = LayoutBuilder(
        builder: (context, c) => r.viewport(
            aspect: c.maxHeight <= 0 ? 1 : c.maxWidth / c.maxHeight),
      );
    } else {
      content = CustomPaint(
        key: const ValueKey('flight3d-plan-2d'),
        painter: FlightPlanPainter(layout, scheme),
        size: Size.infinite,
      );
    }
    return Stack(fit: StackFit.expand, children: [
      ColoredBox(color: const Color(0xFFBFDDF0)),
      Semantics(
        container: true,
        label: _sceneDescription(),
        child: ExcludeSemantics(child: content),
      ),
      Positioned(
        top: 8,
        right: 8,
        child: ExcludeSemantics(
          child: SizedBox.square(
            dimension: 92,
            child: CustomPaint(
                painter: CompassRosePainter(model.heading, scheme)),
          ),
        ),
      ),
      // At large text the card wraps to four lines and hid about 40% of a
      // portrait scene (MI-INT-02E-R2 O-2). The panel's first explanation
      // line carries the same formula at the reader's size, so the overlay
      // steps aside.
      if (MediaQuery.textScalerOf(context).scale(10) / 10 <
          formulaCardMaxTextScale)
      Positioned(
        left: 8,
        top: 8,
        right: 108,
        child: Card(
          key: const ValueKey('flight3d-formula-card'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text(
              'Distance = Speed × Time\n'
              '${_fmt(model.prediction.distanceKm)} km = '
              '${_fmt(model.speed)} km/h × ${_fmt(FlightPathLabModel.timeHours)} h',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      ),
      if (fallbackReason != null)
        Positioned(
          left: 8,
          right: 8,
          bottom: 8,
          child: Card(
            key: const ValueKey('flight3d-fallback-banner'),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fallbackReason!),
                  if (startFailed)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        key: const ValueKey('flight3d-retry-3d'),
                        onPressed: retry3D,
                        child: const Text('Try 3D again'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
    ]);
  }

  /// Text scale from which the formula overlay is hidden (see _view).
  static const formulaCardMaxTextScale = 1.5;

  /// Label colour for a selected level chip, picked against the chip's
  /// actual fill. The app's dark scheme fills selected chips with its
  /// light secondary tone (0xFF8A9DC0) under white text: 2.7:1 on the
  /// Pixel (MI-INT-02E-R2 O-1). A dark label on that fill gives 6.9:1.
  static Color selectedChipLabel(ColorScheme scheme) {
    const dark = Color(0xFF0B1120);
    final fill = scheme.secondaryContainer.computeLuminance();
    // WCAG contrast of each candidate on the fill; keep the higher.
    final onWhite = 1.05 / (fill + .05);
    final onDark = (fill + .05) / (dark.computeLuminance() + .05);
    return onDark > onWhite ? dark : Colors.white;
  }

  Widget _panel(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final onSelected = selectedChipLabel(scheme);
    final p = model.prediction;
    final r = model.result;
    final heading = FlightPathMath.threeFigureBearing(model.heading);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // Chips wrap at large text sizes (a SegmentedButton overflowed at 2x).
      Wrap(spacing: 8, runSpacing: 4, children: [
        for (final (level, label) in const [
          (FlightLearningLevel.explorer, 'Explorer'),
          (FlightLearningLevel.navigator, 'Navigator'),
          (FlightLearningLevel.pilot, 'Pilot'),
        ])
          ChoiceChip(
            label: Text(label),
            selected: model.level == level,
            selectedColor: scheme.secondaryContainer,
            checkmarkColor: onSelected,
            labelStyle:
                model.level == level ? TextStyle(color: onSelected) : null,
            onSelected: (_) => setState(() => model.level = level),
          ),
      ]),
      const SizedBox(height: 12),
      Text(
        'Target: bearing ${FlightPathMath.threeFigureBearing(model.target.bearingDegrees)}°, '
        '${_fmt(model.target.distanceKm)} km, in ${_fmt(FlightPathLabModel.timeHours)} h.',
        style: text.titleMedium,
      ),
      const SizedBox(height: 12),
      Text('Heading ($heading°)', style: text.labelLarge),
      Slider(
        key: const ValueKey('flight3d-heading'),
        value: model.heading,
        min: FlightPathLabModel.headingMin,
        max: FlightPathLabModel.headingMax,
        divisions: ((FlightPathLabModel.headingMax - FlightPathLabModel.headingMin) /
                FlightPathLabModel.headingStep)
            .round(),
        label: '$heading°',
        semanticFormatterCallback: (v) =>
            'Heading ${FlightPathMath.threeFigureBearing(v)} degrees',
        onChanged: _flying ? null : (v) => _changed(() => model.setHeading(v)),
      ),
      Text('Speed (${_fmt(model.speed)} km/h)', style: text.labelLarge),
      Slider(
        key: const ValueKey('flight3d-speed'),
        value: model.speed,
        min: FlightPathLabModel.speedMin,
        max: FlightPathLabModel.speedMax,
        divisions: ((FlightPathLabModel.speedMax - FlightPathLabModel.speedMin) /
                FlightPathLabModel.speedStep)
            .round(),
        label: '${_fmt(model.speed)} km/h',
        semanticFormatterCallback: (v) =>
            'Speed ${_fmt(v.roundToDouble())} kilometres per hour',
        onChanged: _flying ? null : (v) => _changed(() => model.setSpeed(v)),
      ),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        FilledButton.icon(
          key: const ValueKey('flight3d-test-flight'),
          onPressed: _flying ? null : testFlight,
          icon: const Icon(Icons.flight_takeoff),
          label: const Text('Test Flight'),
        ),
        OutlinedButton.icon(
          key: const ValueKey('flight3d-restart'),
          onPressed: () => _changed(model.restart),
          icon: const Icon(Icons.restart_alt),
          label: const Text('Restart'),
        ),
        TextButton(
          key: const ValueKey('flight3d-next-target'),
          onPressed: _flying ? null : () => _changed(model.nextScenario),
          child: const Text('Next target'),
        ),
      ]),
      const SizedBox(height: 12),
      _readout('Predicted distance', '${_fmt(p.distanceKm)} km'),
      _readout('East displacement', '${_fmt(p.displacement.eastKm)} km'),
      _readout('North displacement', '${_fmt(p.displacement.northKm)} km'),
      _readout('Miss distance',
          _landed ? '${_fmt(r!.missKm)} km' : 'Run a Test Flight'),
      const SizedBox(height: 12),
      Semantics(
        liveRegion: _landed,
        child: Column(
          key: const ValueKey('flight3d-explanation'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final line in _landed ? explain(model) : explain(model).take(2))
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(line, style: text.bodyLarge),
              ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      // MI-PRODUCT-01 developer-only challenges. They steer the aircraft only
      // through the same heading setter as the slider.
      FlightMathChallengesPanel(
        key: const ValueKey('flight3d-challenges-panel'),
        enabled: !_flying,
        onHeading: (b) => _changed(() => model.setHeading(b)),
      ),
    ]);
  }

  Widget _readout(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: MergeSemantics(
          child: Row(children: [
            Expanded(child: Text(label)),
            const SizedBox(width: 8),
            // Flexible so long values wrap at large text sizes.
            Flexible(
              child: Text(value,
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
      );
}

String _fmt(double v) {
  final r = (v * 10).round() / 10;
  final s = r == r.roundToDouble() ? r.toStringAsFixed(0) : r.toStringAsFixed(1);
  return s == '-0' ? '0' : s;
}

/// Top-down 2D plan from the same layout as the 3D scene (the fallback).
class FlightPlanPainter extends CustomPainter {
  FlightPlanPainter(this.layout, this.scheme);
  final FlightSceneLayout layout;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final k = math.min(size.width, size.height) / 2 / 13;
    final c = size.center(Offset.zero);
    Offset at(WorldPoint p) => c + Offset(p.x * k, p.z * k); // -z north is up
    final ring = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(c, FlightSceneConfig.compassRadius * k, ring);
    final dash = Paint()
      ..color = const Color(0xFFE0A800)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (final s in layout.dashes) {
      canvas.drawLine(at(s.a), at(s.b), dash);
    }
    canvas.drawCircle(at(layout.start), 6, Paint()..color = const Color(0xFF1F5AE6));
    canvas.drawCircle(at(layout.target), 8, Paint()..color = const Color(0xFFE0A800));
    if (layout.showLanding) {
      canvas.drawCircle(at(layout.predictedEnd), 6, Paint()..color = Colors.white);
    }
    canvas.drawCircle(at(layout.aircraft), 5, Paint()..color = scheme.onSurface);
  }

  @override
  bool shouldRepaint(FlightPlanPainter old) => true;
}

/// Compass rose overlay. Labels are Flutter text, not scene geometry.
class CompassRosePainter extends CustomPainter {
  CompassRosePainter(this.heading, this.scheme);
  final double heading;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 14;
    canvas.drawCircle(c, r + 12, Paint()..color = const Color(0xE6FFFFFF));
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = const Color(0xFF334155));
    for (final (b, l) in const [(0.0, '000'), (90.0, '090'), (180.0, '180'), (270.0, '270')]) {
      final d = FlightPathMath.unitDirection(b);
      final tp = TextPainter(
        text: TextSpan(
            text: l,
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: b == 0 ? const Color(0xFFB91C1C) : const Color(0xFF0F172A))),
        textDirection: TextDirection.ltr,
      )..layout();
      final p = c + Offset(d.eastKm, -d.northKm) * (r - 9);
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }
    final h = FlightPathMath.unitDirection(heading);
    canvas.drawLine(
        c,
        c + Offset(h.eastKm, -h.northKm) * (r - 18),
        Paint()
          ..color = const Color(0xFFE0A800)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(CompassRosePainter old) => old.heading != heading;
}
