# MI-PARENT-13: Parent Intelligence PR Readiness

| Field | Value |
|---|---|
| Date | 2026-12-20 |
| Proposed PR | `integration/mi-parent-13-post-merge` → `feature/math-intelligence-v2` (not created) |
| PR base | `0e3bc7fc5db04ebec4563e6c9e487880e79d43d3` (actual development HEAD; PR #16 merge) |
| Proposed head | The MI-PARENT-13 report commit, whose parent is `a66e370d73ff2009947b2affd36cf006691d630f`. The exact SHA is printed by `git rev-parse integration/mi-parent-13-post-merge` and recorded in private evidence |
| Commits | 24 replayed + 1 MI-PARENT-13 report commit = 25 |
| **Publication readiness** | **Technical GO for an owner-authorised push and PR.** Merge NO-GO until remote CI passes on the exact head and the owner approves |
| Educational acceptance | NO-GO |
| Public release | NO-GO |

## 1. Base and up-to-date status

- The candidate descends directly from `0e3bc7f`, the current `refs/heads/feature/math-intelligence-v2`.
- The strict up-to-date required-checks rule is therefore satisfied as long as the development branch does not move before the PR is merged.
- If it moves, re-run the replay (`6cf6674..e5ccc79`, or equivalently `0e3bc7f..<head>`) onto the new HEAD and re-validate.

## 2. Publication privacy scan (Phase 4)

| Scan | Range | Result |
|---|---|---|
| Pre-push pattern scan (private paths, identifiers, device serial) over all commit messages and patches | `0e3bc7f..a66e370` (24 commits, 734,789 bytes) | **0 hits** |
| Drive-path sweep (messages and patches) | same | **0** |
| Secrets sweep on added lines (private keys, signing passwords, GitHub and AWS tokens) | same | **0** |
| Signing or binary artefacts among changed files (`key.properties`, `*.jks`, `*.keystore`, `*.apk`) | same | **0** |
| Same pre-push scan, re-run after the report commit | `0e3bc7f..<head>` | **0 hits**. The value is recorded in private evidence; the scan patterns are deliberately not listed here |

## 3. CI will execute the parent-enabled tests

`.github/workflows/flutter-ci.yml` on the candidate (from `df72c0a` and `5b4532c`) triggers on `pull_request` to `feature/math-intelligence-v2`. It keeps the three required job names unchanged:

1. **Analyze and test (Flutter 3.47.7):**
   - exact-head checkout plus a `Verify exact candidate head` step;
   - lockfile-locked `pub get`, `flutter analyze`, the full `flutter test`;
   - **Parent Intelligence pilot matrix**, **isolated lab matrix**, and **production and UAT refusal**;
   - **learner progress, resume and profile isolation with the pilot enabled** (10 files).
2. **Release and localisation gate scripts:** exact-head verification and the 4 gate unit-test modules (60 tests, including `test_ci_verifies_exact_head_and_parent_contracts` and `test_production_asset_policy`).
3. **Release build isolation (throwaway signing):**
   - exact-head verification;
   - production `ENV=prod` release APK built with throwaway signing, which then runs the 11B asset filter (`python3` on Linux);
   - `check_release_isolation.py` (including the trusted curriculum asset policy) and `check_flutter_gpu_apk.py`;
   - the product01 and **parentlab03** identity guard refusals.

No existing required job, step or context name was removed or weakened.

## 4. Smallest possible pull request

The PR contains only the accepted Parent Intelligence line. Nothing else from the protected checkout, the WIP branch or other workstreams is included.

- **Code, config, CI and tests:** 42 files, +8,225 / −7. These break down as:
  - `lib/dev/parent_intelligence/*` (10, new) and `lib/main_parent_intelligence_lab.dart` (new);
  - `lib/core/config/build_flags.dart` (+17), `lib/app/router.dart` (+7, a gated route) and `lib/screens/settings/profile_screen.dart` (+2, a gated dev entry);
  - `android/app/build.gradle.kts` (+81 −1: the parentlab03 identity guard and the 11B release asset filter), `android/app/mi_parent03_debug.gradle`, and `android/app/src/miParent03/*` (2, debug-only flavour resources);
  - `.github/workflows/flutter-ci.yml` (+53 −1);
  - `scripts/check_release_isolation.py`, `scripts/production_asset_policy.py`, `scripts/flutter_asset_manifest.py` and their tests (5);
  - `tool/mi_parent03/*.ps1` (2, host-only guard and inspection tools);
  - `test/parent*_test.dart` (14 new), `test/production_asset_manifest_test.dart`, and `test/flight_path_3d/compass_annotation_test.dart` (+4 −1, the line-ending fix).
- **Reports:** 25 files under `docs/` (+2,584 before this milestone's 3 reports). These are the accepted MI-PARENT-04..12 acceptance records. They have no runtime effect and are kept so the PR carries its own audit trail.
- **Removing the reports.** If the owner prefers a code-only PR, the doc-only commits can be dropped in a new replay. That is a deliberate scope decision and has not been done here.
- **Not included:** no pubspec or lockfile changes, no ARB or localisation changes, no curriculum asset additions, no PR #16 file rewrites, and no production learner-data migration.

## 5. Remaining risks and dependencies

| ID | Risk / dependency | Status |
|---|---|---|
| R-1 | The CI changes from 11/11B/12 (parent matrices, asset filter on Linux, parentlab03 guard step, exact-head steps) have **never run on GitHub**. They are validated only locally and by the gate unit tests | Must pass on the exact PR head before merge |
| R-2 | The development branch may move before merge (strict up-to-date rule) | Re-run the deterministic replay and re-validate if it moves |
| R-3 | The rulesets now require 0 approvals and no last-push approval (MI-GOV-01/01B). Owner review is the only human gate | Owner decision; record the review in the PR |
| R-4 | Locally built release APKs embed the build directory path in the AOT snapshot (Flutter toolchain behaviour) | Do not distribute locally built APKs; production artefacts should come from CI or a neutral build path |
| R-5 | The shared `.git/config` `core.autocrlf=false` change (external, 2026-12-19) | Owner confirmation pending; not modified |
| R-6 | Parent Intelligence content is developer-only and educationally unreviewed | Educational acceptance NO-GO; the feature stays gated off in prod and UAT |
| R-7 | Lenovo and human TalkBack acceptance for the parent surfaces | Deferred |

## 6. Next authorised actions (none taken)

1. **Owner authorisation to push** `integration/mi-parent-13-post-merge`, with a fresh pre-push scan of `0e3bc7f..<head>` immediately before pushing.
2. **Open the PR** to `feature/math-intelligence-v2`, then confirm all three required checks pass on the exact head.
3. **Owner review**, then a separately authorised merge using a merge commit only.
