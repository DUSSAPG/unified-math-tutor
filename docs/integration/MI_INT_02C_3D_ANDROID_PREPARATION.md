# MI-INT-02C: 3D Flight Path Lab, Android acceptance preparation

**Status: preparation complete. The Pixel was not accessed, and nothing was installed or uninstalled.**

| Field | Value |
|---|---|
| Date | 2026-12-10 |
| Branch | `integration/mi-int-02-flutter-flight` (worktree `unified_math_tutor_int02`) |
| Base | `79b321e`: R1 acceptance, device on `1.0.0-uat.mi02.daae342` |
| Implementation commit | `afe459a` (source of every APK below) |
| Toolchain | Flutter 3.47.7 |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

## 1. Preflight

| Check | Result |
|---|---|
| Git state | Clean at `79b321e`. Branch ancestry: `a6b9cdb` (01F report) and `2f207fc` (01F source) are both ancestors. |
| Existing 3D gate | `BuildFlags.flightPath3dPrototype` (`FLIGHT_PATH_3D_PROTOTYPE`, default false) registered `/math-studio/interactive-labs/flight-path-lab-3d`. There was no hub tile and no way to reach it on a device (02A §6.1 open item). |
| Preserved APKs | `sha256sum -c` passes for MI-INT-01C (`f081cf25…`), 01F (`6df407eb…`), R1 (`bbdea951…`) and all six 02A size APKs |
| Protected checkout `unified_math_tutor` | HEAD 5f49c50, 24 entries, fingerprint 6ffe17451c970287: unchanged at start and end |
| Cockpit checkout `coachsuite_cockpit_math` | 5d3a134, 159 entries: unchanged. Not touched. |

## 2. Entry-point implementation (`afe459a`)

There are five changes. Nothing else changed: the 2D Flight Path Lab, its route and its hub tile are untouched.

1. **Gate.** `lib/core/config/build_flags.dart` adds `BuildFlags.flightPath3dDevEntry = flightPath3dPrototype && !kReleaseMode`. It is a compile-time constant, and `flightPath3dDevEntryAllowed(...)` states the same rule for tests.
2. **Route.** `lib/app/router.dart` registers the 3D route only under `flightPath3dDevEntry`. Before, the flag alone was enough, so a release build with the flag would have had the route.
3. **Entry.** The new `lib/features/flight_path_3d/flight_path_3d_dev_entry.dart` provides `FlightPath3dDevEntry`, a card titled **"Developer preview: Flight Path Lab 3D"** ("Prototype for device testing only. Not learner content."). It renders `SizedBox.shrink()` unless gated, and its tap pushes the 3D route.
4. **Hub.** `lib/screens/labs/interactive_labs_hub_screen.dart` places `const FlightPath3dDevEntry()` after Applied Maths Studio. The hub itself has no build-flag logic. This keeps the existing guard in `feed_the_hungry_panda_widget_test.dart` ("hub screens contain no environment/build-flag gating"). That guard failed while the first draft gated inside the hub, so the gate was moved into the widget instead of weakening the test.
5. **Exit.** `flight_path_lab_3d_screen.dart` gets an explicit app-bar Back/Exit button (`Key('flightPath3dExit')`, tooltip "Back"). It pops when possible and otherwise goes to `/math-studio/interactive-labs`. It also adds the route constants `flightPathLab3dSegment` and `flightPathLab3dLocation`.

**There are no deep links.** There is no intent filter, no initial-route handling and no new manifest entry. The only way in is a tap on the developer card.

## 3. Development and production isolation

**Why build mode, not `ENV`, is the development/testing gate.** `assets/config/lesson_availability.json` enables the three KS3 lessons that are pending review (`lc1`, `lc3`, `lc4`, `allowPendingReview: true`) for **both** `development` and `uat`. Requiring `ENV=dev` or `ENV=uat` for the 3D entry would therefore have exposed unapproved lessons. Instead:

- the entry needs the prototype flag **and** a debug or profile build;
- R2 test builds keep **`ENV=prod`**, so production lesson rules apply: 0 enabled, 0 approvals;
- a **release** build can never contain the entry or the route, whatever the flag. `kReleaseMode` is a constant, so this is decided at compile time.

| Build | Flag | Mode | 3D route | Dev card | Evidence |
|---|---|---|---|---|---|
| Production release (`build_release.ps1`, `ENV=prod`) | off (the wrapper allows no extra defines) | release | absent | absent | Gate truth table (unit test). Release artefact not built: no `key.properties` in worktrees. |
| Release with the flag forced | on | release | **absent** | **absent** | Gate truth table, `allowed(true, release) == false` |
| Ordinary UAT (R1 command) | off | debug | absent | absent | Default-mode tests (route not registered, no card) |
| Flag-off AOT control from `afe459a` | off | profile | absent | absent | `libapp.so` contains **none** of the dev-entry title, the route segment, `FLIGHT3D_PERF`, the 3D title or `package:flutter_scene`, so all are tree-shaken. Size 145,740,704 bytes, identical to 02A B_profile. |
| **R2 candidates** | on | debug / profile | present | present | Flagged-mode tests. Strings present in kernel and `libapp.so`. |

The flag can't be read back from a debug APK. The debug kernel contains all code; the constant decides at runtime, and the tests prove that decision. The always-packaged 3D assets are 12 entries, about 3.4 MB per 02A, and are in every build, including R1.

## 4. Android artefacts (not installed)

All three APKs come from `afe459a` with Flutter 3.47.7, each built from a clean `build/app/outputs`. They are stored in `qa_evidence_private/MI_INT_02C_2026-12-10/apk/` with `SHA256SUMS`, `build_commands.txt` and `verification.txt`.

| Artefact | Purpose | versionName / versionCode | Size (bytes) | SHA-256 |
|---|---|---|---|---|
| `MI_INT_02C_r2_debug_3d_afe459a.apk` | **R2 functional candidate** | `1.0.0-uat.mi02c.afe459a.3d` / **4** | 216,178,815 | `e53d48702cda25bd5f3e52f6fc9045be90b017819b0a3756f17d67edbc47d689` |
| `MI_INT_02C_r2_profile_3d_afe459a.apk` | **R2 performance companion** (AOT, `FLIGHT3D_PERF` log on) | `1.0.0-uat.mi02c.afe459a.3d-perf` / **4** | 152,261,628 | `8d7de8d7e8cb9cc820527d92d551775cf47bbbd07070fda82ac270e25a8a8207` |
| `MI_INT_02C_ctrl_profile_off_afe459a.apk` | Isolation control only. **Never install.** | `1.0.0-uat.mi02c.afe459a.ctrl` / 4 | 145,740,704 | `c014e4b3d018458f474c8c7b658f7ab390cf366aa09bf7722096786df106ca05` |

Build commands:

```
flutter build apk --debug   --no-pub --dart-define=ENV=prod --dart-define=FLIGHT_PATH_3D_PROTOTYPE=true --build-name=1.0.0-uat.mi02c.afe459a.3d --build-number=4
flutter build apk --profile --no-pub --dart-define=ENV=prod --dart-define=FLIGHT_PATH_3D_PROTOTYPE=true --dart-define=FLIGHT_PATH_3D_PERF_LOG=true --build-name=1.0.0-uat.mi02c.afe459a.3d-perf --build-number=4
flutter build apk --profile --no-pub --dart-define=ENV=prod --dart-define=FLIGHT_PATH_3D_PROTOTYPE=false --build-name=1.0.0-uat.mi02c.afe459a.ctrl --build-number=4
```

**Verified with aapt2 and apksigner:**

- all three have package `com.quantumlab.mathtutor.gb`, minSdk 24, targetSdk 36 and `debuggable`, so `run-as` snapshots are possible;
- the signer is the Android Debug certificate `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763`, the same as the installed R1 and 01F;
- the packaged lesson configuration is production `enabledLessons: []`, `allowPendingReview: false`, 0 approval records.

**Version progression:** 01C 1 → 01F 2 → R1 3 → R2 **4**, so R1 → R2 is an ordinary `install -r` upgrade. The two R2 APKs share versionCode 4 and are told apart by versionName, so switching between them is a same-version `install -r`.

**Why ship a profile companion.** Debug builds run JIT with assertions on, so their frame and memory figures are not representative. Matrix items 12 and 13 are measured on the profile build only. The profile build differs from the debug candidate only in compile mode and the perf-log define.

**Preserved artefacts:** 01C, 01F, R1 and the 02A APKs all match their recorded checksums, unchanged. R1 (`bbdea951…`, versionCode 3) is re-verified alongside the new APKs in `verification.txt`.

## 5. Host tests (Flutter 3.47.7, no device)

| Suite | Result |
|---|---|
| `flutter analyze` | No issues |
| Full suite, default build | **4,064 passed, 0 failed, 1 skipped**: the earlier 4,058 plus 6 new tests. The skip is the flagged-only entry test. |
| Full suite, `--dart-define=FLIGHT_PATH_3D_PROTOTYPE=true` | **4,063 passed, 0 failed, 2 skipped** (see §5.1) |
| `test/flight_path_3d/` (maths, layout, widget, integration, dev entry), default build | 68 passed, 1 skipped |
| `test/flight_path_3d/`, flagged build | 67 passed, 2 skipped (the default-build checks) |
| New `flight_path_3d_dev_entry_test.dart` | Gate truth table (4 cases). Constant equals the rule for the build. Route registered exactly when gated. Hub card exactly when gated, with the 2D tile always present. *Flagged:* card → 3D lab (fake renderer) → explicit Exit → hub, renderer disposed. Exit with nothing to pop goes to the labs hub. |
| Guard and navigation regressions: `feed_the_hungry_panda_widget_test`, `applied_maths_studio_navigation_test`, `math_studio_pillar_reachability_widget_test`, `app_bar_back_semantics_test` | Pass in default and flagged builds |
| Production lesson gate (`scripts/lesson_release_gate.py --env prod`) | **PASS**: 0 enabled, 0 approvals |
| Script gate tests (`unittest discover -s scripts`: release-build and l10n gates) | 65 passed |
| Android build verification | Three builds succeed. Identity, signer, version, lesson asset and string isolation as in §3 and §4. |

**Not rerun:** the Cockpit Math suite (745/0 at 9691443, MI-INT-02). Neither Cockpit nor the shared 3D maths changed in this task.

**Flaky test, not caused by this change.** The first full run had one timeout in `percentages_content_integrity_test.dart`, where the 30 s limit was hit while the KS4 packs loaded under full-suite load. The file passes alone (13/13), and the rerun of the full suite passed.

### 5.1 Flagged full suite
With the flag on, the whole suite passes: **4,063 passed, 0 failed, 2 skipped**. The two skips are the default-build route and flag checks in `flight_path_lab_3d_integration_test.dart`, which the flagged run covers in `flight_path_3d_dev_entry_test.dart` instead. The extra developer card breaks no existing hub, navigation, layout or guard test.

## 6. R2 device matrix (prepared, not executed)

**Session order:**
1. Exclusive-device preflight (§7).
2. `install -r` of the R2 **debug** candidate. Run items 1–11 and 14.
3. `install -r` of the R2 **profile** companion. Run items 12 and 13.
4. Rollback to R1 (§7).

Open the lab from **Home → Math Studio → Visual Maths → Interactive Labs → (end of list) "Developer preview: Flight Path Lab 3D"**. The lab gives a flight time of 2 h, heading 000–355 in steps of 5, speed 50–300 km/h in steps of 5, on target under 15 km, near miss under 60 km, and defaults of heading 090 and speed 100.

| # | Area | Procedure | Pass criterion |
|---|---|---|---|
| 1 | Aircraft and terrain rendering | Open the lab. Wait for loading to finish. Screenshot. | 3D view under Impeller (Vulkan or GLES recorded from logcat). The trainer aircraft GLB is visible, not a placeholder cuboid. Terrain tiles, river, compass ring with red north, target pin and start pad are present. No "could not start" fallback banner. |
| 2 | Camera and flight trajectory | Mission 1 at the defaults (090, 100). Test Flight. Screenshots before, mid-flight and after landing. | The dashed path runs east from the start pad. The aircraft nose follows the heading (yaw = −bearing). The flight animates along the path and lands at the predicted point. The camera keeps the aircraft and target in view. |
| 3 | Bearings 000°, 090°, 180°, 270° | For each heading, set speed 100 and look at the plan or scene before flying. Readouts via `uiautomator`. | 000 points north (screen-up, −z); 090 east (+x); 180 south; 270 west. The heading readout shows three figures ("000", "090", …). The slider stops at 355, never 360. |
| 4 | Speed and distance | At 100, 150, 125 and 90 km/h, read the working line. | "Distance = speed × time" shows speed × 2 h = 200, 300, 250 and 180 km, matching the plotted length. |
| 5 | All four mission targets | Missions 1–4: (090, 100), (045, 150), (180, 125), (270, 90). | Each lands **On target** with a miss of 0 km. The mission advances. |
| 6 | Reachability and landing error | Mission 1 at (090, 115), then (090, 150). | A 30 km miss gives **Near miss**. A 100 km miss gives **Try again**. The miss distance shown matches. |
| 7 | Restart and exit | Restart after a landing. Then the app-bar Back (Exit). Then system Back on re-entry. | Restart returns the sliders to 090/100 and clears the result. Exit and system Back both return to Interactive Labs. Re-entry starts cleanly. (Renderer disposal is measured in item 13.) |
| 8 | 2D fallback | Only automatic (renderer failure). There is no safe trigger on the device. | **NOT TESTED by design** unless a failure happens naturally, in which case record the banner and the 2D plan. Covered by host tests. |
| 9 | 200% text and landscape | Font scale 2.0, landscape locked, portrait. | The panel scrolls. Test Flight and Restart are reachable. Readouts are not clipped. The scene is still visible. Exit is reachable. |
| 10 | Reduce Motion | OS animator scales at 0. Test Flight. | Lands at once with no animation. The result is shown. |
| 11 | Light and dark | `cmd uimode night yes/no` | The panel and banner are legible in both. The scene renders in both. |
| 12 | Frame presentation (**profile APK**) | `logcat -s flutter` for `FLIGHT3D_PERF` lines (initialization phases, frame-timing summary on `closed`). `dumpsys gfxinfo com.quantumlab.mathtutor.gb framestats`, reset before 3 Test Flights plus 60 s idle in the scene. Optionally a sustained 5 min run for thermals. | **Recorded only.** Report the frame-time distribution and the jank count. **No FPS acceptance or claim is made**, and Cockpit's figures are not transferable. |
| 13 | Memory and initialization (**profile APK**) | `dumpsys meminfo` PSS on the labs hub before entry, in the scene after warm-up, and 10 s after exit. `FLIGHT3D_PERF` phases: `static_resources`, `aircraft_asset`, `scene_construction`, `warm_up` and `total_initialization`. | Recorded. After exit, PSS should return close to the pre-entry level, which shows the renderer was released. Phase times are recorded, with no target. |
| 14 | Preservation | §7 checks after each install and at the end. | Learner data and regression apps as in §7. |

