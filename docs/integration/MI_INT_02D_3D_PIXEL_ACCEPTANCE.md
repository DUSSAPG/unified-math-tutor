# MI-INT-02D: 3D Flight Path Lab, controlled Pixel acceptance (R2)

**Result: R2 FAIL. The 3D scene does not start on the Pixel 6a, and the 2D fallback does not appear.**

The panel maths, navigation, gating and preservation all passed. The performance phase was not run. The device was rolled back to R1 (versionCode 3) with learner data byte-identical.

| Field | Value |
|---|---|
| Date | 2026-12-10, session 19:02–19:27 device time |
| Device | Pixel 6a (serial in private evidence only) |
| Branch / worktree | `integration/mi-int-02-flutter-flight` / `unified_math_tutor_int02` |
| Code under test | `afe459a` (02C preparation report `b024f5a`). No rebuild and no code change in this task. |
| Accepted baseline, before and after | `1.0.0-uat.mi02.daae342`, versionCode 3 (R1) |
| Private evidence | `qa_evidence_private/MI_INT_02D_2026-12-10/`: `pre/`, `install/`, `mid/`, `post/` and `shots/` (37 screenshots) |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

## 1. Preflight (Phase 1)

| Check | Result |
|---|---|
| Exclusive device | **PASS.** One adb server process. adbd (one process, up 33 days) shows no requests in the logcat window from 18:09 to the session start apart from this session's own. The launcher was in the foreground. The two existing `adb reverse` forwards were present and left untouched. |
| Installed app | **PASS.** `com.quantumlab.mathtutor.gb` versionCode 3, `1.0.0-uat.mi02.daae342`. base.apk SHA-256 `bbdea951…0c219e88` (pulled and hashed). Signer `e9fbc282…84130763`. firstInstallTime 2026-10-11 15:10:27. |
| R2 APK hashes and identity | **PASS.** `sha256sum -c` OK for all three 02C APKs. aapt2: package `com.quantumlab.mathtutor.gb`, versionCode 4, names `…3d` and `…3d-perf`. Both are signed with the same debug certificate as the installed R1. |
| Inventory | **PASS.** 19 `com.quantumlab.*` and Coach Suite apps. Version, base.apk hash, firstInstallTime and lastUpdateTime are identical to the R1 post-session inventory. The full package list is identical. |
| Learner-data snapshot | **PASS.** `FlutterSharedPreferences.xml` `fdd4c2b8…` (38 keys) is the R1 final state. Per-file hashes were recorded. |
| Settings baseline | **PASS.** font 1.0, auto-rotate on (user_rotation 0), animation scales 1.0, accessibility off, night mode no, density 420, screen-off 30 min, stay-awake 2. This is the same as the R1 final state. |
| Preserved artefacts | **PASS.** 01C, 01F, R1 and the six 02A APKs all pass `sha256sum -c`. |

## 2. Functional build (Phase 2): `MI_INT_02C_r2_debug_3d_afe459a.apk`

**Install:** `adb install -r`, Success.
- versionCode 4, `1.0.0-uat.mi02c.afe459a.3d`.
- base.apk `e53d4870…edbc47d689`.
- firstInstallTime unchanged.
- Prefs byte-identical straight after install (`fdd4c2b8…`).

**Navigation:** Home → Math Studio → Visual Maths → Interactive Labs → (end of list) **"Developer preview: Flight Path Lab 3D. Prototype for device testing only. Not learner content."**

### 2.1 Observed 3D rendering: failure

When the lab opened, the scene area showed the sky-blue background with a `CircularProgressIndicator`. It stayed that way after 35 s, after re-entry and after rotation. There was no aircraft, terrain, path, target or "could not start" banner. Logcat, 19:06:03.921:

```
E/flutter: Unhandled Exception: Exception: Flutter GPU must be enabled via the Flutter GPU manifest
setting. This can be done either via command line argument --enable-flutter-gpu or by adding the
FLTEnableFlutterGPU key set to true in the Info.plist on iOS/macOS, or the
io.flutter.embedding.android.EnableFlutterGPU metadata key to true in the AndroidManifest.xml on Android.
  #0 new GpuContext._createDefault (package:flutter_gpu/src/context.dart:18)
  #3 new Scene (package:flutter_scene/src/scene.dart:337)
  #4 new SceneFlightRenderer (scene_flight_renderer.dart:33)
  #5 FlightPathLab3DScreenState._initialize (flight_path_lab_3d_screen.dart:81)
  #6 FlightPathLab3DScreenState.initState (flight_path_lab_3d_screen.dart:72)
```

The same exception recurred on re-entry at 19:13:38. No `FLIGHT3D_PERF` lines appeared, because the debug build has no perf-log define. The Impeller backend (Vulkan or GLES) was not identified: no renderer ever started, and logcat has no backend line.

**Two defects explain this:**

| ID | Defect | Evidence | Severity |
|---|---|---|---|
| **D-1** | `android/app/src/main/AndroidManifest.xml` has no `io.flutter.embedding.android.EnableFlutterGPU` meta-data. Its only meta-data are `NormalTheme` and `flutterEmbedding`. `flutter_scene` cannot create a GPU context, so **no 3D scene can render on Android with this build**. | Exception above. Manifest at `afe459a`. | **Blocker** for R2 |
| **D-2** | The renderer is constructed (`(widget.rendererFactory ?? SceneFlightRenderer.new)()`) **before** the `try` in `_initialize()`. `SceneFlightRenderer` creates `fs.Scene()` in a field initialiser, so the exception escapes as unhandled. `loading` stays `true` forever and the designed 2D fallback ("3D view could not start. Showing the 2D plan.") is **never shown**. | Stuck spinner (shots `04`, `05`, `14`). `flight_path_lab_3d_screen.dart:78–96`. | **Blocker.** The fallback guarantee is broken. |

**Host-test gap.** The 02C claim "2D fallback covered by host tests" holds only for failures inside `initialize()`. The fake renderers fail there, never in the constructor, so D-2 was invisible on the host. D-1 cannot show up in host tests, which have no Flutter GPU.

### 2.2 R2 matrix results

The panel (sliders, readouts, explanation, Test Flight, Restart, Next target) runs on the model and works without the scene. Its results were read from `uiautomator` and screenshots.

| # | Area | Result | Observation |
|---|---|---|---|
| — | Developer entry appears only in the authorised build | **PASS** | Present on R2 debug (shot `03`). Absent after rollback to R1: the hub ends at Applied Maths Studio, with 0 matches for "Developer preview" (shot `30`). |
| 1 | 3D scene loads; aircraft and terrain render | **FAIL** | D-1. Infinite spinner. Nothing in 3D renders. |
| 2 | Camera and flight trajectory | **FAIL** (not observable) | No scene, so there is no path, aircraft motion or camera. |
| 3 | Bearings 000/090/180/270 | **PASS** (panel only) | 000: E 0, N 200. 090: E 200, N 0. 180: E 0, N −200 ("200 km south"). 270: E −200 ("200 km west"). Three-figure readouts ("000°", "090°"). The slider maximum is **355** (E −17.4, N 199.2, which is correct). The compass rose in the overlay renders and follows the heading. Scene orientation is not observable. |
| 4 | Speed and distance | **PASS** | 100/150/125/90 km/h → 200/300/250/180 km, both in "Distance = speed × time" and in Predicted distance. |
| 5 | All four targets reachable | **PASS** (panel only) | M1 (090, 100), M2 (045, 150), M3 (180, 125), M4 (270, 90): each gives "You landed 0 km from it. On target." M2 displacement is E 212.1, N 212.1. Next target advances through M1–M4 and wraps to M1. |
| 6 | Miss distance and bands | **PASS** | (090, 115): 30 km, "Close. Check the bearing and the speed." (090, 150): 100 km, "To fly 200 km in 2 h you need 200 ÷ 2 = 100 km/h." Hand check: (200°, 220 km/h) against M1 gives 542 km. The app shows 542 km. |
| 7 | Restart and exit | **PASS**, with one caveat | Restart resets to 090/100 and "Run a Test Flight". App-bar Back (Exit) and system Back both return to Interactive Labs. Re-entry opens with defaults but **hits D-1/D-2 again**. |
| 8 | 2D fallback | **FAIL** (occurred naturally) | The renderer failure happened for real, but neither the fallback banner nor the 2D plan appeared (D-2). |
| — | Existing 2D Flight Path Lab still available | **PASS** | Opens with "Mission 1 of 5", Replay, Help and Reset, and Back returns to the hub (shot `15`). |
| — | No pending KS3 lessons | **PASS** | Same as R1. Ratio KS3: Topic Drill, Quick Start, Recall Cards and the long-standing "Ratio scaling foundations" only. Algebra KS3: Topic Drill, Quick Start, Formula Library, Recall Cards and Algebra Balance. |
| 14 | Learner data intact | **PASS** | Prefs byte-identical after install, after the whole functional and layout session (`mid/`), and after rollback. |

## 3. Performance build (Phase 3): **NOT RUN**

The brief allows the profile APK only after the functional phase succeeds, and it did not. The profile APK (`8d7de8d7…`) is built from the same manifest, so D-1 applies to it equally. It was **not installed**. Consequences:

- **GPU frame measurements (item 12): none.** No build, raster or presentation times, and no jank count. **No FPS or performance figure is claimed.**
- **Memory (item 13): not measured.** No PSS figures, and no renderer-release check.
- **Scene initialisation phases:** not available. Initialisation fails at the first step (GPU context creation, at 19:06:03.921, about 3 s after the 19:06:00 tap).
- **Cold and warm entry, camera movement, flight animation:** not measurable.
- **Rendering stability:** apart from D-1 and D-2, there was no crash, ANR or process death during the 25-minute session. The UI stayed responsive behind the spinner.

## 4. Accessibility and layout (Phase 4, on the R2 debug build)

The scene could not render, so these items assess the lab's panel and chrome only. The scene part of each is not observable.

| Check | Result | Observation |
|---|---|---|
| 200% text, portrait | **PASS** (panel) | Navigation to the developer card works (scrolling needed). Labels wrap, and the readout and explanation text is not clipped. Test Flight, Restart, Next target and Exit are reachable by scrolling. Test Flight gives 0 km and On target (shots `20`, `21`). |
| 200% text, landscape | **PASS** (panel) | Side-by-side layout: scene left, scrolling panel right. Every control is reachable mid-scroll. Test Flight gives 0 km, and Restart gives "Run a Test Flight" (shots `22`–`25`). |
| Reduce Motion (animator scales 0) | **PASS** (result only) | The result appears at once ("0 km … On target"). Whether the scene animation is suppressed is not observable. |
| Dark mode | **PASS**, with one observation | The panel, readouts and overlay cards are legible (shot `27b`). **O-1:** the selected "Navigator" chip shows white text on a light slate fill, which looks low-contrast. It was not measured. |
| Light mode | **PASS** | Shot `28`. |
| Navigation and Back/Exit | **PASS** | As in item 7. |
| Human TalkBack | **NOT TESTED** | Excluded for this session. |
| Parent PIN | Not touched | |

All changed settings were restored: font 1.0, auto-rotate on, user_rotation 0, animation scales 1.0, night mode no. The final settings snapshot is identical to the preflight.

## 5. Restoration (Phase 5)

| Step | Result |
|---|---|
| `adb install -r -d MI_INT_02_uat_daae342_debug.apk` (R2 vc4 → R1 vc3) | **Success** |
| Installed identity | versionCode 3, `1.0.0-uat.mi02.daae342`, base.apk `bbdea951687610103dc94d3bdc435f42d3bfe4b51a3d2b445dc456700c219e88`, firstInstallTime 2026-10-11 15:10:27 (unchanged). lastUpdateTime 2026-12-10 19:26:04. |
| Source APK hash | `MI_INT_02_uat_daae342_debug.apk` passes `sha256sum -c` before and after |
| R1 smoke check after downgrade | Cold start OK (TotalTime 2,309 ms). Home renders. The Interactive Labs hub ends at Applied Maths Studio with no developer card. No Flutter errors in logcat. |
| Learner data | `FlutterSharedPreferences.xml` `fdd4c2b8…` is **byte-identical** to the preflight: 38/38 keys, 0 removed, 0 added, 0 changed. Of the other app files, only the install-generated `app_flutter/res_timestamp-*` name (an empty file) and the ART `files/profileInstalled` marker differ, both expected after a package install. |
| Regression apps | The other 18 apps are identical in version, base.apk hash, firstInstallTime and lastUpdateTime (Dino Polo, GCSE Counting `.f1euat`, `.c1duat`, Geometry Frontier, Cockpit Math and the rest). The package list is identical. Nothing was uninstalled. The control APK was never installed. |
| Device settings | Identical to the preflight |
| `adb reverse` forwards | Identical (two entries) |
| Session adb traffic | All 226 adbd requests in the final logcat window are this session's own command types (uiautomator, screencap, input, dumpsys, pm, sha256sum, run-as, settings). Logcat rotated during the session, so the middle window is covered by foreground checks before every tap, not by an adbd log. |

