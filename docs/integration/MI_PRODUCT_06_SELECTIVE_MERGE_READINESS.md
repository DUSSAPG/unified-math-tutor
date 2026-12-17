# MI-PRODUCT-06: selective merge readiness

| Item | Value |
|---|---|
| Date | 2026-12-16 |
| Status | **Proposal only.** Nothing was merged or pushed, and the protected checkout was not modified. No `git fetch` was run: every remote ref below is as of the last local fetch. |
| Supersedes | `MI_PRODUCT_03_SELECTIVE_MERGE_PLAN.md`. That plan stays valid; this document updates its facts for MI-PRODUCT-04 to 06 and makes the execution reversible. |
| Source | `integration/mi-product-01` (worktree `unified_math_tutor_product01`), at the MI-PRODUCT-06 commits |
| Proposed target | `origin/feature/math-intelligence-v2` at `5f21fa2` (PR #14) |
| Not a target | `origin/main` (`bd513c6`, "Initial commit"). It has a single commit and **no merge-base** with this lineage (`git merge-base` returns nothing). PRs #5 to #14 all went to `feature/math-intelligence-v2`. |
| Recommendation | Developer-only Math Intelligence: **CONDITIONAL GO**. Mainline merge: **requires separate authorisation**. Educational acceptance: **NO-GO**. Public release: **NO-GO**. |

## 1. Ancestry (verified with `git merge-base --is-ancestor` and `git rev-list --count`)

| Line of work | Tip | Relation to the source |
|---|---|---|
| Mainline `origin/feature/math-intelligence-v2` | `5f21fa2` | Ancestor. Before MI-06 the source is **54 commits ahead, 0 behind** (226 files, +29,390 / −249 at `71c2cdd`). The merge is a fast-forward if the remote has not moved. |
| Protected original checkout (local `feature/math-intelligence-v2`) | `5f49c50` + 24 uncommitted entries | Ancestor. 81 commits behind mainline, 135 behind `71c2cdd`. Its WIP is not on any branch. |
| GCSE Counting C1A–C1G | `26ca317` | Ancestor, via merge commit `2196ba6`. This is the only merge commit in the range. |
| Accepted MI-INT UI repairs (01C–01F) | `a6b9cdb` | Ancestor |
| Flutter 3.47.7 + developer-only 3D Flight Path Lab (MI-INT-02 to 02J) | `1d07776` (int02 worktree) | Ancestor |
| Original 3D spike branch `spike/flight-path-3d-prototype` | `ba92754` | **Not** an ancestor: its two commits were re-applied as `3aeae18` and `a844f6d`. `git cherry` shows `ba92754` as patch-identical to `a844f6d`. `ba705fe` has the same subject as `3aeae18` but is not patch-identical. The spike branch itself must not be merged. |
| MI-PRODUCT-01 to 03 | `8077a35`, `948dc71`, `fd49408`, `1961bd4` | On the source |
| Curriculum candidate viewer (MI-CURR-04) | `62f3a54` | On the source |
| MI-PRODUCT-04 / 05 | `4b66613`, `fe25399` / `71c2cdd` | On the source |
| MI-PRODUCT-06 | `53152f3` and the docs commit that adds this file | On the source |
| Verified tutor and encryption (MI-AI-15 to 24) | `b2c6ddc` | **Excluded.** 18 commits not in the source. |
| Codex MI-AI-25 durability | `10a537a` | **Excluded.** 19 commits; another session's work. |
| Codex MI-AI-14 spike | `4300876` | **Excluded.** 4 commits. |

The commit-by-commit manifest for `5f21fa2..1961bd4` is in MI-PRODUCT-03 §1 and still holds. It adds:

| Commit | Content | Class |
|---|---|---|
| `62f3a54` | Developer-only curriculum candidate viewer (`lib/dev/curriculum_candidates/`, 10 files; tests in `test/dev/`) | Developer-only, gated |
| `4b66613` | Viewer wired into the product01 build. Gradle guards extended to `MI_CURR_*` defines. App-private archive delivery script (`tool/mi_product04/deliver_candidate_archive.sh`). | Developer-only, gated |
| `fe25399`, `71c2cdd` | MI-PRODUCT-04 readiness report, MI-PRODUCT-05 Pixel acceptance | Docs |
| `53152f3` | OB-1 to OB-3 fixes: 7 product files and 2 test files (QA report §6) | **Product** |
| MI-06 docs commit (follows `53152f3`) | This file and `docs/qa/MI_PRODUCT_06_POLISH_ACCEPTANCE.md` | Docs |

## 2. What would ship to learners, and what stays developer-only

**Product changes (reach every build):**

- Layout repairs (MI-PRODUCT-01) and UX corrections (MI-PRODUCT-03).
- MI-INT learner polish, the `lucide_icons_flutter` migration, and the Settings toggle ink fix.
- MI-06: the stage shown on Profile and Curriculum Settings, stage preload at bootstrap, the Home subtitle, and fuel-card semantics.
- The GCSE lesson framework. Draft lessons are hidden under `ENV=prod`.

**Developer-only, present in source but off in production:**

| Feature | Gate | Production-inappropriate because |
|---|---|---|
| 3D Flight Path Lab + flight maths challenges | `BuildFlags.flightPath3dDevEntry` = `FLIGHT_PATH_3D_PROTOTYPE && !kReleaseMode`; GPU manifest flag only in the `flightPath3dGpu` variant | L-1 open; challenges labelled "Not learner content" |
| Curriculum candidate viewer | `BuildFlags.curriculumCandidateViewer` = `MI_CURR_CANDIDATE_VIEWER && !kReleaseMode`. Gradle refuses any `MI_CURR_*` define without `miProduct01=true`. | Shows unreviewed candidate content; reads an app-private archive that is not an asset |
| `.product01` identity | Gradle property `miProduct01=true`. Refuses release tasks. | Isolated test identity |
| GCSE C1D UAT entry | Separate `lib/uat/gcse_c1d/main_gcse_c1d_uat.dart` target | UAT only |
| Archive delivery script | `tool/`, never bundled | Developer tooling |

The gates are verified by the suite (QA report §4–5): Run A without defines and Run B with the product01 defines. A release-mode build check is still required before merge (§5 step 4).

**Release payload carried anyway (R-3).** The `flutter_scene` code and `flutter_scene_generated/` assets compile into release builds even though the lab is unreachable. The viewer's Dart code is also compiled in but is unreachable when the flag is off.

## 3. Dependencies and SDK

| Item | Requirement |
|---|---|
| Flutter | **3.47.7** (source of truth `/d/AI/Tools/flutter_windows_3.47.7-stable`). `flutter_scene` needs ≥ 3.47. The mainline is still on the older SDK, so this is the R-1 owner decision. |
| `flutter_scene` / `scene` | Git dependency pinned at `855a0d5` (github.com/bdero/flutter_scene). **Not upgraded** in MI-06. Mirror or vendor it before any public release (R-2). |
| `lucide_icons_flutter` | 3.1.24, replacing `lucide_icons` |
| `flutter_shared_models` | Path dependency `../../../packages/flutter_shared_models`, outside the repository. CI and a clean clone need the monorepo layout. |
| Android | `android/gradle.properties` migrator flags (`builtInKotlin=false`, `newDsl=false`) are committed (R-4). Builds need `JAVA_HOME` = the Android Studio JBR. |
| MI-06 | **No new dependency.** No pubspec, Gradle or L-1 budget change. |

## 4. Conflicts with the protected checkout (read-only analysis)

The protected checkout has 24 dirty entries. Fingerprint `6ffe17451c970287`, unchanged before and after MI-06.

| Overlap with `5f21fa2..source` | Status |
|---|---|
| `analysis_options.yaml` | Byte-identical to the source (blob `b94cbd8`). No conflict. |
| `lib/screens/settings/parent_teacher_tools_screen.dart` | **Real conflict**: the WIP has an alternative fix for the same defect. Resolution as in MI-PRODUCT-03 §3: the source version wins, and the WIP's reading-width cap is a separate owner decision. |
| MI-06's 9 files | **No overlap** with the 24 WIP entries. `git diff --name-only` was intersected with the protected `git status` list. |

The other 20 WIP files conflict only with the 81 mainline commits the WIP has never seen, whether or not this merge happens. They mainly concern l10n, practice topic mapping, recall, visual maths and the retag tool. Generated `app_localizations_*.dart` files must be regenerated, never hand-merged.

## 5. Reversible, non-destructive integration plan (for the owner after approval; **not executed**)

Each step either only reads or creates a new ref. Nothing is force-pushed, and the protected checkout's files are never touched by a tool.

1. **Freeze.**
   - `git rev-parse integration/mi-product-01 origin/feature/math-intelligence-v2` and record both.
   - `sha256sum -c` on `qa_evidence_private/MI_PRODUCT_01` to `MI_PRODUCT_06`.
   - Re-compute the protected fingerprint and confirm `6ffe17451c970287`.
2. **Preserve the protected WIP before anything else** (owner, in the protected checkout):
   - `git stash push --include-untracked -m wip-pre-mi-merge` followed by `git stash apply`, or a commit on a new branch `wip/fmiv2-5f49c50-<date>`;
   - then confirm the fingerprint is unchanged.
   - The WIP must exist in at least one Git object before any branch update.
3. **Fetch only:** `git fetch origin`.
   - If `origin/feature/math-intelligence-v2` ≠ `5f21fa2`, **stop**. Re-plan as a true merge in a **new throwaway worktree** (`git worktree add ../umt_mi06_merge origin/feature/math-intelligence-v2`), never in the protected checkout.
4. **Verify in a clean worktree** at the source tip, on Flutter 3.47.7:
   - `flutter pub get`, then `git status` must stay clean;
   - `flutter analyze`;
   - the full `flutter test`;
   - the gating tests with the product01 defines;
   - `build_release.ps1` (production release gate);
   - a release APK checked with `scripts/check_flutter_gpu_apk.py` for the absence of the GPU manifest flag. The 3D route and the viewer are compiled out of reach by `!kReleaseMode` in `BuildFlags`; confirm this with the gating tests and a manual check of the release build's Profile and Math Studio menus;
   - record the release APK size (R-3).
5. **Rollback anchors:**
   - `git tag pre-mi-product-merge-5f21fa2 5f21fa2`;
   - `git branch backup/mi-product-01-<sha> integration/mi-product-01`.
   - Pushing the tags is part of the authorised merge, not of this milestone.
6. **PR** `integration/mi-product-01` → `feature/math-intelligence-v2`, with this document and the MI-03 plan as the description.
   - Recommended strategy: a **merge commit (`--no-ff`)** rather than a fast-forward. The whole integration can then be undone with one `git revert -m 1 <merge>`, without rewriting history.
   - CI must be green and the owner reviews the PR.
7. **After the merge (owner only):**
   - update the protected checkout's branch only after step 2;
   - rebase `wip/…` onto the new mainline in a separate worktree;
   - resolve `parent_teacher_tools_screen.dart` per §4;
   - run `flutter gen-l10n` after ARB merges.
8. **Device follow-up** on a rebuilt developer APK:
   - Pixel re-check of OB-1 to OB-3;
   - Lenovo tablet layout;
   - human TalkBack pass.

**Rollback:**

| Stage | Action |
|---|---|
| Before the PR merges | Close the PR. Nothing changed on the remote. |
| After the merge | `git revert -m 1 <merge-commit>` in a new PR. The tag `pre-mi-product-merge-5f21fa2` marks the previous state. The source branch and backup branch are untouched. |
| Protected WIP | Recover it from the stash or the `wip/` branch made in step 2. |

## 6. Outstanding blockers carried by the merge

| ID | Item | State |
|---|---|---|
| R-1 | SDK switch to Flutter 3.47.7 | Owner decision required |
| R-2 | Pinned `flutter_scene` git dependency | Mirror or vendor before public release. Not upgraded. |
| R-3 | 3D payload in release builds | Measure in step 4 |
| R-4 | Gradle migrator flags | Revisit at the AGP/Kotlin upgrade |
| R-5 | Protected WIP divergence (81 commits, one real conflict) | §4, §5 steps 2 and 7 |
| R-6 | A regressed gate would expose developer features | Gating tests plus the release APK check |
| L-1 | 3D lab GPU memory | **OPEN WITH CHARACTERISATION.** The 150/120 MB developer budgets are unchanged and not waived. The lab is unreachable in release. |
| E | Educational content | GCSE Counting educator sign-off (E-items, AI-draft blocker B-2) is outstanding. Curriculum candidates are unreviewed. **No approval is assumed.** |
| T | Verified tutor and encryption (MI-AI-15 to 24, MI-AI-25) | **Excluded** from this merge and from learner navigation. R-2 (freshness) is open on that branch. Learner-facing NO-GO. |
| A | Tablet and TalkBack acceptance of the integrated product | NOT TESTED on hardware (QA report §7) |
| OB-4 | Continue Learning bar spoken as a fixed "35%" | Open, out of scope |

## 7. Recommendation

| Decision | Outcome |
|---|---|
| Developer-only Math Intelligence (`integration/mi-product-01` with MI-06) | **CONDITIONAL GO.** Host suite and analyzer are green and the developer gates are verified. Device re-check of OB-1 to OB-3 is pending. |
| Mainline merge into `feature/math-intelligence-v2` | **Requires separate authorisation:** R-1 approval, §5 steps 1–5, and PR review. **Not executed.** |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |
