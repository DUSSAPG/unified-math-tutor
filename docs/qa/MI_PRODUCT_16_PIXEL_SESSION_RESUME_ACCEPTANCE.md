# MI-PRODUCT-16 — Continue Learning: Pixel Device Acceptance

| Field | Value |
|---|---|
| Milestone | MI-PRODUCT-16 |
| Date | 2026-12-18 |
| Device | Pixel 6a (shared device; serial held outside Git) |
| Branch / HEAD under test | `integration/mi-product-15-session-resume` @ `02e84cf` (APK built from `7193470`; `02e84cf` adds docs only) |
| Scope | Controlled device acceptance of the existing MI-PRODUCT-15 vc5 APK. No rebuild, no substitution |
| Push / PR / merge / deploy | None performed |
| Private evidence | `qa_evidence_private/MI_PRODUCT_16/` (outside Git): 90 files sealed by `SHA256SUMS`; manifest hash prefix `03808eab4e5bb9b7`; device-serial scan 0 hits |

## 1. Verdict

| Decision | Result |
|---|---|
| Continue Learning session resume on Pixel 6a | **PASS**: steps 1–12 all PASS |
| Back / Cancel / Save & Exit | **PASS for the in-app Exit dialog.** System Back on a live question: **FAIL** (F-16-1, pre-existing, no data loss) |
| Regression (Phase 4) | **PASS**, with known findings recorded |
| Parent-progress contract (Phase 5) | **PASS** for single-profile device scope. Cross-profile: host-tested only. PC-1 **OPEN** |
| Preservation (Phase 6) | **PASS** |
| Subsequent development integration | **GO to prepare** a development-integration PR, conditional on §9 |
| Human TalkBack | DEFERRED (not tested) |
| Lenovo physical acceptance | DEFERRED (not tested) |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

## 2. APK identity

| Property | Value |
|---|---|
| File | `mi_product15_7193470_debug.apk` (held outside Git) |
| SHA-256 | `761b2f94dc8c20b807bc505c9997ae4c63d8908b37961cbef6b9af2dc049885f` |
| Size | 143,108,802 bytes |
| Package | `com.quantumlab.mathtutor.gb.product01` (isolated development identity; **not** the production package) |
| versionCode / versionName | 5 / `1.0.0-dev.product15.7193470` |
| Signer certificate SHA-256 | `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763` (same as the installed vc4) |
| Manifest | Identical to the MI-PRODUCT-11B vc4 manifest except for the version fields |
| Verified-tutor markers | 0 |
| Installed hash (from `pm path`) | `761b2f94…049885f`, which matches the file |

## 3. Preflight (Phase 1): PASS

- The worktree was clean at `02e84cf`. The APK hash, package, version, signer and manifest were all verified before install.
- **Exclusivity:**
  - The device was connected and awake.
  - The foreground app at preflight belonged to another project, last used about 5h42m earlier.
  - Logcat showed no foreign `run-as`, install or input activity.
  - The host showed no competing device session.
  - The foreground app was re-checked before each step.
- **Before-state:**
  - R1 production `com.quantumlab.mathtutor.gb` vc3 (6 readable data files);
  - MI-19 (22 files);
  - MI-22 (24 files);
  - product01 vc4 (7 files);
  - 52 third-party apps (metadata only);
  - key settings.
- parentlab03 was **not installed**. NCLEX apps were present and were recorded by metadata only.
- Unrelated non-debuggable apps were recorded by metadata only (`firstInstallTime` / `lastUpdateTime` / versionCode). No sandbox bypass was attempted.

## 4. Upgrade (Phase 2): PASS

- `install -r` (in-place upgrade) returned Success. No uninstall and no data clear.
- `firstInstallTime` was kept (2026-12-15 05:45:32). `lastUpdateTime` became 2026-12-18 13:56:18.
- The following were **byte-identical** before and after the upgrade:
  - product01 SharedPreferences;
  - the curriculum candidate archive;
  - the profile marker.
- Curriculum archive on device: SHA-256 `e9788bdf…0e17fe`, which matches the pinned archive.

