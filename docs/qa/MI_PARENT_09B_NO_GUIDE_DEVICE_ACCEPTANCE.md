# MI-PARENT-09B — Parent no-guide device acceptance

**Result: PASS.** The outstanding MI-PARENT-09 step 9 is closed on the Pixel 6a:
- a completed KS3 coordinates lesson (`lc4`), unfinished KS3 algebra `sequences_linear` practice and unfinished KS3 algebra `algebra_simplify_substitute` practice each show the recorded topic truthfully;
- none of them selects a parent guide, offers a refresher link or opens a guide journey;
- learner records were not changed by navigation, and no unrelated application or device setting changed.

Human TalkBack and Lenovo testing: **not performed (deferred)**. Educational acceptance: **NO-GO**. Public release: **NO-GO**. No push, merge or deployment.

## Baseline and revisions

| Item | Value |
|---|---|
| MI-PARENT-08 baseline | source `1a7e467`, reports `23713d7` |
| MI-PARENT-09 baseline | report `ef452e1` (11/12 PASS, step 9 NOT EXERCISED), installed `parentlab03` vc1 SHA-256 `dcabb8ad…88ddca` |
| **Tested source** | `4bce0ea` on local branch `integration/mi-parent-09-pixel` (fixtures and tests only, on top of `ef452e1`) |
| This report | committed on the same branch after `4bce0ea` |

## Phase 1 — Synthetic fixture extension

Changed files: `lib/dev/parent_intelligence/parent_lab_storage.dart`, `lib/main_parent_intelligence_lab.dart` (lab-home fixture text), `android/app/mi_parent03_debug.gradle` (lab-only version), and tests.

**Not changed:**
- the question bank or lesson content;
- `parent_guide_mapping.dart`;
- `parent_support.dart`, including the recommendation rules and the synthetic-profile allow-list;
- the guide catalogue;
- production entrypoints, the manifest and `pubspec.yaml` (still `1.0.0+1`).

Three synthetic owners were added. Their IDs use the existing `synthetic-` convention, so personalised support applies to them without any rule change. The matcher lets an unfinished checkpoint take precedence over completed lessons, so each case needs its own owner.

| Learner | Synthetic records (only) | Expected outcome |
|---|---|---|
| Cy (synthetic) `synthetic-p09b_cy` | 1 completed practice session on `lc4_ks3_coordinates_translation` (2 answers, 1 correct) | Geometry and measures · KS3; no guide (the geometry guide is KS2 and browse-only) |
| Dee (synthetic) `synthetic-p09b_dee` | 1 unfinished KS3 algebra checkpoint, 1 of 3 steps; all 3 questions are `sequences_linear` rows from the existing KS3 pack | Algebra · KS3; no guide (the algebra guide maps only `linear_equations_basic`) |
| Eve (synthetic) `synthetic-p09b_eve` | 1 unfinished KS3 algebra checkpoint, 1 of 3 steps; all 3 questions are `algebra_simplify_substitute` | Algebra · KS3; no guide |

**Store versioning.** A fresh store seeds the MI-PARENT-03 fixtures, then this extension, and ends at marker `v2.ready`. An existing `v1.ready` store is upgraded once, as follows:
1. It is validated strictly as v1 (exact roster and key namespace).
2. Its marker is set to `v2.extending`.
3. The roster is extended.
4. Only the three new keys are written.
5. The previously active learner, and with it the display name, is restored.
6. The marker is set to `v2.ready`.

Ada's and Ben's evidence, Ben's checkpoint, the PIN hash and the access settings are never rewritten. Interrupted (`v2.preparing`, `v2.extending`), unknown (`v3.ready`, corrupt) or inconsistent stores are refused, and their data is preserved, matching the original policy.

## Phase 2 — Host verification

New file `test/parent_lab_no_guide_test.dart`, plus `parent_lab_storage_test.dart` updated for the v2 marker. Its future-marker case moved from `v2.ready` to `v3.ready`.

| Check | Result |
|---|---|
| Fresh store: v2 marker, five-owner roster, exactly three new keys, IDs within existing synthetic convention | PASS |
| Owner isolation: Ada 2/5/3, Ben 0/1/0 with ratio checkpoint, Cy 1/2/1, Dee 0/0/0 and Eve 0/0/0 each with their own 1/3 checkpoint; each checkpoint's questions all resolve to the intended subtopic in the asset file | PASS |
| v1 → v2 extension: only `learner_profiles` and the marker change among existing keys; only the three new keys are added; a restart afterwards changes nothing | PASS |
| Invalid v1 store, interrupted and future markers: refused, storage identical | PASS |
| Recommendations (pilot): Cy, Dee and Eve are `unsupported`, `guideId` null, truthful topic and stage; positive control Ben still gets the ratio guide; preferences byte-identical after loading all | PASS |
| Lab app widget test per learner: recorded-topic line exact, no "Open Parent Maths Guide", no `parentHelpLink:*`, no "Guide opened from"; Back returns to the lab home; storage unchanged | PASS (3/3) |
| **Mutation check:** temporarily mapping `sequences_linear` to the algebra guide turns the Dee recommendation and Dee workspace tests red; then reverted | Discriminating |

**Regression runs** (logs in private evidence):

| Run | Result |
|---|---|
| Analyzer | No issues found |
| Parent suite (`test/parent_*`, ENV=dev + pilot) | 243 passed |
| Isolated lab configuration (+ lab flag) | 255 passed |
| Default (no defines) | 150 passed; feature refused |
| prod / UAT gate runs (pilot + lab flags supplied) | 18 / 18 passed; feature refused |
| **Full suite** | **6,067 passed, 8 existing skips, 0 failed** (MI-PARENT-08: 6,060; +7 new default-run tests) |
| Gradle build-guard matrix (dry run) | 13/13 PASS |

The guard and APK-inspection scripts ran unchanged except for their PowerShell error preference (`Continue`). Windows PowerShell 5.1 otherwise treats Gradle's stderr deprecation warning as fatal; each case is judged on its expected message.

## Phase 3 — Artifact

Built from `4bce0ea` with the unchanged MI-PARENT-03 method:
- offline Gradle 8.14, `:app:assembleDebug -PmiParent03=true`;
- the dedicated lab entrypoint;
- exactly `ENV=dev`, `MI_PARENT_PILOT=true` and `MI_PARENT_ANDROID_LAB=true`;
- arm64.

| Property | Value |
|---|---|
| File | `build/mi_parent09b/MI_PARENT_09B_debug.apk` (ignored), 127,184,629 bytes |
| **SHA-256** | `2d747a90773af958dfdff960d9c1809fcb6a80e425f78b670698e31d91c76fbb` |
| Identity | `com.quantumlab.mathtutor.gb.parentlab03`, MI Parent Lab 03 |
| Version | **versionCode 2**, versionName `1.0.09b` (lab-only override; normal builds unaffected) |
| Signer | Android Debug, certificate SHA-256 `e9fbc282…0763`, identical to vc1, so the in-place update is valid |
| Manifest and gates | Debuggable; no sharedUserId; backup, transfer and cleartext disabled; lab-scoped providers; INTERNET and lab receiver permissions only. The kernel contains the three new synthetic IDs and the `v2.extending` guard. There are no verified-tutor identifiers and no private-book assets. |

## Phase 4 — Bounded Pixel test

**Preflight.**
- Exactly one Pixel 6a (Android 17) was attached.
- No established competing ADB clients, and no on-device instrumentation, uiautomator, monkey or scrcpy process.
- The launcher was in the foreground across a 20-second sample.
- The installed lab was exactly MI-PARENT-09's vc1 (`dcabb8ad…`).
- Third-party package metadata and all readable app-data fingerprints were identical to the MI-PARENT-09 after-state.

**Update.** `adb install -r` of the verified vc2 file, addressing only `parentlab03`:
- the installed `base.apk` hash is `2d747a90…6fbb`;
- versionCode is 2 and the first-install time is unchanged;
- the lab's data was byte-identical immediately after the package update, before launch.

**Extension on first launch.**

| Item | Result |
|---|---|
| Unchanged | Ada's evidence, Ben's evidence and checkpoint, active learner, display name, account scope token, role, tools switch, **PIN hash** |
| Changed | `learner_profiles` (five owners), marker `v2.ready` |
| Added | exactly `lesson_evidence_v1_learner:synthetic-p09b_cy`, `continue_learning_checkpoint_v1_learner:synthetic-p09b_dee`, `continue_learning_checkpoint_v1_learner:synthetic-p09b_eve` |
| Lab home | lists "Ada, Ben, Cy, Dee and Eve are fixtures"; the PIN created in MI-PARENT-09 still unlocks the preview; the learner selector lists all five, none preselected |

**No-guide results on the device:**

| Case | Displayed | Guide / refresher / journey | Outcome |
|---|---|---|---|
| Cy: completed KS3 coordinates | "No personalised guide selected. Recorded topic: Geometry and measures · Key Stage 3 (KS3). Evidence state: unsupported … The recorded topic and stage have no compatible parent guide. A similarly named topic or another stage is not substituted." Progress: 1 completed session, 2 answers, 1 correct; recently practised: Geometry and measures. | none / none / none | **PASS** |
| Dee: unfinished sequences | "No personalised guide selected. Recorded topic: Algebra · Key Stage 3 (KS3). Evidence state: unsupported … This practice covers part of the topic that the parent guide does not teach…" Progress 0/0/0, unfinished checkpoint 1 of 3. | none / none / none | **PASS** |
| Eve: unfinished simplify/substitute | Same as Dee, with Eve's own checkpoint | none / none / none | **PASS** |

**Back and Close.**
- From Eve: Coach → hardware Back → overview (Eve still selected); Maths Help → AppBar Back → overview; Back from the overview → lab home inside the app.
- Re-entry requires the PIN and clears the selection.
- From Dee: Maths at Home → Close → lab home.

All **PASS**.

**Positive control.** The roster change affects Ada and Ben, so they were rechecked: Ben (active, 0/1/0) and Ada (completed, 2/5/3) still show Ratio and proportion · KS3 with "Open Parent Maths Guide". This matches MI-PARENT-09, so the other MI-PARENT-09 cases are unaffected and were not repeated.

**Read-only.** Per-key fingerprints after the extension and after all navigation are identical, and the non-preference lab files are unchanged apart from debug runtime artifacts the package update refreshes: the extracted Flutter kernel, the resource timestamp and the ART profile marker. These are not learner data. The lab's own log (184 lines) has no RenderFlex, overflow, exception, FATAL or ANR entries.

## Preservation

| Check | Result |
|---|---|
| Third-party packages | 53 before and after; the only change is `parentlab03` vc1 → vc2 (same first-install time) |
| Production `com.quantumlab.mathtutor.gb`, MI-19, MI-22, product01 vc8 and all other run-as-readable apps | **27/27** private-data fingerprints identical; package hashes and metadata identical |
| Non-debuggable apps (25) | metadata identical; private data NOT VERIFIED (sandbox-protected; no bypass attempted), the same criterion as MI-PARENT-09 |
| Device settings | none modified in this run; 505-line settings snapshot and key settings identical (font scale 1.0, auto-rotate, TalkBack off) |
| ADB mappings | iVCam reverse tcp:6149/6150 unchanged |
| Foreground | returned to the launcher |
| Lab | left installed at vc2 (synthetic data and disposable PIN only); removal not authorised |
| Protected checkout | `5f49c50`, 24 dirty files, fingerprint `6ffe17451c970287` |
| WIP backup | `4f7d9f4`, 24/24 parity |
| Other branches and worktrees | MI-08 branch still `23713d7`; MI-07 `f14e490` and product17 `36975bf` clean; PR #16 remote `6cf6674` |

Private evidence is in `qa_evidence_private/MI_PARENT_09B/` (screenshots, UI text dumps, lab key and file fingerprints, before and after snapshots, logs, build guards, artifact identity), sealed with `SHA256SUMS` (131 files). No device serial appears in it.

## Findings and remaining limitations

- **F-09B-1 (minor wording, not fixed).** For an unsupported subtopic, the generic evidence-state line reads "The recorded topic and key stage do not have a matching parent guide yet." This is imprecise for Dee and Eve: a KS3 algebra guide exists but does not teach their subtopic. The specific explanation on the same card is correct, and no wrong guidance or link is shown. A clearer per-reason meaning string is recommended in a later wording change; it was not altered here to keep this milestone to evidence only.
- For checkpoint-only learners, "Recently practised topics" reads "No recognised topic recorded", because that list derives from completed lesson records only. The checkpoint itself is listed. This is accurate but could be clearer.
- Dee and Eve share an identical seed timestamp. They are separate owners, so this has no effect.
- Not covered: human TalkBack, Lenovo/tablet, dark theme on the device, and 200% text for the new learners. The layout is the same widget tree MI-PARENT-09 accepted at 200%, and host tests cover it.
- Real parental ownership remains unestablished (local role and PIN only).

## Educational-review blockers (unchanged)

These are the five MI-PARENT-08 items:
1. The corrected algebra text and activity.
2. The geometry guide's KS2 relabel and browse-only status.
3. Keeping ratio at KS3 despite the Year 6 overlap.
4. The algebra sequences and simplify/substitute practice excluded from the guide.
5. All guides remaining draft.

No educator approval is assumed.

## GO / NO-GO

| Gate | Decision |
|---|---|
| MI-PARENT-09B no-guide device check | **PASS** |
| MI-PARENT-09 device acceptance overall | **PASS**: 12/12 journey steps now have device evidence |
| Merge into the main learner app | **NO-GO** (not requested) |
| Human TalkBack / Lenovo | **NOT TESTED (deferred)** |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |
