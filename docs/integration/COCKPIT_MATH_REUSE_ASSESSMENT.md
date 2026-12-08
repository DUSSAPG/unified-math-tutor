# Cockpit Math reuse assessment and Flight Path Lab 3D prototype

| | |
|---|---|
| Date | 2026-12-08 |
| Branch | `spike/flight-path-3d-prototype` (local only), based on `origin/feature/math-intelligence-v2` = `5f21fa2` |
| Worktree | `D:\AI\Quantumlab\apps\edex\unified_math_tutor_flight3d` |
| Cockpit Math baseline | `9691443`, read-only detached worktree `D:\AI\Quantumlab\apps\edex\cockpit_math_baseline_9691443` |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

This document answers two briefs together: the Cockpit Math reuse assessment, and the Flight Path Lab 3D prototype (flutter_scene). The prototype is the reuse: it takes Cockpit Math's tested conventions, scene patterns and aircraft asset, and adds the Math Intelligence learning content. It does not replace the existing Flight Path Lab.

**Summary.**
- Reuse is technically safe at component level. Cockpit's regression suite passes, 745 of 745, on its own SDK.
- The blocker is the SDK. flutter_scene needs Flutter 3.47 or later. Math Intelligence is on 3.41.2. Merging the prototype means upgrading the whole app's SDK, so it must not be merged automatically.
- The existing Math Intelligence app does not compile on Flutter 3.47 today, because `lucide_icons` extends `IconData`, which 3.47 makes final (blocker B-0). On 3.47.7, the full suite gives 2,262 passed and 129 test files that cannot load; all 129 have that one cause.
- No device was used. Performance is **NOT TESTED**.

---

## 1. Repository and exact baseline

### 1.1 Cockpit Math, original checkout (not modified)

| | |
|---|---|
| Path | `D:\AI\Quantumlab\apps\edex\coachsuite_cockpit_math` |
| Branch and HEAD | `main` at `5d3a134` ("Polish flight operations library section") |
| Working tree | 159 uncommitted entries, before and after this work |

Nothing in this checkout was modified, reset, cleaned, stashed or overwritten. The checkout on `main` does not contain the 3D work: its pubspec lists flame and vector_math only.

### 1.2 Latest tested baseline: `9691443`

`integration/aviation-unified-qa-v3` = `9691443` ("Preserve Recall identity and guard shared learner evidence"). It is the same commit as `codex/aviation-recall-identity-compatibility-v1-1`.

**Why this commit, not the newest one.** It is the newest commit with a Pixel UAT on record (`D:\AI\AVIATION\benchmarks\aviation_unified_qa_v3_pixel_uat\`). Newer branches exist (ALI v1.x, 2026-12-02 to 2026-12-05). No device acceptance for them was found, so they were not used.

**Device evidence on record.** All of it is Cockpit's own, on a Pixel 6a (Android 17, API 37, Impeller Vulkan). None of it was re-measured here:

| Report | Result |
|---|---|
| Navigation 3D V1.1 final Pixel acceptance (source `b68c61f`) | Max initialization frame 183.489 ms against a 250 ms guard: PASS. Mean frame 12.6–14.2 ms. PSS about 359–378 MB. |
| 3D initialization correction V1 | "PERFORMANCE GATE BLOCKED — Pixel retest pending". Superseded by Unified QA V3. |
| Unified QA V3 Pixel UAT (`9691443`) | 75 measured windows, all under 250 ms. Navigation cold max 72–91 ms. |

**Open items in Cockpit's own register** (`OUTSTANDING_ACCEPTANCE_REGISTER.md`, Unified QA V3 `OUTSTANDING_DEFECT_REGISTER.md`):
- human visual acceptance and TalkBack acceptance are pending;
- memory monitoring is open;
- physical renderer-failure injection is pending;
- the production scene flags are off by default.

### 1.3 Baseline regression run (this work)

| | |
|---|---|
| SDK | Flutter 3.47.7 stable (framework `abaf9c5237`, engine `d8a2d6c768`), Dart 3.13.5. Path: `D:\AI\Tools\flutter_windows_3.47.7-stable` |
| Command | `flutter test -r compact`, in the detached worktree |
| Result | **745 passed, 0 failed** |

`pub get` rewrote seven desktop plugin registrant files in the detached worktree. They were restored afterwards, and the worktree is clean at `9691443`.

### 1.4 Reused files, pinned

Git blob ID and SHA-256 at `9691443`.

| File | Git blob | SHA-256 | How it is reused |
|---|---|---|---|
| `lib/features/navigation_wind/navigation_math.dart` | `defdc502…` | `2432a37d…` | Conventions only: bearing to `(sin, cos)`, normalization, finite checks. Not copied: it uses NM, knots and wind. |
| `lib/features/navigation_wind/scene_adapter.dart` | `521235ac…` | `d27c1c35…` | Patterns: unit-cuboid segments, fixed node pools, camera orbit, deferred disposal. |
| `lib/features/aircraft_controls/renderer.dart` | `f40fcd50…` | `59efe5be…` | GLB import call and 1024 texture cap; directional light values. |
| `lib/features/aircraft_controls/staged_scene_warmup.dart` | `5a2b1e60…` | `f1ac2d9e…` | The staged warm-up order, re-expressed without Cockpit telemetry. |
| `lib/features/aircraft_controls/visual_model_contract.dart` | `638689ab…` | `767c239b…` | The heading rule: yaw = −bearing, nose along −Z. |
| `lib/features/navigation_wind/mission_renderer.dart` | `71a94b06…` | `5e6118a0…` | The renderer-interface pattern, so tests can use a fake. |
| `assets/aircraft_controls/trainer.glb` | `5125d5c8…` | `f3a2d9a0bd494a2824096306fd858eb0b26ff83207d4d30b914fb1197f07318a` | **Copied byte for byte** to `assets/flight_path_3d/trainer.glb`. |
| `assets/aircraft_controls/TRAINER_LICENSE.txt` | `da8a440e…` | `3cc9acd7…` | Copied with the asset. CC0-1.0, original work. |
| `tools/aircraft_visual/generate_trainer.py` | `af53735b…` | `22bc4424…` | Not copied. It is the asset's authoring source and stays in Cockpit. |

Only the trainer asset and its licence file are copied. No Cockpit Dart file is copied, so no Cockpit app architecture (controller, telemetry, platform channel, missions) enters Math Intelligence. The historical `high.glb` (2,455,948 bytes) is not used: the licence file says it is not covered by the CC0 dedication.

---

## 2. Tested capabilities in Cockpit Math

These are tested in Cockpit at `9691443`. Its 63 test files include:
- `navigation_wind_math_test.dart`
- `navigation_wind_widget_test.dart`
- `staged_scene_warmup_test.dart`
- `mission_scene_transform_test.dart`
- `aircraft_visual_model_test.dart`
- `uat_navigation_regression_test.dart`

| Capability | Cockpit evidence |
|---|---|
| Bearing mathematics (true north, clockwise; `(sin, cos)`; normalize and signed difference; finite checks) | Unit tests plus an 80-digit mpmath oracle (`AVIATION_NAVIGATION_MATH_VALIDATION_V1.md`) |
| Wind triangle, ground speed, drift and correction angle | Same oracle; deterministic 0.5 s fixed timestep |
| 3D aircraft (original CC0 trainer GLB) with heading rotation | Unit tests and Pixel acceptance |
| Navigation scene: route, target ring, wind arrow, prediction and correction trails, heading and track lines | Widget tests (fake renderer); Pixel acceptance |
| Staged scene warm-up and initialization-time guard | Unit tests; Pixel measurements (section 1.2) |
| Automatic 2D fallback when 3D is unsupported or fails | Widget tests; physical failure injection still pending |
| Build-time scene flag, off by default | `scene_feature_flags.dart` |

---

## 3. Comparison

### 3.1 Reusable without changes
- The trainer GLB and its CC0 licence (copied, hash-identical).
- The pinned flutter_scene and scene git dependencies (same ref `855a0d53…`), `hooks: ^2.0.2`, and the `flutter_scene_generated/` asset entries with their placeholder `.gitignore` files.
- The importer call `Node.fromGlbBytes(..., maxTextureSize: 1024)` and the light settings.

### 3.2 Reusable with small adaptations
- **The bearing conventions.** Re-implemented in km, km/h and hours, with exact cardinal directions and no wind (`flight_path_math.dart`).
- **Segment drawing.** Unit cuboids, node pools and deferred disposal (`scene_flight_renderer.dart`).
- **The staged warm-up.** Re-expressed without Cockpit's telemetry singleton.
- **The renderer interface and 2D fallback.** The pattern is kept. The native capability channel (`aviation.v3/platform`) is not ported: Math Intelligence has no such channel, so failure is detected by initialization throwing.

### 3.3 What Cockpit already has that Math Intelligence lacks
- A validated wind triangle with an arbitrary-precision oracle: the basis for a later crosswind mode.
- A missions framework with prediction and correction trails.
- Cockpit's own Pixel performance history.

### 3.4 Educational capabilities still missing

The prototype has none of these:
- curriculum mapping and lesson gating;
- learner-evidence recording (deliberately: it writes no evidence and touches no evidence contract);
- localization (English only);
- explicit route-correction tasks;
- vector notation;
- the crosswind mode;
- verified TalkBack behaviour;
- an Interactive Labs hub tile.

### 3.5 Coordinate systems

| | Cockpit Math 3D | Existing MI Flight Path Lab (2D) | Prototype |
|---|---|---|---|
| Units | NM, knots, seconds | km, km/h, hours | km, km/h, hours |
| Bearing | True north, clockwise, `(sin, cos)` | Same | Same; exact at 000/090/180/270 |
| World mapping | `x = 3·east`, `z = 4.5 − 3·north` (route-centred) | Screen pixels, y down | `x = 0.02·east`, `z = −0.02·north`, start at the origin |
| Model heading | yaw = −heading, nose −Z | n/a | Same as Cockpit |
| Heading input | Mission controls | Slider 0–360, 72 divisions: 360 is selectable and shown as "360°" | Slider 0–355, step 5: 360 is never a separate value |
| Speed input | Mission controls | Slider 50–300, step 10 | Slider 50–300, step 5 |

**A finding from the tests.** With a 10 km/h step, the 180°/250 km target needs 125 km/h, which the slider cannot reach: the best landing is 10 km away. The existing 2D lab has the same limitation, hidden by its 20 km tolerance. The prototype uses a 5 km/h step, so every target can be hit exactly. The existing lab is unchanged.

### 3.6 Dependencies and Flutter compatibility

| Item | Status |
|---|---|
| flutter_scene `0.24.3` (git `855a0d53…`), scene `0.4.2` (override), flutter_gpu, flutter_gpu_shaders `0.5.3`, hooks `2.2.0` | Added in the spike branch only |
| **Flutter SDK** | flutter_scene requires **Flutter ≥ 3.47.0** (Flutter GPU render-to-mip-level). The lock file's SDK floor moves from `flutter: ">=3.35.0"` to `">=3.47.0"`. **The whole app must move from 3.41.2 to 3.47.x. This is an incompatible dependency change: not for automatic merge.** |
| SDK-pinned packages changed by 3.47.7 | intl 0.20.2→0.20.3, meta 1.17.0→1.19.0, matcher 0.12.18→0.12.20, test_api 0.7.9→0.7.12, vector_math 2.2.0→2.4.4 (now direct) |
| New transitive packages | code_assets, data_assets, flat_buffers, pub_semver, record_use, yaml_edit |
| Tool side effects of 3.47.7 `pub get` (all reverted, none committed) | It rewrote `analysis_options.yaml`, adding build and platform excludes. It regenerated `untranslated_messages.txt`. It changed line endings of the generated `app_localizations*.dart` and desktop plugin registrants. An SDK-upgrade change would have to review these deliberately. |
| Rendering backend | Flutter GPU needs Impeller. On Android: Vulkan, or the OpenGL ES shader bundle. |
| Build hook | flutter_scene's hook compiles shader bundles into `flutter_scene_generated/` at build time. Generated files are never committed. See section 6.3. |

---

## 4. Proposed architecture

```
lib/features/flight_path_3d/
  flight_path_math.dart          pure Dart, no Flutter import (test-enforced)
  flight_path_lab_model.dart     pure Dart learner state + explanations by level
  flight_scene_layout.dart       pure Dart: everything the scene shows, as data
  flight_scene_renderer.dart     renderer interface + FlightPerfProbe (no flutter_scene)
  scene_flight_renderer.dart     the only flutter_scene file: copies layout into nodes
  flight_path_lab_3d_screen.dart sliders, Test Flight, Restart, readouts, explanation,
                                 compass overlay, 2D plan fallback
```

**The rules that keep physics independent of rendering:**
- The mathematics and the model import nothing from Flutter.
- The layout is computed from the model alone.
- The renderer computes nothing; it only copies layout values into a fixed set of pre-allocated nodes. A slider change allocates no GPU resources.
- Test Flight animation progress is a 0–1 fraction owned by the screen. It cannot move the aircraft beyond the computed destination, because `positionAt` clamps.

**Educational difficulty is separate from rendering.** `FlightLearningLevel` changes only the explanation text. A test checks that the first line (the mathematics) is identical at every level.

**Integration (the smallest safe one):**
- **Route.** A sibling route `/math-studio/interactive-labs/flight-path-lab-3d` is registered only when built with `--dart-define=FLIGHT_PATH_3D_PROTOTYPE=true` (`BuildFlags.flightPath3dPrototype`, default false). It has no hub tile.
- **Unchanged:**
  - the existing Flight Path Lab, its route and its tests;
  - Interactive Labs navigation and the theme;
  - accessibility settings (reduced motion is honoured);
  - lessons and curriculum gates;
  - learner-evidence contracts.
- **No new APK.** No new application ID, entry point or flavour.
- **Scene content:**
  - Low-poly terrain is 225 deterministic cuboid tiles, including a river.
  - The compass is a 36-segment ring with four cardinal ticks; north is red.
  - Bearing labels (000/090/180/270) are Flutter text in a compass-rose overlay, not scene geometry.
  - The start pad, target pin and landing pin are cuboids.
  - The dashed trajectory uses a 64-node pool.
  - The aircraft is the trainer GLB, with a cuboid placeholder if it fails to load (the failure is recorded).
- **No ComfyUI at runtime.** Nothing is generated at runtime.

---

## 5. Mathematical adaptations and learning modes

All values are deterministic. Time is fixed at 2 h, as in the existing lab. There is no wind.

| Quantity | Definition |
|---|---|
| Distance | `d = speed × time`. Rejects negative, NaN and infinite input. Zero speed gives 0. |
| Unit direction | `(east, north) = (sin b, cos b)`, exact `(0,1), (1,0), (0,−1), (−1,0)` at 000/090/180/270 |
| Displacement, destination | `d·(sin b, cos b)`; `start + displacement` |
| Miss distance | Horizontal straight-line distance between the landing point and the target |
| Three-figure bearing | Normalized to [0, 360), rounded; 360 and 359.6 both give "000" |
| World units | 0.02 per km, so the longest flight (600 km) is 12 units |

| Level | Shown to the learner | Scope now |
|---|---|---|
| Explorer (upper KS2) | Compass word and distance: "The plane flies north-east for 300 km." | Compass directions, distance |
| Navigator (KS3) | Three-figure bearing, East/North split, speed–distance–time; after a miss, the speed needed (`D ÷ 2 = S km/h`) | Bearings, S-D-T, a first route-correction hint |
| Pilot (GCSE) | `East = d × sin b`, `North = d × cos b` | Trigonometric components |
| Later | Vectors and crosswind | Not built. Should reuse Cockpit's oracle-validated wind triangle, as a separately tested extension. |

Targets are the existing lab's four no-wind scenarios: 090°/200 km, 045°/300 km, 180°/250 km and 270°/180 km. Its wind scenario is excluded. The result bands use the existing banner thresholds: under 15 km is on target, under 60 km is close.

---

## 6. Test results

### 6.1 New tests (`test/flight_path_3d/`)

Expected values were derived by hand, as exact integers or surds; none is computed by calling the implementation.

| File | Tests | Flutter 3.41.2 | Flutter 3.47.7 |
|---|---|---|---|
| `flight_path_math_test.dart` (maths and model) | 29 | 29 passed. Run before any dependency change. | 29 passed |
| `flight_scene_layout_test.dart` (scene as data, probe statistics) | 8 | n/a (written after the dependency change) | 8 passed |
| `flight_path_lab_3d_widget_test.dart` (fake renderer) | 16 | n/a | 16 passed |
| **Total** | **53** | | **53 passed, 0 failed** |

**Coverage, as the brief lists it:**

| Item | Covered by |
|---|---|
| Bearings | normalization, three-figure text, angular difference, bearing between points (none for identical points) |
| D = S × T | exact products; zero speed; zero time |
| World-unit conversion | round trip; 12-unit maximum; invalid scale rejected; yaw rule |
| East/North displacement | 000/090/180/270 exact; 30°, 45° and 135° against surds; length = distance at every 5° |
| Destination | start + displacement |
| Miss distance | 3-4-5 case; the 090/200 vs 045/300 case against `√(130000 − 60000√2)` |
| Invalid parameters | NaN, ±∞ and negative values rejected with `ArgumentError` |
| Dashed path | deterministic; bounded by the pool; updates with bearing and speed |
| Flight reset | Restart clears the result and resets the sliders |
| Slider limits | clamped and snapped; heading never 360; every target reachable on the grid |
| Aircraft motion | at the start before a flight; mid-flight position exact; lands at the destination; overshoot clamped |
| Target accuracy | bands at 0 km, 20 km and 100 km |
| Accessibility | scene description label; slider semantic values (for example "Heading 005 degrees"); reduced motion lands at once; no overflow at phone 360×780, phone at 2× text, and tablet landscape at 1× and 1.5× text |
| Fallback | renderer failure shows the 2D plan and the lab still works; the renderer is disposed on close |
| Separation | the maths and model files import no Flutter or rendering code |

**Defects the tests found and fixed during the work:**
- the unreachable 250 km target (section 3.5);
- a 100 px overflow of the readout row at 2× text.

### 6.2 Math Intelligence regression suite on Flutter 3.47.7

Command: `flutter test -r compact` in the spike worktree, with Flutter 3.47.7. Duration 9 min 47 s.

| | |
|---|---|
| Passed | **2,262** |
| Failed | **129**. All are **load (compilation) failures**: 129 test files could not compile. No test failed at runtime. |
| Single cause | `lucide_icons` 0.257.0 (`lib/src/icon_data.dart:3`): `class LucideIconData extends IconData`. Flutter 3.47 makes `IconData` a `final` class: "The class 'IconData' can't be extended outside of its library because it's a final class." It appears 258 times in the log, the same message every time. |
| Reach | 25 files under `lib/` import `lucide_icons`. Any test that reaches them, including everything that builds the app router, cannot load. |
| Same tree on 3.41.2 | **3,952 passed, 0 failed** at `5f21fa2`, recorded at the GCSE-F1 integration (PR #14). Not re-run here: the spike branch cannot compile on 3.41.2 (B-1). |

**Conclusion.** The existing app does not compile on Flutter 3.47 at all, before any flutter_scene code is involved. This is a pre-existing SDK incompatibility, not a prototype defect. It makes B-1 larger: replace `lucide_icons` (for example with a maintained successor, under review), or wait for a fix. That is outside this spike: it is a dependency change in 25 app files and must not be merged automatically.

The prototype's 53 tests do not import `lucide_icons` and pass on 3.47.7 (section 6.1). The existing Flight Path Lab tests (`flight_path_lab_widget_test.dart`, `flight_approach_model_test.dart`) are unchanged. They are part of the 3,952-test 3.41.2 record, and their source is untouched in this branch.

### 6.3 Static analysis and asset and rendering checks

**Static analysis.**

| Scope | SDK | Result |
|---|---|---|
| Prototype files, router and build flags | Flutter 3.47.7 | **No issues.** Two `unnecessary_import` infos were found and removed. |
| Whole project | Flutter 3.47.7 | At `ba705fe`: 16 `info` issues (`depend_on_referenced_packages`). **Corrected in the follow-up commit:** they were caused by the prototype's own pubspec edit, which put the three path packages under `dependency_overrides`. With that fixed: **No issues found**, also with the original `analysis_options.yaml`. |

The analyzer does not report the `lucide_icons` failure, because it is inside a dependency. An earlier version of this section blamed the 16 infos on the 3.47.7 analyzer; that was wrong (see `FLUTTER_3_47_7_COMPATIBILITY_GATE.md`).

**Assets.**
- `assets/flight_path_3d/trainer.glb` is byte-identical to Cockpit's tested asset (SHA-256 above).
- The `flutter_scene_generated/` directories exist with Cockpit's placeholder `.gitignore` files. Without them, `flutter test` reported "unable to find directory entry in pubspec.yaml". With them, the error is gone.
- A GLB load failure is handled: the placeholder aircraft is used and the failure is recorded. This is not exercised on a GPU.

**Rendering.**
- **NOT TESTED.** flutter_tester has no Flutter GPU context. The widget tests therefore use a fake renderer, as Cockpit's do.
- The flutter_scene code compiles and analyzes cleanly against the pinned API: `Scene`, `Node`, `CuboidGeometry`, `PhysicallyBasedMaterial`, `Node.fromGlbBytes`, `Scene.warmUp`, `RenderView`, `PerspectiveCamera`, `SceneView`.
- **No APK was built.** On 3.47.7 the app cannot compile (section 6.2), so the shader build hook (`flutter_scene_generated/opengl_es_vulkan/`) is **not verified** for this app. It is verified only in Cockpit's own builds.

### 6.4 Performance

**NOT TESTED.** No device was used: the Pixel is barred until the prototype and its device test plan are reviewed. No frame rate, frame time, initialization time or memory figure is claimed for this prototype. Cockpit's figures in section 1.2 are for a different scene and are not evidence for this one.

Instrumentation is in place for the reviewed device session. `FlightPerfProbe` records:
- the initialization phases (static resources, aircraft asset, scene construction, warm-up, total), as wall-clock microseconds;
- asset-loading failures;
- engine `FrameTiming` build, raster and total-span durations: n, mean, p50, p90, p99, max.

Building with `--dart-define=FLIGHT_PATH_3D_PERF_LOG=true` prints each summary as one `FLIGHT3D_PERF {json}` logcat line. GPU execution time and memory are not measured in-app; both are flagged `false` in the summary. Memory would be read with `adb shell dumpsys meminfo`. 60 FPS is an initial target only.

**Proposed device test plan (for review; not executed):**
- Use a debug-profile build of this branch on Flutter 3.47.7, with the flag, installed with `flutter run` or `adb install`. Never use `flutter test` or `flutter drive` on the shared Pixel.
- Collect: cold initialization phases; frame timings during idle, slider drags and three Test Flights; PSS before, during and after; asset failures (expected 0).
- Visually check: terrain, river, ring, dashes, target, aircraft heading at 000, 090, 180 and 270.
- Check the 2D fallback with an injected failure.
- Do a manual TalkBack pass.

---

## 7. Blockers

| # | Blocker | Needed to clear it |
|---|---|---|
| B-0 | **The existing app does not compile on Flutter 3.47.** `lucide_icons` 0.257.0 extends the now-final `IconData` class. 129 test files cannot load; 25 `lib/` files are affected. | Replace or upgrade `lucide_icons` in a separate, reviewed change, then re-run the full suite on 3.47.x until it reaches 3,952/0 (or more) |
| B-1 | **Flutter SDK upgrade, 3.41.2 to ≥ 3.47.** flutter_scene cannot compile on 3.41.2. | After B-0: a separate, reviewed SDK-upgrade change for the whole app, covering the full suite, the analyzer, l10n regeneration, the plugin registrants and an `analysis_options` decision. Then the prototype on top, then an APK build that verifies the shader hook. |
| B-2 | flutter_scene is a git dependency pinned to a commit, not a pub.dev release | A decision on accepting a git-pinned rendering dependency, or waiting for a release |
| B-3 | No device measurements (frame timing, initialization, memory, asset failures) | The reviewed device session (section 6.4) |
| B-4 | No human visual or TalkBack acceptance | Owner-attested session |
| B-5 | English only | ARB keys for every string and translations, per the l10n release gate |
| B-6 | No curriculum mapping, lesson gate or learner-evidence recording | A design decision. The prototype deliberately records nothing. |
| B-7 | Crosswind and vectors not built | A separately tested extension reusing Cockpit's validated wind mathematics |
| B-8 | Educational review of the explanations and level wording | Educator review. Educational acceptance remains NO-GO. |
| B-9 | Replacing the existing Flight Path Lab | Only after B-1 to B-8, and after this prototype passes acceptance |

## 8. What was not done

- Nothing was pushed, merged or deployed.
- The protected checkout `d:\AI\Quantumlab\apps\edex\unified_math_tutor` is unchanged: HEAD `5f49c50`, fingerprint `6ffe17451c970287` before and after.
- The original Cockpit checkout is unchanged: `main` at `5d3a134`, 159 entries.
- The Pixel was not touched.
- The existing Flight Path Lab was not modified.

Educational acceptance: **NO-GO**. Public release: **NO-GO**.
