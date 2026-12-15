# MI-PRODUCT-03: selective merge plan

| Item | Value |
|---|---|
| Date | 2026-12-15 |
| Status | **Proposal only. No mainline merge, push or protected-checkout change was made.** |
| Source branch | `integration/mi-product-01` (worktree `unified_math_tutor_product01`). Tip is the MI-PRODUCT-03 commit that adds this plan. |
| Proposed target | `feature/math-intelligence-v2` on `origin`, at `5f21fa2` (PR #14) as of the last local fetch (no fetch was run for this plan) |
| Relation | `5f21fa2` is an ancestor of the source. The source is 49 commits (before MI-PRODUCT-03) ahead and 0 behind, so the merge is a **fast-forward**: 197 files, +23,196 / −242 at `fd49408`. |
| Not a target | `origin/main` (`bd513c6`, "Initial commit") shares no history with this lineage. Earlier PRs (#5–#14) went to `feature/math-intelligence-v2`. |
| Toolchain | Flutter 3.47.7 (required, see R-1) |
| Recommendation | **Controlled merge: CONDITIONAL GO**, subject to separate owner approval and the gates in §6. Educational acceptance and public release: **NO-GO**. |

## 1. Integration manifest (source-accurate)

These are the commits in `5f21fa2..integration/mi-product-01`, grouped by workstream. Each hash is an exact commit on the branch.

### 1.1 GCSE Counting lineage (C1A–C1G). Teaching foundation, content disabled

| Commit | Content |
|---|---|
| `39e2898` | Lesson foundation for teaching only (docs) |
| `9e5e217` | Draft original counting lesson content (**disabled**) |
| `ba05744` | Accessible teaching components and recap finish |
| `23d3489` | Isolated UAT assembly (`lib/uat/gcse_c1d/`; disabled in production) |
| `b8b7c0e` | Primary-button contrast and isolated UAT acceptance |
| `53c9653`, `2dfb1d4`, `c9a8449` | C1E Pixel appendix and TalkBack re-walk (records F-DEV-2) |
| `26ca317` | C1G order and equal-likelihood teaching corrections |
| `2196ba6` | Merge commit that brings the lineage into product01 (gated; draft content disabled) |

Gate: lesson availability policy (`test/lesson_availability_policy_test.dart`, `test/lesson_availability_routes_test.dart`). Draft lessons are hidden under `ENV=prod`.

### 1.2 Accepted MI-INT UI and navigation changes (MI-INT-01C to 01F)

| Commit | Content |
|---|---|
| `fc23283` | `lucide_icons` 0.257.0 → `lucide_icons_flutter` 3.1.24 (dependency migration) |
| `e07e66e` | Settings toggle rows paint ink on a Material |
| `830a27d` | Locked Learning Analytics card sized to its content |
| `efd73fc` | Fractions of a Set: 200% landscape test |
| `2f207fc` | Learner polish O-1..O-5 (MI-INT-01D observations) |
| `97e4fac`, `8e9caa5`, `a6b9cdb` | 01C/01D/01F reports (Pixel acceptance) |

### 1.3 Flutter 3.47.7 and the developer-only 3D Flight Path Lab (MI-INT-02 to 02J)

| Commit | Content |
|---|---|
| `52d6179` | Adopt Flutter 3.47.7 |
| `3aeae18`, `a844f6d` | `flutter_scene` prototype and 3.47.7 compatibility gate (pinned git dependency) |
| `cb50d11` | 3D lab integration checks |
| `afe459a` | Developer-only entry (MI-INT-02C) |
| `dbb9c0f` | Scoped Flutter GPU opt-in and complete 2D fallback (02E) |
| `94c1390` | Mirrored-bearing fix (02F, D-3) |
| `b0e6831`, `6809c82` | Compass annotation layer; start marker on the start tile (02H) |
| `c28d5b2` … `1d07776` | 02 to 02J reports, owner decisions, L-1 measurement plans and audit (docs only) |

### 1.4 MI-PRODUCT-01: layout fixes, flight-math controls, isolated identity

| Commit | Content |
|---|---|
| `8077a35` | Layout repairs (2×, landscape, keyboard; AdaptiveFooterLayout, privacy header, tutor chips, parent-tools card); developer-only flight maths challenges A/B; opt-in `.product01` identity in `android/app/build.gradle.kts` |
| `948dc71` | Consolidation report, layout acceptance, flight-maths acceptance plan |
| `fd49408` | MI-PRODUCT-02 Pixel 6a acceptance (11/12 PASS, developer GO) |

### 1.5 MI-PRODUCT-03: UX corrections (this milestone)

The fixes for findings O-1 to O-4 are in the commit that adds this file. See `docs/qa/MI_PRODUCT_03_UX_REPAIR_ACCEPTANCE.md`.

- `lib/features/flight_path_3d/flight_math_challenges_panel.dart`: O-2, O-3, O-4.
- `lib/screens/home/home_shell.dart`: O-1.
- `lib/services/streak_service.dart`: a test-only clock seam.
- Two new test files.

### 1.6 Developer-only feature gates (must stay off in production)

| Gate | Definition | Verified by |
|---|---|---|
| 3D lab route and entry | `BuildFlags.flightPath3dDevEntry` = `FLIGHT_PATH_3D_PROTOTYPE && !kReleaseMode` (`lib/core/config/build_flags.dart`) | `test/mi_product01_gating_test.dart`, `test/flight_path_3d/flight_path_3d_dev_entry_test.dart` |
| Flutter GPU manifest flag | Merged only into debug/profile variants built with the prototype flag | `test/flight_path_3d/flutter_gpu_manifest_isolation_test.dart`, `scripts/check_flutter_gpu_apk.py` |
| Flight maths challenges | Rendered only inside the developer 3D lab screen | gating test above |
| `.product01` identity | Gradle property `miProduct01=true`. It refuses release tasks and any dart-defines other than `ENV=prod` plus `FLIGHT_PATH_3D_PROTOTYPE=true`. | `build.gradle.kts` guards |
| GCSE draft lessons | Hidden under `ENV=prod`; UAT only through the separate `lib/uat/gcse_c1d/main_gcse_c1d_uat.dart` entry | lesson availability tests |

### 1.7 Not in this merge

| Work | Location | Status |
|---|---|---|
| Verified tutor (MI-AI-15 to 24) | `unified_math_tutor_mi_ai15` at `b2c6ddc` (18 commits not in product01) | **Not merged.** Learner-facing activation NO-GO; R-2 open. |
| Codex MI-AI-14 spike | Codex worktree at `4300876` (4 commits) | Not merged |
| Codex MI-AI-25 durability | Codex worktree at `10a537a` (19 commits) | Not merged (another session's work) |
| Protected checkout WIP | `unified_math_tutor` on local `feature/math-intelligence-v2` at `5f49c50`, 24 uncommitted entries | Not merged (owner WIP; see §3) |
| Cockpit Math | Separate repository (`5d3a134`) | Not applicable |

## 2. Open limitations carried by the merge

| Item | State |
|---|---|
| L-1 GPU memory (3D lab) | **OPEN WITH CHARACTERISATION.** The provisional 150/120 MB limits are unchanged and not waived. Only developer builds can reach the lab. |
| Educational approvals | GCSE Counting educator sign-off (E-items, AI-draft blocker B-2) is **outstanding**. The flight challenges are labelled "Not learner content". Nothing is approved by this merge. |
| C1E F-DEV-2 | TalkBack could not scroll Learn (GCSE UAT). Recorded, not fixed here. |
| Tablet acceptance | Not performed on a device. Host layout only. |
| Complete accessibility (TalkBack) for product01 | Not performed |

## 3. Protected original checkout (inspected read-only)

Only `git status`, `git diff`, `git hash-object` and file reads were run. Nothing was modified, cleaned, reset, rebased or merged.

- It is on **local** `feature/math-intelligence-v2` at `5f49c50` (2026-11-07). That is **81 commits behind** `origin/feature/math-intelligence-v2` (`5f21fa2`) and 130 behind product01.
- It has 24 uncommitted entries:
  - 22 modified tracked files (ARB, generated l10n, recall browse, parent tools, visual-maths scaffold, practice topic mapping, retag tool, Gradle wrapper, `analysis_options.yaml`);
  - 2 untracked tests.
  - Fingerprint `6ffe17451c970287`, unchanged.
- **Overlap with this merge** (files changed in `5f21fa2..product01` that are also dirty there):

| File | Finding | Proposed resolution |
|---|---|---|
| `analysis_options.yaml` | The WIP change is byte-identical to product01's (blob `b94cbd8`) | No conflict. Take either. |
| `lib/screens/settings/parent_teacher_tools_screen.dart` | The WIP is an **alternative fix for the same defect** (locked Learning Analytics card stretching), via a `_ReadingWidth` / `_LockedState` wrapper. product01 already carries the reviewed fix (`830a27d`, adjusted in `2f207fc` and `8077a35`). | Keep product01's version as the merge result. The owner decides whether the WIP's extra design rules (below) should follow as a separate reviewed change. |

**WIP test run against product01 (read-only check).** I copied the WIP's untracked `test/learning_analytics_responsive_layout_test.dart` into product01 temporarily, ran it on Flutter 3.47.7, and deleted it. Nothing was committed and the protected checkout was untouched. Result: **13 pass, 28 fail**. The failures are not overflows or crashes:

- 16 look up widget keys that exist only in the WIP implementation (`learningAnalyticsLockedCard`, `learningAnalyticsLockedScroll`).
- 4 assert a WIP design rule that product01 does not have: the PIN field capped at a 680 px reading width on wide viewports. product01 renders it 883 px wide.
- 8 are centring and scroll checks that depend on the same WIP-only keyed wrapper.

The WIP is therefore **not purely superseded**. It adds a reading-width cap and centring. Porting them would be a design decision for the owner, made after the merge and on its own branch, with this test adapted to product01's keys.

- The other 20 dirty files fall in the 81 commits between `5f49c50` and `origin` (l10n, practice mapping, recall, visual maths, retag tool, `untranslated_messages.txt`). They are a WIP-versus-mainline question that exists **regardless of this merge**: the WIP must be rebased onto the current mainline before it can land.

## 4. Proposed execution (for the owner to run after approval; not executed)

1. **Freeze the evidence.** Record `git rev-parse integration/mi-product-01` and re-run `sha256sum -c` on the MI_PRODUCT_01, 02 and 03 evidence.
2. **Fetch, without merging:** `git fetch origin`. If `origin/feature/math-intelligence-v2` moved past `5f21fa2`, stop. Re-plan as a true merge in a **new throwaway worktree** and resolve conflicts there, never in the protected checkout.
3. **Gate the toolchain switch (R-1)** before anything lands. The owner explicitly approves Flutter 3.47.7 as the mainline SDK.
4. **Verify in a clean worktree** at the source tip:
   - `flutter pub get` (then revert any migrator edits it makes, unless they are already committed);
   - `flutter analyze`;
   - the full `flutter test`;
   - the production release gate wrapper (`build_release.ps1`), following its documented procedure (`docs/qa/PRODUCTION_RELEASE_GATE_ACCEPTANCE.md`);
   - a release-mode build check that the GPU manifest flag and the 3D route are absent (`scripts/check_flutter_gpu_apk.py`).
5. **Open a PR** `integration/mi-product-01` → `feature/math-intelligence-v2`, with this plan as the description and a fast-forward or merge-commit strategy the owner chooses. CI must be green, and the owner reviews it.
6. **After the merge, protected checkout (owner only):**
   - commit the 24-entry WIP to a `wip/` branch first, so nothing is lost;
   - then update the local branch;
   - then rebase the WIP branch and resolve `parent_teacher_tools_screen.dart` per §3;
   - regenerate l10n with `flutter gen-l10n` after any ARB merge, rather than hand-merging the generated `app_localizations_*.dart`.
7. **Device follow-up:** a short Pixel 6a re-check of O-2 and O-3 on a rebuilt developer APK (see the QA report §6), before claiming device closure of those findings.

## 5. Conflict-resolution rules

- **Generated localisation files:** never hand-merge `lib/l10n/app_localizations*.dart` or `untranslated_messages.txt`. Merge the ARB sources, then regenerate.
- **`pubspec.lock`:** take the source branch's version, then run `flutter pub get` on 3.47.7 and review the diff.
- **Migrator edits** (`android/gradle.properties` `builtInKotlin`/`newDsl`, `analysis_options.yaml`) are already committed on the source. Do not let a local `pub get` add duplicates.
- **Parent tools:** product01's version wins unless the WIP test shows a regression (§3).
- **Do not merge** the MI-AI tutor branches, Codex worktrees or Cockpit changes as part of this PR.

## 6. Mainline merge risks

| ID | Risk | Severity | Mitigation |
|---|---|---|---|
| R-1 | **SDK switch.** `flutter_scene` needs Flutter ≥ 3.47, so the whole app moves to 3.47.7. MI-SDK-01 recommended NO-GO on switching until the Pixel icon, Settings and TalkBack checks and the Gradle/AGP/Kotlin upgrade were done. R1 vc3 (3.47.7, 3D off) has since passed Pixel acceptance (MI-INT-02B/02G). | High | Explicit owner decision; CI toolchain updated together with the merge |
| R-2 | **Pinned git dependency** `flutter_scene` / `scene` at `855a0d5` (GitHub). Builds depend on that repository staying reachable. | Medium | Vendor or mirror the pinned commit before a public release |
| R-3 | **Release payload.** `flutter_scene_generated/` assets and the `flutter_scene` code ship in release builds even though the 3D route is disabled. MI-INT-02 recorded the size impact. | Medium | Measure the release APK size in step 4; consider conditional assets later |
| R-4 | **Gradle migrator flags** (`android.builtInKotlin=false`, `android.newDsl=false`) | Low–medium | Owner awareness; revisit during the AGP/Kotlin upgrade |
| R-5 | **Protected WIP divergence** (81 commits stale; a real conflict in parent tools) | Medium | §3 and §4 step 6; WIP preserved on a branch first |
| R-6 | **Developer gates regress** and expose the 3D lab or draft lessons | High if it occurs | Gating tests in the suite; release APK manifest check in step 4 |
| R-7 | **L-1 memory** remains open | Medium (developer-only) | Lab unreachable in release; not waived |
| R-8 | **Educational approvals** are outstanding | Blocks learner release | No content approval is implied by the merge |
| R-9 | O-2 and O-3 fixes are **host-verified only** | Low | Pixel re-check (step 7) |

## 7. Recommendation

| Decision | Outcome |
|---|---|
| Developer-only integrated product (`integration/mi-product-01` with MI-PRODUCT-03) | **CONDITIONAL GO.** Host suite and analyzer green (QA report); developer gates verified. |
| Controlled merge into `feature/math-intelligence-v2` | **CONDITIONAL GO, requires separate owner approval** of R-1 (SDK switch), plus step 4's clean-worktree verification and PR review. **Not executed.** |
| Educational acceptance | **NO-GO** |
| Learner-facing verified tutor | **NO-GO** (not part of this merge) |
| Public 3D lab | **NO-GO** |
| Public release | **NO-GO** |