## 5. Session resume (Phase 3)

The session was KS3 Quick Start with 10 questions. Learner scope was `device-guest`, the only profile on the device.

| # | Step | Result | Evidence |
|---|---|---|---|
| 1 | Start KS3 session | PASS | KS3, Quick Start and 10 questions were all selected. Checkpoint session `clc_1797602248936516`, stage KS3, topic none |
| 2 | Answer several questions | PASS | Q1 C (correct), Q2 D (correct), Q3 A (a deliberately wrong answer). Each checked answer saved immediately (checkpoint step 1 → 2 → 3) |
| 3 | Record IDs, order, answers, position | PASS | Order recorded below. Answers `[2,3,0]` at step 3/10 |
| 4 | Save & Exit | PASS | Dialog: "Exit session?" / "Your checked answers will be saved. You can resume this practice session from Home." / Cancel / Save & Exit. Checkpoint kept; history unchanged (2 legacy records) |
| 5 | Home shows topic, stage, count | PASS | "KS3 · Practice", "KS3 practice in progress: 3 of 10 questions answered", Resume |
| 6 | Tap Continue Learning | PASS | Resume opened Practice |
| 7 | Exact session at the right position | PASS | Q3 shown with its checked feedback (A, −8), so only Next was available. resumeCount 1 |
| 8 | Answers and order intact | PASS | Question ID order identical; answers `[2,3,0]` identical; fuel and mission unchanged by resume |
| 9 | Force-stop, cold restart, resume | PASS | Q4 answered (B), so answers were `[2,3,0,1]`. Force-stop, then cold launch (`LaunchState: COLD`). Card read "4 of 10". Resume opened Q4 with feedback. resumeCount 2; fuel, mission and history unchanged |
| 10 | Complete session | PASS | Q5–Q10 answered. Final answers `[2,3,0,1,0,3,0,0,0,2]`. Finish Session was tapped twice deliberately |
| 11 | No duplicate attempts or completion | PASS | History 2 → 3: exactly one new record (`sessionId = clc_1797602248936516`, `learnerScopeId = device-guest`, KS3, 9/10). No second record from the double tap |
| 12 | Truthful empty state | PASS | Checkpoint removed. The card reads "No practice session in progress", with no Resume |

**Question order:** identical at save, after warm resume, after cold resume and in the completion record.

1. `ks3_algebra_simplify_substitute_6ca9eeb50b`
2. `ks3_sequences_linear_41b27fdd88`
3. `ks3_linear_equations_basic_0f5b48b084`
4. `ks3_linear_equations_basic_fd86085ffc`
5. `ks3_integers_directed_numbers_46a4788912`
6. `ks3_linear_equations_basic_e09f03e565`
7. `ks3_algebra_simplify_substitute_9056d32b29`
8. `ks3_ratio_proportion_46f5a85558`
9. `ks3_sequences_linear_0e1d4f5646`
10. `ks3_linear_equations_basic_5cfd114788`

**Answer integrity:**
- The completion record's selected answers equal the sequence entered across all three app lifetimes (initial, warm resume, cold resume).
- Its correct-answer array `[2,3,3,1,0,3,0,0,0,2]` gives 9/10, which matches the one deliberate wrong answer (Q3).

### Back, Cancel and Save & Exit

| Action | Result |
|---|---|
| In-app Exit, then **Cancel** | PASS: stays on the same question, state unchanged |
| System Back while the Exit dialog is open | PASS: behaves like Cancel and stays in the app |
| In-app Exit, then **Save & Exit** | PASS (step 4) |
| **System Back on a live question** (Topic Drill reached from the Topic Hub) | **FAIL, F-16-1:** the app closed instead of showing the Exit dialog. See §7 |

### Second session (Topic Drill, Ratio & Proportion)

- Session `clc_1797602628374793`, topic `ratio_proportion`, 10 `ks3_ratio_proportion_*` items.
- After the F-16-1 close, a warm relaunch showed the card "KS3 · Ratio & Proportion", "1 of 10".
- Resume returned the exact Q1 with feedback (resumeCount 1).
- Completed at 5/10. History 3 → 4 (one record). Checkpoint cleared.

### Third session (200% text)

- KS3 Quick Start at system font scale 2.0.
- Answered Q1 → Save & Exit. The dialog (Cancel / Save & Exit) was fully visible.
- The Home card at 200% showed "KS3 · Practice", "1 of 10 questions answered" and Resume, all readable.
- Resume returned the exact Q1 with feedback (resumeCount 1).
- Completed. History 4 → 5 (one record). Checkpoint cleared. The card returned to the empty state.
- Font scale was restored to 1.0.

## 6. Regression (Phase 4)

| Area | Result | Notes |
|---|---|---|
| Profile / stage consistency | PASS | Profile shows Curriculum Settings KS3. KS3 and School Support selected. The Practice stage chip defaults to KS3 |
| Practice navigation | PASS (except F-16-1) | Setup → Quick Start / Topic Drill, Topic picker → Hub → Drill, Finish → Back to Practice |
| Curriculum viewer integrity and gating | PASS | Reached only through the labelled developer preview ("Educator review pending. Not learner content"). "Mathematically verified: 60 of 60". 40 objective-linked practice and 20 worked examples. Items labelled "Educator review pending". Archive hash matches the pin |
| Airplane challenge A (bearing) | PASS | 180° gave corrective feedback and the plane did not move. 090° was correct and the plane moved east |
| Airplane challenge B (distance) | PASS | Typed 7 → corrective feedback; typed 5 → correct, with a Pythagoras explanation and labelled diagram |
| Normal keyboard behaviour | PASS | Numeric keyboard shown; input field and Check stayed visible above it |
| Default text (1.0) | PASS | — |
| 200% text | PASS | Home, Practice setup, live question, Exit dialog, Home card and Resume were all usable. Tab labels are hidden at large scale (known, by design; tooltips remain) |
| Logcat | PASS | Over the whole session window (16,838 lines): 0 product01 exceptions, overflow reports, FATAL errors or ANRs |

- The 3D memory investigation was **not repeated**, as instructed. **L-1 stays OPEN WITH CHARACTERISATION.**
- Known cosmetic issue: the Home mission card still reads "Captain Number needs fuel!" at 5/5 (existing finding F-4, unchanged).

## 7. Findings

### F-15-1: OPEN, not reproduced on device

- **Status:** host-characterised 24 px overflow in the portrait practice column under a 40% keyboard inset at 200% text.
- **Device test:**
  - Practice questions are multiple choice and never open the soft keyboard, so no supported, safe learner flow reaches the failing state on device.
  - The only keyboard flow exercised (airplane challenge B) does not use the practice column. It laid out correctly.
  - No hotfix was made.
- **Disposition:** remains an outstanding defect. It needs a reviewed fix, or a decision that keyboard insets can't occur on this screen.

### F-16-1 (new): system Back on a live practice question closes the app

