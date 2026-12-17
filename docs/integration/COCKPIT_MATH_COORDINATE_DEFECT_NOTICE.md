# Defect notice: Cockpit Math Navigation & Wind 3D scene draws east and west mirrored

**For: Cockpit Math owner. Raised by: Math Intelligence MI-INT-02G (from MI-3D-ENGINE-01, `b13de37`). Cockpit source was not modified, and no Cockpit build was made or installed.**

| Field | Value |
|---|---|
| Date | 2026-12-11 |
| Cockpit baseline | `9691443` (read through `git show`; the checkout is untouched) |
| Renderer | flutter_scene git `855a0d530be3599c1c1ad09e019701999a0e683f` (`pubspec.yaml:35-39`) |
| Affected screen | Crosswind Navigation 3D (`lib/features/navigation_wind/scene_adapter.dart`) |
| Not affected | Navigation maths and debrief figures. The 2D renderer. Bingo Fuel, which is a 2D `CustomPainter`. |
| Severity | Teaching error in a visual: crosswind arrows and drift appear on the wrong side. The numbers are correct. |
| Private evidence | `qa_evidence_private/MI_3D_ENGINE_01_2026-12-11/` |

## 1. Evidence

| Source | Observation |
|---|---|
| Cockpit Pixel screenshot `benchmarks/navigation_wind_v1_1/3d-B/03-flight-drift.png` (scenario B: wind FROM 090°, "The wind arrow points downwind", so it should point west) | The arrow points to the screen **right**. The route (true north) runs up and to the left, so screen-right is the eastern side. **The westward arrow is drawn pointing east.** |
| `3d-C/03-flight-drift.png` (wind FROM 270°, so it should point east) | The arrow points **left**. This is mirrored the same way, which is why the B/C comparison looked consistent. |
| Host projection (Cockpit's `world()` and `camera()` copied verbatim, projected with flutter_scene `Camera.worldToScreen` at the same ref) | Screen angles clockwise from up: **N 334°, E 255°, S 154°, W 75°**, which is counter-clockwise. The scenario B arrow comes out at dx = **+171 px (right)**, matching the device screenshot. |

## 2. Cause

- **The wrong assumption.** `lib/models/mission_scene_transform.dart:12-13` describes the scene as "a standard right-handed 'camera forward is -Z' scene convention, matching most glTF-based engines including flutter_scene". At this ref, flutter_scene is **left-handed**:
  - its camera builds `right = up × forward` with positive depth along forward (`lib/src/camera.dart`, `_matrix4LookAt`);
  - its glTF importer roots every model under `diag(1, 1, -1)` to convert right-handed assets (`lib/src/runtime_importer/runtime_importer.dart:271`).
- **The unconverted mapping.** `scene_adapter.dart:49-50` maps `world(p) = (3·east, h, 4.5 − 3·north)`, a right-handed east → +x, north → −z layout. It passes this to the engine without conversion, and the camera at `:129` is placed in engine space.
- **Why it went unnoticed.** A Z mirror leaves north where it is, so the northbound route still looks right; only east and west swap. The V1.1 check confirmed that C mirrors B relative to B, not the absolute direction (`AVIATION_NAVIGATION_WIND_V1_1_CORRECTIVE_REPORT.md:45`). The scene has no east/west labels.
- **Aircraft model.** `scene_adapter.dart:56` sets `aircraft.modelRoot!.scale`. flutter_scene's `scale` setter recomposes the transform, which discards the importer's flip. The model is therefore also unconverted, so it stays consistent with the mirrored scene.

## 3. Correction proven in Math Intelligence (MI-INT-02F, `94c1390`)

Math Intelligence's Flight Path Lab had the same mapping and the same symptom (MI-INT-02E-R2, D-3). The correction:

1. **One world root.** A root node carries `diag(1, 1, -1)`, the importer's own conversion, and every scene node is parented to it. Domain mapping and segment maths stay in right-handed layout space.
2. **Camera and light.** The camera eye and the light direction are defined in layout space and converted with the same flip (`z → −z`).
3. **Aircraft.** The aircraft's pose sits on a holder node. The model root's transform is set explicitly to a uniform scale, so it stays in glTF's right-handed axes under the converting root.
4. **Winding.** flutter_scene flips triangle winding for negative-determinant transforms, so no material or cull change is needed. This still needs device confirmation.

Reference: `lib/features/flight_path_3d/scene_axes.dart` and `scene_flight_renderer.dart` in `unified_math_tutor_int02`. For Cockpit, the equivalent change is to parent the `NavigationSceneAdapter` nodes and the aircraft to such a root, and to convert the eye from `camera()` with the same flip. The navigation maths must not be changed.

## 4. Recommended Cockpit regression cases

Project real scene positions with `Camera.worldToScreen`. Scene nodes, their transforms and the camera can be built on the host; only `fs.Scene` needs a GPU.

1. **Cardinal order.** Points at true bearings 000/090/180/270 around the route midpoint run **clockwise** on screen. Repeat at 045/135/225/315; each must lie between its neighbours.
2. **Wind arrow side.** For wind FROM 090°, the arrow's screen direction is clockwise-west of the route (the cross product with the route vector has the expected sign). FROM 270° gives the opposite.
3. **Drift side.** In the scenario B first flight, the amber track ends on the screen side that corresponds to domain west of the route. Scenario C ends on the east side. The correction-track signs are checked the same way.
4. **Aircraft nose.** The model −Z axis projects along the heading line at 000, 090, 180 and 270.
5. **Mutation control.** The same tests must fail when the conversion root is replaced with the identity.
6. **Device check.** Repeat the scenario B and C screenshots. Expected: B's arrow points to the western side, and the drift runs west of the route.

**Cockpit acceptance is outside Math Intelligence's scope. This notice records the defect and a proven correction only.**
