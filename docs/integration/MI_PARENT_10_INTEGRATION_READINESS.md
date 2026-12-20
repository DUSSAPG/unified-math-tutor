# MI-PARENT-10 — Parent Intelligence Integration Readiness Audit

Date: 2026-12-19. Audit only. Nothing was merged, pushed, installed or deployed, and no device was accessed.
The protected checkout was not modified.

| Item | Value |
|---|---|
| Audited branch | `integration/mi-parent-09-pixel` @ `9c9c534` (local only) |
| Target | `origin/feature/math-intelligence-v2` @ `fc4eb96` (PR #15 merge), fetched 2026-12-19 |
| Open PR into the target | PR #16 `integration/mi-product-17-pr` @ `6cf6674` |
| Trial merge | PR #16 head + `9c9c534` → tree `1ce8e19`, built as an unreferenced commit in a throwaway detached worktree. It is not pushed and not branch-referenced. |

The local `feature/math-intelligence-v2` in the protected checkout is at `5f49c50`. That commit is a stale ancestor of `fc4eb96`, 149 commits behind. It is not the integration target.

## 1. Development recommendation

**Development integration: NO-GO now. CONDITIONAL GO once blockers B-1 to B-4 below are closed.**

- The parent work merges cleanly in text.
- On the PR #16 + parent tree, the analyzer is clean and every parent suite passes.
- However, one real behaviour gap appears only when the parent work is combined with PR #16 (B-1).
- In addition, the repository's own merge gates cannot yet accept a parent PR (B-2 to B-4).

Educational acceptance: **NO-GO**. Public release: **NO-GO**.

## 2. Branch ancestry

- `9c9c534` is **14 commits ahead of and 0 behind** `fc4eb96`, in a linear chain with no merges.
- Merge base with the target: `fc4eb96`.
- Merge base with PR #16: `fc4eb96`.
- Overlap with PR #16 is one file, `lib/app/router.dart`. Both sides carry the identical re-indent hunk, and the parent route addition does not touch PR #16's `/practice` hunk. `git merge-tree` reports no conflict.
- Other open PRs into the target (#2, #4) were not assessed.

## 3. Accepted source commits

All accepted milestone heads are ancestors of `9c9c534`.

| Milestone | Source | Report | Branch head | Notes |
|---|---|---|---|---|
| MI-PARENT-02 | `3e91aa1` | (same commit) | `codex/mi-parent-02-pilot` = `3e91aa1` | Codex |
| MI-PARENT-03/04 | `9535123` | `0dbbc3b` | `codex/mi-parent-03-android-readiness` = `0dbbc3b` | Codex; 04 was a blocked preflight |
| MI-PARENT-05 | `9d60984` | `5c9c2c1` | `codex/mi-parent-05-maths-help` = `5c9c2c1` | Codex |
| MI-PARENT-06 | `8de792f` | `52ecc0d` | `codex/mi-parent-06-evidence-support` = `52ecc0d` | Codex |
| MI-PARENT-07 | `098e992` | `f14e490` | `integration/mi-parent-07-journey` = `f14e490` | |
| MI-PARENT-08 | `1a7e467` | `23713d7` | `integration/mi-parent-08-mapping` = `23713d7` | |
| MI-PARENT-09 | (no source change) | `ef452e1` | | Pixel 11/12 |
| MI-PARENT-09B | `4bce0ea` | `9c9c534` | `integration/mi-parent-09-pixel` = `9c9c534` | Pixel step 9 |

- Every report commit changes only files under `docs/`.
- `4bce0ea..9c9c534` changes only the 09B report, so the device-tested APK source (vc2, SHA-256 `2d747a90…`) equals the audited head minus documentation.
- In total the branch changes 48 files (+8,174 / −3).

## 4. Developer-only gates

### Compile-time flags

`BuildFlags.parentIntelligencePilot` is `kDebugMode && MI_PARENT_PILOT && ENV == 'dev'`, a `const`. `parentAndroidLab` additionally requires `MI_PARENT_ANDROID_LAB`.

### Production-code touch points

There are exactly two, both behind the flag:

| File | Change | Gate |
|---|---|---|
| `lib/app/router.dart` | Adds the route `/dev/parent-intelligence` | `if (BuildFlags.parentIntelligencePilot)` |
| `lib/screens/settings/profile_screen.dart` | Adds `ParentIntelligenceDevEntry()` | The entry renders `SizedBox.shrink()` unless the flag is set |

The screen re-checks the gate itself, so constructing it directly cannot bypass it. The lab entrypoint `lib/main_parent_intelligence_lab.dart` refuses to start without `parentAndroidLab`.

### Gradle

- `android/app/build.gradle.kts` changes nothing unless `-PmiParent03=true` is passed. That flag accepts only the exact value `true`.
- With the flag, the build:
  - allows only the `assembleDebug` task;
  - requires the dedicated target and the exact three defines;
  - refuses any `MI_PARENT_*` define without the isolated identity;
  - refuses to combine with `miProduct01`;
  - asserts the application ID `…gb.parentlab03`.
- The lab-only versionCode 2 sits in `mi_parent03_debug.gradle`, which is applied only under the flag. `pubspec.yaml` is unchanged (`1.0.0+1`).
- The local guard script ran 13/13 in MI-PARENT-09B.

### Gap

The gates are verified by the parent tests and the local guard script, but **not by CI**. See B-3.

## 5. Profile isolation and learner-data safety

Verified by reading the code on the trial-merge tree:

- **Reads are explicit, per profile and read-only.** Parent progress reads only `lesson_evidence_v1_<scope>` and `continue_learning_checkpoint_v1_<scope>`, where the scope is `LearnerScopeId.learnerProfile(id)`. No `SharedPreferences` write or remove exists anywhere in `lib/dev/parent_intelligence/` except `parent_lab_storage.dart`. The two `remove` calls in `parent_progress.dart` act on in-memory maps.
- **The lab store is reachable only from the lab.** `parent_lab_storage.dart` is imported only by `lib/main_parent_intelligence_lab.dart`, and refuses unknown, interrupted or future markers.
- **Personalised support is limited to synthetic profiles.** Only IDs that match `^synthetic-…` or the two fixture IDs get it. Real profiles get counts only. This is a developer convention, not authenticated ownership, so it must stay behind the debug flag.
- **No resume path is invoked.** No Continue Learning initialisation, quarantine or resume action is called from parent code.
- **No ownership regression on merge.** PR #16 adds `sessionId` and `learnerScopeId` to practice history. Parent code does not read practice history, so this introduces no regression. The parent view simply does not count completed plain-practice sessions (the existing PC-2 limitation, unchanged).

## 6. Learner-progress compatibility with PR #16

PR #16 changes two models the parent code decodes.

**`PracticeSessionRestorationPayload`** gains `answerChecked` and becomes stricter: duplicate question IDs, and `answerChecked` with no answers, are now rejected. The parent support code already rejects duplicate IDs, so the two agree.

**`ContinueLearningCheckpoint`** keeps its format. Only its documentation changes, and so does what is persisted: PR #16 now saves a resumable checkpoint with `currentStep == totalSteps` and `answerChecked: true`, while feedback for the last question is still showing (`practice_screen.dart` `_saveOrUpdateContinueLearningCheckpoint`; resolver accepts it). That state does not exist on `fc4eb96`.

### F-10-1: final-question checkpoint ignored by parent support (integration-introduced)

`recommendParentSupport` treats a checkpoint as active only when `currentStep < totalSteps`. A throwaway probe test on the trial-merge tree, using the existing `parent_support_test.dart` fixtures (not committed), gave:

| Case | Result |
|---|---|
| 1/2 algebra, mid-session | `active`, algebra guide ✔ |
| 2/2 algebra, `answerChecked`, no other records | `missing`, no guide. The parent is told there is no evidence while a session is open. |
| 2/2 algebra, `answerChecked`, plus a 3-day-old ratio lesson completion | `completed`, **ratio guide**. The parent is pointed at an older, different topic while the learner is mid-session in algebra. |
| 1/2 algebra plus the same ratio completion | `active`, algebra guide ✔ (active takes precedence) |

- **Why it matters:** this breaks the MI-PARENT-06 contract that an active session takes precedence. It can show guidance unrelated to what the learner is actually doing.
- **Exposure:** debug builds with the pilot flag, synthetic profiles only. There is no production exposure.
- **Not caught by the suites:** none of the existing parent tests covers this state, so the green suites in §7 do not prove compatibility here.
- **Separate snapshot inconsistency:** `parent_progress.dart` still lists the same checkpoint as unfinished.

## 7. Verification on the trial-merge tree (host only)

| Check | Result |
|---|---|
| `flutter pub get --enforce-lockfile` | OK; the lockfile is unchanged |
| `flutter analyze` | No issues found |
| Parent pilot suite, `ENV=dev MI_PARENT_PILOT=true`, all `test/parent_*` plus PR #16's `mi_product15_parent_progress_compat_test.dart` | **246 passed, 0 failed** |
| Parent lab suite, plus `MI_PARENT_ANDROID_LAB=true` | **255 passed, 0 failed** |
| Full suite, CI-equivalent `flutter test --no-pub` | 6,146 passed, 9 skipped, 1 failed (12 min 33 s). The one failure, `flight_path_3d/compass_annotation_test.dart` (O-4 source-text assertion), is a line-ending artefact of the fresh Windows worktree: the committed blob of `lib/features/flight_path_3d/scene_flight_renderer.dart` has LF, but it was checked out as CRLF, and the test expects `\n`. With LF restored, that file passes 37/37. Neither side of the merge touches Flight Path. **Net: 6,147 passed, 9 skipped, 0 code failures.** The 9 skips match PR #16 CI (it adds the F-15-1 skip to the parent baseline of 8). |
| F-10-1 probe | Reproduced as in §6, then deleted |

MI-PARENT-09 and 09B were not repeated. The device evidence stands for `4bce0ea` on `fc4eb96`; it does not include PR #16.

## 8. PR #16 status and required CI (GitHub API, read-only, 2026-12-19)

**PR #16:**
- open, not draft, `mergeable: true`, `mergeable_state: blocked`;
- head `6cf6674`, base `feature/math-intelligence-v2` @ `fc4eb96`;
- CI on `6cf6674`: all three required checks succeeded (Analyze and test (Flutter 3.47.7); Release and localisation gate scripts; Release build isolation (throwaway signing));
- reviews: none. It is blocked only on the required independent approval.
- The report commit `36975bf` is still local and not part of PR #16.

**Rules on the target branch:**
- 1 approving review;
- last-push approval required;
- stale reviews dismissed on push;
- merge commits only;
- deletion and non-fast-forward blocked;
- the three required status checks, with **strict up-to-date** enforcement. Any parent PR must be based on the target as it stands after PR #16, and must pass CI again after every base change.

## 9. Blockers

| ID | Blocker | Closes when |
|---|---|---|
| **B-1** | F-10-1: parent support ignores PR #16's final-question `answerChecked` checkpoint and can recommend an unrelated guide. | Parent support and progress treat a `currentStep == totalSteps && answerChecked` checkpoint as active, using the same validation as the resolver. Regression tests cover the 2/2 case with and without an older completion. Parent suites pass. |
| **B-2** | Order and approval. PR #16 must merge first; it is approved by no one. The strict up-to-date rule means the parent branch must be re-based on the post-PR #16 target. Its device evidence predates PR #16. | PR #16 independently approved and merged. Parent branch rebuilt on the new target head, and CI 3/3 green on it. A separate independent approval of the parent PR. |
| **B-3** | CI does not exercise the parent feature or its isolation. The test job runs only the default suite (150 checks that the feature is refused), not the 246 pilot or 255 lab tests. `scripts/check_release_isolation.py` has no Parent Intelligence markers. CI checks the `miProduct01` guard but not the `miParent03` guard. | Include in the parent PR: (a) a CI test step running `test/parent_*` with `ENV=dev MI_PARENT_PILOT=true` and with `MI_PARENT_ANDROID_LAB=true`; (b) Parent Intelligence strings added to the release isolation script's list of strings that must be absent; (c) a guard step proving `-PmiParent03=false` is rejected. All green in CI. |
| **B-4** | Privacy before any push. The pre-push scan over `fc4eb96..9c9c534` found **17 hits**, all local user-profile worktree paths in the docs of the six Codex-authored commits (`3e91aa1`, `9535123`, `0dbbc3b`, `9d60984`, `5c9c2c1`, `52ecc0d`). MI-PARENT-07 to 09B commits: 0 hits. | Build a sanitised PR branch that replays the 14 commits with those doc paths neutralised, as was done for PR #16 (`d795187`). The scan over the full new range must report 0. Original local branches are kept and never force-pushed. |

Non-blocking findings carried forward:
- F-09B-1: the "no matching guide yet" wording is imprecise for subtopic mismatches.
- ED-07-1 to ED-07-5: educator review items.
- PC-2: plain practice is not counted.
- Lenovo and human TalkBack are deferred, not passed.

## 10. Minimal integration plan

Each step needs the owner's authorisation where noted. No step merges or pushes by itself.

1. **PR #16** (owner): independent approval and merge of `6cf6674`. The local report `36975bf` stays separate.
2. **Parent fix, local:** on a branch from the new target head, rebase or replay the 14 commits, then add one fix commit for B-1 and one CI commit for B-3. Run the analyzer, the parent pilot and lab suites, the full suite, and a no-guide regression check.
3. **Sanitise, local (B-4):** neutralise the Codex doc paths in the replay and run the pre-push scan over the full range (target 0).
4. **Push and PR** (owner authorisation): push the sanitised branch with no force, open a PR into `feature/math-intelligence-v2`, and wait for CI 3/3 plus the new parent CI steps.
5. **Device retest** (owner authorisation, bounded): the parent lab only, built from the PR head, installed in place over the lab. It exercises the final-question checkpoint on a synthetic profile, plus one positive and one no-guide check. MI-PARENT-09 and 09B are not repeated.
6. **Merge** (owner): after the independent approval. Development line only; educational and public release stay NO-GO.

## 11. Host preservation (this audit)

- Protected checkout fingerprint `6ffe17451c970287` unchanged, still on `5f49c50` with the same dirty set.
- PR #16 unchanged at `6cf6674`. No branch, tag or remote was created or modified on GitHub.
- The trial-merge worktree was removed after the audit. The unreferenced commit was never pushed.
