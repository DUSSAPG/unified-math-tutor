# MI-INT-02 — Flutter 3.47.7 Migration and Cockpit Math Flight Integration Preparation

| | |
|---|---|
| Date | 2026-12-10 |
| Branch / worktree | `integration/mi-int-02-flutter-flight` / `D:\AI\Quantumlab\apps\edex\unified_math_tutor_int02` |
| Base | `a6b9cdb` (MI-INT-01F acceptance), which contains source `2f207fc` |
| Flutter | **3.47.7** (framework `abaf9c5237`, Dart 3.13.5), used only in this worktree |
| Device | **Not used.** No install, no Pixel access, no performance claims. |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

This is a development baseline. It does not replace the accepted MI-INT-01F UAT APK `1.0.0-uat.mi01f.2f207fc`, and no APK from this branch is intended for installation.

## 1. Integration baseline and ancestry

**Branch history**

| Commit | Content |
|---|---|
| `a6b9cdb` | MI-INT-01F acceptance report (parent `2f207fc`, then `8e9caa5`, `97e4fac`, `efd73fc`, `830a27d`, `e07e66e`, `fc23283`, then `5f21fa2`) |
| `52d6179` | build(sdk): adopt Flutter 3.47.7 (SDK-generated changes only) |
| `3aeae18` | Cherry-pick of `ba705fe`: flutter_scene Flight Path Lab 3D prototype |
| `a844f6d` | Cherry-pick of `ba92754`: 3.47.7 compatibility gate notes and pubspec override fix |
| `cb50d11` | test(flight-path-3d): MI-INT-02 integration checks |
| *(this commit)* | this report |

**Preflight findings**
- **MI-INT-02 did not exist.** There was no branch or worktree with that name.
- **Both compatibility fixes are already in the MI-INT-01F lineage.** They were cherry-picked in MI-INT-01C:
  - `fc23283`, the same change as `073c44f`: `lucide_icons` 0.257.0 → `lucide_icons_flutter` 3.1.24;
  - `e07e66e`, the same change as `7d3a441`: Settings `_ToggleTile` paints its colour on a Material.

  `migration/mi-sdk-01-flutter-3-47-7` was therefore not merged again; nothing in it was missing.
- **Spike commits.** `spike/flight-path-3d-prototype` (`ba705fe`, `ba92754`) branches from `5f21fa2`. It was cherry-picked without conflicts. The original spike branch and its worktree are unchanged.
- **Cockpit Math.** The original checkout `main` at `5d3a134` (159 entries) was not touched. The tested baseline is the detached read-only worktree `cockpit_math_baseline_9691443`; it was used and left clean.

## 2. Flutter 3.47.7 compatibility results

### 2.1 SDK gate: MI-INT-01F app on 3.47.7, without the 3D lab (`52d6179`)

| Check | Result |
|---|---|
| `flutter pub get` | Resolves. The SDK pins intl 0.20.3, matcher 0.12.20, meta 1.19.0, test_api 0.7.12 and vector_math 2.4.4. |
| `flutter analyze` | **No issues** |
| Full suite | **3,996 passed, 0 failed**. This is the same count as MI-INT-01F on 3.41.2. |
| `flutter build apk --debug` | **Builds** |

**SDK-generated changes, handled deliberately**

| File | Decision |
|---|---|
| `pubspec.lock` | **Kept.** The SDK-pinned versions are required. |
| `analysis_options.yaml` | **Kept.** The 3.47 tool adds `build/**` and platform-directory excludes, and re-adds them on every `pub get`. |
| `android/gradle.properties` | **Kept.** The migrator adds `android.builtInKotlin=false` and `android.newDsl=false`. These are AGP 9 opt-outs, inert on AGP 8.11.1, and are re-added on every build. |
| Desktop plugin registrants (Linux, macOS, Windows) | **Reverted.** Line endings only. |
| `untranslated_messages.txt` | **Reverted.** Regenerated report noise. |

**Build caches.** Flutter 3.47.7 is invoked by its full path, and only in this worktree. `.dart_tool/`, `build/` and `build/unit_test_assets` belong to the worktree and were never shared with a 3.41.2 checkout. The MI-SDK-01 stale-shader gotcha therefore cannot occur. The default Flutter on PATH is still 3.41.2.

### 2.2 With the 3D prototype

`flutter_scene` raises the lock file's SDK floor to `flutter: ">=3.47.0"`. **From `3aeae18` onwards this branch cannot build on 3.41.2.** That is the intended SDK switch, and 3.41.2 remains the toolchain for MI-INT-01F.

| Check | Result |
|---|---|
| `flutter pub get` | Lock file consistent after the cherry-picks (no change). `scene` override from git `855a0d53…`. |
| `flutter analyze` | **No issues** |
| Full suite | **4,058 passed, 0 failed**: the 3,996 baseline plus 62 flight tests |
| Production lesson gate | **PASS**: 0 lessons enabled for production, 0 approvals |
| Android debug build, default | **Builds.** 216,167,355 bytes from a clean output directory. |
| Android debug build, `--dart-define=FLIGHT_PATH_3D_PROTOTYPE=true` | **Builds.** 216,172,255 bytes from a clean output directory. |

**APK size.** The flutter_scene shader bundles (`opengl_es_vulkan`, about 8.1 MB) and `trainer.glb` (533 KB) are bundled in **every** build, because they are declared assets; this happens even with the flag off. The debug APK grows from 202,176,391 bytes (01F) to about 216.2 MB (**+6.9%**). Rebuilding over an existing APK inflated it to 255 MB (the zip-gap gotcha), so all sizes above were measured from a clean `build/app/outputs`. Debug APKs are not a size reference. A profile or release measurement is still needed.

### 2.3 Android toolchain (unchanged, recorded separately)

| Component | Version in the project | 3.47.7 "support will soon be dropped" threshold |
|---|---|---|
| Gradle | 8.14 | 9.1.0 |
| AGP | 8.11.1 | 9.0.1 |
| Kotlin | 2.2.20 | 2.3.20 |

These versions build on 3.47.7, with three deprecation warnings and the javac `source/target value 8 is obsolete` notice from a plugin. As instructed, they were **not** upgraded. A Gradle 9, AGP 9 and Kotlin 2.3 upgrade should be planned before the next Flutter release.

## 3. Reused Cockpit Math components

Reuse is from the tested Cockpit baseline **`9691443`**, which has a Pixel UAT on record. The asset and the pinned source blobs were re-verified in this task:

| Cockpit component (9691443) | Pin | How it is reused here |
|---|---|---|
| `assets/aircraft_controls/trainer.glb` (CC0) | sha256 `f3a2d9a0…` | **Copied byte for byte** to `assets/flight_path_3d/trainer.glb`. The hash was re-checked. |
| `assets/aircraft_controls/TRAINER_LICENSE.txt` | sha256 `3cc9acd7…` | Copied byte for byte. The hash was re-checked. |
| flutter_scene and scene, git ref `855a0d53…` | — | **Same pinned renderer.** It was not replaced or upgraded. |
| `navigation_wind/navigation_math.dart` | blob `defdc502` | Flight mathematics conventions: true-north clockwise bearings, (sin, cos), normalization, finite checks. Re-expressed in km, km/h and h with no wind. |
| `aircraft_controls/visual_model_contract.dart` | blob `638689ab` | Heading rule: yaw = −bearing, nose along −Z. Test-enforced. |
| `aircraft_controls/renderer.dart` | blob `f40fcd50` | GLB import with a 1024 texture cap; light values. |
| `navigation_wind/scene_adapter.dart` | blob `521235ac` | Rendering and camera patterns: unit-cuboid segments, fixed node pools, camera orbit, deferred disposal. |
| `aircraft_controls/staged_scene_warmup.dart` | blob `5a2b1e60` | Staged warm-up order, without Cockpit telemetry. |
| `navigation_wind/mission_renderer.dart` | blob `71a94b06` | Renderer interface with a test fake, and an automatic 2D fallback. |

**Not ported:**
- Cockpit's controller, telemetry, platform channel (`aviation.v3/platform`), missions framework and wind triangle. They are Cockpit app architecture, or (for the wind triangle) crosswind physics, which the brief defers.
- Cockpit Dart files are not copied. Only the asset and licence are byte copies.

**Cockpit regression.** On Flutter 3.47.7, Cockpit's own suite gives **745 passed, 0 failed**. Its `pub get` regenerated 7 desktop registrants, which were restored, so the worktree is clean at `9691443`.

**Can the existing Flight Path Lab reuse these components with minimal adaptation?** Yes, as a sibling screen. The 3D lab reuses the existing lab's no-wind scenarios, its result thresholds (15 km / 60 km) and its km, km/h and h units. The 2D `FlightPathLabScreen` and its route are unchanged and remain the regression baseline. Merging the two screens into one is not recommended until device performance is measured.

**Difficulty configurations.** `FlightLearningLevel` has three values:
- **Explorer:** compass directions and simple distance;
- **Navigator:** three-figure bearings and speed = distance ÷ time;
- **Pilot:** trigonometric East/North components (the Captain role).

A level changes **only the explanation text**. A test checks that the mathematics line is identical at every level. **No curriculum mapping was added or changed.** The 3D lab has no topic binding, no lesson, no hub tile and no learner-evidence writes.

## 4. Mathematical and rendering test results (Flutter 3.47.7)

| Suite | Result |
|---|---|
| `test/flight_path_3d/` (math 29, layout 8, widget 15, MI-INT-02 integration 10) | **62 passed** |
| Maths and navigation group (46 files: flight, number line, coordinates, angle, pitch, bearing, navigation, routes) | **457 passed** |
| Accessibility and 200% text group (20 files) | **619 passed** |
| Learner-evidence and progress compatibility group (22 files) | **275 passed** |
| Fractions and sports-maths group (51 files) | **577 passed** |
| Parent, PIN, analytics, lessons, family, Early Maths and MI-INT-01E group (30 files) | **265 passed** |
| Cockpit Math regression at 9691443 | **745 passed** |
| Production lesson gate | **PASS** (0/0) |

**Required 3D behaviour and its evidence**

| Behaviour | Evidence |
|---|---|
| Bearing and speed controls | Heading slider 0–355 in steps of 5, so 360 is never a separate value. Speed slider 50–300 km/h in steps of 5. Clamping and snapping are tested. Semantics read "Heading 090 degrees" and "Speed 100 kilometres per hour". |
| Correct navigation coordinates | Bearings are true north, clockwise. East = d·sin θ, North = d·cos θ, exact at 000/090/180/270. Displacement length equals distance. World mapping: east → +x, north → −z. |
| Reachable mission targets | All four targets are reachable exactly on the slider grid (test). A 045 / 150 km/h flight hits the (045, 300 km) target with a miss under 1e-9 km. |
| Deterministic trajectory | Dashes are deterministic. `positionAt` is clamped and linear. Two models with the same settings give identical destinations and misses. Terrain is deterministic. |
| Destination and miss-distance feedback | Miss is the straight-line horizontal gap. Bands: on target (< 15 km), near miss (< 60 km), try again. The explanation states the miss and the speed needed. |
| Units and conventions | km, km/h, h; three-figure bearings; Cockpit yaw rule. |
| Restart and exit | Restart clears the result and resets the sliders. The app bar Back leaves the lab and disposes the renderer. |
| 200% text | No overflow at phone portrait, phone landscape (915×412) and dark phone landscape, all at 2×. Test Flight and Restart are reachable. The integration test asserts that the lab itself receives the 2× scale. |
| Reduce Motion | The flight lands at once with no animation, including at 200% in landscape. |
| Light and dark | Both themes render without exceptions, and the full flow works in both. |
| Renderer failure | Falls back to the 2D plan. With 3D off, no renderer is created. |

**Rendering is not GPU-tested on the host.** `flutter_tester` has no GPU, so widget tests use a fake renderer. `SceneFlightRenderer` and its shader bundles are exercised only by the Android build, which compiles the shaders. **No frame-rate claim is made.** 60 and 120 FPS are NOT MEASURED.

## 5. Features preserved

The full suite passes, 4,058 of 4,058. `git diff a6b9cdb..HEAD` is empty for:
- `lib/screens/labs/flight_path_lab_screen.dart`;
- the Fractions of a Set screens;
- `lab_related_links.dart`;
- `fraction_builder_screen.dart`;
- `topic_learning_hub_screen.dart`;
- `parent_teacher_tools_screen.dart`;
- `assets/config` and `assets/lessons`.

| Feature | Coverage on 3.47.7 |
|---|---|
| Early Maths Playground | 10 test files: pass |
| Parent-led Activities and PIN gating | PIN and parent-tools tests: pass. PIN behaviour unchanged. |
| Learning Analytics layout correction (O-5, 830a27d) | Responsive layout test and the MI-INT-01E tests: pass |
| Fraction Builder (O-3), Fractions of a Set (O-1), related chips (O-2), Algebra KS3 wording (O-4) | `mi_int_01e_learner_polish_test.dart` (16 tests) and the fractions groups: pass. **None of the five defects is reintroduced.** |
| Football Precision, Pitch Coordinates, Create the Angle | 2, 8 and 6 test files: pass |
| Football Studio launcher; Dino Polo integration | Studio launcher tests and `companion_app_contract_test.dart`: pass |
| Learner progress and persistence | Evidence and progress group (275 tests): pass. The 3D lab writes no learner evidence. |
| Accessibility settings (Reading Size, Reduce Motion, Settings toggle ripple and focus) | Accessibility group (619 tests): pass |
| Lesson availability | Production: no lessons. Unapproved KS3 and GCSE lessons are not enabled. |

## 6. Source files changed (vs `a6b9cdb`)

| Area | Files |
|---|---|
| SDK (`52d6179`) | `pubspec.lock`, `analysis_options.yaml`, `android/gradle.properties` |
| Dependencies and assets | `pubspec.yaml` (hooks, vector_math, flutter_scene git pin, scene override, asset entries); `assets/flight_path_3d/trainer.glb`, `TRAINER_LICENSE.txt`; `flutter_scene_generated/**/.gitignore` placeholders (5) |
| App | `lib/features/flight_path_3d/` (6 new files); `lib/app/router.dart` (+8: flag-gated sibling route `flight-path-lab-3d`); `lib/core/config/build_flags.dart` (+4: `FLIGHT_PATH_3D_PROTOTYPE`, default false) |
| Tests | `test/flight_path_3d/` (4 files, including the new `flight_path_lab_3d_integration_test.dart`) |
| Docs | Spike docs carried over (`COCKPIT_MATH_REUSE_ASSESSMENT.md`, `FLUTTER_3_47_7_COMPATIBILITY_GATE.md`, the historical `flutter_3_47_7_source_migration.patch`, which is already applied in this lineage) and this report |

No PIN, learner-evidence, lesson, curriculum, l10n or Android identity file changed.
- `applicationId` is still `com.quantumlab.mathtutor.gb`.
- No new flavour or entry point.
- The 3D route exists only in builds with `--dart-define=FLIGHT_PATH_3D_PROTOTYPE=true`. A default build matches only the 2D route (test).

## 7. Remaining dependency and toolchain issues

1. **The whole-app SDK switch is one-way for this lineage.** After the flutter_scene commits, 3.41.2 cannot resolve the lock file. Adopting this baseline means retiring 3.41.2 for Math Intelligence. MI-INT-01F stays on 3.41.2.
2. **Gradle, AGP and Kotlin are at 3.47.7's deprecation floor** (§2.3). Plan the upgrade separately, with its own regression and device check.
3. **flutter_scene is a git dependency** at `855a0d53…` with a `scene` dependency override. It is not on pub.dev and has an early API. It is pinned identically to Cockpit.
4. **The shader bundles are always packaged**, even with the flag off (+6.9% debug APK). Options: accept this, or move them behind a flavour or a deferred component later. Profile and release size are NOT MEASURED.
5. **Generated-file churn.** Every 3.47.7 `pub get` or build rewrites `untranslated_messages.txt`, and line endings in the desktop registrants. Revert them before committing, as here.
6. **Flutter GPU needs Impeller** (Vulkan, or the OpenGL ES bundle on Android). Renderer failure falls back to 2D, but physical failure injection is NOT TESTED.
7. **The 3D lab is English-only.** There is no l10n yet, so it must stay flag-gated with no hub tile.
8. **The plugin's javac source/target 8 warning** is cosmetic.

## 8. Device tests required before acceptance (none performed)

All of the following are **NOT TESTED**:
1. Install the 3.47.7 build (default flags) over MI-INT-01F with `install -r`. Preserve learner data, and check signer and versionCode continuity.
2. Run a full regression of the MI-INT-01F accepted checks on 3.47.7. Priorities:
   - Fractions of a Set at 200% landscape;
   - Next and Finish reachability;
   - Learning Analytics card;
   - Settings icons (55 lucide glyphs) and toggle ripple/focus;
   - Reduce Motion;
   - light and dark;
   - no lessons or dev options in prod.
3. A separate flag-on build: Flight Path Lab 3D on the Pixel 6a.
   - Scene renders on Impeller/Vulkan; GLB loads.
   - Bearing, speed and target behaviour as in §4.
   - 200% text, Reduce Motion, light and dark.
   - Back and exit.
   - The 2D fallback when 3D fails.
4. Performance: initialization time, frame timings with `FLIGHT_PATH_3D_PERF_LOG=true`, memory (PSS), and thermal behaviour over a sustained session. **Make no FPS claim until measured.**
5. Human TalkBack pass on the 3D lab and the regression checks. adb cannot do this.
6. Parent-PIN flows: still NOT TESTED until there is an authorised, safe PIN procedure.

## 9. Commit

Report commit: see `git log -1` on `integration/mi-int-02-flutter-flight`. The SHA is reported in the hand-off. The preceding commits are `cb50d11`, `a844f6d`, `3aeae18` and `52d6179` on `a6b9cdb`. Local only: not pushed, not merged.

## 10. Recommendation

| Decision | Recommendation |
|---|---|
| Use this branch as the next development baseline | **GO.** It is green on 3.47.7: analyze clean, 4,058/0, Cockpit 745/0, production lesson gate PASS, Android builds. |
| Future consolidated UAT upgrade with Flutter 3.47.7, default flags (3D route off) | **CONDITIONAL GO.** Build it as the next UAT candidate only after the size decision (§7.4). Then run the §8 items 1–2 device regression against MI-INT-01F before accepting it. |
| Expose Flight Path Lab 3D to learners (flag on, hub tile) | **NO-GO** until §8 items 3–5 pass. It also needs l10n, a curriculum mapping decision and educational review. |
| Crosswind physics | **Deferred**, as instructed, until the basic 3D integration passes its device mathematics and rendering checks. |
| Gradle 9, AGP 9 and Kotlin 2.3 upgrade | Separate task. Not required for 3.47.7. |

**Preserved:**
- **MI-INT-01F:** `1.0.0-uat.mi01f.2f207fc` (sha256 `6df407eb…e317`) and the rollback APK `1.0.0-uat.mi01c.efd73fc` (`f081cf25…82d7`) are verified against `qa_evidence_private/MI_INT_01F_2026-12-09/apk/SHA256SUMS`.
- **Checkouts:**
  - protected checkout: 5f49c50, 24 entries, fingerprint 6ffe17451c970287;
  - Cockpit `main`: 5d3a134, 159 entries;
  - int01c, int01e and int01f: clean.
- **Device and learner data:** no device access, so the installed apps and learner data were not touched.

Educational acceptance: **NO-GO**. Public release: **NO-GO**.