Items that **stay human-only:** the TalkBack listening pass, the visual quality judgement of the 3D scene, and parent-PIN flows, which are NOT TESTED without separate authorisation.

## 7. Device preservation plan (for R2)

**Preconditions.** Stop if any of these fails.
1. **Exclusive device.** One adb server. No adbd requests from another session in the logcat window. Foreground app known. The owner confirms that no other session (for example Codex or MI-AI) is using the Pixel.
2. **Installed app is R1:** versionCode 3, base.apk `bbdea951…`, signer `e9fbc282…`.
3. **Read-only inventory** of every `com.quantumlab.*` and Coach Suite app: version, base.apk hash, firstInstallTime, lastUpdateTime. Must match the R1 post-session inventory (`qa_evidence_private/MI_INT_02B_2026-12-10/post/app_identities.txt`), allowing for any interim change the owner approves.
4. **Learner-data snapshot** with `run-as`: `FlutterSharedPreferences.xml` and per-file hashes. **Settings snapshot:** font scale, rotation, animation scales, accessibility, night mode, density, screen-off and stay-awake. These values become the restoration baseline.
5. **Leave the two existing `adb reverse` forwards untouched.**

**Install and rollback:**

| Step | Command | Check |
|---|---|---|
| R1 → R2 debug | `adb install -r MI_INT_02C_r2_debug_3d_afe459a.apk` | versionCode 4, name `…3d`, hash `e53d4870…`. firstInstallTime unchanged. Prefs byte-identical straight after install. |
| R2 debug → R2 profile | `adb install -r MI_INT_02C_r2_profile_3d_afe459a.apk` | Same versionCode 4, name `…3d-perf`, hash `8d7de8d7…`. Prefs preserved. |
| **Rollback** R2 → R1 | `adb install -r -d MI_INT_02_uat_daae342_debug.apk` | A downgrade 4 → 3, allowed because the installed app is debuggable, with data kept. Confirm versionCode 3, hash `bbdea951…`, firstInstallTime unchanged and the prefs diff. The device ends on R1, the accepted UAT build. |

**Never:** uninstall, `pm clear`, or `flutter test`/`run`/`drive` against the device. Never install the control APK. Never create or change a parent PIN. If `install -r -d` fails, **stop and report**. Do not uninstall to recover.

**Expected learner-data changes:** activity counters only, if any (the 3D lab writes no preferences of its own; to be confirmed by the diff). Any preference changed through the UI is restored through the UI, as in R1.

## 8. Recommendation

| Decision | Verdict |
|---|---|
| Developer-only entry (`afe459a`) as the R2 access path | **GO.** Gated by flag and build mode. Absent from release, ordinary UAT and AOT flag-off builds (artefact-verified). No deep links. Explicit exit. The 2D lab and production lesson gate are unchanged. |
| R2 device session with these artefacts | **GO to schedule**, subject to separate owner authorisation and the §7 preconditions. This task did not access the device. |
| FPS or performance acceptance | **NO-GO until measured**. Item 12 records figures only. |
| Exposing the 3D lab to learners, or merging the developer entry towards main | **NO-GO.** Prototype only, English only. TalkBack and visual review are not done. |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |
