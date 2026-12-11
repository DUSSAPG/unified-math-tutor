# MI-3D-ENGINE-01: Cockpit Math / GLINT / flutter_scene renderer review

**Recommendation: A. Keep flutter_scene and accept the corrected 02F implementation (`94c1390`, report `2ceb0f7`).** Reusing more of Cockpit Math (B) would bring back the mirror, because Cockpit's navigation scene has the same defect. A GLINT prototype (C) has no measurable benefit to justify it.

| Field | Value |
|---|---|
| Date | 2026-12-11 |
| Math Intelligence | `unified_math_tutor_int02` at `2ceb0f7` (not modified by this review) |
| Cockpit Math | Baseline `9691443`, read only through `git show` and `git grep`. Checkout untouched (HEAD `5d3a134`, 159 entries). |
| GLINT sources | Pub cache only: `hosted/pub.dev/glint_engine-0.3.0` and `git/glint-f9dcebd…` (same 0.3.0). Nothing downloaded or installed. |
| Private evidence | `qa_evidence_private/MI_3D_ENGINE_01_2026-12-11/`: Cockpit B/C Pixel screenshots and the host projection result, sealed by `SHA256SUMS` |
| Device | Not accessed. Nothing installed or uninstalled. |
| Educational acceptance / public release | **NO-GO / NO-GO** |

## 1. Cockpit Math, verified at `9691443`

**Q1. Which renderer does Cockpit use?** It uses **flutter_scene**, pinned to the same git ref as Math Intelligence:
- `pubspec.yaml:35-39`: `flutter_scene` git `855a0d530be3599c1c1ad09e019701999a0e683f`, `packages/flutter_scene`;
- the `scene` override at the same ref (`:55-59`);
- `pubspec.lock:230-236` (resolved-ref identical).

Only two screens render through it, each with an `fs.SceneView`:
- `lib/features/aircraft_controls/renderer.dart:205`;
- `lib/features/navigation_wind/scene_adapter.dart:209`.

Bingo Fuel (`lib/screens/bingo_fuel_scene_screen.dart:256`) is a 2D `CustomPainter`. Its `MissionSceneTransform` is never drawn through flutter_scene.

**Q2. Is GLINT integrated in Cockpit?** **No.**
- There is no dependency or import at `9691443`.
- `AVIATION_3D_MISSION_ARCHITECTURE_V1.md:45` says: "Introduce no Glint, Unreal or second 3D framework."
- GLINT exists only in separate projects: HumanPattern, Astraeum, Dino Polo, the MedFrame comparison, and the `glint_explorer` experiment APK.

**Q3. What did Math Intelligence reuse?**
- The same flutter_scene ref.
- A byte-identical `trainer.glb` (SHA-256 prefix `f3a2d9a0bd494a28` in both).
- The patterns cited in `scene_flight_renderer.dart:3-8`:
  - unit cuboid segments, with the same `atan2(d.x, d.z)` yaw (`scene_adapter.dart` `segment`);
  - fixed node pools;
  - `Node.fromGlbBytes` with a 1024 texture cap;
  - staged warm-up across frame boundaries;
  - deferred disposal.
- The spherical yaw/pitch camera formula.
- The world mapping east → +x, north → −z.
- Setting the import root's `scale` (`aircraft.modelRoot!.scale = .30` in Cockpit).

**Q4. What was rewritten or adapted?**
- `FlightSceneLayout`, which is pure data, together with the terrain, compass ring and ticks.
- The `FlightPerfProbe` telemetry, instead of Cockpit's `v3_telemetry`.
- A local warm-up, instead of importing `warmUpScene`.
- The 02E GPU opt-in and the 2D fallback.
- The 02F world root, converted camera and light, and explicit aircraft holder.

**Q5. Does Cockpit render correctly on the Pixel? No. It has the same mirror.**

