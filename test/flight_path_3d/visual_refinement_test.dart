import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_layout.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_model.dart';
import 'package:unified_math_tutor/features/flight_path_3d/scene_flight_renderer.dart';

void main() {
  final baseline = jsonDecode(
      File('test/flight_path_3d/fixtures/mi_3d02_baseline.json')
          .readAsStringSync()) as Map;
  test('terrain keeps every grid centre and river cell, without gaps/cliffs',
      () {
    final tiles = FlightSceneLayout.terrain();
    expect(tiles.length, 225);
    expect([
      for (final t in tiles) [t.centre.x, t.centre.z]
    ], baseline['grid_centres']);
    expect([
      for (final t in tiles.where((t) => t.kind == TerrainKind.river))
        [t.centre.x, t.centre.z]
    ], baseline['river_cells']);
    for (final t in tiles) {
      expect(t.size, FlightSceneConfig.tileSize);
      expect(t.height, greaterThan(0));
      expect(t.height, lessThanOrEqualTo(.061));
      expect(t.centre.y + t.height / 2, lessThan(.11));
    }
    var different = 0;
    for (var i = 0; i < 15; i++) {
      for (var j = 0; j < 15; j++) {
        for (final (di, dj) in [(1, 0), (0, 1)]) {
          if (i + di >= 15 || j + dj >= 15) continue;
          final a = tiles[i * 15 + j], b = tiles[(i + di) * 15 + j + dj];
          if (a.kind != b.kind) different++;
          expect(
              ((a.centre.y + a.height / 2) - (b.centre.y + b.height / 2)).abs(),
              lessThan(.061));
          expect(di == 1 ? b.centre.x - a.centre.x : b.centre.z - a.centre.z,
              closeTo(a.size, 1e-10));
        }
      }
    }
    expect(
        different, lessThan(baseline['old_neighbour_colour_changes'] as int));
  });

  test('location markers keep exact X/Z at every mission and tested route end',
      () {
    for (final target in flightTargets) {
      for (final heading in [0.0, 45.0, 90.0, 180.0, 225.0, 270.0, 355.0]) {
        final model = FlightPathLabModel()..setHeading(heading);
        model.scenarioIndex = flightTargets.indexOf(target);
        model.testFlight();
        final layout = FlightSceneLayout.of(model, flightFraction: 1);
        for (final point in [layout.target, layout.predictedEnd]) {
          for (final position in [
            SceneFlightRenderer.targetStemPosition(point),
            SceneFlightRenderer.targetHeadPosition(point),
            SceneFlightRenderer.landingStemPosition(point),
            SceneFlightRenderer.landingHeadPosition(point)
          ]) {
            // Render matrices store float32; the authoritative point is unchanged.
            expect(position.x, closeTo(point.x, 1e-6));
            expect(position.z, closeTo(point.z, 1e-6));
          }
          expect(
              SceneFlightRenderer.targetStemPosition(point).y -
                  SceneFlightRenderer.targetStemHeight / 2,
              closeTo(point.y, 1e-6));
          expect(
              SceneFlightRenderer.landingStemPosition(point).y -
                  SceneFlightRenderer.landingStemHeight / 2,
              closeTo(point.y, 1e-6));
        }
        expect(layout.predictedEnd.x,
            closeTo(model.prediction.destination.eastKm * .02, 1e-12));
        expect(layout.predictedEnd.z,
            closeTo(-model.prediction.destination.northKm * .02, 1e-12));
      }
    }
  });
}
