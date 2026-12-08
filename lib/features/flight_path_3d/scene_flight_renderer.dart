// Flight Path Lab 3D prototype: flutter_scene renderer.
//
// Reuses Cockpit Math's tested scene patterns (commit 9691443):
// - unit cuboids as segments (NavigationSceneAdapter.segment);
// - fixed, pre-allocated node pools, so a slider change allocates nothing;
// - Node.fromGlbBytes with a 1024 texture cap (SceneAircraftAdapter);
// - staged warm-up across frame boundaries (staged_scene_warmup.dart);
// - disposal deferred until SceneView has unmounted.
// All positions come from FlightSceneLayout; this file computes no maths.
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_scene/scene.dart' as fs;
import 'package:vector_math/vector_math.dart' as vm;

import 'flight_path_math.dart';
import 'flight_scene_layout.dart';
import 'flight_scene_renderer.dart';

class SceneFlightRenderer implements FlightSceneRenderer {
  SceneFlightRenderer({this.aircraftAsset = defaultAircraftAsset});

  /// Cockpit Math's original CC0 trainer (see assets/flight_path_3d/).
  static const defaultAircraftAsset = 'assets/flight_path_3d/trainer.glb';
  static const textureCap = 1024;

  /// Trainer span is 9.56 model units (metres); 0.1 gives about 1 world unit.
  static const aircraftScale = 0.1;

  final String aircraftAsset;
  final scene = fs.Scene();
  final _unit = fs.CuboidGeometry(vm.Vector3.all(1));
  final _dashes = <fs.Node>[];
  late fs.Node _aircraft, _target, _targetTop, _landing, _landingTop, _start;
  bool _disposed = false;

  /// True when the GLB failed and the placeholder aircraft is shown.
  bool usedPlaceholderAircraft = false;

  @override
  bool ready = false;

  fs.Mesh _mesh(double r, double g, double b, {double rough = .95}) =>
      fs.Mesh(
        _unit,
        fs.PhysicallyBasedMaterial()
          ..baseColorFactor = vm.Vector4(r, g, b, 1)
          ..roughnessFactor = rough,
      );

  fs.Node _node(fs.Mesh mesh, vm.Vector3 pos, vm.Vector3 scale,
      [fs.Node? parent]) {
    final n = fs.Node(mesh: mesh)
      ..position = pos
      ..scale = scale;
    (parent ?? scene.root).add(n);
    return n;
  }

  static vm.Vector3 _v(WorldPoint p) => vm.Vector3(p.x, p.y, p.z);

  static void _segment(fs.Node n, SceneSegment s) {
    final a = _v(s.a), b = _v(s.b), d = b - a;
    n.position = (a + b) * .5;
    n.scale = vm.Vector3(s.width, s.width * .5, math.max(.001, d.length));
    n.rotation =
        vm.Quaternion.axisAngle(vm.Vector3(0, 1, 0), math.atan2(d.x, d.z));
  }

  @override
  Future<void> initialize(FlightPerfProbe probe) async {
    await probe.phase('static_resources', fs.Scene.initializeStaticResources);
    if (_disposed) return;
    final model = await probe.phase('aircraft_asset', _loadAircraft(probe));
    if (_disposed) return;
    await probe.phase('scene_construction', () async {
      final kinds = {
        TerrainKind.grass: _mesh(.36, .62, .32),
        TerrainKind.field: _mesh(.70, .74, .38),
        TerrainKind.hill: _mesh(.30, .50, .28),
        TerrainKind.river: _mesh(.22, .55, .85, rough: .4),
      };
      for (final t in FlightSceneLayout.terrain()) {
        _node(kinds[t.kind]!, _v(t.centre), vm.Vector3(t.size, t.height, t.size));
      }
      final ring = _mesh(.95, .95, .95);
      for (final s in FlightSceneLayout.compassRing()) {
        _segment(_node(ring, vm.Vector3.zero(), vm.Vector3.all(1)), s);
      }
      final north = _mesh(.85, .15, .12), tick = _mesh(.15, .18, .22);
      final ticks = FlightSceneLayout.cardinalTicks();
      for (var i = 0; i < ticks.length; i++) {
        _segment(_node(i == 0 ? north : tick, vm.Vector3.zero(),
            vm.Vector3.all(1)), ticks[i]);
      }
      final yellow = _mesh(1, .82, .1, rough: .6);
      final white = _mesh(1, 1, 1, rough: .6);
      _start = _node(_mesh(.12, .35, .9), vm.Vector3.zero(),
          vm.Vector3(.5, .06, .5));
      _target = _node(yellow, vm.Vector3.zero(), vm.Vector3(.08, .7, .08));
      _targetTop = _node(yellow, vm.Vector3.zero(), vm.Vector3.all(.26));
      _landing = _node(white, vm.Vector3.zero(), vm.Vector3(.06, .5, .06))
        ..visible = false;
      _landingTop = _node(white, vm.Vector3.zero(), vm.Vector3.all(.2))
        ..visible = false;
      // Fixed dash pool: dashFractions never returns more than maxDashes.
      for (var i = 0; i < FlightSceneConfig.maxDashes; i++) {
        _dashes.add(_node(yellow, vm.Vector3.zero(), vm.Vector3.all(.001))
          ..visible = false);
      }
      _aircraft = model ?? _placeholderAircraft();
      if (model != null) {
        _aircraft.scale = vm.Vector3.all(aircraftScale);
        scene.add(_aircraft);
      }
      scene.directionalLight = fs.DirectionalLight(
        direction: vm.Vector3(-.4, -1, -.6),
        color: vm.Vector3(1, .97, .92),
        intensity: 2.2,
        castsShadow: false,
      );
    });
    if (_disposed) return;
    await probe.phase('warm_up', _warmUp);
    if (_disposed) return;
    ready = true;
  }

