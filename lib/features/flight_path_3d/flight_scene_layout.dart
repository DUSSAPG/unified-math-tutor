// Flight Path Lab 3D prototype: what the scene shows, as plain data.
//
// Pure Dart. The flutter_scene renderer copies these values into fixed,
// pre-allocated nodes; it computes nothing itself. Widget tests and the
// host test suite can therefore check the scene's content without a GPU.
import 'dart:math' as math;

import 'flight_path_lab_model.dart';
import 'flight_path_math.dart';

/// A straight bar between two world points (drawn as a thin cuboid).
class SceneSegment {
  const SceneSegment(this.a, this.b, this.width);
  final WorldPoint a, b;
  final double width;

  double get length {
    final dx = b.x - a.x, dy = b.y - a.y, dz = b.z - a.z;
    return math.sqrt(dx * dx + dy * dy + dz * dz);
  }
}

/// One deterministic terrain tile: a low-poly cuboid column.
class TerrainTile {
  const TerrainTile(this.centre, this.size, this.height, this.kind);
  final WorldPoint centre;
  final double size, height;
  final TerrainKind kind;
}

enum TerrainKind { grass, field, hill, river }

abstract final class FlightSceneConfig {
  static const scale = WorldScale(unitsPerKm: 0.02);

  /// Flight height of the path and aircraft, in world units.
  static const pathHeight = 0.35;
  static const dashWidth = 0.07;

  /// The dash pool size. dashFractions never returns more.
  static const maxDashes = 64;

  /// Compass ring around the start: 36 ring segments, radius in world units.
  static const compassRadius = 1.6;
  static const compassSegments = 36;

  /// Terrain: (2n+1)^2 tiles of [tileSize] centred on the start.
  static const terrainHalfTiles = 7;
  static const tileSize = 1.8;
}

/// The complete, deterministic content of one frame of the scene.
class FlightSceneLayout {
  const FlightSceneLayout({
    required this.dashes,
    required this.start,
    required this.target,
    required this.predictedEnd,
    required this.aircraft,
    required this.aircraftYawRadians,
    required this.showLanding,
  });

  final List<SceneSegment> dashes;
  final WorldPoint start, target, predictedEnd, aircraft;
  final double aircraftYawRadians;

  /// True after a Test Flight has finished: the landing marker is shown.
  final bool showLanding;

  /// [flightFraction] is the animation progress of a Test Flight, 0..1.
  /// Without a result the aircraft waits at the start.
  static FlightSceneLayout of(FlightPathLabModel m,
      {double flightFraction = 0}) {
    const s = FlightSceneConfig.scale;
    const h = FlightSceneConfig.pathHeight;
    final p = m.result?.prediction ?? m.prediction;
    WorldPoint w(EastNorth e, [double y = h]) => s.toWorld(e, height: y);
    final dashes = [
      for (final (a, b) in dashFractions(
        lengthKm: p.distanceKm,
        maxDashes: FlightSceneConfig.maxDashes,
      ))
        SceneSegment(w(p.positionAt(a)), w(p.positionAt(b)),
            FlightSceneConfig.dashWidth),
    ];
    final fraction = m.result == null ? 0.0 : flightFraction;
    return FlightSceneLayout(
      dashes: dashes,
      start: w(p.start, 0),
      target: w(m.target.position, 0),
      predictedEnd: w(p.destination, 0),
      aircraft: w(p.positionAt(fraction)),
      aircraftYawRadians: WorldScale.yawRadians(p.bearingDegrees),
      showLanding: m.result != null && fraction >= 1,
    );
  }

  /// Static compass ring and cardinal ticks around the start. North is
  /// index 0 of [cardinalTicks]; then east, south, west.
  static List<SceneSegment> compassRing() {
    const r = FlightSceneConfig.compassRadius;
    const n = FlightSceneConfig.compassSegments;
    const s = FlightSceneConfig.scale;
    WorldPoint at(double bearing, double radius) => s.toWorld(
        FlightPathMath.unitDirection(bearing) * (radius / s.unitsPerKm),
        height: 0.06);
    return [
      for (var i = 0; i < n; i++)
        SceneSegment(at(i * 360 / n, r), at((i + 1) * 360 / n, r), 0.04),
    ];
  }

  static List<SceneSegment> cardinalTicks() {
    const r = FlightSceneConfig.compassRadius;
    const s = FlightSceneConfig.scale;
    WorldPoint at(double bearing, double radius) => s.toWorld(
        FlightPathMath.unitDirection(bearing) * (radius / s.unitsPerKm),
        height: 0.07);
    return [
      for (final b in const [0.0, 90.0, 180.0, 270.0])
        SceneSegment(at(b, r - 0.35), at(b, r + 0.35), 0.09),
    ];
  }

  /// Low-poly terrain with a river, from a fixed integer hash: identical
  /// on every run and every device. Decorative only.
  static List<TerrainTile> terrain() {
    const n = FlightSceneConfig.terrainHalfTiles;
    const size = FlightSceneConfig.tileSize;
    final tiles = <TerrainTile>[];
    for (var i = -n; i <= n; i++) {
      for (var j = -n; j <= n; j++) {
        final x = i * size, z = j * size;
        // River: a gentle fixed curve crossing the map north-south.
        final riverX = 4.2 + 1.6 * math.sin(z * 0.28);
        // Coherent land parcels instead of unrelated colour per grid cell.
        // River membership and every mathematical X/Z coordinate are retained.
        final kind = (x - riverX).abs() < size * 0.55
            ? TerrainKind.river
            : _hash(i ~/ 3, j ~/ 3) % 7 == 0
                ? TerrainKind.hill
                : _hash(i ~/ 3, j ~/ 3) % 3 == 0
                    ? TerrainKind.field
                    : TerrainKind.grass;
        // Tile top height; every tile stands on the same base, and every
        // top stays below the flight path.
        final top = switch (kind) {
          TerrainKind.river => 0.045,
          TerrainKind.hill => 0.10,
          TerrainKind.field => 0.065,
          TerrainKind.grass => 0.07,
        };
        final height = top - terrainBase;
        tiles.add(TerrainTile(
            WorldPoint(x, terrainBase + height / 2, z), size, height, kind));
      }
    }
    return tiles;
  }

  // Thin decorative ground; X/Z grid centres, spacing and route units stay
  // unchanged. Contiguous tiles avoid dark gaps and oversized cliff faces.
  static const terrainBase = 0.04;

  static int _hash(int a, int b) {
    var h = (a * 73856093) ^ (b * 19349663);
    h = (h ^ (h >> 13)) * 1274126177;
    return (h ^ (h >> 16)) & 0x7fffffff;
  }
}
