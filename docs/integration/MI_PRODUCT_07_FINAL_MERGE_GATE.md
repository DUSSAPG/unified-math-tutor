# MI-PRODUCT-07: final merge gate

| Item | Value |
|---|---|
| Date | 2026-12-16 |
| Status | **Decision record only.** Nothing was merged or pushed, and the protected checkout was not modified. No `git fetch` was run. The remote was read with `git ls-remote`, which changes no local ref. |
| Builds on | `MI_PRODUCT_03_SELECTIVE_MERGE_PLAN.md` and `MI_PRODUCT_06_SELECTIVE_MERGE_READINESS.md`. Their manifests, conflict rules and risk register R-1 to R-6 still apply. This document updates the facts and gives the gate decision. |
| Source | `integration/mi-product-01` at `2084be5`, plus the MI-07 documentation commit. **Local only:** the branch does not exist on `origin`. |
| Target | `feature/math-intelligence-v2` |
| Recommendation | Development-line integration: **CONDITIONAL GO, subject to separate owner authorisation** (§5). Educational acceptance: **NO-GO.** Public release: **NO-GO.** |

## 1. Topology (re-verified 2026-12-16)

| Ref | Value | Source of the value |
|---|---|---|
| `origin/feature/math-intelligence-v2` | `5f21fa2` (PR #14) | `git ls-remote` (live) and the local tracking ref agree |
| `origin/main` | `bd513c6` "Initial commit" | `git ls-remote`. No merge-base with this lineage, so **not a target**. |
| `integration/mi-product-01` | `2084be5` | Local. Not on the remote. |
| Protected checkout: local `feature/math-intelligence-v2` | `5f49c50` + 24 uncommitted entries | Read-only. Fingerprint `6ffe17451c970287`, unchanged. |

| Relation | Result |
|---|---|
| `5f21fa2` is an ancestor of `2084be5` | Yes. **56 ahead, 0 behind.** 235 files, +30,248 / −285. The merge is **still a fast-forward**. |
| `5f49c50` is an ancestor of `2084be5` | Yes, 137 behind it. The protected branch is still 81 commits behind the remote. |
| Merge commits in the range | One: `2196ba6` (GCSE Counting C1A–C1G, gated) |
| Excluded lines | Verified tutor and encryption `b2c6ddc` (18 commits), Codex MI-AI-25 `10a537a` (19), Codex MI-AI-14 `4300876` (4), spike branch `ba92754`. **None is an ancestor.** All of those worktrees are clean and at the same commits as before. |

## 2. Accepted commits (`5f21fa2..2084be5`)

The commits up to `1961bd4` are listed in MI-PRODUCT-03 §1; `62f3a54`…`2084be5` are in MI-PRODUCT-06 §1. Acceptance evidence for each group:

| Group | Commits | Host | Device (Pixel 6a) |
|---|---|---|---|
| GCSE Counting C1A–C1G (gated; draft content disabled) | `39e2898`…`26ca317`, merge `2196ba6` | Lesson availability gate | C1E appendix; F-DEV-2 open |
| MI-INT UI repairs 01C–01F | `fc23283`, `e07e66e`, `830a27d`, `efd73fc`, `2f207fc` + reports | Full suite | 01D/01F PASS |
| Flutter 3.47.7 + developer 3D lab (MI-INT-02 to 02J) | `52d6179`, `3aeae18`, `a844f6d`, `cb50d11`, `afe459a`, `dbb9c0f`, `94c1390`, `b0e6831`, `6809c82` + docs | Full suite, GPU manifest checks | 02G/02H PASS; L-1 open |
| MI-PRODUCT-01 to 03 | `8077a35`, `948dc71`, `fd49408`, `1961bd4` | 696 + 18 layout cases | MI-02 11/12, MI-05 PASS |
| Curriculum viewer (developer-only) | `62f3a54`, `4b66613`, `fe25399` | Parser, isolation, Gradle guards | MI-05 PASS, MI-07 PASS |
| MI-PRODUCT-05 report | `71c2cdd` | — | — |
| MI-PRODUCT-06 polish | `53152f3`, `2084be5` | 5,922 / 8 skip / 0 fail; analyzer clean | **MI-07 PASS** |
| MI-PRODUCT-07 reports | the commit that adds this file | — | — |

## 3. The remaining protected-file conflict

Only two of the protected checkout's 24 dirty entries are also changed in `5f21fa2..2084be5`. This was re-computed today by intersecting the two file lists.

| File | Status |
|---|---|
| `analysis_options.yaml` | **Not a conflict.** The WIP blob equals the source blob (`b94cbd8`). |
| `lib/screens/settings/parent_teacher_tools_screen.dart` | **The one real conflict.** The WIP has an alternative fix for the locked Learning Analytics card: a `_ReadingWidth` / `_LockedState` wrapper with a 680 px reading-width cap. The source carries the reviewed fix (`830a27d`, `2f207fc`, `8077a35`). Resolution: keep the source version; the WIP's reading-width cap is a later owner decision on its own branch (MI-03 §3). |

The other 22 entries conflict only with the 81 mainline commits the WIP predates, whether or not this merge happens. They do not touch any MI-06 or MI-07 file.

## 4. Recommended clean-worktree integration procedure

This is for the owner, after separate authorisation. **None of it was executed.** No step touches the protected checkout's files, and no step stashes, resets or overwrites anything there.

1. **Preserve first** (owner, protected checkout). Save the 24-entry WIP as a commit on a **new** branch, for example `wip/fmiv2-5f49c50-<date>`, made from a **separate worktree**:
   - export it with `git -C <protected> diff > wip.patch` plus a copy of the 2 untracked tests;
   - apply it in a new worktree based on `5f49c50`;
   - commit it there.

   Afterwards the protected checkout is byte-identical (re-check fingerprint `6ffe17451c970287`).
2. **Freeze evidence:**
   - `sha256sum -c` on `MI_PRODUCT_01` … `MI_PRODUCT_07`;
   - record `git rev-parse integration/mi-product-01`;
   - `git ls-remote origin refs/heads/feature/math-intelligence-v2` must still be `5f21fa2`. If it has moved, stop and re-plan as a true merge.
3. **Clean worktree:** `git worktree add ../umt_merge_gate integration/mi-product-01`.
   - Use `-c core.autocrlf=false` if source-reading tests are sensitive to CRLF.
   - On Flutter 3.47.7 run `flutter pub get` (the tree must stay clean), `flutter analyze`, the full `flutter test`, the gating tests with the product01 defines, and `build_release.ps1`.
   - Build a release APK and check it with `scripts/check_flutter_gpu_apk.py` (no GPU flag). The 3D lab and viewer are unreachable through `!kReleaseMode`; confirm that on the release build's menus.
   - Record the release size (R-3).
4. **Rollback anchors:**
   - `git tag pre-mi-product-merge-5f21fa2 5f21fa2`;
   - `git branch backup/mi-product-01-<sha> integration/mi-product-01`.
5. **Publish for review** (needs push authorisation):
   - push `integration/mi-product-01`;
   - open a PR to `feature/math-intelligence-v2`;
   - use a **merge commit (`--no-ff`)**, so one `git revert -m 1` undoes it;
   - CI must be green and the owner reviews the PR.
6. **After the merge:**
   - rebase the `wip/` branch onto the new mainline in its own worktree;
   - resolve `parent_teacher_tools_screen.dart` per §3;
   - run `flutter gen-l10n` after any ARB merge; never hand-merge the generated files.

   Only then does the owner update the protected checkout.

**Rollback:**

| Stage | Action |
|---|---|
| Before the merge | Close the PR. Nothing has changed on the remote. |
| After the merge | `git revert -m 1 <merge>` in a new PR. The tag marks the old head. |
| WIP | Recover it from the `wip/` branch |

## 5. Remaining blockers and gate decision

| ID | Item | Blocks |
|---|---|---|
| R-1 | Mainline SDK switch to Flutter 3.47.7 | Merge: owner decision required |
| R-2 | `flutter_scene` git pin `855a0d5` (not upgraded) | Public release (mirror or vendor first) |
| R-3 | 3D payload in release builds | Measure in step 3 |
| R-4 | Gradle migrator flags | Revisit at the AGP/Kotlin upgrade |
| R-5 | Protected WIP divergence: 81 commits, 1 real conflict (§3) | Handled by §4 steps 1 and 6 |
| R-6 | Developer gates must stay off in release | Step 3 release check |
| L-1 | 3D GPU memory | **OPEN WITH CHARACTERISATION.** Budgets unchanged. Developer-only. |
| A-1 | Lenovo tablet physical acceptance | **NOT TESTED** (not connected) |
| A-2 | Human TalkBack for the integrated product (OB-3, V6) | **NOT TESTED** |
| A-3 | OB-5: Curriculum Settings chips have no selected state for screen readers | Accessibility follow-up |
| A-4 | OB-4 (Continue Learning fixed 35%), OB-6 (Settings card layout) | Polish follow-up |
| E | GCSE Counting educator sign-off; 60 curriculum candidates are educator-pending | Educational acceptance |
| T | Verified tutor and encryption (MI-AI-15 to 25) | **Excluded** from this merge and from learner navigation |

| Decision | Outcome |
|---|---|
| Developer-only Math Intelligence (product01 vc3) | **GO.** Device-verified on Pixel 6a (MI-07). |
| Development-line integration into `feature/math-intelligence-v2` | **CONDITIONAL GO.** Requires the owner's separate authorisation of R-1, push and PR, and §4 steps 1–5. The fast-forward relationship is intact and the only file conflict is understood. A-1/A-2 should be completed or explicitly accepted as open before the PR merges. |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |
