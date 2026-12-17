# MI-PRODUCT-04: integrated product polish, curriculum viewer and device readiness

| Item | Value |
|---|---|
| Date | 2026-12-15 |
| Worktree / branch | `unified_math_tutor_product01`, `integration/mi-product-01` |
| Baseline | `62f3a54` (MI-CURR-04), clean |
| Code commit | `4b66613`: build guard, app-private delivery, tests |
| This report | the next local commit (with the device acceptance plan) |
| Toolchain | Flutter 3.47.7; Gradle via `android/gradlew.bat` with the Android Studio JBR |
| Device | **None.** No Pixel or tablet access. Nothing installed. Delivery script not run against any device. |
| Host result | **PASS.** One isolated development APK holds the corrected UI, the airplane maths pilot and the gated curriculum viewer. |
| Device testing | **GO, subject to separate owner authorisation** (plan: `docs/qa/MI_PRODUCT_04_DEVICE_ACCEPTANCE_PLAN.md`). |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

## 1. Baseline (Phase 1)

- **MI-PRODUCT-03** is complete (`1961bd4`, O-1 to O-4 fixed) and was not repeated.
- **MI-CURR-04** is complete (`62f3a54`) and was reused as-is: parser, typed model, archive reader, pins, viewer and route.
- **MI-CURR-05:** no milestone, branch, document or code found in the product worktree or the WSL lab. Nothing to reuse.
- **Read before work:** the MI-PRODUCT-02 Pixel report and the MI-CURR-04 report.
- **Integrity:**
  - the accepted product01 APK `a18f1010…5bffef` still matches its seal;
  - the candidate archive matches its pin `e9788bdf…e17fe`;
  - the evidence seals MI_PRODUCT_01, MI_PRODUCT_02, MI_PRODUCT_03 and MI_CURR_04 all verify OK, before and after this work.

### Commits incorporated in the build

| Commit | Content |
|---|---|
| `948dc71` | MI-PRODUCT-01 consolidation: Flutter maths, 3D airplane lab (developer card), product01 identity |
| `fd49408` | MI-PRODUCT-02 Pixel report (docs only) |
| `1961bd4` | MI-PRODUCT-03: O-1 to O-4 fixes |
| `62f3a54` | MI-CURR-04: developer-only curriculum candidate viewer |
| `4b66613` | MI-PRODUCT-04: Gradle guard extension, app-private delivery, regression tests |

## 2. UX defect closure (Phase 2)

All four findings were already fixed in `1961bd4`. No app code was changed for them in this milestone (no unrelated design changes). The closure evidence was extended with new host tests:

| Finding | Existing evidence (`1961bd4`) | Added in MI-PRODUCT-04 |
|---|---|---|
| O-1: fresh streak | `test/streak_fresh_install_test.dart` (9): fresh install "0 day streak", restart, learner switch | `test/mi_product04_practice_journey_test.dart` (16): a completed journey records 1 session and sets the streak to 1 |
| O-2: feedback hidden | `flight_math_challenges_reveal_test.dart` (28): auto-reveal, typed answer preserved, Retry | `flight_math_challenges_safe_area_test.dart` (12): after a wrong answer the feedback starts in the visible area and "7" stays in the field |
| O-3: keyboard and safe area | reveal test: narrow landscape, Done runs Check | safe-area test: Pixel portrait/landscape (camera cutout 32 dp) and Lenovo portrait insets, keyboard 261–380 dp. Check is inside the safe area, or the keyboard's Done action is available. |
| O-4: spacing at 200% | reveal test: chip gap, 48 dp chips | safe-area test runs every case at 1× and 2×, **light and dark** |

## 3. Curriculum viewer device readiness (Phase 3)

- **Reuse:** the MI-CURR-04 parser, model and archive (`dev_content/mi_curr_03/candidate-package.zip`) are unchanged.
- **Gate:** the viewer exists only when `MI_CURR_CANDIDATE_VIEWER=true` and not release mode. The route is `/dev/curriculum-candidates`. The only entry is a "development only" card at the foot of Profile.
- **The archive is still not an asset.** There are no build flavours, so an asset would reach every APK. The APK scan in §6 confirms it is absent.

### App-private archive delivery

- **Fixed location:** `/data/user/0/com.quantumlab.mathtutor.gb.product01/files/mi_curr/candidate-package.zip`. It is pinned in two places:
  - in Gradle, as the only accepted `MI_CURR_CANDIDATE_PACKAGE` value;
  - in Dart, as `product01CandidateArchivePath`.
- **Android read guard** (`candidate_package_source_io.dart`): on Android, any other path is refused with a "never from shared or external storage" message, and so is a symbolic link. There is no fallback to `/sdcard`, `/storage`, `Android/data`, `/data/local/tmp` or the production app's directory.
- **Integrity on load:** unchanged. The pinned SHA-256 of the archive and its members is verified before parsing. A mismatch is refused.

**Delivery tool:** `tool/mi_product04/deliver_candidate_archive.sh`.

- `--check` (host only) verifies the repository archive against the pin.
- `<serial>` does the following:
  1. requires product01 to be installed and debuggable (`run-as`);
  2. streams the bytes with `adb exec-in run-as … sh -c "cat > files/mi_curr/candidate-package.zip.partial"`, so **no staging on shared storage**;
  3. hashes the copy on the device and deletes it on a mismatch;
  4. moves it into place with `mv`, sets mode 600, and re-hashes.

  The script never addresses the production ID, never uses `adb push` or `install`, and works only on debuggable builds.
- **Host evidence:**
  - `--check` printed `archive OK: e9788bdf…e17fe`;
  - with no argument it exits 1 with a usage message;
  - the guard test enforces the script's identity, pin, `exec-in`, hash-before-move order and banned strings.
- **Not run against a device.**

## 4. Build and security gates (Phase 5)

`android/app/build.gradle.kts` was extended minimally (+54/−8). The product01 identity and its existing rules (MI-PRODUCT-01 G1–G6) are kept.

| Rule | Where |
|---|---|
| `miProduct01` must be absent or exactly `true` | existing |
| product01: exactly one task, `assembleDebug` or `assembleProfile` (no release) | existing |
| product01: entrypoint must be `lib/main.dart` (if `-Ptarget` is given) | **new** |
| product01: defines must be exactly `ENV=prod` + `FLIGHT_PATH_3D_PROTOTYPE=true`, optionally plus **both** `MI_CURR_CANDIDATE_VIEWER=true` and the exact app-private `MI_CURR_CANDIDATE_PACKAGE` (perf-log define still tolerated) | **extended** |
| Any build: `MI_CURR_*` defines outside product01 are refused (protects the production ID and release builds) | **new** |
| Any build: `pubspec.yaml` mentioning `dev_content`, `candidate-package` or `lesson_bank` is refused | **new** |
| product01: the resolved `applicationId` must be `com.quantumlab.mathtutor.gb.product01` | **new** |

**Real Gradle runs** (`gradlew -m -q`, dry run; private evidence `gradle_guard_cases.txt`):

| Case | Input | Result |
|---|---|---|
| G1 | `-PmiProduct01=yes` | refused: "miProduct01 must be omitted or exactly true" |
| G2 | FLIGHT define missing | refused: exact-defines rule |
| G3 | `ENV=dev` | refused: exact-defines rule |
| G4 | extra `MI_AI22_ENCRYPTED_STORE=true` | refused: exact-defines rule |
| G5 | `assembleRelease` with viewer defines | refused: "requires assembleDebug or assembleProfile only" |
| G6 | two tasks | refused: same |
| G7 | viewer without package path | refused: exact-defines rule |
| G8 | viewer with `/sdcard/…` path | refused: exact-defines rule |
| G9 | path without viewer | refused: exact-defines rule |
| G10 | `MI_CURR_CANDIDATE_VIEWER=1` | refused: exact-defines rule |
| G11 | `-Ptarget=lib/uat/gcse_c1d/main_gcse_c1d_uat.dart` | refused: "requires the lib/main.dart entrypoint" |
| G12 | viewer defines, production ID, `assembleDebug` | refused: "MI_CURR_* defines are allowed only in the isolated MI-PRODUCT-01 build" |
| G13 | same, `assembleRelease` | refused: same |
| G14 | pubspec temporarily listing `dev_content/…` | refused: "pubspec.yaml must not bundle curriculum candidates (dev_content)"; pubspec restored, hash `0ff9bdd0…` before and after, `git diff` empty |
| P1 | product01 base defines, `lib/main.dart` | **accepted** |
| P2 | P1 plus both viewer defines | **accepted** |

- **No plain `flutter build apk`:** it does not forward the product01 property and would produce the production ID. The APK was built only through `gradlew` with `-PmiProduct01=true` (§6).
- **Release activation:** the viewer gate also requires `!kReleaseMode`. Release builds are refused at Gradle level for product01 (G5) and for any `MI_CURR_*` define (G13).
- **Verified tutor:** no tutor flags are accepted in product01 (G4). The tutor's security and auth components are not in learner navigation; the existing gating tests confirm this.

## 5. Verification (Phase 6)

