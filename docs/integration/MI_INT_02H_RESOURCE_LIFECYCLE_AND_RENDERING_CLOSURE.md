# MI-INT-02H: Bounded 3D Resource Lifecycle and Rendering Closure

| | |
|---|---|
| Date | 2026-12-11 |
| Worktree / branch | `unified_math_tutor_int02` / `integration/mi-int-02-flutter-flight` |
| Baseline | `974c59e` (MI-INT-02G report), on `1edf3af`, `b13de37`, `2ceb0f7`, `94c1390` |
| Scope | O-4 compass visibility (repaired, host-verified, `b0e6831`); O-5 start marker (repaired in the scene after owner decision, §11); O-3 retained resources (investigated, not changed); resource acceptance protocol (prepared; run in the separate device report) |
| Device | **Not accessed.** This brief stops at hardware-test readiness. |
| Educational acceptance | **NO-GO** (unchanged) |
| Public release | **NO-GO** (unchanged) |

## 1. Summary

- **O-4 is repaired in the presentation layer.** The south compass tick was not hidden *behind* terrain. It was *inside* it: the tick (y 0.05–0.09) and the ring's arc from about 150° to 210° (y 0.05–0.07) lie within the hill tile south of the start, whose top is at y 0.18. The compass is now an annotation layer painted over the 3D view. It uses the same layout points and the same camera projection, and depth does not apply. Camera, headings, aircraft, terrain and mission maths are unchanged. There are 37 new regression tests and a mutation check.
- **O-3 is explained in part.** All per-scene resources have an owner and a release path. Four things can keep GPU memory after exit:
  1. flutter_scene's process-lifetime caches;
  2. GPU objects that are disposed but not yet collected, because `releaseTexture` is a no-op on native Impeller and memory waits for the Dart collector;
  3. allocator or driver retention;
  4. the platform memory-pressure path, which is the only automatic release.

  The existing evidence cannot divide the 72.7 MB among them. The retention is still bounded and does not grow, and nothing was changed. The protocol in §6 includes two attribution steps that need no code change.
- **The resource protocol and budget are prepared** (§6, §7) for owner approval. No new device measurement is claimed.
- **Recommendation: GO for a bounded Pixel session** (vc7 APKs from the 02H commit), subject to authorisation. NO-GO for learner exposure and release.

## 2. Phase 1: baseline verification

| Item | Result |
|---|---|
| HEAD / tree at start | `974c59e`, clean, branch `integration/mi-int-02-flutter-flight` |
| Accepted commits | `94c1390` (02F fix), `2ceb0f7`, `b13de37`, `1edf3af`, `974c59e`: all present |
| R1 vc3 APK (`MI_INT_02B/apk/…daae342_debug.apk`) | `bbdea951…9e88`: matches |
| vc6 debug 3D (`MI_INT_02F/apk/…r2_debug_3d_94c1390.apk`) | `ee60b0e4…742e`: matches |
| vc6 profile 3D (`…r2_profile_3d_94c1390.apk`) | `2232ca25…a9ac`: matches |
| Evidence seals (`sha256sum -c`) | 02F (11 files), ENGINE-01 (5), 02G (81): **all OK** |
| 3D engine configuration | `flutter_scene` git ref `855a0d5…` (pinned, as Cockpit 9691443). The Flutter GPU opt-in exists only in the `flightPath3dGpu` overlay manifest. The route requires `FLIGHT_PATH_3D_PROTOTYPE=true` and a non-release build (`BuildFlags.flightPath3dDevEntry`). |
| Protected checkout | `5f49c50`, 24 entries, fingerprint `6ffe17451c970287`: unchanged |
| Cockpit Math checkout | `5d3a134`, 159 entries: unchanged, not modified |

**Resource ownership contract (as built at `974c59e`):**
- The screen owns one renderer per attempt. `dispose()` and the 2D fallback both call `renderer.dispose()`.
- The renderer defers `scene.dispose()` to a post-frame callback, so it runs after `SceneView` has unmounted and stopped its ticker.
- The node pool is fixed: a slider change allocates nothing.

## 3. Phase 2: O-4 compass visibility

### Root cause

`FlightSceneLayout.terrain()` gives two hill tiles at the start (host computation using the layout's own hash):

| Tile | Kind | Top (y) | What it contains |
|---|---|---|---|
| (0, 0), the start | hill | 0.10 | the start marker (y 0–0.06): see O-5 |
| (0, +1), south of the start | hill | **0.18** | the **south tick** (y about 0.05–0.09) and the ring arc from about 150° to 210° (y about 0.05–0.07) |
| (0, −1), (+1, 0), (−1, 0) | field / grass | 0.00–0.02 | N, E, W ticks: above the surface, visible |

The compass is drawn as depth-tested opaque meshes, so the GPU correctly hides geometry inside a solid. The 02G nose-zoom screenshots show exactly this: no south tick, no south-west arc, no blue start disc. Projection was never wrong. The 02G measurements matched the expected projection to within ±1.5°.

### Options considered

| Option | Decision |
|---|---|
| Depth-independent material in flutter_scene | Rejected. `Material.depthCompare` is `@internal` and only applies in the translucent pass. It needs a custom preprocessed `.fmat` shader, which is effectively an engine-level change and a new shader asset. |
| Raise the compass or lower the hill | Rejected. Changing the compass height would move the projected positions, and the brief rules out changing terrain to expose an annotation. |
| **Separate annotation layer** (chosen) | A Flutter `CustomPaint` above the `SceneView`. It projects the existing layout points with the same camera through flutter_scene's own `Camera.worldToScreen` (logical pixels, the method 02G validated on the device). |

### Repair

- `lib/features/flight_path_3d/compass_annotation.dart` (new, 90 lines):
  - `CompassAnnotation.project(camera, size)` converts each `FlightSceneLayout.compassRing()` / `cardinalTicks()` endpoint with `SceneAxes.pointToEngine`, which is the world root's conversion, and projects it.
  - `CompassAnnotationPainter` draws 36 ring chords (white) and 4 ticks (north red, E/S/W slate): the colours of the former meshes.
  - The file computes no maths of its own.
- `scene_flight_renderer.dart`:
  - The 36 ring and 4 tick meshes are no longer added to the scene, so the compass is not drawn twice and the scene has 40 fewer nodes.
  - `viewport()` returns `withCompassLayer(SceneView, aspect)`: a `Stack` with the layer inside `IgnorePointer` and `RepaintBoundary`.
  - The layer paints once per size or aspect, not on every scene frame. Pointers pass through to the scene.
- Unchanged: `camera()` / `cameraEye()`, `SceneAxes`, heading and yaw conventions, aircraft holder, terrain, missions, `FlightSceneLayout`, the 2D fallback plan and the screen.

**Trade-off.** As an annotation, the compass is drawn above everything in the scene, including the aircraft while it crosses the ring during a Test Flight. That is the usual behaviour for map annotations, but it needs a visual check on the device (§8, R-2).

### Regression coverage (`test/flight_path_3d/compass_annotation_test.dart`, 37 tests)

Each check runs in three viewports: Pixel 6a as measured in 02G (411.4×352.4), portrait 412×420, and landscape 560×380.

| Check | Tests |
|---|---|
| Root cause: S tick is inside terrain, N/E/W are not | 1 |
| Source guard: the scene builds no compass meshes; the viewport uses the layer | 1 |
| Every overlay endpoint equals the scene projection through a real world root (≤ 1e-3 px) | 3 |
| All 4 ticks and all 36 ring chords are inside the view (visibility) | 3 |
| Ticks run N, E, S, W clockwise; N upper-right, S lower-left (02G orientation) | 3 |
| **All eight principal headings** 000–315: the flight path crosses the ring on its own bearing; for cardinals, the tick lies on the path ray, on the path side | 24 |
| Widget: layer above the scene, own repaint boundary, 40 lines in order (36 ring, then red north, then 3 slate), taps reach the scene | 1 |
| Repaint only on aspect change | 1 |

**Mutation check.** Projecting the layout points without the layout→engine conversion (the R2 mirror) fails **12 of 37** tests, including the endpoint-equality, clockwise-order and heading-crossing tests. The original file was restored.

## 4. Phase 3: O-3 retained resource investigation

The source is flutter_scene at `855a0d5` (pub cache, read only), together with this app's renderer.

### Resource ownership

| Resource | Owner / lifetime | Released by |
|---|---|---|
| GPU backend / Flutter GPU context, base shader library | Process (`Scene.initializeStaticResources`, memoised) | Never (process exit) |
| BRDF/LTC lookup atlas | Process (`Material._brdfLutTexture`) | Never. Small. |
| Default studio environment map (256×128 source plus radiance mips) | Process (`Material._defaultEnvironmentMap`, built in warm-up) | Never. Under 1 MB. |
| Render pipeline cache (`scene_encoder.dart:394`, module-level map) | Process | Never. Driver-side pipeline objects. |
| Memory-pressure observer | Process (registered once) | n/a |
| Texture / scene-template registries | Process, **only for registry asset loads**. `Node.fromGlbBytes` (our path) does not use them. | n/a for this lab |
| `fs.Scene`, its `Surface` (per-view swapchain ring of 2, transient pool: HDR colour, depth, post-process chain) | Per scene (one per lab entry) | `Scene.dispose()` → `Surface.dispose()`, post-frame after `SceneView` unmounts |
| Node graph, meshes, materials, GLB geometry and textures (≤ 1024 px) | Per scene (renderer fields) | Unreachable after dispose. **Reclaimed when the Dart collector finalises them.** |
| `SceneView` ticker | Per view | Widget unmount |

### Key findings

1. **Explicit GPU release is a no-op on native.** `ImpellerGpuHost.releaseTexture` / `releaseBuffer` are empty (`gpu/impeller/host.dart:55`, `TODO(gpu-release): flutter_gpu has no explicit release, so native memory still waits for the collector`). `Scene.dispose()` makes the per-scene textures unreachable. Their GPU memory returns only when the Dart GC finalises the `flutter_gpu` wrappers (`NativeFieldWrapperClass1`). The Dart source does not show whether the engine reports their native size to the collector. **Not established.**
2. **The transient render-target pool has no eviction of its own.** The source says it "settles at the high-water mark … and holds that for the life of the process" while its surface lives. The pool belongs to the scene's surface, which is disposed on exit, so it should not outlive the lab. The one automatic shed is `releaseTransientRenderTargets()` on platform memory pressure (`didHaveMemoryPressure`), which is on by default.
3. **Backgrounding.** Neither the app nor flutter_scene releases GPU resources on pause. While the app is hidden, Flutter stops scheduling frames, so the scene stops rendering but keeps its resources. Android memory pressure reaches flutter_scene only through the observer in finding 2.
4. **Reuse between entries.** Each entry builds a new `Scene`, re-imports the GLB, and re-creates its surface and pool. It reuses only the process caches: context, shaders, pipelines, BRDF, environment map. This matches 02G: warm initialisation was 56–72 ms against 290 ms cold.

### Evidence-supported conclusions

- The 02G pattern fits these explanations:
  - GL mtrack 21.6 → 111.6 MB in the scene, then **exactly 94.3 MB** after each of 6 exits;
  - PSS retained 75–90 MB, with no growth.

  Several mechanisms would all produce an identical plateau: process caches, one generation of disposed-but-uncollected scene objects that are replaced at each cycle, and allocator block retention. The existing measurements **cannot attribute** the 72.7 MB among them.
- **It is not a demonstrated leak.** Retention did not grow over 6 cycles, and the per-scene share (about 17 MB GL) was released at each exit.
- **No defect in this app's ownership code was found.** Every per-scene object has one owner and one release path.
- **No change made.** No cache eviction, forced GC, engine teardown or engine modification. A proven fix would require one of:
  - an upstream explicit-release API in flutter_gpu;
  - an owner-approved call to the public `releaseTransientRenderTargets()`, but only if attribution shows the pool is the retained memory;

  either needs separate authorisation.

## 5. Phase 5: regression (host)

| Check | Result |
|---|---|
| `flutter analyze` | **No issues** |
| Full suite, default build | **4,145 passed, 0 failed, 1 skipped** (02F: 4,108 + 37 new) |
| Full suite, `FLIGHT_PATH_3D_PROTOTYPE=true` | **4,144 passed, 0 failed, 2 skipped** (02F: 4,107 + 37 new) |
| `test/flight_path_3d/` (default) | **149 passed, 1 skipped** (02F baseline 112 + 1 skipped, plus 37 new) |
| Script gates (`unittest discover -s scripts`) | **90 passed** (OK), including the Flutter GPU APK checker |
| Production lesson gate (`lesson_release_gate.py --env prod`) | **PASS**: 0 enabled, 0 approvals |

| Preserved property | How verified |
|---|---|
| D-3 correction, eight heading projections | `scene_orientation_test` (15) unchanged and passing; plus the 24 heading tests of the new layer |
| M1–M4 mission mathematics | `flight_path_math_test`, mission-pin tests in `scene_orientation_test`: passing, no maths file touched |
| Aircraft nose/path alignment | `scene_orientation_test` aircraft-nose test: passing, holder untouched |
| Vulkan face rendering | Unchanged: no material, winding or transform change. The removed compass meshes were the only scene change. **Device re-check in §6.** |
| Existing 2D Flight Path Lab, developer-only gating, 200% text, dark-mode contrast, navigation and lifecycle, learner profile and progress isolation | Existing suites (fallback, integration, dev-entry, observations, GPU manifest isolation, full app suite): passing. No change to routes, flags, manifests, screens, l10n or content. |

## 6. Phase 4: resource acceptance protocol (prepared, not run)

**Authorisation required before any step.** Prepared files (scratchpad; copied to the evidence folder at run time):
- `mi02h_build.sh`: vc7 debug and profile 3D APKs from the committed 02H source, with hash, signer and GPU-key checks. Needs the 02H commit.
- `mi02h_resource_protocol.sh`: the steps below.
- `present.py`: the SurfaceFlinger latency summary (self-tested).

**Session order:**
1. Preflight as 02G: foreground check, no foreign adb client, state snapshot.
2. Install vc7 debug in place (`install -r`). O-4 and regression visual pass, using the 02G shots and projection checks:
   - all 4 ticks and the full ring visible at the 8 headings;
   - tick over aircraft during a flight (R-2);
   - start marker (O-5);
   - 200%, dark mode, 2D lab, KS3 hubs.
3. Install vc7 profile in place, then run the resource protocol.
4. Restore R1 vc3 with `install -r -d`. No uninstall, no data clearing. Then verify the post-state against pre.

**Checkpoints.** Logcat is streamed to the host, because the 256 KiB ring buffer lost lines in 02G.

| Step | Coverage |
|---|---|
| R1 | Cold application start (`am start -W`), hub baseline |
| R2 | First 3D entry; 3 flights; exit; hub at 15 s and 60 s |
| R3 | **20 controlled entry/exit cycles**, one flight each; memory every 5th cycle in the scene and 15 s after exit |
| R4 | Warm re-entry after the cycles |
| R5 | Background in the scene (HOME): 10 s, 60 s; foreground; render and flight after resume |
| R6 | Rotation to landscape and back in the scene (`cmd window user-rotation`; auto-rotate restored) |
| R7 | 3D → ordinary learning screen (Topics) |
| R8 | 3D → existing 2D Flight Path Lab → 3D |
| R9 | Stabilisation after leaving 3D: 60 s, 120 s, 300 s |
| R10 | Responsiveness after extended use: hub scroll presentation, warm entry |
| H1 (owner-optional, diagnostic only) | VM-service GC (`getAllocationProfile gc=true`) on the hub after exit. If GL mtrack falls, the retention is uncollected scene objects. Not product behaviour. |
| H2 (owner-optional, diagnostic only) | `am send-trim-memory … RUNNING_CRITICAL`: exercises the platform memory-pressure path that flutter_scene already answers. **NOT AUTHORISED** (owner decision, 2026-12-11) and removed from the protocol. |

**Measurements, recorded separately:**

| Measure | Source | If unavailable |
|---|---|---|
| Process memory | `dumpsys meminfo` TOTAL PSS / RSS | n/a |
| Native memory | `dumpsys meminfo` Native Heap | n/a |
| GPU memory | `dumpsys meminfo` Graphics, GL mtrack, EGL mtrack | n/a |
| Dart heap | VM service `getMemoryUsage` (heapUsage, heapCapacity, externalUsage) in the profile build | **NOT MEASURED** |
| Scene startup latency | `FLIGHT3D_PERF` phasesMicros | n/a |
| Frame build / raster time | `FLIGHT3D_PERF` frameBuild / frameRaster (Flutter `FrameTiming`, **not presentation**) | n/a |
| Actual presentation timing | `dumpsys SurfaceFlinger --latency` on the Flutter SurfaceView layer (actual-present intervals, missed-vsync share) | **NOT MEASURED** |

`FrameTiming` build/raster figures will not be used as presentation acceptance.

## 7. Proposed production resource budget (for owner approval)

This is a **proposal**, not an acceptance result. It is derived from the R2 and 02G Pixel 6a evidence (6 GB RAM, Mali-G78, 60 Hz panel as observed) with stated margins. Present evidence covers only 6 cycles. The 20-cycle run must meet the budget before it is claimed.

| Budget item | Evidence so far | Proposed limit |
|---|---|---|
| Cold scene start (`total_initialization`) | 290 ms (02G), 441 ms (R2) | ≤ 500 ms; 2D fallback by the existing 20 s timeout |
| Warm scene start | 56–72 ms | ≤ 150 ms |
| Scene PSS above the pre-entry hub | +116.5 MB (02G), +122.7 MB (R2) | ≤ 140 MB |
| Retained PSS after exit (15 s) above pre-entry | 75–90 MB | ≤ 100 MB; owner to decide whether learners may carry this |
| Growth across 20 cycles | flat over 6 (GL mtrack 94.3 MB each time) | mean of cycles 16–20 minus mean of 1–5: ≤ 5 MB PSS, ≤ 2 MB GL mtrack |
| Frame build / raster p99 (FrameTiming) | 12.64 / 9.17 ms | ≤ 14 / ≤ 12 ms (diagnostic budget, not presentation) |
| Actual presentation | **not yet measured** | Proposed: ≥ 95% of intervals at one refresh period in steady scene state; no interval > 100 ms outside entry/exit |
| Errors | 0 `E/flutter`, FATAL, ANR | 0 |

The owner should also decide how the O-3 retention is treated. One option is to accept it as bounded. The other is to require attribution (H1/H2) first, and then a separately authorised fix.

## 8. Remaining risks and open items

| ID | Item | Status |
|---|---|---|
| R-1 | O-4 repair verified on host only | Device visual check in the next session |
| R-2 | The annotation draws over the aircraft when it crosses the ring | Accepted map-annotation behaviour; confirm visually |
| R-3 | O-3 attribution unknown; GPU release depends on the Dart collector (flutter_scene TODO) | Protocol H1/H2; owner decision before learner exposure |
| R-4 | Presentation timing never measured | Protocol R2/R3/R5/R10 |
| R-5 | Only 6 entry/exit cycles evidenced | 20-cycle run in the protocol |
| **O-5** | The blue start marker (y 0–0.06) was inside the hill tile at the start (top 0.10), so it was invisible in 3D, as in 02G `03_nose_zoom`. Same cause as O-4. | **Repaired in the scene** after owner decision (§11); device check pending |
| — | Cockpit Math mirrored navigation scene (`1edf3af`) | Owner decision on notification; Cockpit not modified |

## 9. Files changed

| File | Change |
|---|---|
| `lib/features/flight_path_3d/compass_annotation.dart` | New: compass annotation projection and painter |
| `lib/features/flight_path_3d/scene_flight_renderer.dart` | Compass meshes removed from the scene; `viewport()` composes `withCompassLayer` |
| `test/flight_path_3d/compass_annotation_test.dart` | New: 37 tests |
| `docs/integration/MI_INT_02H_RESOURCE_LIFECYCLE_AND_RENDERING_CLOSURE.md` | This report |
| `lib/features/flight_path_3d/scene_flight_renderer.dart` (O-5, §11) | Start marker height from the start tile's top; `startMarkerPosition`, `terrainTopAt` |
| `test/flight_path_3d/start_marker_test.dart` (O-5, §11) | New: 8 tests |

Not changed: camera, heading and yaw conventions, aircraft orientation, terrain, mission maths, screen, routes, build flags, manifests, dependencies, assets, l10n, educational content, Cockpit Math.

## 10. Recommendation

| Decision | Recommendation |
|---|---|
| O-4 repair, host level | **GO**: root cause established, presentation-only repair, 37 tests, mutation-checked |
| O-3 | **Bounded, not a demonstrated leak, not attributed.** No change. Owner decision. |
| Bounded Pixel session (vc7 debug + profile, protocol §6, restore R1 vc3) | **GO, subject to explicit authorisation**, which has not been given |
| Learner exposure of the 3D lab | **NO-GO** (O-3 decision, budget approval, device evidence pending) |
| Educational acceptance / public release | **NO-GO** |

The host-level work above was committed locally as `b0e6831` after the owner's GO (2026-12-11). Nothing has been pushed, installed or deployed.

## 11. O-5 start marker (owner decision, 2026-12-11)

**Overlay rejected on evidence.** The owner first authorised an overlay repair. Before implementing it, the marker and the waiting aircraft were projected through the live camera at the 02G Pixel view size (411.4 × 352.4):

| | x (px) | y (px) |
|---|---|---|
| Start marker top face | 199.9–211.5 | 171.5–179.6 |
| Aircraft fuselage (east–west extent) | 199.6–211.9 | 169.0–175.1 |
| Aircraft wings (north–south extent) | 200.8–210.5 | 167.4–176.8 |

The aircraft waits directly above the start and covers the marker on screen. An overlay ignores depth, so it would have painted the marker over the aircraft before every flight. The owner then approved the in-scene alternative.

**Repair.** The marker stays native scene geometry with the same horizontal position, size (0.5 × 0.06 × 0.5) and colour. Its height now comes from the top of the terrain tile beneath the start, plus a 0.02 clearance: it spans y 0.12–0.18 on the start tile (top 0.10) instead of y 0–0.06. Flight mathematics, camera, aircraft geometry, terrain and flutter_scene are unchanged.

**Why 0.02.** On the Pixel's Vulkan path flutter_scene uses a 24-bit depth buffer (D24S8). It fits the near plane to the nearest visible content, but in the worst case it keeps the authored 0.1. At 0.1, a 0.01 clearance separated the tile top and the marker's underside by only about 17 depth steps, so the clearance was raised to 0.02, which gives more than 32. The trainer model's lowest point (the wheels, model y −1.245, scaled 0.1, at flight height 0.35) is at y 0.2255, so 0.045 remains between the marker top and the aircraft. The aircraft is nearer the camera at the same screen position, so depth still hides the marker beneath it.

**Tests** (`test/flight_path_3d/start_marker_test.dart`, 8):

| Area | Test |
|---|---|
| Root cause | The start tile's top (0.10) is above the old marker top (0.06) |
| Unchanged properties | Horizontal position equals the start; scale 0.5 × 0.06 × 0.5; colour (0.12, 0.35, 0.9); `apply` uses `startMarkerPosition` |
| Not in the overlay | The overlay source has no start-marker reference |
| Terrain clearance | Underside is exactly 0.02 above the start tile; footprint inside its tile; the same holds on all 225 tiles |
| Aircraft occlusion | Trainer underside from the GLB's own accessor bounds is 0.2255; marker top is more than 0.04 below it, below the placeholder fuselage and below the path dashes; in all 3 views the two overlap on screen and the aircraft is nearer the camera |
| Projection alignment | In all 3 views the marker projects within a quarter-radius of the compass ring's centre, with all four top corners inside the view |
| No Z-fighting (where testable) | With the authored near plane (worst case), the depth gap is more than 32 steps of a 24-bit buffer in all 3 views. flutter_scene's GPU `probeDepthConflicts` cannot run on the host. |

Mutation check: restoring the fixed 0.03 height fails 2 of the 8 tests (both clearance tests); the other properties are deliberately independent of the height.

**Host regression after O-5:**

| Check | Result |
|---|---|
| `flutter analyze` | **No issues** |
| `test/flight_path_3d/` | **157 passed, 1 skipped** (149 + 8 new) |
| Full suite, default build | First run: 4,152 passed, **1 failed**, 1 skipped. The failure was a 30 s timeout in `percentages_content_integrity_test.dart` ("no selector or locale can serve any of the 538 audited inexact KS4 rows"), which loads the full KS4 packs. That file passed alone (13/13) and in the flagged run. **Re-run of the full default suite: 4,153 passed, 0 failed, 1 skipped.** |
| Full suite, `FLIGHT_PATH_3D_PROTOTYPE=true` | **4,152 passed, 0 failed, 2 skipped** |
| Script gates | **OK** |
| Production lesson gate | **PASS**: 0 enabled, 0 approvals |
