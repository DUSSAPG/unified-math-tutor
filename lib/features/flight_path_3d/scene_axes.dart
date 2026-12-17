// Flight Path Lab 3D prototype: layout space to flutter_scene engine space.
//
// The layout (flight_path_math.dart, WorldPoint) is right-handed: +Y up,
// +X east, -Z north, and yaw is a right-handed turn about +Y.
//
// flutter_scene is left-handed: its camera builds right = up x forward with
// positive depth along forward, and its own glTF importer roots every model
// under diag(1, 1, -1) for the same reason. Drawing layout points directly
// mirrors east and west (MI-INT-02E-R2 finding D-3).
//
// The fix is the importer's conversion, applied once: every scene node lives
// under a root carrying [layoutToEngine], and the camera eye and light
// direction are converted with [toEngine]. The solver and the layout are
// untouched.
import 'package:vector_math/vector_math.dart' as vm;

import 'flight_path_math.dart';

abstract final class SceneAxes {
  /// Mirrors Z: right-handed layout to left-handed engine. Its own inverse.
  static vm.Matrix4 layoutToEngine() => vm.Matrix4.diagonal3Values(1, 1, -1);

  /// A layout-space point or direction in engine space.
  static vm.Vector3 toEngine(vm.Vector3 p) => vm.Vector3(p.x, p.y, -p.z);

  /// A layout point in engine space.
  static vm.Vector3 pointToEngine(WorldPoint p) => vm.Vector3(p.x, p.y, -p.z);
}