**The Pixel has been released.** It is on R1 (versionCode 3), the accepted UAT build.

## 6. Exact APK hashes

| APK | Role in 02D | SHA-256 |
|---|---|---|
| `MI_INT_02C_r2_debug_3d_afe459a.apk` (vc4, `…3d`) | Installed for Phase 2 and 4, then rolled back | `e53d48702cda25bd5f3e52f6fc9045be90b017819b0a3756f17d67edbc47d689` |
| `MI_INT_02C_r2_profile_3d_afe459a.apk` (vc4, `…3d-perf`) | **Not installed** (Phase 3 not run) | `8d7de8d7e8cb9cc820527d92d551775cf47bbbd07070fda82ac270e25a8a8207` |
| `MI_INT_02C_ctrl_profile_off_afe459a.apk` (vc4, `…ctrl`) | Never installed | `c014e4b3d018458f474c8c7b658f7ab390cf366aa09bf7722096786df106ca05` |
| `MI_INT_02_uat_daae342_debug.apk` (vc3, R1) | Installed before and after | `bbdea951687610103dc94d3bdc435f42d3bfe4b51a3d2b445dc456700c219e88` |

## 7. Remaining blockers

1. **D-1 (blocker):** add `<meta-data android:name="io.flutter.embedding.android.EnableFlutterGPU" android:value="true"/>` to the main activity or application in the Android manifest. That makes Flutter GPU, an experimental API, a **process-wide** switch for the whole app, including R1-equivalent builds. It needs a decision: always on, or injected only for prototype builds, for example through a debug/profile-only manifest overlay in `android/app/src/debug` and `src/profile`. Then it needs a full host suite and an R1-style regression on device.
2. **D-2 (blocker):** move renderer construction inside the `try`, or construct `Scene` lazily in `initialize()`, so every renderer failure reaches `_use2D`. Add a host test whose fake renderer throws from its **constructor**.
3. **New R2 builds needed.** After D-1 and D-2, rebuild the debug and profile candidates (versionCode **5**, so the R1 → R2 upgrade stays ordinary) and rerun the full R2 matrix, including items 1, 2, 8, 12 and 13, which were never exercised here.
4. **O-1 (minor):** measure the contrast of the selected chip in dark mode.
5. **Still open, unchanged:** human TalkBack pass, visual-quality judgement of the 3D scene, frame and memory acceptance (no figures exist yet), and parent-PIN flows.

## 8. Recommendation

| Decision | Verdict |
|---|---|
| R2 device acceptance of `afe459a` | **FAIL.** The 3D scene cannot render on Android (D-1), and the fallback is broken (D-2). |
| Developer-only entry and gating | **PASS on device.** Visible only on the flagged debug build, absent on R1, no pending lessons, Exit works. |
| Flight maths shown in the panel | **PASS.** Bearings, displacements, speed × time, all four missions, miss distances and bands are correct. |
| Performance or FPS acceptance | **NO-GO.** Not measured. No figures exist. |
| Rollback and preservation | **PASS.** Back on R1 vc3. Learner data and regression apps intact. |
| Next step | Fix D-1 and D-2 in a separate code task, then run a new R2 with versionCode 5 builds. A new owner authorisation is needed before the device is used again. |
| Exposing the 3D lab to learners | **NO-GO** |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |
