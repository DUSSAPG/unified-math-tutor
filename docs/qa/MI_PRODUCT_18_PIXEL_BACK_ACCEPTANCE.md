# MI-PRODUCT-18 — Pixel 6a Android Back Acceptance

| Field | Value |
|---|---|
| Milestone | MI-PRODUCT-18 |
| Date | 2026-12-18 |
| Device | Pixel 6a (shared device; serial held outside Git) |
| APK under test | product01 vc6, built from PR #16 head `e36f6ac` |
| Private evidence | `qa_evidence_private/MI_PRODUCT_18/` (outside Git): 55 files sealed by `SHA256SUMS`, manifest prefix `11f9e5b94c32db63`, device-serial scan 0 hits |

## 1. Verdict

| Item | Result |
|---|---|
| MI-17 Back correction on device | **FAIL: blocking (F-18-1).** The first system Back during a session showed Exit Session. After Cancel, the next Back closed the app |
| Continue Learning (resume, cold restart, complete once) | **PASS** |
| Ordinary Home/Profile navigation (in-app controls) | **PASS** |
| Preservation | **PASS** |
| Correction for F-18-1 | Prepared and host-verified locally (`c10d084`, not pushed). **Device NOT TESTED**: needs authorisation for a new APK |
| Merge PR #16 | **NO-GO** |
| Human TalkBack | DEFERRED |
| Lenovo | NOT TESTED |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

## 2. APK identity (vc6)

| Property | Value |
|---|---|
| SHA-256 | `f25e8b70343933f73469d5e02b15964a75b4560ac955f8134429bb3a5eb158a4` |
| Size | 143,110,590 bytes |
| Package | `com.quantumlab.mathtutor.gb.product01` (isolated development identity; not the production package) |
| versionCode / versionName | 6 / `1.0.0-dev.product17.e36f6ac` (installed vc5, so 6 is the next valid increment) |
| Signer certificate SHA-256 | `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763` (debug; same as vc4 and vc5) |
| minSdk / targetSdk | 24 / 36 |
| Permissions | `INTERNET` and the package-scoped `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` only (unchanged) |
| Label | "MI Product 01 (dev)" |
| Build | Guarded Gradle build: `-PmiProduct01=true`, `ENV=prod`, developer 3D and curriculum-viewer defines, arm64 debug. Version from the git-ignored `local.properties`. No `key.properties` |

**Compared with the vc5 APK** (`761b2f94…`):
- **Entries:** 755 vs 755, none added or removed.
- **Changed entries:** only `AndroidManifest.xml` (version attributes only) and `kernel_blob.bin`.

**Kernel contents:**
- The Back correction is present: `_RouterBackGuard` (10 occurrences), `_handleRouterBack` (3), `_exitDialogOpen` (6). None of these are in vc5.
- Verified-tutor markers (`mi_verified_tutor`, `flutter_secure_storage`, `sqlcipher`, `VerifiedTutor`): 0.
- The developer 3D and curriculum gates are compiled in, as for vc5. This is a development build.
- No curriculum archive is bundled.

## 3. Preflight: PASS

| Check | Result |
|---|---|
| Attached and authorised | Yes. Awake and unlocked |
| Foreground at start | Another project's app. Its last activity event was 14:20:02, the moment MI-PRODUCT-16 stopped product01 |
| Device activity since MI-16 | No app launches, installs or `run-as` (only system providers) |
| Host adb clients | The shared adb server, plus a second adb server on another port that lists **no devices**. iVCam (a desktop webcam utility, running since 06:14) holds two reverse mappings (`tcp:6149`, `tcp:6150`). These were left untouched and were identical before and after |
| Camera | No active clients (the listed package was a historical event from 11-10) |
| product01 before | vc5, APK `761b2f94…` |
| Protected apps | R1 production `gb` vc3 (APK `bbdea951…`), MI-19, MI-22. parentlab03 is not installed |
| Data, settings and third-party metadata | Production, MI-19, MI-22 and product01 data fingerprints, key settings, identities and the 52 third-party metadata records were **identical** to the MI-PRODUCT-16 after-state |

Unrelated non-debuggable apps were checked by metadata only.

## 4. Install: PASS

- `install -r` (in place; no uninstall, no data clear) returned Success.
- vc6 installed. `firstInstallTime` was kept (2026-12-15 05:45:32); `lastUpdateTime` is 15:54:20.
- Saved data was byte-identical after the upgrade, and the on-device archive matches its pin (`e9788bdf…0e17fe`).

## 5. Targeted Back acceptance

The session was KS3 Quick Start `clc_1797609321714057` (10 questions; Q1 Ratio & Proportion).

| # | Step | Result | Evidence |
|---|---|---|---|
| 1 | Start an active KS3 session | PASS | KS3 and Quick Start selected. Checkpoint scope `device-guest` |
| 2 | Select and check an answer | PASS | Q1 answer B (90), correct. Checkpoint saved: `[1]`, checked |
| 3 | System Back (on checked feedback) | PASS | — |
| 4 | Exit Session appears; the app stays open | PASS | "Exit session?", the Save & Exit body text, Cancel and Save & Exit shown; product01 still in the foreground |
| 5 | Cancel keeps answer, feedback and position | PASS | Q1, B (90) with its feedback, Next only; checkpoint unchanged |
| 6 | Back again → Save & Exit | **FAIL (F-18-1)** | The next system Back **closed the app to the launcher**; no dialog. Sequence stopped as instructed and not retried. The checkpoint survived. Save & Exit was then checked through the in-app Exit control: PASS |
| 7 | Continue Learning resumes the same session | PASS | After relaunch the card read "KS3 · Practice", "1 of 10". Resume opened Q1 with its feedback (resumeCount 1). The in-app Exit dialog's Cancel and Save & Exit both worked |
| 8 | Force-stop and cold restart | PASS | `LaunchState: COLD`. Card "1 of 10". Resume opened Q1 with its feedback (resumeCount 2) |
| 9 | Back with checked feedback visible | **PASS once, then FAIL** | Step 3 was on feedback. Back after the dialog closes fails (F-18-1) |
| 10 | Back on completed summary and on Practice setup | **NOT TESTED** | Stopped: on vc6 this is the same failing mechanism or a known app-exit path |
| 11 | Topic Hub return | **NOT TESTED** | Stopped (same reason) |
| 12 | Ordinary Home and Profile navigation | PASS with in-app controls | Home card shows the empty state; More → Profile; More → Settings → in-app Back → Profile. System Back on these screens was not tested |
| — | Duplicate dialog | **NOT TESTED on device** | It needs a Back while the dialog is open, which comes after the failing step |
| — | Duplicate completion | PASS | Finish double-tapped; history 5 → 6 (one record, `sessionId` `clc_1797609321714057`, `device-guest`); 4 unique session IDs; checkpoint cleared |
| — | Logcat (12,775 lines) | PASS | 0 product01 exceptions, overflow reports, FATAL errors or ANRs |

### F-18-1: root cause (device log and Flutter 3.47.7 source)

**Device log.** The window back-callback log shows:

| Time | Event |
|---|---|
| 15:55:02 | `FlutterActivity` back callback registered (session start) |
| 15:55:38 | Replaced by the Activity's default callback (the dialog had closed) |
| Next Back | Handled natively: the Activity finished. Flutter never saw it |

**Why the callback was dropped:**
- The app targets SDK 36. On Android 16 predictive back is on by default for such apps, so Back reaches Flutter only while the framework reports `SystemNavigator.setFrameworkHandlesBack(true)`.
- `WidgetsApp` reports the latest `NavigationNotification`.
  - The Practice page's `PopScope` reported "handles pop" when the session started, which is why the first Back worked.
  - Closing the dialog changed the root Navigator's history. The root, holding only the shell, reported `canHandlePop: false`. Flutter's callback was unregistered.

**Why host tests missed it.** The MI-17 tests called `handlePopRoute()` directly, which skips this engine-level gate.

**Correction (`c10d084`, local):**
- `SystemBackClaims` is installed as `MaterialApp.router(onNavigationNotification:)` in `lib/main.dart`. It reports `canHandlePop` or any active claim, with the framework's own lifecycle guard.
- Practice claims Back only in the states its handler acts on (session, summary, unavailable, Hub-launched setup), and only while its branch is visible.
- The claim is released on Save & Exit, tab switch, profile switch and dispose.
- Plain setup and other tab roots keep their existing behaviour.

**New host tests** (`test/mi_product18_framework_back_test.dart`, 6) model the engine gate:
- One test reproduces the device failure with the framework-default wiring.
- 3 of 6 fail without the claim.
- Full suite: 6,042 passed, 9 skipped, 0 failed. Analyzer clean.

## 6. Timed Challenge timer behaviour

The Timed Challenge clock keeps running while the Exit dialog is open, as it already did with the in-app Exit control before MI-17:
- Cancel returns to the same question and selection with the timer not reset.
- Expiry while the dialog is open was not examined. The timer code is unchanged since before MI-17.

This is host-tested only; it was not tested on the device. Pausing the timer while the dialog is open would be a product decision.

## 7. Preservation: PASS

| Check | Result |
|---|---|
| product01 | Force-stopped (no process); left installed at vc6 with its synthetic development data (history 6 records, no open checkpoint) |
| R1 production `gb` vc3 | Identity and readable learner-data fingerprints **identical** |
| MI-19 and MI-22 | Identical |
| Full package list | Identical |
| Third-party metadata (52) | Identical except product01 (vc5 → vc6) |
| Key settings | Identical (font scale 1.0, rotation, night mode, density, animation scales, accessibility off) |
| Reverse mappings | Identical (iVCam's two mappings, untouched) |
| Candidate archive | `e9788bdf…0e17fe`, matches its pin |
| Protected checkout | `5f49c50`, 24 dirty entries, fingerprint `6ffe17451c970287` (unchanged) |
| WIP backup | `4f7d9f4`, 24/24 |

## 8. Incidents

The Back after Cancel closed product01 to the launcher. No other app came to the foreground and no input reached any other app. product01 was relaunched through its launcher entry, and the saved session was intact.

## 9. Open findings

| ID | Status |
|---|---|
| **F-18-1** | **OPEN, blocking.** Correction `c10d084` is host-verified; device acceptance needs authorisation |
| F-16-1 | Partly fixed: the first Back works on device; repeated Back depends on F-18-1 |
| F-17-1 | Hub return: host-verified; device NOT TESTED |
| F-15-1 | OPEN: practice overflow at 200% with a keyboard inset (host only) |
| F-17-2 | OPEN: Home learner chip overflow with multiple profiles (pre-existing) |
| PC-1 | OPEN: parent reports are device-wide |
| L-1 | OPEN WITH CHARACTERISATION |
| L-15-1 | OPEN: 4 English-only keys pending Swiss translation |
