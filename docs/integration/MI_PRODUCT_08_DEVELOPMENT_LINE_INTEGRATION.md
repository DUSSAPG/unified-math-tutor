# MI-PRODUCT-08: controlled development-line integration

| Item | Value |
|---|---|
| Date | 2026-12-16 |
| Status | **Integrated locally.** The tested product is consolidated on the new local branch `integration/mi-product-08-dev` in a clean worktree. **Nothing was pushed. No PR was created.** No device was accessed and no APK was installed. The protected checkout is byte-identical (§3). |
| Source | `integration/mi-product-01` @ `113ce4ac62186a7e0ab0f784950f555bf391a8df` (MI-PRODUCT-07 head, local only) |
| Target | `feature/math-intelligence-v2`. Remote head `5f21fa25568b4517b08e05b1a313bc40e7c848bb` (PR #14), read with `git ls-remote`. No `git fetch` was run. |
| Operation | **Fast-forward** of a new branch from `5f21fa2` to `113ce4a`: 57 commits, 237 files, +30,493 / −285. There is no conflict, so no merge commit was created. |
| Recommendation | Remote push and PR: **GO for the owner to authorise**, conditions in §12. Educational acceptance: **NO-GO.** Public release: **NO-GO.** |

## 1. Preflight (Phase 1)

| Check | Result |
|---|---|
| Source branch | `integration/mi-product-01` = `113ce4a`, worktree `unified_math_tutor_product01`, 0 dirty entries |
| Remote target | `refs/heads/feature/math-intelligence-v2` = `5f21fa2` (unchanged since MI-03/06/07). `refs/heads/main` = `bd513c6`, an unrelated "Initial commit", so not a target. |
| Local tracking ref | `origin/feature/math-intelligence-v2` = `5f21fa2`, which agrees with the remote |
| Relationship | `5f21fa2` is an ancestor of `113ce4a`: **57 ahead, 0 behind** (MI-07's 56 plus its own report commit) |
| Protected checkout | `D:/AI/Quantumlab/apps/edex/unified_math_tutor`, local `feature/math-intelligence-v2` @ `5f49c50`, 24 entries (22 modified + 2 untracked), fingerprint **`6ffe17451c970287`** (expected value) |
| Prior integration? | **None.** Only `integration/mi-product-01` contains `113ce4a` or `2084be5`. No `*product-08*` or `dev-integration` branch or tag existed. |
| Worktrees | 63 registered. All excluded lines are at their recorded commits: `mi_ai15` `b2c6ddc`, Codex `mi-ai-14` `4300876`, Codex `mi-ai-25` `10a537a`, `flight3d` `ba92754`, `int02` `1d07776`. None was modified. |
| Evidence hashes | `sha256sum -c` over **all 29 sealed evidence sets** in `qa_evidence_private` (MI-AI-15…24, MI-CURR-04, MI-INT-02E_R2…02I, MI-PRODUCT-01…07, MI-3D-ENGINE-01): **0 failures; listed = present for every set.** The 11 older folders without a `SHA256SUMS` were never sealed, so they cannot be hash-verified; MI-08 did not write to them. |

The protected checkout could be preserved without modification, so the STOP condition did not arise.

## 2. Branch and worktree topology

```
origin/feature/math-intelligence-v2  5f21fa2 ──(57 commits, ff)──► 113ce4a  integration/mi-product-01        (MI-01..07, local)
                                                                   └─► + MI-08 report  integration/mi-product-08-dev (local, NEW)
local feature/math-intelligence-v2    5f49c50 (ancestor of 5f21fa2; protected checkout, untouched)
                                       └─► 4f7d9f4  wip/fmiv2-5f49c50-20261216 (local, NEW; WIP preservation)
tag pre-mi-product-08-5f21fa2 → 5f21fa2 (local, NEW; rollback anchor)
```

| New ref or worktree | Path | Purpose |
|---|---|---|
| `wip/fmiv2-5f49c50-20261216` @ `4f7d9f4` | `D:/AI/Quantumlab/apps/edex/unified_math_tutor_wip_5f49c50_20261216` | Byte-exact preservation of the protected checkout's WIP |
| `integration/mi-product-08-dev` | `D:/AI/Quantumlab/apps/edex/unified_math_tutor_product08` | Clean development integration |
| tag `pre-mi-product-08-5f21fa2` | — | Rollback anchor at the old remote head |

Both worktrees were created with `git -c core.autocrlf=false`. The system Git config has `autocrlf=true`, which would produce CRLF checkouts and break source-reading tests (the MI-PRODUCT-01 gotcha). No Git config was changed.

## 3. Preservation of the protected work (Phase 2)

The protected checkout was **not** stashed, reset, checked out, cleaned or rewritten. Its files were only read.

1. Recorded the SHA-256 of the 24 pending files (22 modified + 2 untracked) in the protected checkout.
2. `git worktree add` (with `autocrlf=false`) created a new worktree on a new branch `wip/fmiv2-5f49c50-20261216` at `5f49c50`, the protected HEAD.
3. Copied the 24 files byte-for-byte (`cp -p`) and committed them **with filters disabled** as `4f7d9f4`. The repository's own blobs already contain CRLF, and some WIP files mix line endings (`untranslated_messages.txt`). Committing raw bytes is the only way the preserved blobs can equal the originals exactly.
4. Verification:
   - for every file, `git hash-object --no-filters <protected file>` equals the committed blob: **24 of 24 identical**;
   - the wip worktree status is clean.
5. Re-checked the protected checkout:
   - the raw SHA-256 list matches the one taken before (`cmp` identical);
   - fingerprint **`6ffe17451c970287`**, HEAD `5f49c50`, 24 entries.

Before and after lists and the blob-identity table are in the sealed evidence (§11).

Caveat: `4f7d9f4` preserves the WIP. It is **not** reviewed, is not part of the integration, and must not be merged as is. Its divergence and the one real conflict are covered in §6.

## 4. Integration operation (Phase 3)

```
git -c core.autocrlf=false worktree add -b integration/mi-product-08-dev ../unified_math_tutor_product08 5f21fa2
git -c core.autocrlf=false merge --ff-only integration/mi-product-01      # 5f21fa2 → 113ce4a
git tag pre-mi-product-08-5f21fa2 5f21fa2
```

- **Why fast-forward:** the target is a strict ancestor of the source, so a fast-forward is the smallest auditable operation the topology supports. No merge commit or conflict was manufactured.
- **Tree identity:** after the fast-forward the tree is identical to `integration/mi-product-01` (`git diff --quiet` = 0), which is the tree that passed MI-06 host testing and MI-07 device testing.
- **Merge commits:** the range contains one merge commit, `2196ba6`, the GCSE Counting C1A–C1G lineage (gated). It was already accepted in MI-03.
- **Reversible PR option:** the owner may still use a `--no-ff` merge commit when merging the PR, so that one `git revert -m 1` undoes it (§10). That choice belongs to the PR step, not to this local integration.

### Preserved (all in the range and verified by tests, §8)

| Line | Evidence |
|---|---|
| MI-INT UI repairs 01C–01F | navigation, layout and overflow suites |
| GCSE Counting C1A–C1G (draft content disabled) | 214 GCSE tests |
| MI-PRODUCT-01…07, including the MI-06 polish | gating, polish, practice journey, overflow matrices |
| Developer-only airplane gate (`FLIGHT_PATH_3D_PROTOTYPE && !kReleaseMode`) | gating and flight suites, runs A and B |
| Developer-only curriculum viewer (`MI_CURR_CANDIDATE_VIEWER && !kReleaseMode`) | `test/dev/`, runs A and B |
| Navigation and learner-progress safeguards | 160 navigation, navigator-key and progress tests |

### Excluded (verified)

| Excluded | Check |
|---|---|
| Verified-tutor and security branches `b2c6ddc`, `10a537a`, `4300876` | `merge-base --is-ancestor`: **not ancestors**. `pubspec.yaml`/`.lock` have no `mi_verified_tutor`, secure-storage or encryption dependency. The only matching `lib` file is `lib/dev/verified_practice/verified_practice_boundary.dart`: the MI-01 developer-only interface, which links nothing. A gating test asserts that "no lib file imports the boundary or the tutor package". |
| Flight-3D spike `ba92754` | Not an ancestor |
| Protected WIP `4f7d9f4` | Not an ancestor |
| Unapproved curriculum activation | The candidate archive is outside `assets` (gating test). The default debug APK contains no candidate, `mi_curr` or `dev_content` entry. All 60 items remain educator-pending (§8). |
| Production authentication changes | None in the range. `tutor_screen.dart` changed only for the `lucide_icons_flutter` swap and an overflow fix. |

### Changed files (`5f21fa2..113ce4a`)

237 files: **178 added, 59 modified**, 0 deleted. The largest areas are `test/`, `docs/integration`, `lib/screens`, the GCSE C1E Pixel evidence, `test/flight_path_3d`, `docs/learning_architecture`, `lib/features/flight_path_3d` and `lib/dev/curriculum_candidates`.

Build and SDK files changed:

- `pubspec.yaml` and `pubspec.lock`: Flutter ≥ 3.47, `flutter_scene` pin, `lucide_icons_flutter`;
- `android/app/build.gradle.kts`: product01 guard and source sets;
- `android/gradle.properties`: the Flutter migrator flags (R-4);
- two new manifest overlays, `flightPath3dGpu` and `miProduct01`;
- `analysis_options.yaml`.

The full list is reproducible with `git diff --name-status 5f21fa2 113ce4a`.

## 5. Flutter 3.47.7 adoption (Phase 4)

| Item | Value |
|---|---|
| Flutter | **3.47.7** stable, framework `abaf9c5237` (2026-10-08), engine `d8a2d6c768` |
| Dart | **3.13.5** |
| Lockfile SDK constraint | `dart >=3.11.0 <4.0.0`, `flutter >=3.47.0` |
| `flutter pub get` | Clean. The lockfile is unchanged and the generated `lib/l10n/*.dart` are unchanged. The only side effect is the regenerated report `untranslated_messages.txt`, which was restored with `git checkout`, the same as every product01 build. |
| `flutter_scene` | git `855a0d530be3599c1c1ad09e019701999a0e683f`; `ref` = `resolved-ref`, also for `scene`. **Unchanged.** |
| Gradle wrapper | 8.14 |
| Android Gradle plugin | 8.11.1 |
| Kotlin Gradle plugin | 2.2.20. Gradle's embedded Kotlin is 2.0.21. |
| JDK | Android Studio JBR 21.0.9 |
| SDK and Java targets | compileSdk 36, targetSdk 36, minSdk 24, Java 17 |
| Migrator flags | `android.builtInKotlin=false`, `android.newDsl=false` (R-4, unchanged) |
| Guard | `-PmiProduct01=false` fails at configuration with "miProduct01 must be omitted or exactly true" |
| Default debug build | `assembleDebug` with no product01 property and no defines, 107 s, exit 0. Package `com.quantumlab.mathtutor.gb` vc1 / 1.0.0, label "Math Intelligence", target 36. The APK has no candidate, `mi_curr` or `dev_content` entry; the 3D assets are present (R-3). SHA `c3db4373…a363`. **Deleted after inspection, never installed.** |

Without `-PmiProduct01=true`, every build on this line uses the **production package ID**. Developers must keep building device-test APKs only through the guarded product01 path (`gradlew -PmiProduct01=true`, never `flutter build apk`), so that no development build can replace or touch the production app.

The release build was **not run**: it requires `android/key.properties`, which this task must not copy, and the release wrapper `scripts/build_release.ps1` has no dry-run mode. The release-mode gate is covered on the host by the `!kReleaseMode` tests ("release builds can never enable the entry"). The real release-APK check (R-3/R-6) remains a PR precondition (§12).

## 6. Conflicts

**None in the integration.** The fast-forward applied without conflict.

The only known conflict is between the integrated line and the preserved **WIP**, and it is not part of this integration:

| File | Status |
|---|---|
| `lib/screens/settings/parent_teacher_tools_screen.dart` | Real conflict. The WIP has an alternative fix for the locked Learning Analytics card (`_ReadingWidth` / `_LockedState`, 680 px cap). The integrated line has the reviewed fix (`830a27d`, `2f207fc`, `8077a35`). Resolution when the WIP is rebased: keep the integrated version; the reading-width cap is a later owner decision. |
| `analysis_options.yaml` | Not a conflict: identical blob `b94cbd8` |

The other 22 WIP entries diverge only from the 81 mainline commits that the WIP predates. They do not touch MI-06 or MI-07 files.

## 7. New observations (Phase 6)

These are recorded and not fixed: the merge was not expanded into a redesign.

| ID | Observation | Cause (read only) | Fix before… |
|---|---|---|---|
| OB-4 | Home "Continue Learning" shows a fixed 35 % progress bar | Hard-coded `value: 0.35`, `lib/screens/home/home_shell.dart:1415` | **Before educational and public acceptance.** It shows learners false progress. It does not block wider accessibility or tablet acceptance. |
| OB-5 | Curriculum Settings stage chips expose no selected state to screen readers | The chips are bare `GestureDetector`s (`curriculum_settings_screen.dart:79`), with no `Semantics(selected:, button:)`, no focus and no keyboard or switch activation. The Practice chips do expose it. | **Before wider accessibility acceptance** (human TalkBack, A-2). A screen-reader user cannot tell or reliably change their stage. |
| OB-6 | The Key Stage card sits far below the app bar and is narrower than the Learning Mode card | The body is `Center` → `ConstrainedBox(maxWidth: 430)` → `SingleChildScrollView`, so short content centres vertically. The Key Stage `Wrap` sizes to its content inside a start-aligned `Column`. On the 1333 px Lenovo the screen is a narrow floating column. | **Before tablet acceptance** (A-1). It is cosmetic only: nothing clips or overflows on any audited viewport. |
| T-1 | `percentages_content_integrity_test.dart` "no selector or locale can serve any of the 538 audited inexact KS4 rows" **timed out at 30 s once** under full-suite parallel load (run 1). | It iterates every selector and locale over the 18,462-row KS4 pack. Alone the file passes in 29 s (13/13); full-suite run 2 passes. | Optional: give this test an explicit timeout in a separate change. It is not an assertion failure and it predates this work (same test in MI-06). |
| D-1 | A comment in `verified_practice_boundary.dart` cites `test/mi_product01_boundary_test.dart`, which does not exist | The enforcement lives in `mi_product01_gating_test.dart` (group "verified tutor boundary is not wired into the product") | Doc nit. Correct the comment in a later change. |

## 8. Test results (Phase 5)

All runs were in the clean integration worktree on Flutter 3.47.7, host only.

| Run | Result |
|---|---|
| `flutter analyze` | **No issues found** (106.8 s) |
| Full suite, run 1 | 5,921 pass, 8 skip, **1 fail**: the T-1 30 s timeout |
| T-1 file alone | 13 pass, 0 fail (29 s) |
| **Full suite, run 2** | **5,922 pass, 8 skip, 0 fail** (388 s). This equals MI-06's 5,922 / 8 / 0 on the identical tree. |
| Layout regressions: MI-01 overflow matrix and layout regression, MI-06 dark matrix, text-scaling sweeps, polish-audit sweep | **1,918 pass, 0 fail** |
| Curriculum viewer, parser, isolation and Gradle guards (`test/dev/`) | **99 pass, 6 skip, 0 fail** |
| GCSE Counting (`gcse_c1a…c1g`, 11 files) | **214 pass, 0 fail** |
| Airplane mathematics and 3D lab (`test/flight_path_3d/`, 16 files) | **221 pass, 2 skip, 0 fail** |
| Gating, MI-06 polish, MI-04 practice journey | **50 pass, 0 fail** |
| Navigation, navigator-key and progress (`*navigation*`, `*navigator_key*`, `*progress*`, streak, compact nav, nav visibility) | **160 pass, 0 fail** |
| **Run B**, product01 defines (`ENV=prod`, `FLIGHT_PATH_3D_PROTOTYPE=true`, `MI_CURR_CANDIDATE_VIEWER=true`, `MI_CURR_CANDIDATE_PACKAGE=<app-private path>`): gating, flight, `test/dev/`, polish, practice journey | **369 pass, 9 skip, 0 fail**, which equals MI-06 |

The skips are the existing, deliberate configuration-dependent skips; none is new.

**Curriculum candidates:**

- the archive `dev_content/mi_curr_03/candidate-package.zip` has SHA-256 `e9788bdf…17fe`, equal to the pinned constant and byte-identical to product01's copy;
- the parser tests assert 40 practice + 20 worked = **60 unique items**, every one mathematically verified and **every one educator-pending**;
- `EducatorReviewStatus` has only the value `pending`;
- the viewer shows "Educator review: pending for all 60".

## 9. Developer-only feature gates

| Gate | Definition | Default | Release |
|---|---|---|---|
| 3D flight lab and airplane challenges | `FLIGHT_PATH_3D_PROTOTYPE` (`lib/core/config/build_flags.dart:13`); entry = flag `&& !kReleaseMode` (line 23) | off | **cannot be enabled** (tested) |
| Curriculum candidate viewer | `MI_CURR_CANDIDATE_VIEWER` (line 37); entry = flag `&& !kReleaseMode` (line 39); package path `MI_CURR_CANDIDATE_PACKAGE` | off | **cannot be enabled** (tested) |
| Isolated product01 identity | Gradle property `miProduct01=true`, which selects package `…gb.product01` and its manifest overlay | omitted, giving the production ID | n/a (developer builds only) |
| GCSE Counting draft content | lesson availability gate | disabled | disabled |
| Verified tutor | not linked; boundary interface only | — | — |

## 10. Rollback

| Stage | Action |
|---|---|
| Now (local only) | Nothing on the remote changed. To discard: `git worktree remove ../unified_math_tutor_product08` and `git branch -D integration/mi-product-08-dev`. The source branch `integration/mi-product-01` is untouched. |
| After a push, before the PR merge | Close the PR and delete the remote branch. The target is unchanged. |
| After the PR merge (merge commit) | `git revert -m 1 <merge>` in a new PR. The tag `pre-mi-product-08-5f21fa2` marks the old head. |
| After the PR merge (fast-forward, if chosen) | `git revert --no-commit 5f21fa2..<head>` plus one commit in a new PR. Prefer the merge-commit option for a single revert point. |
| SDK | Reverting the range also reverts the Flutter ≥ 3.47 constraint. Developers then return to Flutter 3.41.2, deleting `build/unit_test_assets` on the switch. |
| WIP | Untouched in the protected checkout. A byte-exact copy is on `wip/fmiv2-5f49c50-20261216` (`4f7d9f4`). |

## 11. Evidence

`D:/AI/Quantumlab/apps/edex/qa_evidence_private/MI_PRODUCT_08/`, **15 files**, sealed with `SHA256SUMS` (verified). It contains no device serial and no signing material.

| Files | Content |
|---|---|
| `logs/` | Both full-suite logs, the 6 targeted-run logs, the default debug build log |
| `preservation/` | Protected before and after SHA-256 lists, the WIP file list, and `blob_identity.txt` (24 rows, 0 mismatches) |
| `SUMMARY.txt` | Key SHAs and versions |

## 12. Outstanding blockers and recommendation

| ID | Item | Status and effect |
|---|---|---|
| R-1 | Mainline SDK switch to Flutter 3.47.7 | **Adopted on the isolated development line** (this task). Applying it to the remote line needs the push and PR authorisation. Every developer and CI machine needs 3.47.7. |
| R-2 | `flutter_scene` git pin `855a0d5` | Unchanged. Mirror or vendor it **before public release**. |
| R-3 / R-6 | 3D payload and developer gates in a **real release build** | Host-tested only. Release build not run (signing material out of scope). **PR precondition:** an owner-run `build_release.ps1` or CI release build, `check_flutter_gpu_apk.py`, and a check of the release menus. |
| R-4 | Gradle migrator flags | Revisit at the AGP/Kotlin upgrade |
| R-5 | Protected WIP divergence (81 commits, 1 real conflict) | Preserved on `wip/…` (§3). Rebase there after the merge (§6). |
| L-1 | 3D GPU memory | **OPEN WITH CHARACTERISATION.** Budgets unchanged. Developer-only. |
| A-1 | Lenovo physical tablet acceptance, including OB-6 | **NOT TESTED** |
| A-2 | Human TalkBack acceptance, including OB-5 | **NOT TESTED** |
| A-4 | OB-4 fixed 35 % indicator | Open. Before educational and public acceptance. |
| T-1 / D-1 | Load-sensitive test timeout; stale comment | Minor, optional follow-up |
| E | GCSE Counting educator sign-off; 60 candidates educator-pending | Educational acceptance |
| T | Verified tutor and encryption (MI-AI-15…25) | **Excluded** |

| Decision | Outcome |
|---|---|
| Local development integration (`integration/mi-product-08-dev`) | **DONE / PASS.** Clean fast-forward; analyzer clean; full suite 5,922 / 8 / 0; all targeted categories pass; protected checkout byte-identical. |
| Remote push of the integration branch and PR to `feature/math-intelligence-v2` | **GO, subject to separate owner approval.** Conditions: (1) re-confirm with `ls-remote` that the target is still `5f21fa2`, otherwise re-plan as a true merge; (2) CI on Flutter 3.47.7 green; (3) the R-3/R-6 release-build check; (4) A-1/A-2 completed or explicitly accepted as open; (5) prefer a merge commit for one-step revert. |
| PR merge | Owner decision after review. Not authorised here. |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |
