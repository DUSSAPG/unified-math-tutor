# MI-INT-02F: Mirrored 3D bearings repair (D-3)

**Status: host verification complete. D-3 (mirrored 3D scene) is root-caused and repaired, and tests using the real scene transforms confirm the repair. O-1 and O-2 have small repairs. O-3 was investigated and classified as retention, not a proven leak, with no code change. The two versionCode 6 R2 APKs are built and verified. The Pixel was not accessed, and nothing was installed or uninstalled. On-device confirmation of D-3 is still required.**

| Field | Value |
|---|---|
| Date | 2026-12-10 |
| Branch / worktree | `integration/mi-int-02-flutter-flight` / `unified_math_tutor_int02` |
| Base | `4454471`: MI-INT-02E-R2 Pixel report, NO-GO (D-3) |
| Implementation commit | **`94c1390`**, the source of both APKs below |
| Toolchain | Flutter 3.47.7 (engine `deb28748…`), AGP 8.11.1, Gradle 8.14 |
| Device baseline (unchanged, not accessed) | `1.0.0-uat.mi02.daae342`, versionCode 3 (R1) |
| Private evidence | `qa_evidence_private/MI_INT_02F_2026-12-10/`: `apk/` (APKs, merged manifests, `build_commands.txt`, `verify.txt`, `gpu_check.txt`, `lesson_check.txt`), `contrast.py`, sealed by `SHA256SUMS` |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

## 1. D-3 root cause

The 3D scene is drawn by `flutter_scene` (git `855a0d5…`), which uses **left-handed** coordinates. The flight layout uses **right-handed** coordinates. The renderer passed layout coordinates to the engine without converting them, so the scene was a mirror image.

| Source | What it shows |
|---|---|
| `flutter_scene` `camera.dart`, `Camera.right` and `_matrix4LookAt` | `right = up × forward`, with positive depth along `forward` and no x flip in the projection. This is a left-handed view. |
| `flutter_scene` `runtime_importer.dart:271` | Every glTF model is rooted under `diag(1, 1, -1)`. That is the engine's own right-handed→left-handed conversion. |
| `flight_path_math.dart` `WorldPoint`, `WorldScale.toWorld`, `yawRadians` | "Right-handed, +Y up, +X east, -Z north": `(east·u, h, -north·u)`, yaw `= -bearing`. |
| `scene_flight_renderer.dart` (vc5) | `_v(p) = Vector3(p.x, p.y, p.z)`, with every node parented to `scene.root`. There was no conversion. |
| Cockpit Math `lib/models/mission_scene_transform.dart` (read only) | It documents the same right-handed "-Z forward" convention, which this lab inherited. Whether Cockpit Math is affected was **not checked**, and Cockpit Math was not modified. |

**What this explains.** Every element was mirrored together: path, pins, aircraft yaw and the red north tick. That is why the scene was internally consistent and every mission could still be reached (R2 checks 2 and 5). It is also why the 2D plan and the compass overlay, which do not use the engine, were correct.

**Reproducing the device result on the host.** Projecting the vc5 mapping with the real camera gives the same quadrants seen on the Pixel. The table below uses the portrait scene area of 412×420. Screen angles run clockwise from straight up.

| Bearing | 000 | 045 | 090 | 135 | 180 | 225 | 270 | 315 |
|---|---|---|---|---|---|---|---|---|
| vc5 (R2) | 314° | 277° | 244° | 193° | 134° | 97° | 64° | 13° |
| **vc6 (fixed)** | **46°** | **83°** | **116°** | **167°** | **226°** | **263°** | **296°** | **347°** |

- **vc5:** the angles fall as the bearing rises (counter-clockwise). North is upper-left, east lower-left, south lower-right and west upper-right, exactly as observed in R2.
- **vc6:** the angles rise with the bearing (clockwise). North is upper-right, east lower-right, south lower-left and west upper-left. The 045/135/225/315 bearings each fall between their two cardinals.

The solver did not cause this. It was not changed.

## 2. The correction (`94c1390`)

| File | Change |
|---|---|
| `lib/features/flight_path_3d/scene_axes.dart` (new) | `SceneAxes.layoutToEngine()` is `diag(1, 1, -1)`, the same conversion the engine applies to glTF. `toEngine` and `pointToEngine` apply it to vectors and points. The helper is pure and depends only on `vector_math`. |
| `lib/features/flight_path_3d/scene_flight_renderer.dart` | **World root:** a `worldRoot` node carries `layoutToEngine`, and every scene node (terrain, ring, ticks, pads, pins, dashes, aircraft) is its child instead of a child of `scene.root`. Segment and yaw maths stay in layout space.<br>**Camera:** `cameraEye(aspect)` is the eye in layout space, south-south-east of the start with north away from the viewer. `camera()` converts it with `toEngine`. Distance, pitch, field of view and portrait widening are unchanged.<br>**Light:** defined in layout space and converted the same way. It comes from high in the south-east.<br>**Aircraft:** an explicit `aircraftHolder` takes the layout position and yaw. The GLB root's import `diag(1, 1, -1)` is replaced by a uniform 0.1 scale (`modelTransform()`), so the model stays in glTF's right-handed axes, like the layout, and the world root converts both together. vc5 reached the same result implicitly, because the `scale` setter discarded the import flip; it is now explicit.<br>**Testing:** `_segment` is renamed `placeSegment` (`@visibleForTesting`, body unchanged). |

**Not changed:**
- `flight_path_math.dart` and `flight_scene_layout.dart` (solver and layout);
- the 2D lab and `FlightPlanPainter`;
- crosswind and physics (none added);
- Flutter GPU gating and the D-2 fallback;
- the developer-only entry.

`flutter_scene` flips the triangle winding for nodes with a negative-determinant transform (`Node.globalTransform` `selfFlip`), so mirrored geometry is still drawn front-face out. **This needs device confirmation:** a winding fault would show as missing or inside-out faces.

## 3. Orientation tests (`test/flight_path_3d/scene_orientation_test.dart`, 15 tests)

These tests use the real transforms. Each one:
- builds the renderer's actual `createWorldRoot()` and real `fs.Node`s;
- composes them with flutter_scene's `Node.globalTransform`;
- projects with flutter_scene's `Camera.worldToScreen` and the real `SceneFlightRenderer.camera()`.

Only `fs.Scene` is not constructed, because it needs a GPU. No fake renderer is involved.

| Test | Portrait | Landscape |
|---|---|---|
| Bearings 000–315 in 45° steps turn clockwise on screen, making exactly one turn | PASS | PASS |
| North is up the screen and east is right of north. Exact quadrants: N upper-right, E lower-right, S lower-left, W upper-left | PASS | PASS |
| 045/135/225/315 each lie between their two cardinals | PASS | PASS |
| Compass ticks: the red north tick comes first, then E, S, W clockwise, with north above the start | PASS | PASS |

| Test | Result |
|---|---|
| **Control:** the vc5 mapping (no root, raw eye) turns counter-clockwise from N to E. This proves the suite distinguishes the two mappings. | PASS |
| World root is exactly the Z mirror (det −1); `toEngine` and `pointToEngine` agree | PASS |
| Camera eye is south of the start in layout space; `camera()` uses the converted eye | PASS |
| `placeSegment` dash ends land on the segment's a and b on screen, at all 8 bearings | PASS |
| Aircraft nose (model −Z) points along the path on screen at all 8 headings, within 2°. Holder and model carry no reflection of their own. | PASS |
| Each mission pin (M1–M4) lies on its stated bearing on screen. Flying that heading lands on the pin. | PASS |
| Restart and re-entry give an identical camera and root; Restart returns to the fresh 090 scene | PASS |

**Mutation check.** Temporarily restoring the identity mapping in `scene_axes.dart` made **9 of 15** tests fail. The file was then restored.

## 4. Secondary observations

| ID | Finding | Action |
|---|---|---|
| **O-1** dark-mode selected chip | **Measured.** From R2 shot `14_dark.png`, the label is white on `#8A9DC0`, a ratio of **2.74:1**, below the WCAG AA threshold of 4.5:1. The host test computes the same 2.74:1 from `AppTheme.dark()`.<br>**Cause:** `ColorScheme.dark` gets `secondary` from the secondary-text token (`#8A9DC0`) and `onSecondary` = white. With no container colours supplied, M3 chips use `secondaryContainer` = `secondary` with an `onSecondary` label. | **Repaired, 3D screen only.** `selectedChipLabel()` picks white or `#0B1120`, whichever has the higher contrast on the chip's actual fill. That gives **6.87:1** in dark mode. Light mode is unchanged (white is still the higher-contrast choice). Unselected chips keep the theme style.<br>**Not repaired:** the same theme pairing affects the 26 other `ChoiceChip(` uses in `lib/` (17 other files) in dark mode. That is outside this brief; it needs a theme-level fix and its own review. |
| **O-2** formula card at 200% text | **Confirmed** from shot `11`: at 2×, the card wraps to four lines over the start and aircraft area. The panel's first explanation line already shows "Distance = speed × time = … km/h × … h = … km" at every level, at the reader's text size. | **Repaired.** The overlay card is hidden at text scale ≥ 1.5 (`formulaCardMaxTextScale`). It still shows at 1.0 and 1.3. Tests cover 1.0, 1.3, 1.5 and 2.0, and check that the panel formula is still present. |
| **O-3** about 88 MB retained after exit | flutter_scene keeps process-lifetime GPU resources and has no public API to release them:<br>• GPU backend context (`Scene.initializeStaticResources`);<br>• BRDF/LTC lookup texture;<br>• memoised studio environment map (`Material.getDefaultEnvironmentMap`);<br>• shader pipeline cache (`scene_encoder.dart`).<br>Its memory-pressure hook frees only transient render targets. The R2 measurements match: memory plateaus across re-entries (365.6 → 362.8 → 363.8 MB), and the per-scene delta (about 22–33 MB) is released on each exit. | **Classified as measured retention, not a proven leak. No code change.** Proving or ruling out a leak needs a device run of 10 or more entry/exit cycles with `dumpsys meminfo` and `gfxinfo` per cycle. An owner decision is needed before any learner exposure. |

`test/flight_path_3d/flight_path_lab_3d_observations_test.dart` (7 tests):
- O-1 dark and light themes: label contrast ≥ 4.5 on the real fill, and the checkmark matches;
- an evidence test showing the theme-default pair is below 3:1;
- O-2 at four text scales.

## 5. Verification results

| Check | Result |
|---|---|
| `flutter analyze` | **No issues** |
| Full suite, default build | **4,108 passed, 0 failed, 1 skipped**: the 02E total of 4,086 plus 22 new tests |
| Full suite, `FLIGHT_PATH_3D_PROTOTYPE=true` | **4,107 passed, 0 failed, 2 skipped** |
| `test/flight_path_3d/`, default / flagged (rerun after the final comment-only edit) | 112 passed, 1 skipped / 111 passed, 2 skipped |
| Maths, layout, widget, fallback (D-2), Flutter GPU isolation (D-1) and dev entry tests | All pass, unchanged |
| Script gates (`unittest discover -s scripts`) | **90 passed**, including the Flutter GPU APK checker |
| Production lesson gate (`lesson_release_gate.py --env prod`) | **PASS**: 0 enabled, 0 approvals |
| Developer-only 3D entry | Unchanged. The default-build route checks still pass, and the hub guard passes. |

## 6. Artefacts (none installed)

| APK | versionName | SHA-256 |
|---|---|---|
| `MI_INT_02F_r2_debug_3d_94c1390.apk` | `1.0.0-uat.mi02f.94c1390.3d` | `ee60b0e4536016e4c1ac51d023e1de74e353eadb8307326051b22e79e8be742e` |
| `MI_INT_02F_r2_profile_3d_94c1390.apk` | `1.0.0-uat.mi02f.94c1390.3d-perf` | `2232ca25a37d2b1a6e2f1e6246ac2953db0ba880acbafa352e78ac92bc6aa9ac` |

Both APKs:
- package `com.quantumlab.mathtutor.gb`, **versionCode 6**, debuggable;
- signer `CN=Android Debug`, SHA-256 `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763`. This is the same signer as R1, so an in-place upgrade over vc3 is possible;
- `EnableFlutterGPU` **present** (`check_flutter_gpu_apk.py --expect present`);
- `ENV=prod`, with packaged production `enabledLessons: []`, `allowPendingReview: false` and 0 approval records.

The profile build also sets `FLIGHT_PATH_3D_PERF_LOG=true`. Earlier evidence folders are preserved (01F, 02B, 02C and 02E; the 02E `apk/` and `controls/` checksums re-verify).

## 7. Remaining device requirements (separately authorised R2 retest)

1. **D-3 on device:**
   - At 000, 045, 090, 135, 180, 225, 270 and 315, the dashed path, the aircraft nose and the landing pin must run clockwise viewed from above. Expected positions: north upper-right, east lower-right, south lower-left, west upper-left.
   - The red tick must mark north.
   - The 3D view must agree with the compass overlay and the panel's east/north figures.
2. **Mirrored geometry:**
   - The trainer and terrain cuboids must show no missing, inside-out or dark faces.
   - Lighting must look plausible, with the sun from the south-east.
3. **Missions M1–M4:** each must still land "On target" with the solved heading and speed.
4. **O-1 on device:** the dark-mode selected chip must be legible.
5. **O-2 on device:** at 200% text, portrait and landscape, the overlay card must be absent and the panel must still show the formula.
6. **Regression of the R2 PASS checks:**
   - scene start (Vulkan), fallback, Restart and Exit;
   - persistence, Reduce Motion and the 2D labs;
   - performance and memory against the R2 figures (O-3 decision input).
7. Human TalkBack: **NOT TESTED** (unchanged).

## 8. Recommendation

D-3 is repaired on the host and verified with the engine's own transforms. The vc6 R2 APKs are ready for a separately authorised Pixel retest. Do not treat D-3 as closed until that retest confirms orientation and face rendering on the device. Educational acceptance: **NO-GO**. Public release: **NO-GO**. Nothing has been pushed, merged or deployed.
