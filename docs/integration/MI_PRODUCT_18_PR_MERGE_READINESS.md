# MI-PRODUCT-18 — PR #16 Merge Readiness

| Field | Value |
|---|---|
| Milestone | MI-PRODUCT-18 |
| Date | 2026-12-18 |
| PR | https://github.com/DUSSAPG/unified-math-tutor/pull/16 |
| PR head | `integration/mi-product-17-pr` @ `e36f6aca3469083b97c4e1b6a95b8788a2a180d3` (7 commits, 39 files) |
| Base | `feature/math-intelligence-v2` @ `fc4eb963097d8b2a8cf01953b0d9f4db052f0f31` (verified on `origin` before pushing) |
| PR state | Open, not merged. GitHub `mergeable: true`, `mergeable_state: blocked` (required approval missing). 0 reviews, 0 comments |
| Local, not pushed | `integration/mi-product-18-pr-update`: `e36f6ac` + `c10d084` (F-18-1 correction) + this report commit |
| **Merge recommendation** | **NO-GO** |

## 1. Gate 1 (publication): PASS

| Check | Result |
|---|---|
| Source | `integration/mi-product-17-pr` at `e36f6ac`, clean worktree |
| Target | `origin/feature/math-intelligence-v2` = `fc4eb96`, the base of the series (fast-forward, no conflicts) |
| Repository | Public |
| Rulesets | `29776012` and `29776017` active |
| Open PRs | #2 (`feat/early-maths-lane-foundation-v1`) overlaps 14 files: generated l10n plus `app_en.arb`. #4 (`feat/topic-hub-coverage-truth-repair-v1`) overlaps 15 files: the same plus `lib/app/router.dart`. Both were left untouched; whichever merges second must resolve these |
| Privacy scan of the complete history to be published | `fc4eb96..e36f6ac`, including messages and identities: pre-push patterns 0 hits (223,339 bytes); device serial 0; local user paths, per-user application-data folders, agent worktree folders and other projects' app identifiers 0; credentials (access tokens, signing key material, keystore secrets) 0. Only the GitHub noreply author address and the co-author trailer appear |
| Curriculum candidates | 60 of 60 educator-review pending (40 questions plus 20 worked examples in 2 pending lessons). Archive `e9788bdf…0e17fe` unchanged and matches its pin. Manifest: not approved for learner distribution; educational acceptance and public release NO-GO |
| Feature gates | `lib/core/config`, `android/`, `ios/`, `pubspec.*`, `assets/`, `.github/` and `dev_content/` unchanged vs `fc4eb96`. `FLIGHT_PATH_3D_PROTOTYPE` and `MI_CURR_CANDIDATE_VIEWER` default false; `ENV` defaults dev |
| Pushed | Only `integration/mi-product-17-pr` (new remote branch, no force). Not pushed: `integration/mi-product-15-session-resume`, the WIP branch, tutor-security branches, research, evidence |

## 2. Gate 2 (CI) on the exact head `e36f6ac`: PASS

| Required job | Check run | Result | Ran (UTC) |
|---|---|---|---|
| Analyze and test (Flutter 3.47.7) | 155257892466 | success | 15:49:37 to 16:05:50 |
| Release and localisation gate scripts | 155257892107 | success | 15:49:48 to 15:50:05 |
| Release build isolation (throwaway signing) | 155257892537 | success | 15:49:40 to 15:58:12 |

**Analyze and test:**
- `flutter analyze`: no issues.
- `flutter test`: **6,036 passed, 9 skipped, 0 failed.**

The 9 skips are the known, documented ones:

| Count | Skipped test | Reason |
|---|---|---|
| 1 | `gpu_resource_lifecycle_test` (real flutter_scene) | Needs a Flutter GPU context |
| 1 | `candidate_gating_test` developer-only gating | Gated |
| 5 | `candidate_viewer_screenshots_test` screenshots | Gated |
| 1 | `flight_path_3d_dev_entry_test` | Flagged-build entry |
| 1 | `mi_product15_resume_usability_test` | F-15-1 (Pixel portrait, keyboard, 200%) |

**Gate scripts:** 34 tests OK.

**Release isolation:** `RESULT: PASS`. The release build is AOT, with no forbidden entries, 8 developer-only markers absent and 3 controls present. `EnableFlutterGPU` is absent from the release APK.

These results apply **only to `e36f6ac`**. They do not cover `c10d084`, which has not been pushed or run in CI.

## 3. Gate 3 (isolated APK): PASS

| Property | Value |
|---|---|
| APK | vc6 `f25e8b70343933f73469d5e02b15964a75b4560ac955f8134429bb3a5eb158a4` |
| Package | `com.quantumlab.mathtutor.gb.product01` |
| Signer | Debug, `e9fbc282…130763` |
| Manifest and permissions | Same as vc5 apart from the version |
| MI-17 correction | Present |
| Verified-tutor code | Absent |

Details are in `docs/qa/MI_PRODUCT_18_PIXEL_BACK_ACCEPTANCE.md` §2.

## 4. Gates 4–6 (device): FAIL, blocking

**Preflight, install and preservation:** PASS.

**Continue Learning resume, cold restart and complete-once:** PASS.

**Android Back: FAIL (F-18-1).**
- On Android 16 (targetSdk 36, predictive back), the first system Back during a session opens Exit Session.
- After the dialog closes, the framework reports to the engine that it cannot handle Back, and the next Back closes the app.
- No data was lost: the answer was already saved and resumed exactly.
- Steps 10–11 (summary, setup, Hub) and on-device duplicate-dialog checks were **NOT TESTED**: stopped as instructed.

## 5. Correction prepared (local, not pushed)

**`c10d084` fix(practice): keep Android delivering system Back during a session.**
- **Files:**
  - `lib/app/system_back_claims.dart` (new);
  - `lib/main.dart` (one `onNavigationNotification` argument);
  - `lib/screens/practice/practice_screen.dart` (guard claims Back);
  - `test/mi_product18_framework_back_test.dart` (6 tests).
- **Host results:** analyzer clean; full suite **6,042 passed, 9 skipped, 0 failed**.
  - The new tests model the engine gate. One reproduces the device failure with framework-default wiring.
  - 3 of 6 fail without the claim.
- **Scope:**
  - No router or navigation redesign.
  - No Android manifest change: predictive back stays enabled and the app's other screens are unaffected.
  - No gate, dependency or signing change.
- **UAT entry point:** `lib/uat/gcse_c1d` builds its own `MaterialApp.router` and does not install the handler. It is outside the product01 build; consider it separately if that entry hosts Practice.

## 6. Recommendation

**Merge PR #16: NO-GO.** The PR head `e36f6ac` fails the targeted Android Back acceptance on the Pixel 6a.

To reach GO, each step needs separate authorisation:
1. Push `c10d084` (and the MI-18 reports) to `integration/mi-product-17-pr`. This is a fast-forward; no force. Repeat the complete-history privacy scan first.
2. Get all three required CI jobs passing on the new head.
3. Build and inspect a product01 vc7 APK from that head. Repeat the targeted Pixel Back acceptance, covering:
   - steps 1–12;
   - repeated Back and Cancel cycles;
   - the duplicate dialog;
   - summary, setup and Hub;
   - Home and Profile system Back;
   - preservation.
4. Get the required independent approval (ruleset `29776017`).

**Remaining open items:**
- not blocking development integration once F-18-1 passes on device: F-15-1, F-17-2, PC-1, L-1 (characterised), L-15-1;
- not tested: TalkBack, Lenovo and the Timed Challenge expiry-while-dialog case.

Educational acceptance: **NO-GO**. Public release: **NO-GO**.
