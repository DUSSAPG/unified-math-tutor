// Flight Path Lab 3D prototype: flutter_scene renderer.
//
// Reuses Cockpit Math's tested scene patterns (commit 9691443):
// - unit cuboids as segments (NavigationSceneAdapter.segment);
// - fixed, pre-allocated node pools, so a slider change allocates nothing;
// - Node.fromGlbBytes with a 1024 texture cap (SceneAircraftAdapter);
// - staged warm-up across frame boundaries (staged_scene_warmup.dart);
// - disposal deferred until SceneView has unmounted.
// All positions come from FlightSceneLayout; this file computes no maths.
// Every node lives under [worldRoot], which converts the right-handed
// layout to flutter_scene's left-handed engine space (see scene_axes.dart).
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_scene/scene.dart' as fs;
import 'package:vector_math/vector_math.dart' as vm;

import 'compass_annotation.dart';
import 'flight_path_math.dart';
import 'flight_scene_layout.dart';
import 'flight_scene_renderer.dart';
import 'scene_axes.dart';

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

  /// Root of all scene content: layout space to engine space.
  final worldRoot = createWorldRoot();

  /// The aircraft's pose (layout position and yaw). The model or the
  /// placeholder is its child.
  final aircraftHolder = fs.Node(name: 'aircraft');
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
    (parent ?? worldRoot).add(n);
    return n;
  }

  static vm.Vector3 _v(WorldPoint p) => vm.Vector3(p.x, p.y, p.z);

  /// Places a unit cuboid along [s] in layout space (+Z of the cuboid runs
  /// from s.a to s.b). Static so host tests check the real transform.
  @visibleForTesting
  static void placeSegment(fs.Node n, SceneSegment s) {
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
      scene.add(worldRoot);
      final kinds = {
        TerrainKind.grass: _mesh(.36, .62, .32),
        TerrainKind.field: _mesh(.70, .74, .38),
        TerrainKind.hill: _mesh(.30, .50, .28),
        TerrainKind.river: _mesh(.22, .55, .85, rough: .4),
      };
      for (final t in FlightSceneLayout.terrain()) {
        _node(kinds[t.kind]!, _v(t.centre), vm.Vector3(t.size, t.height, t.size));
      }
      // The compass ring and ticks are drawn by the annotation layer over
      // the view (see viewport and compass_annotation.dart), not as scene
      // meshes: raised terrain buried them (MI-INT-02H O-4).
      final yellow = _mesh(1, .82, .1, rough: .6);
      final white = _mesh(1, 1, 1, rough: .6);
      _start = _node(
          _mesh(.12, .35, .9), vm.Vector3.zero(), startMarkerScale.clone());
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
      worldRoot.add(aircraftHolder);
      _aircraft = model ?? _placeholderAircraft();
      if (model != null) {
        // Replaces the importer's diag(1, 1, -1) root: the model stays in
        // glTF's right-handed axes, like the layout, and worldRoot converts
        // both together.
        _aircraft.localTransform = modelTransform();
      }
      aircraftHolder.add(_aircraft);
      scene.directionalLight = fs.DirectionalLight(
        direction: SceneAxes.toEngine(lightDirection),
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

  /// The scene root that converts layout space to engine space.
  static fs.Node createWorldRoot() =>
      fs.Node(name: 'world', localTransform: SceneAxes.layoutToEngine());

  /// The aircraft model's transform under [aircraftHolder]: uniform scale.
  static vm.Matrix4 modelTransform() =>
      vm.Matrix4.diagonal3Values(aircraftScale, aircraftScale, aircraftScale);

  /// Sun direction in layout space: from high in the south-east, over the
  /// viewer's right shoulder (the R2 light, mirrored with the camera).
  static final lightDirection = vm.Vector3(-.4, -1, -.6);

  /// Camera eye in layout space: south-south-east of the start, looking
  /// north-west and down, so north is away from the viewer.
  static vm.Vector3 cameraEye(double aspect) {
    const yaw = .62, pitch = .78;
    const radius = 12.6, fov = 45 * math.pi / 180;
    final d = radius / math.sin(fov / 2) * .78 * math.max(1, 1 / aspect);
    return vm.Vector3(d * math.sin(yaw) * math.cos(pitch),
        d * math.sin(pitch), d * math.cos(yaw) * math.cos(pitch));
  }

  /// Fixed isometric-style camera. Frames a 12-unit radius (the longest
  /// possible flight, 600 km) and widens for portrait screens. Engine space.
  static fs.PerspectiveCamera camera(double aspect) => fs.PerspectiveCamera(
        fovRadiansY: 45 * math.pi / 180,
        position: SceneAxes.toEngine(cameraEye(aspect)),
        target: vm.Vector3(0, 0, 0),
      );

  /// The blue start pad's size (unchanged since R1): a flat unit cuboid.
  static final startMarkerScale = vm.Vector3(.5, .06, .5);

  /// Gap between the start tile's top and the pad's underside, so the two
  /// surfaces never share a depth: over 32 steps of a 24-bit depth buffer
  /// even at the authored 0.1 near plane (flutter_scene fits a far larger
  /// one), and still 0.045 below the waiting aircraft's wheels.
  static const startMarkerClearance = .02;

  static final _terrain = FlightSceneLayout.terrain();

  /// Top of the terrain tile whose grid cell contains [p] (layout space);
  /// 0 outside the terrain.
  static double terrainTopAt(WorldPoint p) {
    const size = FlightSceneConfig.tileSize;
    final cx = (p.x / size).round() * size, cz = (p.z / size).round() * size;
    for (final t in _terrain) {
      if ((t.centre.x - cx).abs() < 1e-9 && (t.centre.z - cz).abs() < 1e-9) {
        return t.centre.y + t.height / 2;
      }
    }
    return 0;
  }

  /// The start pad's centre: the start's horizontal position, resting just
  /// above the tile beneath it. At a fixed 0.03 it sat inside the raised
  /// start tile and was never drawn (MI-INT-02H O-5). It stays scene
  /// geometry so the aircraft waiting above it still hides it naturally.
  static vm.Vector3 startMarkerPosition(WorldPoint start) => vm.Vector3(
      start.x,
      terrainTopAt(start) + startMarkerClearance + startMarkerScale.y / 2,
      start.z);

  @override
  void apply(FlightSceneLayout layout) {
    if (!ready || _disposed) return;
    for (var i = 0; i < _dashes.length; i++) {
      final show = i < layout.dashes.length;
      _dashes[i].visible = show;
      if (show) placeSegment(_dashes[i], layout.dashes[i]);
    }
    _start.position = startMarkerPosition(layout.start);
    _target.position = _v(layout.target) + vm.Vector3(0, .35, 0);
    _targetTop.position = _v(layout.target) + vm.Vector3(0, .78, 0);
    _landing
      ..visible = layout.showLanding
      ..position = _v(layout.predictedEnd) + vm.Vector3(0, .25, 0);
    _landingTop
      ..visible = layout.showLanding
      ..position = _v(layout.predictedEnd) + vm.Vector3(0, .56, 0);
    aircraftHolder
      ..position = _v(layout.aircraft)
      ..rotation = vm.Quaternion.axisAngle(
          vm.Vector3(0, 1, 0), layout.aircraftYawRadians);
  }

  @override
  Widget viewport({required double aspect}) => withCompassLayer(
      fs.SceneView(scene, cameraBuilder: (_) => camera(aspect)), aspect);

  static const compassLayerKey = ValueKey('flight3d-compass-layer');

  /// The 3D view with the compass annotation layer above it, projected by
  /// the same [camera]. The layer ignores pointers and depth. Its own
  /// repaint boundary keeps it out of the per-frame scene repaint: it paints
  /// again only when the view's size or aspect changes.
  static Widget withCompassLayer(Widget sceneView, double aspect) =>
      Stack(fit: StackFit.expand, children: [
        sceneView,
        IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              key: compassLayerKey,
              painter: CompassAnnotationPainter(camera(aspect), aspect),
            ),
          ),
        ),
      ]);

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