- **Observed:**
  - Topic Drill, reached from the Topic Hub; Q1 checked.
  - Android system Back closed product01 and brought the previously used app (another project's app) to the foreground.
  - No input was sent to that app. product01 was relaunched via its launcher activity.
- **Expected:** the in-app "Exit session?" dialog, as with the on-screen Exit control.
- **Impact:**
  - **No data loss.** The checked answer had already been saved.
  - The Home card offered Resume ("1 of 10") and the exact position was restored.
  - The exit is unexpected but recoverable.
- **Pre-existing:**
  - The session `PopScope(canPop: false)` (`lib/screens/practice/practice_screen.dart` ~L837 and the setup PopScope ~L931) is unchanged by MI-14.
  - The same code is on the development branch `fc4eb96`. `android/` is unchanged by MI-14/15, and the manifest declares no predictive-back opt-in.
- **Root cause:** not established. One hypothesis, unverified: Practice is a shell-branch root page, so an Android Back with nothing to pop is handled as a system exit before the page's PopScope is consulted.
- **Disposition:**
  - No hotfix in this milestone.
  - Recommend a reviewed fix with a host test that drives system Back via `handlePopRoute` at the shell-branch root.
  - Not a blocker for integrating the resume feature, because the resume feature is what prevents data loss here.

### PC-1: OPEN

- Parent report services remain device-wide, not learner-scoped. This is unchanged.
- No legacy unowned parent-history records were opened or exposed during this milestone.

## 8. Parent-progress contract (Phase 5)

| Contract | Result | Evidence |
|---|---|---|
| Learner-scoped records | PASS (single profile) | Every new checkpoint and history record carries `learnerScopeId = device-guest` and a `sessionId` |
| No duplicate history from resuming | PASS | 3 sessions → 3 new records (2 → 5), 1 each. Resumes (warm, cold, 200%) and a double-tapped Finish added none |
| No backwards progress | PASS | Checkpoint step only increased (1 → 2 → 3 → 4 … 10). Resume never reset answers. Fuel and mission did not move on resume |
| Completion represented once | PASS | One record per `sessionId`. Checkpoint removed on completion |
| No cross-profile exposure | **NOT TESTED on device** | The device has one learner scope only. Creating extra profiles would modify learner data beyond scope. Multi-learner isolation is covered by host tests (MI-14; MI-15 `mi_product15_parent_progress_compat_test.dart`, learners `mi15_a` / `mi15_b`) |
| Legacy records untouched | PASS | The 2 pre-existing legacy records (no `sessionId`) were unchanged throughout and were not opened in any parent view |

## 9. Preservation (Phase 6): PASS

| Check | Result |
|---|---|
| product01 stopped | Force-stopped; no process |
| product01 left installed | vc5, with its existing development data plus the 3 test-session records |
| R1 production `gb` vc3 | Identity unchanged; readable learner-data fingerprints **identical** to before |
| MI-19 | Identical (identity and data) |
| MI-22 | Identical (identity and data) |
| parentlab03 | Not installed (before or after) |
| NCLEX and all other third-party apps | 52/52 metadata identical except product01 (versionCode 4 → 5) |
| Full package list | Identical |
| Device settings | Key settings identical to before (font scale restored to 1.0; rotation, night mode, density, animation scales and accessibility unchanged). The temporary 2.0 font scale was logged and reverted |
| adb reverse | Identical (none) |
| Curriculum archive | `e9788bdf…0e17fe`, pin match |
| Protected checkout | HEAD `5f49c50`, 24 dirty entries, fingerprint `6ffe17451c970287` (unchanged) |
| WIP backup | `wip/fmiv2-5f49c50-20261216` @ `4f7d9f4`, 24/24 blobs match the protected working files |

product01 data changes are limited to:
- `FlutterSharedPreferences.xml`: session history and Captain Number fuel;
- refreshed Flutter assets from the upgrade;
- the ART profile marker.

No other package was installed, uninstalled, cleared or modified.

### Incident record

There was one incident: the F-16-1 exit brought another project's app to the foreground on the shared device.
- No input was sent to it.
- Its metadata is unchanged.
- It is recorded in the private evidence.

## 10. Remaining blockers and conditions

Before a development-integration PR:
1. **P-15-2:** sanitise the MI-14 report, which contains a local user-profile path, before any push.
2. Run the pre-push privacy scan over the full push range (serials, local paths).
3. Branch rulesets apply: 3 required checks, 1 approval plus last-push approval, merge commit only.

Recorded and tracked, not blocking resume integration:
- F-16-1 (system Back on a live question);
- F-15-1 (keyboard-inset overflow at 200%, host-only);
- L-15-1 (4 new English-only strings outside the Swiss gate count);
- PC-1 (device-wide parent reports);
- L-1 (OPEN WITH CHARACTERISATION).

Still outstanding:
- Human TalkBack acceptance;
- Lenovo physical acceptance;
- cross-profile device test;
- educator review.

## 11. Decision

- **Development integration of Continue Learning: GO to prepare a PR**, once conditions 1–3 in §10 are met. This report does not authorise a push, PR, merge or deployment.
- Educational acceptance: **NO-GO**. Public release: **NO-GO**.