| Evidence | Result |
|---|---|
| Cockpit's mapping | `world(p) = (3·east, h, 4.5 − 3·north)` (`scene_adapter.dart`). Right-handed coordinates go into the same left-handed engine with no conversion. |
| Host projection of Cockpit's exact `world()` and `camera()` formulas through flutter_scene `855a0d5` | N 334°, E 255°, S 154°, W 75°: **counter-clockwise**. |
| Cockpit's own Pixel screenshot `benchmarks/navigation_wind_v1_1/3d-B/03-flight-drift.png` (wind FROM 090°, "arrow points downwind" = west) | The arrow points to screen **right**. The host projection predicts dx = +171 px (right). **Device and host agree: west is drawn to the east.** |
| Why it went unnoticed | A mirror leaves north in place, so the northbound route looks right. The V1.1 report (`AVIATION_NAVIGATION_WIND_V1_1_CORRECTIVE_REPORT.md:45`) checked that scenario C mirrors B relative to B, not the absolute east–west direction. The scene has no east/west labels. |
| Source of the false assumption | `lib/models/mission_scene_transform.dart:12` says the right-handed "−Z forward" convention matches "most glTF-based engines including flutter_scene". At this ref, flutter_scene is left-handed: `camera.dart` sets `right = up × forward`, and `runtime_importer.dart:271` roots glTF under `diag(1, 1, −1)`. Its changelog records no handedness change. |

Cockpit's aircraft-controls explorer keeps the importer's flip on its model (`renderer.dart:85`), so the model itself is correctly handed. That view has no compass, so its screen-relative left/right was not assessed here.

**Q6. Can Cockpit's conversion and camera be reused directly?** **No.** Cockpit has no layout-to-engine conversion. Reusing its mapping and camera unchanged would bring D-3 back exactly. The 02F `SceneAxes` world root is the correction Cockpit's navigation scene would also need. That is for Cockpit's owner to decide; Cockpit was not modified.

## 2. GLINT 0.3.0 compared with flutter_scene (ref `855a0d5`, 0.24.3)

| Area | flutter_scene (in use) | GLINT 0.3.0 (pub cache) |
|---|---|---|
| GLB loading | Runtime glTF/GLB importer with texture size cap. Recent glTF extensions (`CHANGELOG` 0.24.x). The Cockpit trainer is proven on the Pixel (R2). | GLB loader `lib/src/assets/glb.dart` (KTX2/basisu). Not tested with `trainer.glb`. In MedFrame's three-way control on the Pixel, GLINT rendered the shared GLB "very dark" (`MEDFRAME_SPRINT48_RENDERER_DECISION.md:15-17`). |
| Coordinate convention | **Left-handed.** Needs the 02F `diag(1, 1, −1)` root. | **Right-handed.** `vm.makeViewMatrix` / `makePerspectiveMatrix` (`gpu/game_view.dart:601-611`). The layout would map without conversion. This is the only structural advantage, and 02F already removes the need for it. |
| Camera | `PerspectiveCamera` eye/target/up. `worldToScreen` is public and works on the host without a GPU, which the 02F tests use. | Eye/target/up per frame. No equivalent host projection API was found. |
| Heading / rotation | Node TRS with quaternions. Winding is flipped automatically for mirrored transforms. | Per-instance transforms. Fixed counter-clockwise back-face culling (`game_view.dart:597-598, 728-729`), so mirrored transforms would render inside out. |
| Scene graph | Full node hierarchy (parent transforms, `globalTransform`). | Game instances in `GlintGameView`, plus physics and audio modules (a broader engine than the lab needs). |
| GPU initialisation | Flutter GPU. Needs the `EnableFlutterGPU` meta-data (02E D-1). | Same requirement (`README.md:90-107`). No change to the D-1 work. |
| Rendering performance | MI R2 on the Pixel 6a: build p99 about 11.9 ms, raster p99 about 8.7 ms, about 60 Hz. | No MI measurement. Other apps' point observations on the Pixel: 54–61 fps on a 256-triangle fixture (HumanPattern P2:106), 17–61 fps (P3A:91), 43.8 fps short rotation (MedFrame:168). These are different scenes and **not comparable**. |
| Memory | About 88 MB retained after first use: process-lifetime static GPU caches, a plateau rather than a proven leak (02F O-3). | 132.1 MiB host PSS for a whole small control app (MedFrame:164). This is a different app and baseline, so **not comparable** with MI's 88 MB figure. |
| Lifecycle | MI defers disposal until `SceneView` unmounts. No device errors in R2. | Upstream disposal race: a render-stats `ValueNotifier` was used after dispose on Back. HumanPattern carries a local patch (`third_party/glint_engine/lib/src/gpu/game_view.dart:1048-1051`, `HUMANPATTERN_GLINT_P2_ACCEPTANCE.md:14-18`). |
| Flutter 3.47.7 | In use. 4,108 tests pass. | Built on 3.47.7 stable by HumanPattern and the MedFrame control (`environment flutter >=3.44.1`). The 0.2.1 changelog records breakage from Flutter GPU API churn. |
| Portability | Android, iOS, macOS, plus web/desktop backends in the package. | iOS, macOS and Android only. No software fallback (`pubspec.yaml` `platforms`). |
| Maintenance risk | Git-pinned ref, not a pub release. Already shared with Cockpit, and patterns proven in two apps. | Single-maintainer 0.x engine with one known lifecycle bug. Would add a second renderer, contrary to Cockpit's architecture rule. |

