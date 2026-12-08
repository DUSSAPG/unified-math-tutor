// Flight Path Lab 3D prototype: pure, deterministic navigation mathematics.
//
// No Flutter or rendering import. The renderer only reads values produced
// here; nothing here reads a rendering value.
//
// Conventions are adapted from Cockpit Math's validated
// lib/features/navigation_wind/navigation_math.dart (commit 9691443):
// bearings are true-north, clockwise, in degrees; a bearing b has the unit
// direction (east, north) = (sin b, cos b). This prototype uses kilometres,
// km/h and hours (the units of the existing Flight Path Lab) instead of
// nautical miles and knots, and has no wind.
import 'dart:math' as math;

/// A horizontal position or displacement on the local East/North plane, in
/// kilometres. +east is to the right of north.
class EastNorth {
  const EastNorth(this.eastKm, this.northKm);

  static const zero = EastNorth(0, 0);

  final double eastKm;
  final double northKm;

  EastNorth operator +(EastNorth o) =>
      EastNorth(eastKm + o.eastKm, northKm + o.northKm);
  EastNorth operator -(EastNorth o) =>
      EastNorth(eastKm - o.eastKm, northKm - o.northKm);
  EastNorth operator *(double k) => EastNorth(eastKm * k, northKm * k);

  /// Straight-line length in km.
  double get lengthKm => math.sqrt(eastKm * eastKm + northKm * northKm);

  @override
  bool operator ==(Object other) =>
      other is EastNorth && other.eastKm == eastKm && other.northKm == northKm;

  @override
  int get hashCode => Object.hash(eastKm, northKm);

  @override
  String toString() => 'EastNorth(east: $eastKm km, north: $northKm km)';
}

/// A renderer-agnostic world point. Right-handed, +Y up, +X east and
/// -Z north (the glTF / flutter_scene "forward is -Z" convention).
class WorldPoint {
  const WorldPoint(this.x, this.y, this.z);
  final double x, y, z;

  @override
  String toString() => 'WorldPoint($x, $y, $z)';
}

/// Everything a Test Flight produces, computed once and deterministically.
class FlightPrediction {
  const FlightPrediction({
    required this.bearingDegrees,
    required this.speedKmh,
    required this.timeHours,
    required this.distanceKm,
    required this.displacement,
    required this.start,
    required this.destination,
  });

  final double bearingDegrees;
  final double speedKmh;
  final double timeHours;
  final double distanceKm;
  final EastNorth displacement;
  final EastNorth start;
  final EastNorth destination;

  /// Position after [fraction] of the flight (0 = start, 1 = destination).
  /// Clamped, so an animation overshoot can never move the aircraft past
  /// the computed destination.
  EastNorth positionAt(double fraction) {
    FlightPathMath.requireFinite(fraction, 'fraction');
    final f = fraction.clamp(0.0, 1.0);
    return start + displacement * f;
  }
}

abstract final class FlightPathMath {
  /// Rejects NaN and infinities with a named [ArgumentError].
  static void requireFinite(double value, String name) {
    if (!value.isFinite) {
      throw ArgumentError.value(value, name, 'must be a finite number');
    }
  }

  static void _requireNonNegative(double value, String name) {
    requireFinite(value, name);
    if (value < 0) {
      throw ArgumentError.value(value, name, 'must not be negative');
    }
  }

  /// Any finite angle to [0, 360). 360 and -0.0 become 0.
  static double normalizeBearing(double degrees) {
    requireFinite(degrees, 'bearing');
    final r = degrees % 360; // Dart % is non-negative for a positive divisor.
    return (r == 0 || r == 360) ? 0.0 : r;
  }

  /// Three-figure bearing text: 0 -> "000", 90 -> "090", 359.6 -> "000".
  static String threeFigureBearing(double degrees) {
    final whole = normalizeBearing(degrees).round() % 360;
    return whole.toString().padLeft(3, '0');
  }

  /// Smallest angle between two bearings, in [0, 180].
  static double angularDifference(double a, double b) {
    final d = (normalizeBearing(a) - normalizeBearing(b)).abs();
    return d > 180 ? 360 - d : d;
  }

  /// Unit direction for a bearing. Exact at the four cardinal bearings, so
  /// 090 has exactly zero north component (sin/cos of pi multiples are not
  /// exactly zero in floating point).
  static EastNorth unitDirection(double bearingDegrees) {
    final b = normalizeBearing(bearingDegrees);
    if (b == 0) return const EastNorth(0, 1);
    if (b == 90) return const EastNorth(1, 0);
    if (b == 180) return const EastNorth(0, -1);
    if (b == 270) return const EastNorth(-1, 0);
    final r = b * math.pi / 180;
    return EastNorth(math.sin(r), math.cos(r));
  }

  /// Distance = speed x time, in km. Zero speed or zero time gives 0.
  static double distanceKm({required double speedKmh, required double timeHours}) {
    _requireNonNegative(speedKmh, 'speedKmh');
    _requireNonNegative(timeHours, 'timeHours');
    return speedKmh * timeHours;
  }

  /// East/North displacement for flying [distanceKm] on [bearingDegrees].
  static EastNorth displacement({
    required double bearingDegrees,
    required double distanceKm,
  }) {
    _requireNonNegative(distanceKm, 'distanceKm');
    return unitDirection(bearingDegrees) * distanceKm;
  }

  /// Destination = start + displacement.
  static EastNorth destination({
    required EastNorth start,
    required double bearingDegrees,
    required double distanceKm,
  }) {
    requireFinite(start.eastKm, 'start.eastKm');
    requireFinite(start.northKm, 'start.northKm');
    return start +
        displacement(bearingDegrees: bearingDegrees, distanceKm: distanceKm);
  }

  /// Horizontal (straight-line, East/North plane) miss distance in km.
  static double missDistanceKm(EastNorth landed, EastNorth target) {
    for (final v in [landed.eastKm, landed.northKm, target.eastKm, target.northKm]) {
      requireFinite(v, 'position');
    }
    return (landed - target).lengthKm;
  }

  /// Bearing from [from] to [to], in [0, 360). Null when the points are the
  /// same: there is no direction, and none is invented.
  static double? bearingBetween(EastNorth from, EastNorth to) {
    final d = to - from;
    if (d.lengthKm < 1e-12) return null;
    return normalizeBearing(math.atan2(d.eastKm, d.northKm) * 180 / math.pi);
  }

  /// One complete, deterministic Test Flight prediction.
  static FlightPrediction predict({
    required double bearingDegrees,
    required double speedKmh,
    required double timeHours,
    EastNorth start = EastNorth.zero,
  }) {
    final bearing = normalizeBearing(bearingDegrees);
    final d = distanceKm(speedKmh: speedKmh, timeHours: timeHours);
    final disp = displacement(bearingDegrees: bearing, distanceKm: d);
    return FlightPrediction(
      bearingDegrees: bearing,
      speedKmh: speedKmh,
      timeHours: timeHours,
      distanceKm: d,
      displacement: disp,
      start: start,
      destination: start + disp,
    );
  }
}

/// Fixed, explicit km -> world-unit scale. Rendering-only: no mathematics
/// above depends on it.
class WorldScale {
  const WorldScale({this.unitsPerKm = 0.02, this.groundHeight = 0});

  /// Default: 0.02 world units per km, so the lab's largest flight
  /// (300 km/h x 2 h = 600 km) spans 12 units.
  final double unitsPerKm;
  final double groundHeight;

  WorldPoint toWorld(EastNorth p, {double height = 0}) {
    FlightPathMath.requireFinite(unitsPerKm, 'unitsPerKm');
    if (unitsPerKm <= 0) {
      throw ArgumentError.value(unitsPerKm, 'unitsPerKm', 'must be positive');
    }
    FlightPathMath.requireFinite(height, 'height');
    return WorldPoint(
      p.eastKm * unitsPerKm,
      groundHeight + height,
      -p.northKm * unitsPerKm,
    );
  }

  EastNorth fromWorld(WorldPoint w) =>
      EastNorth(w.x / unitsPerKm, -w.z / unitsPerKm);

  /// Rendering yaw (radians, about +Y) that points a model whose nose is
  /// along -Z towards [bearingDegrees]. Same rule as Cockpit Math's
  /// AircraftVisualModel.headingRotation: yaw = -bearing.
  static double yawRadians(double bearingDegrees) =>
      -FlightPathMath.normalizeBearing(bearingDegrees) * math.pi / 180;
}

/// Evenly spaced dash segments (start, end) along a straight path, as
/// fractions of the path. Pure: the same inputs always give the same
/// dashes, so the dashed line updates predictably with bearing and speed.
List<(double, double)> dashFractions({
  required double lengthKm,
  double dashKm = 12,
  double gapKm = 8,
  int maxDashes = 64,
}) {
  FlightPathMath.requireFinite(lengthKm, 'lengthKm');
  if (lengthKm <= 0) return const [];
  if (dashKm <= 0 || gapKm < 0) {
    throw ArgumentError('dashKm must be > 0 and gapKm >= 0');
  }
  var period = dashKm + gapKm;
  // Keep the dash count bounded for a fixed-size renderer node pool.
  if (lengthKm / period > maxDashes) period = lengthKm / maxDashes;
  final dash = period * dashKm / (dashKm + gapKm);
  final out = <(double, double)>[];
  for (var s = 0.0; s < lengthKm - 1e-9 && out.length < maxDashes; s += period) {
    out.add((s / lengthKm, math.min(s + dash, lengthKm) / lengthKm));
  }
  return out;
}
