import 'package:flutter_scene/scene.dart' as fs;
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_math/vector_math.dart' as vm;
import 'package:unified_math_tutor/features/flight_path_3d/scene_flight_renderer.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_math.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_layout.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_model.dart';
import 'start_marker_test.dart' show trainerMinY;

// Flutter Scene node transforms use float32 storage; solver tests remain exact.
void main() {
  test(
      'visual enlargement preserves uniform proportions and old gear clearance',
      () {
    final m = SceneFlightRenderer.modelTransform();
    expect(trainerMinY(), closeTo(SceneFlightRenderer.aircraftModelMinY, 1e-9));
    expect(m.getMaxScaleOnAxis(), closeTo(.2, 1e-6));
    for (final axis in [
      vm.Vector3(1, 0, 0),
      vm.Vector3(0, 1, 0),
      vm.Vector3(0, 0, 1)
    ]) {
      final a = m.transform3(vm.Vector3.zero());
      final b = m.transform3(axis);
      expect((b - a).length, closeTo(.2, 1e-6));
    }
    expect(m.determinant(), greaterThan(0));
    final oldBottom = FlightSceneConfig.pathHeight + trainerMinY() * .1;
    final newBottom = FlightSceneConfig.pathHeight +
        m.transform3(vm.Vector3(0, trainerMinY(), 0)).y;
    expect(newBottom, closeTo(oldBottom, 1e-6));
  });

  test('every supported heading keeps nose on travel vector at start/mid/end',
      () {
    for (var bearing = 0.0; bearing <= 355; bearing += 5) {
      final model = FlightPathLabModel()..setHeading(bearing);
      model.testFlight();
      for (final fraction in [0.0, .5, 1.0]) {
        final layout = FlightSceneLayout.of(model, flightFraction: fraction);
        final holder = fs.Node()
          ..position = vm.Vector3(
              layout.aircraft.x, layout.aircraft.y, layout.aircraft.z)
          ..rotation = vm.Quaternion.axisAngle(
              vm.Vector3(0, 1, 0), layout.aircraftYawRadians);
        final plane =
            fs.Node(localTransform: SceneFlightRenderer.modelTransform());
        holder.add(plane);
        final tail = plane.globalTransform.transform3(vm.Vector3(0, 0, 1));
        final nose = plane.globalTransform.transform3(vm.Vector3(0, 0, -1));
        final forward = (nose - tail).normalized();
        final direction = FlightPathMath.unitDirection(bearing);
        expect(forward.x, closeTo(direction.eastKm, 1e-6));
        expect(forward.z, closeTo(-direction.northKm, 1e-6));
        expect(forward.y, closeTo(0, 1e-6));
        expect(holder.position.y, closeTo(FlightSceneConfig.pathHeight, 1e-6));
        expect(layout.aircraftYawRadians.isFinite, isTrue);
        expect(forward.length, closeTo(1, 1e-6));
      }
    }
  });
}
