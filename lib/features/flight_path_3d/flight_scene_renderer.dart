// Flight Path Lab 3D prototype: renderer boundary and measurement probe.
//
// No flutter_scene import here. The screen talks only to this interface, so
// widget tests use a fake renderer and the mathematics never depends on the
// GPU. Pattern adapted from Cockpit Math's MissionRenderer (commit 9691443).
import 'dart:convert';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'flight_scene_layout.dart';

abstract class FlightSceneRenderer {
  bool get ready;

  /// Loads assets and builds the fixed scene. Throws on failure; the screen
  /// then shows the 2D plan instead.
  Future<void> initialize(FlightPerfProbe probe);

  /// Copies [layout] into the scene. Never allocates GPU resources.
  void apply(FlightSceneLayout layout);

  Widget viewport({required double aspect});

  void dispose();
}

typedef FlightSceneRendererFactory = FlightSceneRenderer Function();

/// Host-side measurements for the device session. Records:
/// - initialization phases (Stopwatch, wall clock, microseconds);
/// - asset-loading failures;
/// - per-frame build and raster durations from the engine (FrameTiming).
///
/// It does not measure GPU execution time or memory: memory is read
/// externally (adb dumpsys meminfo) during the reviewed device session.
class FlightPerfProbe {
  FlightPerfProbe({this.log = false});

  /// When true (only with --dart-define=FLIGHT_PATH_3D_PERF_LOG=true), each
  /// summary is printed as one "FLIGHT3D_PERF {json}" line for logcat.
  final bool log;

  final phasesMicros = <String, int>{};
  final assetFailures = <String>[];
  final _build = <int>[], _raster = <int>[], _total = <int>[];
  bool _listening = false;

  Future<T> phase<T>(String name, Future<T> Function() body) async {
    final sw = Stopwatch()..start();
    try {
      return await body();
    } finally {
      phasesMicros[name] = sw.elapsedMicroseconds;
    }
  }

  void assetFailure(String asset, Object error) =>
      assetFailures.add('$asset: $error');

  void startFrameTimings() {
    if (_listening) return;
    _listening = true;
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  void stopFrameTimings() {
    if (!_listening) return;
    _listening = false;
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
  }

  @visibleForTesting
  void addTimings(List<FrameTiming> timings) => _onTimings(timings);

  void _onTimings(List<FrameTiming> timings) {
    for (final t in timings) {
      _build.add(t.buildDuration.inMicroseconds);
      _raster.add(t.rasterDuration.inMicroseconds);
      _total.add(t.totalSpan.inMicroseconds);
    }
  }

  static Map<String, num> stats(List<int> v) {
    if (v.isEmpty) return const {'n': 0};
    final s = [...v]..sort();
    int pct(double p) => s[((s.length - 1) * p).round()];
    return {
      'n': s.length,
      'meanMs': s.reduce((a, b) => a + b) / s.length / 1000,
      'p50Ms': pct(.5) / 1000,
      'p90Ms': pct(.9) / 1000,
      'p99Ms': pct(.99) / 1000,
      'maxMs': s.last / 1000,
    };
  }

  Map<String, Object> summary() => {
        'phasesMicros': phasesMicros,
        'assetFailures': assetFailures,
        'frameBuild': stats(_build),
        'frameRaster': stats(_raster),
        'frameTotalSpan': stats(_total),
        'gpuExecutionTimeMeasured': false,
        'memoryMeasured': false,
      };

  void report(String event) {
    if (log) debugPrint('FLIGHT3D_PERF ${jsonEncode({'event': event, ...summary()})}');
  }
}