| Run | Result |
|---|---|
| Full suite, default defines (`flutter test`) | **5,324 pass, 8 skipped, 0 fail** (`full.log`) |
| First full run (before two test-only fixes, §5.1) | 5,323 pass, 8 skipped, 1 fail: `percentages_content_integrity_test` timed out at 30 s under load. **Pre-existing load sensitivity:** alone it passes 13/13 in 28 s (`percentages_rerun.log`), and it passed in the rerun. |
| Product01 defines (`ENV=prod`, `FLIGHT_PATH_3D_PROTOTYPE=true`, `MI_CURR_CANDIDATE_VIEWER=true`, app-private path): `test/dev`, `test/flight_path_3d`, gating, overflow matrix, journey, streak, practice text scaling | **1,084 pass, 9 skipped, 0 fail** (`product01_defines.log`) |
| Layout: `mi_product01_overflow_matrix_test` + `mi_product01_layout_regression_test` | **714 pass = 696 layout scenarios + 18 regressions** (`layout_matrix.log`) |
| New: build guard and candidate integrity (`product01_build_guard_test`) | 10 pass |
| New: airplane challenges safe area / dark / 2× | 12 pass |
| New: practice journey Topic → Question → Validate → Feedback → Next → Progress (4 viewports × 1×/2× × light/dark) | 16 pass |
| Curriculum parser / viewer / gating (MI-CURR-04) | 49 / 30 / 10 pass (+1 skipped by design per gate state) |
| `flutter analyze` | **No issues found** |
| Line endings | the worktree is CRLF with `core.autocrlf=true`; commits are normalised. The delivery script runs under Git Bash. |

### 5.1 Test-only fixes needed for the product01-define run

Neither change affects the default run, which still passes.

- `test/mi_product01_gating_test.dart`: the "this host build has no 3D route" assertion describes the *default* build. It is now skipped when `FLIGHT_PATH_3D_PROTOTYPE` is set on purpose.
- `test/dev/curriculum_candidates/candidate_gating_test.dart`: with a package path defined, the screen does real file I/O that fake time never completes. The test now lets real time pass (`runAsync`) and still expects "No candidate package", because the Android path does not exist on the host.

### 5.2 Candidate integrity

- **60 candidates intact:** 40 practice and 20 worked examples, 60 unique IDs, all mathematically verified and **all educator-pending**.
- **The 16 beyond-GCSE items stay separate from the initial KS3 pilot**, asserted by a new test:
  - KS3 pilot = **24** practice items (`MI.ENG.KS3.ALG.07` 20, `MI.ENG.KS3.PRB.03` 4), level "KS3 candidate";
  - enrichment = **16** (`MI.ENG.ALEVEL.D1`), level "Beyond-GCSE enrichment; outside pilot formal coverage";
  - the two sets do not overlap;
  - the 20 worked examples carry no objective.

## 6. Isolated development APK (Phase 7)

Built from `4b66613` with:

```
gradlew.bat -q -PmiProduct01=true -Ptarget=lib/main.dart -Ptarget-platform=android-arm64 \
  -Pdart-defines=<b64 ENV=prod>,<b64 FLIGHT_PATH_3D_PROTOTYPE=true>,\
<b64 MI_CURR_CANDIDATE_VIEWER=true>,<b64 MI_CURR_CANDIDATE_PACKAGE=/data/user/0/com.quantumlab.mathtutor.gb.product01/files/mi_curr/candidate-package.zip> \
  assembleDebug
```

`build/app/outputs` was deleted first. The version comes from the git-ignored `android/local.properties`.

| Property | Value |
|---|---|
| File (private evidence) | `mi_product04_4b66613_debug.apk` |
| SHA-256 | `723de42fb4863ceb2ba5685c13c0e82e9631a86f1825f323a3124cd8efb3fd86` |
| Size | 143,085,442 bytes (MI-PRODUCT-01: 142,985,294) |
| Application ID | `com.quantumlab.mathtutor.gb.product01` (output metadata and badging) |
| Label | "MI Product 01 (dev)" |
| Version | `1.0.0-dev.product04.4b66613`, versionCode **2** (accepted APK: 1, so `install -r` is an upgrade) |
| SDK | min 24, target 36 |
| Build type | debug, `application-debuggable` |
| Signing | APK Signature Scheme v2, verifies. Signer "C=US, O=Android, CN=Android Debug", cert SHA-256 `e9fbc282…130763`, **identical to the accepted MI-PRODUCT-01 APK** (update keeps product01 data). Not a release key. |
| Permissions | `INTERNET` and the package-scoped `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. Same as MI-PRODUCT-01. |
| Manifest | identical to MI-PRODUCT-01 except versionCode and versionName. Exported components: the launcher activity and AndroidX `ProfileInstallReceiver` only. |
| Native code | `arm64-v8a`, `armeabi-v7a`, `x86_64` (plugin libraries; same as MI-PRODUCT-01) |
| Developer features enabled | `ENV=prod`; `FLIGHT_PATH_3D_PROTOTYPE=true` (3D airplane lab card, challenges A/B); `MI_CURR_CANDIDATE_VIEWER=true` with the app-private package path |
| Not enabled | verified tutor / encrypted store, perf logging, GCSE draft lessons, any release route |

### Curriculum content and production isolation

- **APK entries:** 755 files. **0** entries match `dev_content`, `candidate`, `lesson_bank`, `mi_curr`, `contract.schema` or `package_manifest`. The AssetManifest has no `dev_content`.
- **Dart code** (a debug build ships it as `kernel_blob.bin`, 128 MB): 341 distinct bank strings were searched (60 problems, 13 explanations, 204 step reasons, 26 corrections, 20 claims, 18 case IDs). **0 found.** The blob holds only:
  - the app-private path define (1 occurrence);
  - the viewer's pinned archive hash (2 occurrences, the expected pin constants).
- **No private textbook passages:** the candidate package holds none (MI-CURR-04 §2), and the APK holds no package content at all.
- **Curriculum-package checksum** the viewer will accept: `e9788bdfd5f70802be34a6555e0b5f17b947ea8541624ea214623402400e17fe`.
- **Production isolation:**
  - the production ID `com.quantumlab.mathtutor.gb` is not the package;
  - no production learner data is touched (separate app sandbox);
  - the viewer cannot read outside product01's private files.

**Not installed.** The APK and its inspection outputs are in private evidence only.

## 7. Remaining blockers

| Area | Blocker |
|---|---|
| Educational | All 60 candidates are **educator-pending**. Worked examples have no curriculum mapping. The 16 ALEVEL.D1 items are enrichment, outside the KS3 pilot. **Educational acceptance: NO-GO.** |
| Device | Nothing in this milestone has run on a device. The viewer, app-private delivery, safe-area behaviour and dark theme need Pixel 6a and Lenovo confirmation (plan cases A–V, T). |
| Security | Delivery relies on `run-as`, so it works only for debuggable builds. That is intended, but means the viewer path cannot ship as is. The verified tutor stays out of this build (MI-AI-24 R-2 still OPEN; learner-facing NO-GO). |
| Performance | L-1 memory budgets are **unchanged and still open**. The APK is about 143 MB (debug, JIT). |
| Accessibility | TalkBack on the viewer is not tested; it needs owner-operated gestures. |
| Release | Debug-signed, debuggable, developer flags on. **Public release: NO-GO.** No mainline merge. |
| Test reliability | `percentages_content_integrity_test` is close to its 30 s timeout under full-suite load (pre-existing). |

## 8. Preservation

- **Protected checkout** `unified_math_tutor`: `feature/math-intelligence-v2` `5f49c50`, 24 entries, fingerprint `6ffe17451c970287`. Unchanged.
- **Other worktrees:** int02 `1d07776`, mi_ai15 `b2c6ddc`, Codex mi-ai-14 `4300876`, Codex mi-ai-25 `10a537a`. All clean and unchanged.
- **WSL lab** `~/math-intelligence-lab` `49198a1`: only the pre-existing untracked `docs/reports/mi_p3b3a/Owner_Sign Off/`. Nothing written.
- **Not changed:**
  - `pubspec.yaml` (the G14 change was temporary and restored);
  - Flutter Scene dependencies;
  - memory budgets;
  - ARB and l10n files;
  - tutor code.
- **No `dart format` on existing files. No push, merge or deployment.**
- **Private evidence:** `qa_evidence_private/MI_PRODUCT_04/`, sealed with `SHA256SUMS`. It holds:
  - the APK and its inspection outputs (badging, manifest, signature, entries, content scan);
  - the Gradle guard cases and build log;
  - the test logs and analyzer output.

## 9. Recommendation

- **Host acceptance: PASS.** MI-PRODUCT-04 meets its acceptance condition: one isolated development build with the corrected UI, the tested airplane maths pilot and the gated curriculum viewer, plus regression evidence and a safe device plan.
- **Device testing: GO, subject to separate owner authorisation** for Pixel 6a and Lenovo access, the `install -r` of this APK, and running the delivery script.
- **Educational acceptance: NO-GO.**
- **Public release: NO-GO.**
