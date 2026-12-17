# MI-INT-02E-R2: 3D Flight Path Lab, controlled Pixel 6a acceptance retest

**Result: NO-GO for 3D acceptance.** The 02D blockers are resolved on the device:
- the 3D scene now renders under Impeller with Vulkan;
- there is no endless spinner;
- performance is healthy.

**New blocker D-3:** the rendered 3D scene is a mirror image. Bearings run counter-clockwise when the scene is viewed from above, so east and west are swapped relative to north.

The device was rolled back to R1 (versionCode 3). Learner data was preserved apart from one first-use flag that the test caused (§7).

| Field | Value |
|---|---|
| Date | 2026-12-10, session 21:40–22:01 device time |
| Device | Pixel 6a (`bluejay`, product model "Pixel 6a"). The serial is in private evidence only. |
| Code under test | `dbb9c0f` (report `f6b7471`). No code change, rebuild or commit in this session. |
| Baseline before and after | `1.0.0-uat.mi02.daae342`, versionCode 3 (R1) |
| Private evidence | `qa_evidence_private/MI_INT_02E_R2_2026-12-10/`: `pre/`, `install/`, `mid/`, `perf/`, `logs/`, `post/` and `shots/` |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

## 1. Preflight and device coordination

| Check | Result |
|---|---|
| Git | Clean at `f6b7471`. `dbb9c0f` is an ancestor. |
| First attempt (20:46) | **Stopped before installing.** Another session (Illicit Whispers) had run a read-only identity sequence at 20:42:14–18 and installed `com.quantumlab.illicitwhispers.uat.coachparentrss` (vc1, firstInstallTime 20:42:17). Nothing was changed by this session. |
| Owner decision | The other session finished, the Pixel was released, and `coachparentrss` was **approved** as part of the baseline. Resumed at 21:40. |
| Exclusivity at resume | One adb server. Since 20:47, only two read-only `/proc/meminfo` reads by the other session (20:58 and 21:37). After 21:40: no foreign requests, checked before each install and at the end. The launcher was in the foreground. The idle cached process `…coachrssprobe` was left untouched. |
| Device identity | `ro.product.model` Pixel 6a, device `bluejay` |
| Installed app | `com.quantumlab.mathtutor.gb` vc3 `1.0.0-uat.mi02.daae342`. base.apk `bbdea951…` (pulled and hashed). Signer `e9fbc282…84130763`. |
| R2 APKs | `sha256sum -c` OK. Both vc5, same package. Signer `e9fbc282…`, identical to the installed R1. |
| Baseline against the 02D end state | App identities (19 + approved `coachparentrss`), package list, settings and per-file learner-data hashes are **identical**. Prefs `fdd4c2b8…` (38 keys). |

## 2. Install and rollback

| Step | Result |
|---|---|
| R1 → **R2 debug** (`install -r`) | Success. vc5 `1.0.0-uat.mi02e.dbb9c0f.3d`, base.apk `fde1d4c8…0f631`. firstInstallTime 2026-10-11 15:10:27 unchanged. Prefs byte-identical. |
| Force-stop, then cold relaunch (on R2 debug) | Process stopped. Prefs unchanged by force-stop and by cold relaunch (`LaunchState: COLD`, 1,853 ms). Home renders. |
| R2 debug → **R2 profile** (`install -r`, same vc5) | Success. `…3d-perf`, base.apk `b62d8fb5…e6904`. firstInstallTime unchanged. Prefs byte-identical across the install. |
| R2 → **R1** (`install -r -d`) | Success. vc3, base.apk `bbdea951…0c219e88`. firstInstallTime unchanged. Prefs byte-identical across the install. R1 cold start OK (2,472 ms). No developer card. No Flutter errors. |

## 3. Acceptance results (02C §6 matrix and 02E additions)

| # | Criterion | Result | Evidence |
|---|---|---|---|
| — | Developer entry only in the authorised build | **PASS** | Present on R2 (shot `02`). Absent on R1 after rollback (0 matches, shot `31`). |
| 1 | 3D scene loads; aircraft and terrain render (02D: FAIL) | **PASS** | Impeller backend **Vulkan** (logcat `android_context_vk_impeller`). No `E/flutter`. GLB trainer aircraft (not the placeholder), terrain tiles, river, compass ring with red north tick, start pad, target pin and dashed path all visible. No fallback banner (shots `03`, `20`). |
| 2 | Camera and flight trajectory | **PASS**, with D-3 | The flight animates along the path and lands on the pin. The camera keeps the aircraft and target in view. The nose follows the path at every heading (shots `05_*`, `04_aircraft_zoom_strip`). Direction on screen is mirrored (D-3). |
| 3 | Bearings 000/090/180/270 | **FAIL (scene)**, PASS (panel) | Panel readouts are correct, as in 02D. **Scene, D-3:** viewed from above, the headings run **counter-clockwise** (000 upper-left through the red tick, 090 lower-left, 180 lower-right, 270 upper-right). A correct map runs clockwise. East and west are swapped relative to north, contradicting the 2D compass overlay and the panel text "moves 200 km east" (shot `04_scene_cardinal_strip`). |
| 4 | Speed × time | **PASS** | 100/150/125/90 → 200/300/250/180 km (02D-verified panel). Path lengths scale visibly in the scene. |
| 5 | All four targets | **PASS** | M1–M4 each give "You landed 0 km from it. On target.", with the aircraft on the pin. Next target wraps to M1 (shots `07_*`). The scene is internally consistent (targets mirrored the same way), so every mission is reachable. |
| 6 | Miss distance and bands | **PASS** | (090, 115) gives 30 km "Close". (090, 150) gives 100 km with the speed hint. (200°, 220 km/h) gives 542 km. (180, 100) against M1 gives 282.8 km = 200√2. Landing beyond the pin is visible (shots `06_*`). |
| 7 | Restart, Exit, system Back, re-entry | **PASS** | Restart gives 090/100 and "Run a Test Flight". Exit and system Back return to Interactive Labs. Warm re-entry shows the scene within about 1 s (shot `09_reentry_strip`). Cold re-entry after force-stop: scene within about 1.3 s (debug; shot `16_cold_entry_strip`). |
| 8 | 2D fallback and "Try 3D again" on device | **NOT TESTED** | No renderer failure happened, and there is no safe way to force one on the device. Host tests cover it (17 tests). D-2 is resolved in the sense that the 02D failure (constructor exception, endless spinner) no longer happens. |
| 9 | 200% text, portrait and landscape | **PASS**, with O-2 | Portrait: the panel reflows and Test Flight gives On target. Landscape: the scene re-renders at the new aspect beside a scrolling panel, and Restart is reachable. No overflow errors. **O-2:** at 200% in portrait, the "Distance = Speed × Time" overlay card covers about 40% of the scene. The aircraft and path stay visible (shots `11`, `12`). |
| 10 | Reduce Motion | **PASS** | With animator scales at 0, the aircraft is at the landing point 0.3 s after the tap, and the result is shown (shot `13`). |
| 11 | Light and dark | **PASS**, with O-1 | The scene renders identically. The panel is legible. The selected chip in dark mode still looks low-contrast (O-1, not measured; shot `14`). |
| 12 | Frame presentation (profile) | **Recorded** | §4 |
| 13 | Memory and initialisation (profile) | **Recorded**, with O-3 | §4 |
| 14 | Learner-data and device preservation | **PASS**, with one disclosed change | §7 |
| — | Force-stop and relaunch persistence | **PASS** | Prefs identical before and after force-stop and after cold relaunch |
| — | 2D regression with Flutter GPU on for the whole process | **PASS** | 2D Flight Path Lab, Fraction Builder, Spatial Cube Lab, Aircraft Landing Lab and Data Detective all render normally. 0 `E/flutter`, FATAL or ANR (`logs/logcat_2d_regression.txt`, shot `10_labs_strip`). |
| — | No pending KS3 lessons | **PASS** | Same as R1. Ratio KS3: Drill, Quick Start, Recall Cards and "Ratio scaling foundations". Algebra KS3: Drill, Quick Start, Formula Library, Recall Cards and Algebra Balance. Geometry KS3: "No activities…". |
| — | Human TalkBack | **NOT TESTED** | Out of scope |
| — | Visual-quality judgement of the scene | **Owner review** | Screenshots provided. No subjective acceptance is claimed. |
| — | Sustained thermal run (5 min) | **NOT TESTED** | Session time was used for memory cycling |

### D-3: mirrored 3D scene (new blocker)

- **Observed:** viewed from above, bearings rotate counter-clockwise on screen. All scene elements (path, target pins, aircraft yaw, red north tick) agree with each other, so the fault is in how the world is mapped to the screen, not in the maths. The panel, the 2D compass overlay and the 2D plan (`FlightPlanPainter`: east right, north up) are correct. They now disagree with the 3D view.
- **Likely cause, unverified:** a handedness mismatch between `FlightSceneLayout` (east +x, north −z, right-handed with y up) and the projection or camera conventions of `flutter_scene`.
- **Why the host tests missed it:** they use a fake renderer and cannot see it.
- **Impact:** for a bearings lab this teaches the wrong orientation (090 shown where 270 should be relative to north). It blocks educational use and any learner exposure.
- **No speculative fix was attempted**, as instructed.

## 4. Performance measurements (R2 profile APK, Pixel 6a)

**Source:** the app's `FLIGHT3D_PERF` logcat lines and `dumpsys meminfo`.

**What these figures are:**
- Frame figures are Flutter `FrameTiming` (UI-thread build, raster thread). **They are not GPU execution time.**
- `dumpsys gfxinfo` does not see Flutter's SurfaceView frames, so it was not used.
- Scene rendering runs continuously at the display rate, including when idle.

| Measure | Cold first entry (5,904 frames, about 99 s incl. 3 flights + 60 s idle) | Warm re-entry 1 (1,295 frames) | Warm re-entry 2 (1,303 frames) |
|---|---|---|---|
| `total_initialization` | **441.4 ms** | 55.1 ms | 56.5 ms |
| `static_resources` / `aircraft_asset` / `scene_construction` / `warm_up` | 50.8 / 20.9 / 0.6 / 368.9 ms | 8.5 / 19.4 / 1.9 / 25.2 ms | 7.0 / 18.0 / 1.5 / 30.1 ms |
| Asset failures | none | none | none |
| Frame build p50 / p90 / p99 / max | 9.08 / 10.39 / 11.92 / 27.82 ms | 8.87 / 10.31 / 11.66 / 23.70 ms | 8.89 / 10.29 / 11.74 / 25.19 ms |
| Frame raster p50 / p90 / p99 / max | 5.30 / 7.35 / 8.68 / 11.89 ms | 5.29 / 7.49 / 9.13 / 11.54 ms | 5.26 / 7.43 / 8.67 / 11.49 ms |
| Frame total span p50 / p99 / max | 15.79 / 20.80 / 149.9 ms (first frame) | 15.62 / 20.82 / 29.63 ms | 15.52 / 20.75 / 34.53 ms |

- **Frame budget:** 5,904 frames in about 99 s is consistent with continuous rendering at about 60 Hz. At p99, build and raster each stay under a 16.7 ms frame budget. Isolated build maxima of 24–28 ms show occasional single over-budget frames. The probe records distributions only, so no jank count can be derived. **No FPS acceptance is claimed.**
- **The 20 s start timeout is not a concern on this device:** a cold start took 0.44 s.
- **App launch (profile):** cold launch 712 ms.

| Memory (PSS / Graphics, KB) | Value |
|---|---|
| Labs hub before first 3D entry | 275,553 / 94,136 |
| In scene after load | 398,213 / 184,552 (**+122.7 MB**) |
| In scene after 3 flights + 60 s idle | 396,469 / 186,592 (stable) |
| Hub 10 s / 30 s after exit | 365,842 / 155,736; 365,586 / 155,736 |
| Warm entry 1: scene / hub 15 s after exit | 385,266 / 175,908; 362,796 / 153,604 |
| Warm entry 2: scene / hub 15 s after exit | 396,280 / 186,160; 363,768 / 153,476 |

**O-3:** after the first 3D use, about 88 MB (mostly Graphics) stays allocated for the life of the process. It does **not** grow across repeated entries (365.6 → 362.8 → 363.8 MB after exits), which fits retained Impeller and Flutter GPU pipelines and static resources rather than a per-entry leak. The renderer itself is released on exit: scene PSS minus hub PSS is about 22–33 MB each cycle. This needs an owner decision if the 3D lab ever reaches learners.

**Stability:** 0 `E/flutter`, FATAL or ANR in any profile or debug logcat window of the session.

## 5. R1 against R2 comparison

| Aspect | R1 `daae342` (vc3) | 02D R2 `afe459a` (vc4) | **02E R2 `dbb9c0f` (vc5)** |
|---|---|---|---|
| Developer 3D entry | absent | present | present |
| Flutter GPU manifest key | absent | **absent (D-1)** | **present** (R2 only) |
| 3D scene | n/a | endless spinner, unhandled exception (D-1, D-2) | **renders (Vulkan); mirrored (D-3)** |
| Panel maths, missions, bands | n/a | PASS | PASS |
| 2D labs and pending-lesson gate | PASS | PASS | PASS |
| Learner data across install and rollback | preserved | preserved | preserved; one test-caused first-use flag added (§7) |

## 6. Device and APK identity

| Item | Value |
|---|---|
| Device | Pixel 6a (`bluejay`) |
| R2 debug | `MI_INT_02E_r2_debug_3d_dbb9c0f.apk`, vc5, `1.0.0-uat.mi02e.dbb9c0f.3d`, `fde1d4c809e9d65ef85f61666b53b4f70fb3e2a3ae3b901f656e37625750f631` |
| R2 profile | `MI_INT_02E_r2_profile_3d_dbb9c0f.apk`, vc5, `1.0.0-uat.mi02e.dbb9c0f.3d-perf`, `b62d8fb573674e8f6b445d6183941bbc1df55fe584a1ded5e180bd5160ee6904` |
| R1 (restored) | `MI_INT_02_uat_daae342_debug.apk`, vc3, `bbdea951687610103dc94d3bdc435f42d3bfe4b51a3d2b445dc456700c219e88` |
| Signer (all three) | Android Debug `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763` |
| Control APKs | Not installed |

## 7. Learner-data and device preservation

- **Prefs across every install** (R2 debug, R2 profile, rollback to R1): byte-identical before and after each install.
- **Prefs, session start against end:** 38 → 39 keys, 0 removed, 0 changed, **1 added**: `flutter.labs_first_use_seen_default_dataDetective = true`.
  - **Cause:** this session's 2D-regression visit to Data Detective showed its one-time "Before you start" intro, and the app recorded it as seen.
  - **Effect:** the learner will not see that intro again.
  - **Scope:** no learner records, progress, streaks, lanes or settings changed.
  - **Not removed:** that would need editing the prefs file outside the app, which this session does not do.
  - **Owner decision (MI-INT-02F):** recorded as an **expected, test-generated change**. It is accepted and will not be reverted.
- **Other app files:** only the install-generated `app_flutter/res_timestamp-*` name (an empty file) and the ART `files/profileInstalled` marker changed. Both are expected after package installs.
- **Other apps:** the 19 others (including Dino Polo, GCSE Counting `.f1euat`, `.c1duat`, Geometry Frontier, Cockpit Math and the approved `coachparentrss`) are identical in version, base.apk hash, firstInstallTime and lastUpdateTime. The package list is identical. Nothing was uninstalled. No data was cleared.
- **Settings:** identical to preflight (font 1.0, auto-rotate on, animation scales 1.0, night mode no).
- **`adb reverse` forwards:** both unchanged.
- **Parent PIN:** not touched.

## 8. Outstanding blockers and observations

1. **D-3 (blocker): the mirrored 3D scene.** It needs a code fix: verify the handedness convention of `flutter_scene`, then flip the world-to-scene mapping or the camera. It also needs a device check of the four cardinal headings against the red north tick, because host tests cannot see the orientation. Then a new R2 (vc6) is needed.
2. **O-3:** about 88 MB is retained after the first 3D use (plateau, not a leak). Decide before any learner exposure.
3. **O-2:** the overlay card covers about 40% of the scene at 200% text in portrait.
4. **O-1:** possible low contrast of the selected chip in dark mode (unmeasured).
5. **Not tested on the device:** the 2D fallback and "Try 3D again" (no natural failure), human TalkBack, the sustained thermal run, and the owner's visual-quality review.
6. **Test-caused learner-data change:** the Data Detective first-use flag (§7) is recorded as an expected, test-generated change (owner decision, MI-INT-02F).

## 9. Recommendation

| Decision | Verdict |
|---|---|
| D-1 (Flutter GPU) and D-2 (no endless spinner) on the device | **Resolved.** The scene renders under Vulkan. No unhandled exception. |
| Developer entry gating, panel maths, navigation, 2D regression, lesson gate, preservation, rollback | **PASS** |
| Performance | **Measured, not accepted.** The figures support smooth frame times on the Pixel 6a. Retained memory (O-3) is open. No FPS claim. |
| **3D Flight Path Lab R2 acceptance** | **NO-GO**, because of D-3 (mirrored orientation) |
| Exposing the 3D lab to learners or merging towards main | **NO-GO** |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

The report was committed in MI-INT-02F as documentation only. The device is on R1 (vc3) and the Pixel has been released.
