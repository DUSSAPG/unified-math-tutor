// Flight Path Lab 3D prototype: developer-only mathematics challenges
// (MI-PRODUCT-01).
//
// Pure Dart, deterministic, no LLM. Each challenge states its own verified
// answer, checks it against [FlightPathMath] (the lab's navigation engine)
// and an independent exact-integer derivation, and grades learner input by
// fixed rules. Nothing here reads a rendering value. English only, like the
// prototype; not learner content.
import 'flight_path_lab_model.dart' show compassWord;
import 'flight_path_math.dart';

/// The result of grading one attempt.
enum ChallengeVerdict {
  /// The answer matches the verified answer.
  correct,

  /// A well-formed answer that does not match.
  incorrect,

  /// Not a number / not a bearing; nothing is graded.
  unreadable,
}

class ChallengeOutcome {
  const ChallengeOutcome(this.verdict, this.feedback, {this.value});

  final ChallengeVerdict verdict;

  /// Learner-facing feedback (fixed text, never generated).
  final String feedback;

  /// The parsed value, when the input was readable.
  final double? value;

  bool get isCorrect => verdict == ChallengeVerdict.correct;
}

/// Reads a number typed by a learner: digits with an optional decimal part,
/// optionally followed by a unit word or symbol (`°`, `deg`, `degrees`,
/// `km`). Anything else is unreadable. No expression evaluation.
double? parseLearnerNumber(String raw, {Set<String> units = const {}}) {
  var s = raw.trim().toLowerCase();
  for (final u in units.toList()..sort((a, b) => b.length - a.length)) {
    if (s.endsWith(u)) {
      s = s.substring(0, s.length - u.length).trim();
      break;
    }
  }
  if (!RegExp(r'^\d{1,4}(\.\d{1,3})?$').hasMatch(s)) return null;
  final v = double.parse(s);
  return v.isFinite ? v : null;
}

/// Challenge A: bearings. The aircraft starts facing north (000°); the
/// learner turns it clockwise to bearing 090°.
class BearingChallenge {
  const BearingChallenge({this.startBearing = 0, this.targetBearing = 90});

  final double startBearing;
  final double targetBearing;

  static const _units = {'°', 'deg', 'degrees', 'degree'};

  String get prompt =>
      'The aircraft is facing north (${FlightPathMath.threeFigureBearing(startBearing)}°). '
      'Turn clockwise to bearing ${FlightPathMath.threeFigureBearing(targetBearing)}°. '
      'Which bearing should the aircraft fly?';

  /// The clockwise turn from the start to the target, in [0, 360).
  double get clockwiseTurnDegrees =>
      FlightPathMath.normalizeBearing(targetBearing - startBearing);

  /// Self-check: the target bearing points due east on the engine's unit
  /// circle (exact at the cardinal bearings) and the turn is a quarter turn.
  bool get verified {
    final d = FlightPathMath.unitDirection(targetBearing);
    return d.eastKm == 1 && d.northKm == 0 && clockwiseTurnDegrees == 90;
  }

  ChallengeOutcome grade(String raw) {
    final v = parseLearnerNumber(raw, units: _units);
    if (v == null) {
      return const ChallengeOutcome(ChallengeVerdict.unreadable,
          'Enter a bearing as a number of degrees, for example 045.');
    }
    if (v >= 360) {
      return ChallengeOutcome(ChallengeVerdict.incorrect,
          'Bearings go from 000° up to 359°. Try again.',
          value: v);
    }
    final target = FlightPathMath.threeFigureBearing(targetBearing);
    if (FlightPathMath.angularDifference(v, targetBearing) < 1e-9) {
      return ChallengeOutcome(
          ChallengeVerdict.correct,
          'Correct. A quarter turn clockwise from north is $target°, so the '
          'aircraft now flies east.',
          value: v);
    }
    final entered = FlightPathMath.threeFigureBearing(v);
    final hint = FlightPathMath.angularDifference(v, startBearing + 270) < 1e-9
        ? 'That is a quarter turn anticlockwise (west). '
        : '';
    return ChallengeOutcome(
        ChallengeVerdict.incorrect,
        'Not quite: $entered° points ${compassWord(v)}. ${hint}Bearings are '
        'measured clockwise from north. Try again.',
        value: v);
  }
}

/// Challenge B: route geometry. Fly [eastKm] east, then [northKm] north;
/// what is the direct distance back to the start's straight line?
class RouteGeometryChallenge {
  const RouteGeometryChallenge({this.eastKm = 3, this.northKm = 4});

  final int eastKm;
  final int northKm;

  static const _units = {'km', 'kilometres', 'kilometers'};

  /// Accepted distance from the verified answer (typing tolerance only).
  static const tolerance = 0.001;

  String get prompt => 'The aircraft flies $eastKm km east, then $northKm km '
      'north. What is the direct distance from the start to where it ends?';

  /// The route on the engine: two legs flown on bearings 090° and 000°.
  ({EastNorth turn, EastNorth end}) get legs {
    final turn = FlightPathMath.destination(
        start: EastNorth.zero, bearingDegrees: 90, distanceKm: eastKm.toDouble());
    final end = FlightPathMath.destination(
        start: turn, bearingDegrees: 0, distanceKm: northKm.toDouble());
    return (turn: turn, end: end);
  }

  /// Direct distance computed by the navigation engine.
  double get engineDistanceKm =>
      FlightPathMath.missDistanceKm(EastNorth.zero, legs.end);

  /// Direct distance by exact integer Pythagoras, or null when the legs do
  /// not form a Pythagorean triple (then no whole-number answer is claimed).
  int? get exactDistanceKm {
    final sq = eastKm * eastKm + northKm * northKm;
    for (var d = 0; d * d <= sq; d++) {
      if (d * d == sq) return d;
    }
    return null;
  }

  /// The verified answer: the engine and the exact derivation agree.
  double get verifiedAnswerKm {
    final exact = exactDistanceKm;
    final engine = engineDistanceKm;
    if (exact == null || (engine - exact).abs() > 1e-9) {
      throw StateError('route answer could not be verified');
    }
    return exact.toDouble();
  }

  /// Direct bearing from the start to the end (for the explanation only).
  double get directBearing =>
      FlightPathMath.bearingBetween(EastNorth.zero, legs.end)!;

  List<String> get explanation {
    final d = verifiedAnswerKm.round();
    return [
      'The two legs meet at a right angle: east, then north.',
      'Pythagoras: distance² = $eastKm² + $northKm² = '
          '${eastKm * eastKm} + ${northKm * northKm} = ${d * d}.',
      'distance = √${d * d} = $d km. This is the 3-4-5 right triangle.',
    ];
  }

  ChallengeOutcome grade(String raw) {
    final v = parseLearnerNumber(raw, units: _units);
    if (v == null) {
      return const ChallengeOutcome(ChallengeVerdict.unreadable,
          'Enter a distance in kilometres, for example 6.');
    }
    final answer = verifiedAnswerKm;
    if ((v - answer).abs() <= tolerance) {
      return ChallengeOutcome(ChallengeVerdict.correct,
          'Correct: ${answer.round()} km.',
          value: v);
    }
    final sum = eastKm + northKm;
    final hint = (v - sum).abs() <= tolerance
        ? '$sum km is the distance flown along both legs, not the direct '
            'distance. '
        : '';
    return ChallengeOutcome(ChallengeVerdict.incorrect,
        'Not quite. ${hint}The direct path is the long side of a right '
        'triangle. Try again.',
        value: v);
  }
}
