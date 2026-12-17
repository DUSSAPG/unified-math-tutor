# MI-INT-02E: Flutter GPU opt-in and 2D fallback repair

**Status: host verification complete. Both R2 blockers from MI-INT-02D (D-1 and D-2) are repaired and verified on the host. The two versionCode 5 R2 APKs are ready for a separately authorised R2 device retest. The Pixel was not accessed, and nothing was installed or uninstalled.**

| Field | Value |
|---|---|
| Date | 2026-12-10 |
| Branch / worktree | `integration/mi-int-02-flutter-flight` / `unified_math_tutor_int02` |
| Base | `67fcf97`: MI-INT-02D report, R2 FAIL |
| Implementation commit | **`dbb9c0f`**, the source of every APK below |
| Toolchain | Flutter 3.47.7 (engine `deb28748…`), AGP 8.11.1, Gradle 8.14 |
| Device baseline (unchanged, not accessed) | `1.0.0-uat.mi02.daae342`, versionCode 3 (R1) |
| Private evidence | `qa_evidence_private/MI_INT_02E_2026-12-10/`: `apk/`, `controls/`, `verification.txt` and `build_commands.txt` |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

## 1. Files changed (`dbb9c0f`)

| File | Change |
|---|---|
| `android/app/build.gradle.kts` (+29) | D-1. Decodes Flutter's `dart-defines` Gradle property. When `FLIGHT_PATH_3D_PROTOTYPE == "true"` **and** the variant's build type is `debug` or `profile`, adds the overlay manifest with `androidComponents.onVariants { variant.sources.manifests.addStaticManifestFile(...) }`. |
| `android/app/src/flightPath3dGpu/AndroidManifest.xml` (new) | D-1. A single `<application><meta-data io.flutter.embedding.android.EnableFlutterGPU = true/></application>`. It is not a source set, so it is never merged unless Gradle adds it. |
| `lib/features/flight_path_3d/flight_path_lab_3d_screen.dart` (+97/−10) | D-2. The 3D start-up lifecycle (§3). |
| `test/flight_path_3d/flight_path_lab_3d_fallback_test.dart` (new, 17 tests) | D-2 regression |
| `test/flight_path_3d/flutter_gpu_manifest_isolation_test.dart` (new, 5 tests) | D-1 source-level guard |
| `scripts/check_flutter_gpu_apk.py` and `scripts/test_check_flutter_gpu_apk.py` (new, 5 tests) | D-1 check on packaged APKs. Reads the compiled manifest with `aapt2 dump xmltree` and accepts the key only on `<application>`. |
| `test/flight_path_3d/flight_path_lab_3d_widget_test.dart` (1 line) | The existing fallback test uses the new message constant |

Unchanged:
- `FlightPathMath`, `FlightPathLabModel`, `FlightSceneLayout` and `SceneFlightRenderer`;
- the 2D Flight Path Lab;
- the main, debug and profile Android manifests;
- `BuildFlags` and the router;
- the lesson configuration;
- every existing gate and guard test.

## 2. Flutter GPU configuration (D-1)

**Rule:** the opt-in is merged only when both of these hold, mirroring `BuildFlags.flightPath3dDevEntry = flightPath3dPrototype && !kReleaseMode`:
- `--dart-define=FLIGHT_PATH_3D_PROTOTYPE=true`;
- the build type is debug or profile.

The engine reads the key from the application meta-data. This was confirmed in the 3.47.7 embedding: `FlutterLoader` reads `ApplicationInfo.metaData`, and `FlutterEngineFlags` maps `EnableFlutterGPU` to `--enable-flutter-gpu`.

**Merged-manifest evidence.** Gradle `process*MainManifest` intermediates from each real build were copied to the evidence folder.

| Build | `EnableFlutterGPU` in merged manifest | In the packaged APK (`check_flutter_gpu_apk.py`) |
|---|---|---|
| R2 debug, flag on | **1** | **present** |
| R2 profile, flag on | **1** | **present** |
| Standard UAT debug, flag off (R1 command) | 0 | absent |
| Profile, flag off | 0 | absent |
| **Release, flag forced on** | 0 | absent |
| Release, flag off (production command shape) | 0 | absent |

- **Diff against the flag-off controls.** Each R2 merged manifest differs from its flag-off control in **only** two things: `versionName` and the single `EnableFlutterGPU` meta-data. There is no new activity, intent filter, permission, provider or data scheme. All six have five intent filters, the same as before, and zero `android:scheme` entries, so there are **no deep links**.
- **The previous APKs lack the key.** The checker reports it absent from the 02C R2 APK `e53d4870…` and from R1 `bbdea951…`. This confirms the 02D root cause.
- **Extra Gradle checks.** `processDebugMainManifest` and `processProfileMainManifest` were also run with the define set to `false` and with no defines at all: 0 matches each time.

## 3. Renderer failure handling (D-2)

| Failure stage | Before (`afe459a`) | Now (`dbb9c0f`) |
|---|---|---|
| Renderer **construction** throws. On the device this is the GPU-context failure, because `SceneFlightRenderer` builds its `Scene` in a field initialiser. | Unhandled exception. Indefinite spinner. | Caught. 2D plan. Stage `renderer_construction`. |
| `initialize()` throws: static resources, asset or scene construction, warm-up | 2D plan | 2D plan. Stage `renderer_initialization`. Renderer disposed. |
| `initialize()` returns but the scene is not ready | Plain 2D plan with no explanation | 2D plan with the message |
| `initialize()` never finishes | Indefinite spinner | **20 s start timeout** (`startTimeout`), then 2D plan. The abandoned renderer is disposed. A late error from it is ignored. |
| `apply()` throws after start-up (slider, flight animation) | Unhandled | 2D plan. Stage `renderer_apply`. |
| Screen left while starting | Renderer disposed | Same. Late completion or timeout is ignored with no `setState` after dispose. |

**Learner-facing text:** "The 3D view could not start on this device, so the 2D plan is shown. Your heading, speed and target are kept."
- It contains no exception text and no stack trace; a test checks the banner for `Exception`, `Error`, `#n`, `GPU` and `dart:`.
- Diagnostics go only to `debugPrint`, the `FLIGHT3D_PERF` probe (`assetFailures`, with the stage name) and logcat.

**No failure loop.** A failure never creates a renderer by itself; time passing, rebuilds and rotation are tested. The banner offers an explicit **"Try 3D again"** button. It creates one new renderer per tap and keeps heading, speed and target. A retry that fails returns to the fallback once.

**Kept working:** Restart, Next target, Test Flight, the app-bar Exit and system Back. The mathematics is untouched, and the fallback test re-checks On target, the 30 km "Close" band and Restart.

## 4. Verification results

| Check | Result |
|---|---|
| `flutter analyze` | **No issues** |
| Full suite, default build | **4,086 passed, 0 failed, 1 skipped**: the 02C total of 4,064 plus the 22 new tests. The skip is the flagged-only entry test. |
| Full suite, `FLIGHT_PATH_3D_PROTOTYPE=true` | **4,085 passed, 0 failed, 2 skipped** (the default-build route checks) |
| `test/flight_path_3d/`, default / flagged | 90 passed, 1 skipped / 89 passed, 2 skipped |
| Rerun at committed `dbb9c0f`: fallback, manifest isolation, widget, dev entry, and the hub guard `feed_the_hungry_panda_widget_test` | 97 passed, 1 skipped (default). Fallback and dev entry, flagged: 24 passed. |
| D-2 tests (17) | Constructor throws, `initialize()` throws, scene-loading phase fails, not ready, start never finishes (custom and default timeout), `apply()` fails after start, no automatic retry, explicit retry success (state kept), failed retry, maths on the fallback, Back/Exit and system Back from the fallback, leaving while starting, stale late failure ignored, banner layout at 2× text in portrait and landscape and on tablet: **all pass** |
| D-1 tests | Dart guard (5): the main, debug and profile manifests lack the key; the overlay is the only file with it and contains exactly one meta-data, with no activity, intent filter, data, permission or component; Gradle gating on flag and build type; flag name matches `BuildFlags`. Python checker (5). **All pass.** |
| Script gates (`unittest discover -s scripts`) | **90 passed**, including the release-build and l10n gate tests |
| Production lesson gate (`lesson_release_gate.py --env prod`) | **PASS**: 0 enabled, 0 approvals |
| Pending lessons in the packaged APKs | All six APKs: production `enabledLessons: []`, `allowPendingReview: false`, 0 approval records. The R2 builds keep `ENV=prod`. |
| Existing gates and guards | None weakened. The hub guard ("hub screens contain no environment/build-flag gating") still passes. |

## 5. Artefacts (none installed)

All six were built from **`dbb9c0f`** with Flutter 3.47.7. The exact commands are in `build_commands.txt`.

| APK | Purpose | versionName / versionCode | Size (bytes) | Signer | SHA-256 |
|---|---|---|---|---|---|
| `apk/MI_INT_02E_r2_debug_3d_dbb9c0f.apk` | **R2 functional candidate** | `1.0.0-uat.mi02e.dbb9c0f.3d` / **5** | 216,186,371 | debug `e9fbc282…84130763` | `fde1d4c809e9d65ef85f61666b53b4f70fb3e2a3ae3b901f656e37625750f631` |
| `apk/MI_INT_02E_r2_profile_3d_dbb9c0f.apk` | **R2 performance candidate** (`FLIGHT_PATH_3D_PERF_LOG=true`) | `1.0.0-uat.mi02e.dbb9c0f.3d-perf` / **5** | 152,261,664 | debug `e9fbc282…84130763` | `b62d8fb573674e8f6b445d6183941bbc1df55fe584a1ded5e180bd5160ee6904` |
| `controls/MI_INT_02E_ctrl_debug_off_dbb9c0f.apk` | Control: standard UAT command, flag off. **Never install.** | `….ctrl-uat` / 5 | 216,186,575 | debug | `ed134c6ea817394088b31add56c5c2288f592821d41bf8480e5001440a5bdb0c` |
| `controls/MI_INT_02E_ctrl_profile_off_dbb9c0f.apk` | Control: profile, flag off. **Never install.** | `….ctrl-profile` / 5 | 145,740,712 | debug | `f470cf2507cbc0f0d279d9cf8130c1ad53c907bd8034da0e9bf1b2e13a0103af` |
| `controls/MI_INT_02E_ctrl_release_flag_on_dbb9c0f.apk` | Control: **release with the flag forced on**. **Never install.** | `1.0.0-mi02e.dbb9c0f.ctrl-release-flag` / 5 | 110,034,992 | throwaway control key `c9946916…` | `73c756a9c2d35c98bdf0da704a558df2e48aeec5173a12e9980417f9954c20e3` |
| `controls/MI_INT_02E_ctrl_release_off_dbb9c0f.apk` | Control: release, flag off. **Never install.** | `1.0.0-mi02e.dbb9c0f.ctrl-release` / 5 | 110,034,988 | throwaway control key `c9946916…` | `e531cc51f7eed98b0645f40dbef414ac4dc53245aab1d0853e959e719d6f2b7c` |

**Identity:**
- all six have package `com.quantumlab.mathtutor.gb`, minSdk 24 and targetSdk 36;
- the R2 candidates and the debug/profile controls are debuggable;
- the two release controls are not debuggable.

**Signing:**
- The two R2 candidates are signed with the **same debug certificate** as the installed R1 and 01F.
- The release controls exist only for isolation evidence. Worktrees have no production `key.properties`, so they were signed with a one-day keystore generated in the session scratchpad.
- That keystore and the temporary gitignored `android/key.properties` were deleted straight after. The tree was clean afterwards.

**Compiled contents** (`verification.txt`):

| Build | 3D code in compiled app | What it shows |
|---|---|---|
| R2 profile `libapp.so` and R2 debug kernel | Contains the developer-entry title, route segment, new fallback message, `FLIGHT3D_PERF`, 3D title and `package:flutter_scene` | The prototype is present where authorised |
| Flag-off profile, release with flag on, release with flag off (`libapp.so`) | Contains **none** of them | Tree-shaken |
| Flag-off debug control kernel | Contains them, as every JIT debug kernel does | The compile-time constant keeps the route and card unreachable. The flag-off debug build has neither the GPU key nor reachable 3D (host tests). |

All six package the same 12 3D asset entries, as in every build since 02A.

**Version progression:** 01C 1 → 01F 2 → R1 3 → 02C R2 4 (failed) → **02E R2 5**. Upgrading from R1 (vc3) to 02E is an ordinary `install -r`. Rolling back to R1 needs `install -r -d`, as practised in 02D.

**Release-build note.** The first attempt at the release controls used `--no-pub` and failed in `compileReleaseJavaWithJavac`: the generated `GeneratedPluginRegistrant.java` still referenced the dev-only `flutter_native_splash` plugin. That is a quirk of the build environment, not a code issue. Rebuilding with the normal `pub get` step, as the production wrapper `build_release.ps1` does, succeeded. The R2 debug and profile builds are unaffected, because debug and profile include dev-dependency plugins.

**Preserved artefacts:** `sha256sum -c` passes for:
- MI-INT-01C (`f081cf25…`) and 01F (`6df407eb…`);
- the six 02A APKs;
- R1 (`bbdea951…`);
- the three 02C APKs (`e53d4870…`, `8d7de8d7…`, `c014e4b3…`).

**Protected checkouts:** `unified_math_tutor` is at 5f49c50, 24 entries, fingerprint 6ffe17451c970287. `coachsuite_cockpit_math` is at 5d3a134, 159 entries. Both are unchanged.

## 6. Remaining platform and rendering risks

1. **The 3D scene has never rendered on a device.** The repair removes the known Android blocker. Whether Impeller (Vulkan, or GLES fallback) plus `flutter_gpu` and `flutter_scene` actually draws on the Pixel 6a is unknown until R2 runs. That covers shader compilation, the GLB aircraft at a 1024 texture cap, warm-up and visual output. If it fails, the fallback now handles it; that is expected but not yet observed on a device.
2. **Flutter GPU is experimental.** In the authorised builds the opt-in is process-wide, so it also applies to the 2D parts of the app. R2 must include a short regression of the 2D labs, as R1 did. It must not ship to learners: the release builds never carry it.
3. **The 20 s start timeout is a guess.** A slow but healthy first start (cold shader compilation) that takes longer would be cut off to 2D. R2 item 13 records the phase times, so it can be tuned.
4. **Renderer failures after start-up are only partly covered.** `apply()` is guarded. A failure inside `SceneView` painting or rasterisation is not caught by the screen: Flutter reports it as a framework error and the app keeps running. If it happens, it must be watched for in logcat during R2.
5. **Host tests use fake renderers.** The real `SceneFlightRenderer` cannot run in `flutter_tester` (no GPU). The constructor-throw path matches exactly what the Pixel logged in 02D, but the real failure modes on the device are still unverified.
6. **Frame time, memory and thermals:** no figures exist yet. No FPS or performance claim is made.
7. **Still open from earlier:** human TalkBack, visual-quality review, dark-mode chip contrast (02D O-1) and parent-PIN flows.

## 7. Recommendation

| Decision | Verdict |
|---|---|
| D-1 (Flutter GPU opt-in scoped to authorised 3D debug/profile builds) | **Repaired.** Verified in merged manifests and packaged APKs. Absent from standard UAT, flag-off profile and both release controls. |
| D-2 (complete 2D fallback, no endless spinner, no automatic retry loop) | **Repaired.** Verified by host tests. |
| The two versionCode 5 R2 APKs (`fde1d4c8…`, `b62d8fb5…`) | **Ready for a separately authorised R2 device retest** with the MI-INT-02C §6 matrix and the §7 preservation plan. Add a check that the "Try 3D again" button works on the device and a 2D-lab regression (risk 2). Upgrade by `install -r` from R1. Roll back with `install -r -d` to R1 `bbdea951…`. |
| Device access in this task | None |
| Performance or FPS acceptance | **NO-GO until measured** |
| Exposing the 3D lab to learners, or merging towards main | **NO-GO** |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |
