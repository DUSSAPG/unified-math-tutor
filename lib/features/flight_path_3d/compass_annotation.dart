// Flight Path Lab 3D prototype: compass annotation layer (MI-INT-02H O-4).
//
// The compass ring and cardinal ticks are map annotations, not terrain. As
// depth-tested scene geometry at 0.06-0.07 units high they sat inside raised
// terrain tiles: the south tick and the ring's south-west arc were buried in
// the hill tile south of the start (top 0.18) and never drawn. This layer
// draws them over the scene instead, independent of depth.
//
// Positions are unchanged: the same FlightSceneLayout points, converted to
// engine space exactly as the world root does, projected by the same camera
// the SceneView renders with (flutter_scene's Camera.worldToScreen, logical
// pixels). This file computes no maths of its own.

import 'package:flutter/widgets.dart';
import 'package:flutter_scene/scene.dart' as fs;

import 'flight_scene_layout.dart';
import 'scene_axes.dart';

/// The compass as screen segments in logical pixels, origin top-left.
class CompassAnnotation {
  const CompassAnnotation(this.ring, this.ticks);

  /// One chord per [FlightSceneLayout.compassRing] segment.
  final List<(Offset, Offset)> ring;

  /// North, east, south, west, as [FlightSceneLayout.cardinalTicks].
  final List<(Offset, Offset)> ticks;

  /// Projects the layout's compass through [camera] for a view of [size].
  /// A segment with an end behind the camera is left out (never the case
  /// for the lab's fixed camera).
  static CompassAnnotation project(fs.Camera camera, Size size) {
    List<(Offset, Offset)> each(List<SceneSegment> segments) => [
          for (final s in segments)
            if ((
              camera.worldToScreen(SceneAxes.pointToEngine(s.a), size),
              camera.worldToScreen(SceneAxes.pointToEngine(s.b), size),
            )
                case (final Offset a?, final Offset b?))
              (a, b),
        ];
    return CompassAnnotation(
      each(FlightSceneLayout.compassRing()),
      each(FlightSceneLayout.cardinalTicks()),
    );
  }
}

/// Paints [CompassAnnotation] over the 3D view. Colours match the former
/// scene meshes: white ring, red north tick, dark slate E/S/W ticks.
class CompassAnnotationPainter extends CustomPainter {
  CompassAnnotationPainter(this.camera, this.aspect);

  final fs.Camera camera;

  /// The aspect [camera] was built for; the only input that changes it.
  final double aspect;

  static const ringColor = Color(0xF2FFFFFF);
  static const northColor = Color(0xFFD9261F);
  static const tickColor = Color(0xFF262E38);
  // Keep the annotation legible without letting thick strokes read as
  // extensions of the aircraft wings. Projection/radius/positions are unchanged.
  static const ringWidth = 1.5, tickWidth = 3.5;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final c = CompassAnnotation.project(camera, size);
    final ring = Paint()
      ..color = ringColor
      ..strokeWidth = ringWidth
      ..strokeCap = StrokeCap.round;
    for (final (a, b) in c.ring) {
      canvas.drawLine(a, b, ring);
    }
    for (var i = 0; i < c.ticks.length; i++) {
      final (a, b) = c.ticks[i];
      canvas.drawLine(
          a,
          b,
          Paint()
            ..color = i == 0 ? northColor : tickColor
            ..strokeWidth = tickWidth
            ..strokeCap = StrokeCap.butt);
    }
  }

  @override
  bool shouldRepaint(CompassAnnotationPainter old) => old.aspect != aspect;
}