  Future<fs.Node?> Function() _loadAircraft(FlightPerfProbe probe) => () async {
        try {
          final bytes = await rootBundle.load(aircraftAsset);
          return await fs.Node.fromGlbBytes(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
            maxTextureSize: textureCap,
          );
        } catch (e) {
          // Placeholder geometry instead of failing the whole scene.
          probe.assetFailure(aircraftAsset, e);
          usedPlaceholderAircraft = true;
          return null;
        }
      };

  /// Low-poly stand-in: fuselage, wing and tail, nose along -Z like the GLB.
  fs.Node _placeholderAircraft() {
    final root = fs.Node();
    scene.add(root);
    final body = _mesh(.95, .95, .97, rough: .5), trim = _mesh(.85, .2, .15);
    _node(body, vm.Vector3.zero(), vm.Vector3(.16, .16, .9), root);
    _node(body, vm.Vector3(0, 0, -.05), vm.Vector3(1.0, .04, .22), root);
    _node(trim, vm.Vector3(0, .12, .38), vm.Vector3(.04, .22, .14), root);
    _node(trim, vm.Vector3(0, 0, .4), vm.Vector3(.36, .03, .1), root);
    return root;
  }

  /// Cockpit Math's staged warm-up: environment, frame boundary, pipeline
  /// resolve, frame boundary, offscreen upload. Each step yields a frame.
  Future<void> _warmUp() async {
    fs.Material.getDefaultEnvironmentMap();
    await SchedulerBinding.instance.endOfFrame;
    if (_disposed) return;
    final cam = camera(1);
    await scene.warmUp([fs.RenderView(camera: cam, layerMask: 0)],
        sliceBudget: const Duration(microseconds: 1));
    await SchedulerBinding.instance.endOfFrame;
    if (_disposed) return;
    await scene.warmUp([fs.RenderView(camera: cam)],
        includeOffscreen: true, sliceBudget: const Duration(microseconds: 1));
  }

  /// Fixed isometric-style camera. Frames a 12-unit radius (the longest
  /// possible flight, 600 km) and widens for portrait screens.
  static fs.PerspectiveCamera camera(double aspect) {
    const yaw = .62, pitch = .78;
    const radius = 12.6, fov = 45 * math.pi / 180;
    final d = radius / math.sin(fov / 2) * .78 * math.max(1, 1 / aspect);
    return fs.PerspectiveCamera(
      fovRadiansY: fov,
      position: vm.Vector3(d * math.sin(yaw) * math.cos(pitch),
          d * math.sin(pitch), d * math.cos(yaw) * math.cos(pitch)),
      target: vm.Vector3(0, 0, 0),
    );
  }

  @override
  void apply(FlightSceneLayout layout) {
    if (!ready || _disposed) return;
    for (var i = 0; i < _dashes.length; i++) {
      final show = i < layout.dashes.length;
      _dashes[i].visible = show;
      if (show) _segment(_dashes[i], layout.dashes[i]);
    }
    _start.position = _v(layout.start) + vm.Vector3(0, .03, 0);
    _target.position = _v(layout.target) + vm.Vector3(0, .35, 0);
    _targetTop.position = _v(layout.target) + vm.Vector3(0, .78, 0);
    _landing
      ..visible = layout.showLanding
      ..position = _v(layout.predictedEnd) + vm.Vector3(0, .25, 0);
    _landingTop
      ..visible = layout.showLanding
      ..position = _v(layout.predictedEnd) + vm.Vector3(0, .56, 0);
    _aircraft
      ..position = _v(layout.aircraft)
      ..rotation = vm.Quaternion.axisAngle(
          vm.Vector3(0, 1, 0), layout.aircraftYawRadians);
  }

  @override
  Widget viewport({required double aspect}) =>
      fs.SceneView(scene, cameraBuilder: (_) => camera(aspect));

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    ready = false;
    // SceneView owns its ticker; release the scene after it has unmounted.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scene.dispose();
      _dashes.clear();
    });
  }
}
