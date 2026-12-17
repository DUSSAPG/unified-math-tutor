// Flight Path Lab 3D prototype: learner state, independent of rendering.
//
// Pure Dart. The 3D view and the widgets read this model; they never write
// mathematical values into it.
import 'flight_path_math.dart';

/// Educational difficulty. Changes only the explanation text, never the
/// rendering or the mathematics.
enum FlightLearningLevel {
  /// Upper KS2: compass directions, simple distance.
  explorer,

  /// KS3: three-figure bearings, speed-distance-time.
  navigator,

  /// GCSE: trigonometric East/North components.
  pilot,
}

/// A fixed target. Reuses the four no-wind scenarios of the existing
/// Flight Path Lab; its wind scenario is excluded (no crosswind yet).
class FlightTarget {
  const FlightTarget(this.bearingDegrees, this.distanceKm);
  final double bearingDegrees;
  final double distanceKm;

  EastNorth get position => FlightPathMath.destination(
        start: EastNorth.zero,
        bearingDegrees: bearingDegrees,
        distanceKm: distanceKm,
      );
}

const flightTargets = <FlightTarget>[
  FlightTarget(90, 200),
  FlightTarget(45, 300),
  FlightTarget(180, 250),
  FlightTarget(270, 180),
];

enum FlightResultBand { onTarget, nearMiss, tryAgain }

class FlightResult {
  const FlightResult(this.prediction, this.missKm, this.band);
  final FlightPrediction prediction;
  final double missKm;
  final FlightResultBand band;
}

class FlightPathLabModel {
  FlightPathLabModel({this.level = FlightLearningLevel.navigator});

  // Same limits as the existing lab's sliders, with two deliberate changes:
  // the heading slider stops at 355 so 360 (= 000) is never a separate
  // value, and the speed step is 5 km/h, not 10, so the 250 km target
  // (125 km/h for 2 h) is exactly reachable.
  static const timeHours = 2.0;
  static const headingMin = 0.0, headingMax = 355.0, headingStep = 5.0;
  static const speedMin = 50.0, speedMax = 300.0, speedStep = 5.0;

  // Existing lab banner thresholds (km).
  static const onTargetKm = 15.0, nearMissKm = 60.0;

  FlightLearningLevel level;
  int scenarioIndex = 0;
  double _heading = 90;
  double _speed = 100;
  FlightResult? result;

  /// Increments on every change, so a renderer can skip redundant updates.
  int revision = 0;

  double get heading => _heading;
  double get speed => _speed;
  FlightTarget get target => flightTargets[scenarioIndex];

  /// The predicted path for the current settings. Recomputed from the
  /// sliders alone, before and after a Test Flight.
  FlightPrediction get prediction => FlightPathMath.predict(
        bearingDegrees: _heading,
        speedKmh: _speed,
        timeHours: timeHours,
      );

  static double _snap(double v, double min, double max, double step) {
    FlightPathMath.requireFinite(v, 'slider value');
    final clamped = v.clamp(min, max);
    final snapped = min + ((clamped - min) / step).round() * step;
    return snapped.clamp(min, max).toDouble();
  }

  void setHeading(double v) {
    _heading = _snap(v, headingMin, headingMax, headingStep);
    result = null;
    revision++;
  }

  void setSpeed(double v) {
    _speed = _snap(v, speedMin, speedMax, speedStep);
    result = null;
    revision++;
  }

  FlightResult testFlight() {
    final p = prediction;
    final miss = FlightPathMath.missDistanceKm(p.destination, target.position);
    final band = miss < onTargetKm
        ? FlightResultBand.onTarget
        : miss < nearMissKm
            ? FlightResultBand.nearMiss
            : FlightResultBand.tryAgain;
    revision++;
    return result = FlightResult(p, miss, band);
  }

  /// Restart: clear the result and return the sliders to the defaults.
  /// The scenario is kept.
  void restart() {
    _heading = 90;
    _speed = 100;
    result = null;
    revision++;
  }

  void nextScenario() {
    scenarioIndex = (scenarioIndex + 1) % flightTargets.length;
    result = null;
    revision++;
  }
}

String _km(double v) {
  final r = (v * 10).round() / 10;
  final s = r == r.roundToDouble() ? r.toStringAsFixed(0) : r.toStringAsFixed(1);
  return s == '-0' ? '0' : s;
}

const _compass = ['north', 'north-east', 'east', 'south-east', 'south',
  'south-west', 'west', 'north-west'];

String compassWord(double bearing) =>
    _compass[((FlightPathMath.normalizeBearing(bearing) + 22.5) ~/ 45) % 8];

/// Worked explanation for the current prediction (and result, if any).
/// English only: this is a UAT prototype (see the assessment report).
List<String> explain(FlightPathLabModel m) {
  final p = m.result?.prediction ?? m.prediction;
  final b = FlightPathMath.threeFigureBearing(p.bearingDegrees);
  final lines = <String>[
    'Distance = speed × time = ${_km(p.speedKmh)} km/h × ${_km(p.timeHours)} h = ${_km(p.distanceKm)} km.',
  ];
  switch (m.level) {
    case FlightLearningLevel.explorer:
      lines.add('The plane flies ${compassWord(p.bearingDegrees)} for ${_km(p.distanceKm)} km.');
    case FlightLearningLevel.navigator:
      lines.add('Bearing $b° is measured clockwise from north. '
          'The plane moves ${_km(p.displacement.eastKm.abs())} km '
          '${p.displacement.eastKm < 0 ? 'west' : 'east'} and '
          '${_km(p.displacement.northKm.abs())} km '
          '${p.displacement.northKm < 0 ? 'south' : 'north'}.');
    case FlightLearningLevel.pilot:
      lines.add('East = ${_km(p.distanceKm)} × sin $b° = ${_km(p.displacement.eastKm)} km. '
          'North = ${_km(p.distanceKm)} × cos $b° = ${_km(p.displacement.northKm)} km.');
  }
  final r = m.result;
  if (r != null) {
    lines.add('Target: ${FlightPathMath.threeFigureBearing(m.target.bearingDegrees)}°, '
        '${_km(m.target.distanceKm)} km. You landed ${_km(r.missKm)} km from it.');
    final speedNeeded = m.target.distanceKm / FlightPathLabModel.timeHours;
    lines.add(switch (r.band) {
      FlightResultBand.onTarget => 'On target.',
      FlightResultBand.nearMiss => 'Close. Check the bearing and the speed.',
      FlightResultBand.tryAgain =>
        'To fly ${_km(m.target.distanceKm)} km in ${_km(FlightPathLabModel.timeHours)} h you need '
            '${_km(m.target.distanceKm)} ÷ ${_km(FlightPathLabModel.timeHours)} = ${_km(speedNeeded)} km/h.',
    });
  }
  return lines;
}