## 3. Mathematical and rendering parity at `2ceb0f7`

The authoritative maths (`flight_path_math.dart`, `flight_scene_layout.dart`) is unchanged. On 2026-12-11, `scene_orientation_test.dart` (real flutter_scene nodes and camera projection) together with the maths and layout tests: **52 passed, 0 failed**.

Screen angles below are clockwise from up, portrait:

| Bearing | 000 N | 045 | 090 E | 135 | 180 S | 225 | 270 W | 315 |
|---|---|---|---|---|---|---|---|---|
| 02F | 46° | 83° | 116° | 167° | 226° | 263° | 296° | 347° |

- The angles increase clockwise from north. North is upper-right, east lower-right, south lower-left, west upper-left.
- The aircraft nose follows the path within 2° at all 8 headings.
- The M1–M4 pins lie on their bearings, and flying each solved heading reaches the pin.
- Dash endpoints match their segments.
- The red north tick is first, with ticks clockwise after it.

The same projection method, applied to Cockpit's mapping, reproduced Cockpit's real Pixel screenshot (§1 Q5). That is independent evidence that the host projection predicts device orientation. Device confirmation of vc6 is still required.

## 4. Recommendation

**A. Keep flutter_scene and accept the 02F correction** for the developer-only prototype.

- **Root cause.** The mirror came from a convention mismatch, not an engine defect. 02F fixes it with one conversion that matches flutter_scene's own importer, and engine-level tests guard it.
- **Why not B.** Reusing more of Cockpit gains nothing for orientation. Cockpit's navigation scene has the same mirror, and its transform comment states the wrong assumption.
- **Why not C.**
  - The only GLINT advantage is native right-handedness, which 02F already provides.
  - Every measured GLINT figure available locally comes from other apps and scenes.
  - GLINT brings a known lifecycle bug, narrower platform support and a second-renderer maintenance cost.
  - There is no identified, measurable benefit, so C is not selected.

**Follow-ups (owner decisions; no action taken):**
1. **Authorised Pixel retest of the vc6 R2 APKs** to confirm the bearings, mirrored-face rendering, O-1 and O-2.
2. **Cockpit's owner should be told** that the Navigation & Wind 3D scene draws east–west mirrored on the device (crosswind arrows and drift sides reversed), and that `mission_scene_transform.dart:12` misstates flutter_scene's handedness. The 02F `SceneAxes` approach is the proven correction. Cockpit was not modified.
3. **O-3 retention** stays an owner decision before any learner exposure. It does not argue for GLINT without a like-for-like measurement.
