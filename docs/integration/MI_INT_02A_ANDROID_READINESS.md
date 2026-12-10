# MI-INT-02A — Flutter 3.47.7 Android Readiness and 3D Flight Validation Plan

| | |
|---|---|
| Date | 2026-12-10 |
| Worktree / branch | `unified_math_tutor_int02` / `integration/mi-int-02-flutter-flight` |
| Baseline | `c28d5b2` (MI-INT-02). This task changes **no source or build configuration**; it adds this report only. |
| Accepted device baseline | MI-INT-01F, `1.0.0-uat.mi01f.2f207fc` (versionCode 2) |
| Device | **Not accessed.** Nothing was installed. |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

## 1. Preflight

| Check | Result |
|---|---|
| Git state | `int02` was clean at `c28d5b2` before and after every build; generated-file churn was reverted after each build. |
| Build A worktree | Throwaway detached worktree `unified_math_tutor_int02a_size_a` at `a6b9cdb` (MI-INT-01F source plus report), built on 3.41.2. Clean afterwards. The accepted `int01f` worktree and its outputs were **not** touched. |
| Accepted 01F APK and rollback APK | `sha256sum -c` against `qa_evidence_private/MI_INT_01F_2026-12-09/apk/SHA256SUMS`: **both OK** (01F `6df407eb…e317`, 01C `f081cf25…82d7`) |
| 3D disabled without the flag | `BuildFlags.flightPath3dPrototype` defaults to false. The only reference outside `lib/features/flight_path_3d/` is the flag-gated route in `router.dart`. See §5 for compiled-binary evidence. |
| Protected checkout | 5f49c50, 24 entries, fingerprint 6ffe17451c970287: unchanged |
| Cockpit Math original | `main` 5d3a134, 159 entries: unchanged. The Cockpit baseline worktree `9691443` was not used in this task. |

## 2. Build-size analysis

### 2.1 Builds

Every build started from an empty `build/app/outputs`, because a rebuild over an existing APK leaves zip gaps that inflate the file. Every build used the same command form:

`flutter build apk --<mode> --no-pub --dart-define=ENV=prod --build-name=<name> --build-number=<n>`

| ID | Source | Flutter | Mode | Extra define | versionName / versionCode |
|---|---|---|---|---|---|
| A_debug, A_profile | `a6b9cdb` (01F source `2f207fc`) | 3.41.2 | debug, profile | none | 1.0.0-uat.mi01f.2f207fc / 2 |
| B_debug, B_profile | `c28d5b2` | 3.47.7 | debug, profile | none (3D off) | 1.0.0-uat.mi02a.c28d5b2 / 3 |
| C_debug, C_profile | `c28d5b2` | 3.47.7 | debug, profile | `FLIGHT_PATH_3D_PROTOTYPE=true` | 1.0.0-uat.mi02a.c28d5b2 / 3 |

**Profile builds are AOT, which makes them the closest measurable proxy for release.** A release build needs `android/key.properties`, which is not copied into worktrees. **None of these figures is a release size.**

### 2.2 Totals (bytes)

| | A (01F, 3.41.2) | B (3.47.7, 3D off) | C (3.47.7, 3D on) | B − A | C − B |
|---|---:|---:|---:|---:|---:|
| **Debug APK** | 202,176,399 | 216,172,315 | 216,172,307 | **+13,995,916 (+6.92%)** | −8 |
| **Profile APK** | 140,424,508 | 145,740,704 | 152,261,620 | **+5,316,196 (+3.79%)** | **+6,520,916** (C is +8.43% vs A) |
| Profile, estimated arm64-only payload (non-native entries plus arm64 libraries) | 73,609,811 | 77,633,002 | 79,664,702 | +4,023,191 (+5.5%) | +2,031,700 |

All APKs are universal, with three ABIs (arm64-v8a, armeabi-v7a, x86_64). The arm64-only column estimates what a per-ABI split or App Bundle would deliver to a Pixel. It is an estimate, not a measured split.

### 2.3 Breakdown by category (compressed bytes in the APK)

**Profile**

| Category | A | B | C | B − A | C − B |
|---|---:|---:|---:|---:|---:|
| Dart AOT `libapp.so` arm64 | 19,334,064 | 19,530,632 | 21,562,248 | +196,568 | **+2,031,616** |
| Dart AOT `libapp.so` armeabi-v7a | 21,398,108 | 21,578,312 | 24,035,912 | +180,204 | **+2,457,600** |
| Dart AOT `libapp.so` x86_64 | 19,334,064 | 19,596,168 | 21,627,784 | +262,104 | **+2,031,616** |
| Engine `libflutter.so` arm64 | 12,148,424 | 12,568,184 | 12,568,184 | +419,760 | 0 |
| Engine `libflutter.so` armeabi-v7a | 8,786,060 | 9,137,740 | 9,137,740 | +351,680 | 0 |
| Engine `libflutter.so` x86_64 | 13,457,568 | 13,923,328 | 13,923,328 | +465,760 | 0 |
| Other native libraries (3 ABIs) | 5,197,588 | 5,230,256 | 5,230,256 | +32,668 | 0 |
| **flutter_scene shader bundles** (`opengl_es_vulkan`, 2 bundles plus JSON) | 0 | 2,180,780 | 2,180,780 | +2,180,780 | 0 |
| **flutter_scene package assets** (`royal_esplanade.png` environment map 810,663; `ltc.bin`, `smaa_area.bin`, `dfg.bin`, `smaa_search.bin`) | 0 | ~920,500 | ~920,500 | ~+920,500 | 0 |
| **Aircraft model** `trainer.glb` + licence | 0 | 299,032 | 299,032 | +299,032 | 0 |
| Other app assets (packs, images, fonts; NOTICES −4,517; engine shaders +250) | 25,513,670 | ~25,509,500 | ~25,509,600 | ~−4,200 | +84 (MaterialIcons font subset) |
| `classes.dex` | 4,334,894 | 4,345,436 | 4,345,436 | +10,542 | 0 |
| Android resources | 10,616,664 | 10,616,664 | 10,616,664 | 0 | 0 |

**Debug** (JIT; the Dart code is in `kernel_blob.bin`, not `libapp.so`):
- **Kernel and snapshots:** 37,910,449 → 43,603,137 (+5.69 MB). The debug kernel always contains the 3D code, so C − B is about 0 in debug.
- **`libflutter.so`, all ABIs:** +4.91 MB.
- **3D assets:** +3.40 MB, as in profile.
- **Vulkan validation layer** `libVkLayer_khronos_validation.so` (arm64, about 15.2 MB): present in A and B alike. It is a debug-engine artefact and is not in profile builds.

### 2.4 SDK change vs. 3D overhead

| Source of growth (profile) | Bytes | Share of B − A |
|---|---:|---:|
| **3D static assets, packaged even with 3D off** (shader bundles, flutter_scene package assets, trainer GLB) | ~3,400,300 | ~64% |
| **Flutter 3.47.7 engine** (`libflutter.so`, 3 ABIs) plus other native libraries | ~1,269,900 | ~24% |
| **Dart AOT code**, 3D off (SDK framework changes; vector_math 2.4.4; small non-tree-shaken flutter_scene and hooks remnants) | ~638,900 | ~12% |
| Everything else (dex, NOTICES, engine shaders, manifest) | ~7,100 | ~0% |
| **3D code when the flag is on** (C − B, entirely Dart AOT) | +6,520,832 | (not in B) |

**Conclusion.** About two thirds of the 3D-off growth is not the SDK. It is 3D assets that are always packaged because they are declared in `pubspec.yaml`, plus flutter_scene's own package assets. The 3.47.7 SDK itself costs about 1.3 MB of engine and about 0.6 MB of Dart code across three ABIs (about 0.62 MB on arm64 alone).

**Option, not done here:** moving the 3D assets into a flavour, or a deferred component, would bring a default build to about +1.9 MB over 01F. Not done here: it is a build-configuration change that needs separate review.

## 3. Android compatibility

| Check | Result |
|---|---|
| **Package ID** | `com.quantumlab.mathtutor.gb` in A, B and C. Same as 01C and 01F. **No new package identity.** |
| **Label / launcher** | Math Intelligence / `com.quantumlab.mathtutor.gb.MainActivity`: identical |
| **Signing** | All six APKs: APK Signature Scheme v2, Android Debug certificate, SHA-256 `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763`. This is the same signer as 01C, 01F and the installed regression apps, so `install -r` is possible. |
| **Version ordering** | 01C (1) → 01F (2) → **MI-INT-02 UAT candidate (3)**. `install -r` upgrades without `-d`. Rolling back to 01F needs `install -r -d`, which debug builds allow, and app data is kept. |
| **Manifest** | The merged manifests of A, B and C are **identical** (`aapt dump badging`: minSdk 24, targetSdk 36, permissions INTERNET plus the AndroidX dynamic-receiver permission, three native ABIs, faketouch feature). There is only the MAIN/LAUNCHER intent filter: **no deep-link or VIEW filters**, so no route, including the 3D route, can be opened from outside the app. |
| **Debuggable** | Debug **and** profile APKs are `debuggable=true` (Flutter's profile build type is based on debug). Expected for UAT. A release build would not be. |
| **package_info_plus** | 8.3.1, with platform interface 3.2.1. **Identical in both lock files.** It builds on 3.47.7 without warnings. `profile_version_footer_widget_test.dart` passes on 3.47.7. The versionName is the Profile footer string, so a device check is still needed (§6, step 2). |
| **Reproducibility** | A_debug compared with the accepted 01F APK (same source and version): all entries except `kernel_blob.bin` have identical CRCs. The debug kernel embeds absolute source paths, and the two came from different worktree folders. Sizes: 202,176,399 vs 202,176,391. |

### 3.1 Toolchain warnings (not upgraded)

| Build | Warnings |
|---|---|
| A (3.41.2) | javac `source value 8 / target value 8 is obsolete` (from a plugin's Java module). Cosmetic. |
| B and C (3.47.7) | The same javac notice, **plus** "Flutter support … will soon be dropped" for **Gradle 8.14.0** (upgrade to ≥ 9.1.0), **AGP 8.11.1** (≥ 9.0.1) and **Kotlin 2.2.20** (≥ 2.3.20). |

`android/gradle.properties` carries the 3.47 migrator flags `android.builtInKotlin=false` and `android.newDsl=false`, committed in `52d6179`; they are inert on AGP 8. **No toolchain upgrade was made.** Gradle 9, AGP 9 and Kotlin 2.3 need a separate reviewed task with its own build and device check.

### 3.2 No unapproved lessons, and no 3D prototype by accident

- **The lesson asset inside B_debug, B_profile and C_profile** is `production: enabledLessons [], allowPendingReview false`, and `approvals.json` has 0 records. The production lesson gate (`scripts/lesson_release_gate.py --env prod`) gives **PASS (0/0)**.
- **Risk: `ENV=prod` is a build define.** A UAT build made **without** `--dart-define=ENV=prod` defaults to `dev`, which shows the three pending-review KS3 lessons and the dev UI. The define cannot be read back from a debug artefact. **The candidate build command in §6.1 is the only approved one**, and the device plan verifies `ENV=prod` visually (Profile has no dev rows; there are no lessons).
- **3D prototype:** see §5. It cannot appear in a build without `FLIGHT_PATH_3D_PROTOTYPE=true`.

### 3.3 Existing UAT navigation

The sources are unchanged since MI-INT-02, which had a full suite of 4,058/0. Re-run here on 3.47.7:
- 46 router and route-sweep test files, plus `profile_version_footer_widget_test.dart` and `lesson_studio_link_routes_test.dart`: **1,158 passed, 0 failed**;
- `test/flight_path_3d/`: **62 passed, 0 failed** (deterministic mathematics, layout, widget, integration);
- `flutter analyze`: **No issues**.

The full suite was not repeated: source and build configuration are unchanged.

## 4. Artifact hashes

Stored outside Git in `qa_evidence_private/MI_INT_02A_2026-12-10/apk/`, with a `SHA256SUMS` file. **These are for analysis only and are not approved for installation.**

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| A_debug.apk | 202,176,399 | `1b14b83fdc0cb9ee90ca25580001ca73437dbba01126c5366ff07f7babb908a7` |
| A_profile.apk | 140,424,508 | `fed4303f52dae49ce645871ed5d897405c412daaaa5b1badea667ddbca93c337` |
| **B_debug.apk** (UAT candidate shape, 3D off) | 216,172,315 | `3281fe38a929d0b0a321466f2e3c653ee2a70d0a642696a2f292720c23482013` |
| B_profile.apk | 145,740,704 | `270dbda58c4be2ead9b0d740d57e729c0f5f4209b367d533f054e0ef98f3f0cc` |
| **C_debug.apk** (3D validation shape) | 216,172,307 | `5c5ac8d2cdbb641ab6dc8886e6d267e54bc075ee3463af635b47717f089d28d8` |
| C_profile.apk | 152,261,620 | `accd36e0941f6741a89d580df663e8991d3d613d889b162e5f27de5a42c44bb8` |
| Accepted 01F (reference) | 202,176,391 | `6df407eb1c63559b0a1472069c3c45908773ff079b695bef2c359ca5b2e8e317` |
| Rollback 01C (reference) | 202,177,071 | `f081cf2508e118b303b9501616ac4fd4ce225d933d36de13a77a10e041c882d7` |

**Rebuild before any device session.** B and C carry versionName `…mi02a.c28d5b2`, but this report adds a commit. Rebuild the device candidates from the final approved commit, with its SHA in the versionName, and record the new hashes before installing.

## 5. 3D isolation evidence

| Evidence | A_profile | **B_profile (3D off)** | C_profile (3D on) |
|---|---|---|---|
| `flight-path-lab-3d` route string in arm64 `libapp.so` | 0 | **0** | 1 |
| Screen title "Flight Path Lab 3D (prototype)" in `libapp.so` | 0 | **0** | 1 |
| `flutter_scene` symbols or strings in `libapp.so` | 0 | **0** | 202 |
| 2D `flight-path-lab` route string | 2 | 2 | 3 |
| `libapp.so` size difference vs B | — | — | +2.0 to 2.5 MB per ABI |

- **Compiled code.** With the flag off, the AOT compiler removes the 3D screen, its route and all flutter_scene Dart code from the binary. The flag-off build cannot reach the 3D lab because the code is not present at all.
- **Host tests.** The default `BuildFlags.flightPath3dPrototype` is false, and `appRouter` matches `/math-studio/interactive-labs/flight-path-lab` but not `/…/flight-path-lab-3d` (`flight_path_lab_3d_integration_test.dart`).
- **Not isolated: assets.** The 3D **assets** (about 3.4 MB) are still packaged in B (§2.4). They are inert data and unreachable without the code.
- **Debug builds** keep the 3D code in the JIT kernel, but the route is still not registered: it is a compile-time `if` on a const flag.

## 6. Device acceptance plan (future; bounded; not executed)

### 6.1 Candidates (build at the time, from the approved commit)

| Run | Build | Purpose |
|---|---|---|
| **R1, normal UAT** | `flutter build apk --debug --dart-define=ENV=prod --build-name=1.0.0-uat.mi02.<sha> --build-number=3` with Flutter **3.47.7**, from a clean `build/app/outputs` | Replacement for the consolidated UAT. 3D off. |
| **R2, 3D validation** | The same, plus `--dart-define=FLIGHT_PATH_3D_PROTOTYPE=true`, and `--dart-define=FLIGHT_PATH_3D_PERF_LOG=true` for the performance part | Separate session, run after R1 passes. Installed over R1 with the same package and version, using `install -r`, then rolled back to R1 when done. |

**Keep the 3D test separate.** R2 has no hub tile, so the 3D lab is opened only by its route, through a debug-only entry such as `adb shell am start` with Flutter's initial-route extra, or a test hook decided at that time. It must never be offered in normal UAT navigation. *How to open the route on the device is to be confirmed before R2. Without deep-link filters, it may need a small debug-only entry, which would be a separate reviewed change.*

### 6.2 Preconditions (stop if any fails)
1. **Exclusive device.**
   - Exactly one Pixel 6a.
   - No foreign adb client or adbd requests from another session.
   - The foreground app is known.
   - Other attached devices (for example an emulator) are addressed with `-s` only.
2. **Read-only inventory.**
   - Every `com.quantumlab.*` package: versionName, versionCode, firstInstallTime and lastUpdateTime.
   - Pulled-APK hashes and signers.
   - `com.quantumlab.mathtutor.gb` must be the 01F APK `6df407eb…`, signed `e9fbc282…`.
   - Dino Polo, `.c1duat`, `.f1euat` and the Geometry Frontier spike must be byte-identical to the MI-INT-01F inventory.
3. **Learner-data snapshot** (read-only, `run-as`): `FlutterSharedPreferences.xml`, plus per-file hashes of the app data directory.
4. **Settings snapshot:** font scale, rotation, night mode, animation scales, accessibility services, stay-awake.
5. **Fixed rules.**
   - Never run `flutter test`, `flutter drive` or `flutter run` against the device.
   - No `pm clear`, no uninstall.
   - No parent PIN may be created or changed without separate written authorisation.

### 6.3 R1: in-place upgrade and regression (3D off)

| # | Check | Pass criterion |
|---|---|---|
| 1 | `adb install -r` (no `-d`) | Success. versionCode 3, versionName as built. **firstInstallTime unchanged.** Installed APK hash equals the built hash. |
| 2 | Version identity | Profile shows "Version 1.0.0-uat.mi02.<sha>" (package_info_plus on 3.47.7). |
| 3 | Learner-data preservation | Prefs byte-identical straight after install. After a cold start and a force-stop/relaunch, all pre-existing keys are present. Only expected keys change, each recorded. |
| 4 | Cold start | Starts at Home with no crash. Cold-start time recorded (`am start -W`), with no target claimed. |
| 5 | Navigation | Home, Topics, Practice, Journey and More. Math Studio pillars. Interactive Labs. Applied Maths Studio. Interactive Studios / Football Studio. Back from each. |
| 6 | `ENV=prod` and lessons | No dev rows in Profile or Settings. No structured lessons in any topic hub (Algebra, Ratio, Coordinates at KS3). |
| 7 | Fractions regression | Fraction Builder (O-3 Next and Try again). Fractions of a Set at 200% landscape (O-1 Confirm and groups-ready auto-scroll; feedback and **Next/Finish** reachable). Related chips (O-2). |
| 8 | Football regression | Football Precision. Pitch Coordinates. Create the Angle. Dino Polo still shown as installed in Football Studio. |
| 9 | Algebra KS3 wording (O-4); Learning Analytics card in landscape and at 200% (O-5) | As accepted in MI-INT-01F |
| 10 | Settings on 3.47.7 | The 55 lucide icons render. Toggle-row ripple and focus are visible (the `_ToggleTile` Material fix). Light and dark. |
| 11 | Reduce Motion (OS animator scales 0) and 200% text, portrait and landscape; dark and light (system night mode) | No overflow. Controls reachable. |
| 12 | No 3D entry | Interactive Labs shows the 2D Flight Path Lab only. The 2D lab works. |
| 13 | Restore | Settings restored exactly as snapshotted. Protected apps unchanged. |

### 6.4 R2: 3D Flight Path Lab validation (separate session)

| # | Check | Pass criterion |
|---|---|---|
| 1 | Rendering | Scene appears under Impeller/Vulkan. Trainer aircraft (GLB) visible. Terrain tiles and river, compass ring with red north, target pin and start pad present. No placeholder cuboid aircraft, which would mean the GLB failed. |
| 2 | Bearing and speed | Heading slider 000–355 in steps of 5, with no 360. Speed 50–300 km/h in steps of 5. Readouts equal the slider values. TalkBack values via `uiautomator` ("Heading 090 degrees", "Speed 100 kilometres per hour"). |
| 3 | Mission reachability | All four targets (090/200 km, 045/300 km, 180/250 km, 270/180 km over 2 h) reachable exactly. Each lands **On target** with a miss of 0 km. |
| 4 | Camera and trajectory | The dashed path follows the bearing (east → +x, north → −z). The aircraft nose follows the heading (yaw = −bearing). Test Flight animates along the path and lands at the predicted destination. Miss distance and band are correct for one deliberate near miss and one try-again. |
| 5 | Reduce Motion | With OS animations off, Test Flight lands at once. |
| 6 | 200% text and landscape | Panel scrolls; Test Flight and Restart reachable; no clipped readouts. |
| 7 | Dark and light | Scene and panel legible in both. |
| 8 | Memory and frame presentation | `FLIGHT3D_PERF` log lines (initialization phases, frame-timing statistics). `dumpsys gfxinfo` for frame presentation. `dumpsys meminfo` PSS before entry, in the scene, and after exit, checking that it returns. Sustained 5 minutes for thermal behaviour. Values are **recorded only**: no FPS claim unless measured, and Cockpit's figures are not transferable. |
| 9 | 2D fallback | Exercised only if a safe trigger exists. Otherwise record it as NOT TESTED; the host tests cover it. |
| 10 | Restart and exit | Restart resets the sliders and clears the result. Back returns to the previous screen. The renderer is disposed (memory returns, per item 8). |
| 11 | Rollback | `adb install -r` of R1 (same versionCode 3) returns the device to normal UAT. Prefs are checked again. |

### 6.5 Rollback procedure (both runs)
- **R2 → R1:** `adb install -r <R1.apk>`. Same versionCode, so no `-d` is needed.
- **R1 → MI-INT-01F:** `adb install -r -d MI_INT_01F_uat_2f207fc_debug.apk` (`6df407eb…`). Downgrading 3 → 2 is allowed for debuggable apps, and data is kept. Afterwards verify the hash, firstInstallTime and the prefs diff.
- **Never** uninstall or clear data to recover. If `install -r -d` fails, stop and report.

### 6.6 Human-only items (cannot be done through adb)
- TalkBack listening pass for R1 and R2.
- Visual quality judgement of the 3D scene.
- Parent-PIN flows, which stay NOT TESTED without separate authorisation.

## 7. Recommendation

| Decision | Recommendation |
|---|---|
| **R1: Flutter 3.47.7 consolidated UAT with 3D off, for a controlled Pixel acceptance** | **GO**, subject to §6.2 preconditions. Identity, signer, version ordering and manifest are compatible with an in-place upgrade from 01F. Lessons and 3D are provably absent. The size cost is +3.8% (profile) or +6.9% (debug). Build it from the approved commit using the §6.1 command. |
| **R2: 3D validation session** | **GO for planning; run only after R1 passes.** The method of opening the route on the device must be settled first (§6.1). |
| Showing the 3D lab to learners | **NO-GO.** Device rendering and performance, TalkBack, l10n and curriculum review are outstanding. |
| Removing the 3D assets from default builds (flavour or deferred component) | **Recommended before any public-release candidate.** Saves about 3.4 MB. Needs separate review. |
| Gradle 9, AGP 9 and Kotlin 2.3 upgrade | Separate reviewed task. Not required for 3.47.7. |
| Release-size equivalence | **Not claimed.** Measure it with a signed release or App Bundle build in a release-gate task. |

Educational acceptance: **NO-GO**. Public release: **NO-GO**.
