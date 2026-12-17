# MI-PRODUCT-12: Branch Protection and Final Development Merge Gate

| Item | Value |
|---|---|
| Date | 2026-12-17 |
| Repository | `DUSSAPG/unified-math-tutor` (public, user-owned, single collaborator with the admin role) |
| PR | #15, `integration/mi-product-10-pr` → `feature/math-intelligence-v2` |
| Source head when verified | `ab196a12502f8b56bffdbf9b3cab538e6b14d09f` (MI-PRODUCT-11B report) |
| Target head | `5f21fa25568b4517b08e05b1a313bc40e7c848bb` (unchanged since MI-PRODUCT-08) |
| PR state | Open, not merged, not draft, 65 commits, 65 ahead / 0 behind, merge base `5f21fa2` |
| Development-line merge | **GO, conditional** (§7) |
| Merge performed | **No.** PR #15 remains open and unmerged. |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

This milestone made no Pixel or tablet access, no APK build or installation, no protected-checkout change, no WIP push, no signing change, no educational activation and no deployment.

## 1. Phase 1: current state

| Check | Result |
|---|---|
| PR #15 open and unmerged | **Yes.** `state=open`, `merged=false`. Before protection, `mergeable_state=clean`. |
| Source SHA | `ab196a1` on the remote and in the local worktree. The worktree is clean. |
| Target SHA | `5f21fa2` |
| Accepted CI applies to the head | **Yes.** Run `49956693816` (`pull_request`, `.github/workflows/flutter-ci.yml`) has `head_sha=ab196a1` and concluded `success`. Its 3 check runs, all from the GitHub Actions app (id 15368) on `ab196a1`, succeeded. |
| MI-PRODUCT-11B report | Read. It recommended holding the merge pending owner decisions on branch protection, Lenovo/TalkBack and production signing. Its findings are F-1 (OB-8) to F-4. |
| Protected checkout | Local `feature/math-intelligence-v2` @ `5f49c50`, 24 dirty entries, fingerprint **`6ffe17451c970287`** (expected value). |
| Preserved WIP | `wip/fmiv2-5f49c50-20261216` @ `4f7d9f4`. It is local only: no remote branch contains it. Its 24-file change set against `5f49c50` equals the protected checkout's 24 dirty paths, and all 24 blobs are byte-identical to the working files (`git hash-object --no-filters`). |
| Private evidence seals | 34 `SHA256SUMS` folders verified, 0 failures (the 33 earlier ones plus MI_PRODUCT_11B). |
| Existing protection | **None.** Classic protection on the target returned `404 Branch not protected`. `GET /rulesets` returned `[]`. The effective rules for the target and for `main` were `[]`. No branch was protected, so nothing was duplicated or modified. |

## 2. Phase 2: branch protection configuration

Two repository rulesets were created. Both target only `refs/heads/feature/math-intelligence-v2`, and both have enforcement **active**. No other branch or ruleset was touched; the effective rules for `main` are still `[]`.

### 2.1 Ruleset `29776012`: "mi-v2 development line: required CI and history protection"

**Bypass list: empty.** GitHub reports `current_user_can_bypass: never` for the repository admin.

| Rule | Configuration |
|---|---|
| `deletion` | The branch cannot be deleted. |
| `non_fast_forward` | No force pushes or history rewrites. |
| `pull_request` | Changes only through a pull request. 0 approvals required here (approval is in ruleset 2). Stale reviews are dismissed on push. Allowed merge method: **`merge` only**. |
| `required_status_checks` | `strict_required_status_checks_policy: true`: the PR branch must be up to date with the target. `do_not_enforce_on_create: false`. The required checks are listed below. |

**Required checks** (actual check-run names, bound to integration id `15368`, GitHub Actions):

1. `Analyze and test (Flutter 3.47.7)`
2. `Release and localisation gate scripts`
3. `Release build isolation (throwaway signing)`

Binding the checks to the GitHub Actions app means a status posted under the same name by another integration does not satisfy the rule.

### 2.2 Ruleset `29776017`: "mi-v2 development line: independent approval"

| Rule | Configuration |
|---|---|
| `pull_request` | **1 approving review** required. Stale reviews are dismissed on push. `require_last_push_approval: true`: the approver must not be the person who pushed last. Allowed merge method: `merge` only. |
| Bypass | `RepositoryRole` admin (id 5), **`bypass_mode: pull_request`**. GitHub reports `current_user_can_bypass: pull_requests_only`. The admin can bypass only this ruleset, only when merging a PR, never by a direct push. No app, bot or integration is on any bypass list. |

### 2.3 Enforcement status and exact limitation

| Requirement | Status |
|---|---|
| Pull-request-only changes | **Enforced**, with no bypass (ruleset 1). |
| All three Flutter CI jobs pass | **Enforced**, with no bypass (ruleset 1). |
| Required checks up to date | **Enforced**, strict policy (ruleset 1). |
| No force pushes | **Enforced**, with no bypass. |
| No branch deletion | **Enforced**, with no bypass. |
| No bypass for automated integration | **Enforced.** No integration, app or deploy key is on any bypass list. The only bypass is the admin role on the approval ruleset, at PR merge only. |
| At least one independent approval | **Active, but not independently satisfiable. This is a platform limitation.** The repository has exactly one collaborator, the owner, who is also the PR author. GitHub never counts an author's approval of their own PR. A no-bypass approval rule would therefore make PR #15, and every later PR, permanently unmergeable. Instead, the rule is active for everyone, and the owner can merge only through an explicit, audit-logged admin bypass of this one ruleset. **That bypass is not an independent review**, and this report does not claim one took place. Making approval genuinely enforceable requires adding a second collaborator with write access as a reviewer, then removing the bypass entry from ruleset `29776017`. |

**Observed effect.** After the rulesets were created, PR #15 changed from `mergeable_state=clean` to **`blocked`**. All three checks were green on an up-to-date head, so the block is the missing approval, which confirms the rules are evaluated against the PR. The effective rules endpoint for the target lists `pull_request` (both rulesets), `deletion`, `non_fast_forward` and `required_status_checks`.

**Not tested empirically.** No direct push, force push or deletion was attempted against the target to confirm rejection. If a rule failed, such a test would itself alter the development line. Enforcement is evidenced by the ruleset read-back, `current_user_can_bypass: never`, the effective-rules endpoint and the blocked PR state.

**Effect on the report commit.** Pushing this report changes the PR head. Run `49956693816` then no longer applies to the head, and the required checks must pass again on the new head before a merge is possible. The rulesets enforce this automatically.

## 3. Phase 3: final source verification (on `ab196a1`)

| Check | Result |
|---|---|
| No private device information or credentials in public history | **PASS** for serials and credentials. The full range `5f21fa2..ab196a1` (65 commits, patches and commit metadata) was scanned against 21 indexed patterns, with pattern text never printed. Device serial: 0. Owner email: 0. Windows user name and user-profile paths: 0. Temp-session paths: 0. Private-key headers and token prefixes: 0. Other projects' package names: 0. **Hits, reviewed:** 3 are keystore property names in the CI throwaway-key template and the MI-11A report's description of it (`storePassword=%s`, with no value); 16 are local drive and folder paths without a user name or serial, in reports public since MI-10, which deliberately sanitised only the path containing the user name. Removing them would require a history rewrite and force push, which is forbidden; they are recorded as observation **P-OBS-1**. |
| Developer-only 3D and curriculum routes gated | **PASS.** `lib/core/config/build_flags.dart`: `FLIGHT_PATH_3D_PROTOTYPE` and `MI_CURR_CANDIDATE_VIEWER` both default to `false`, and both effective flags are combined with `!kReleaseMode`. The CI release-isolation job (ruleset 1, required) asserts the release APK excludes them. |
| Verified-tutor security work excluded | **PASS.** At `ab196a1`, `pubspec.yaml`, `pubspec.lock` and `lib/` contain no `mi_verified_tutor`, `flutter_secure_storage` or `sqlcipher` reference. The only text match is the boundary comment in `lib/dev/verified_practice/verified_practice_boundary.dart` stating the package is **not** linked. The CI analyze-and-test job enforces the absence. |
| 60 candidate items educator-pending | **PASS.** `dev_content/mi_curr_03/candidate-package.zip`: 40 practice questions, each `educator_review: pending`, and 2 lessons carrying the 20 worked examples, both `educator_review: pending`. No other review value occurs. The manifest has `approved_for_learner_distribution: false`, `educational_acceptance: NO-GO`, `public_release: NO-GO` and `isolated_development_only: true`. |
| Release signing blocked | **PASS.** No `key.properties`, `.jks` or `.keystore` file is tracked, and `android/key.properties` is git-ignored. CI uses only a throwaway key generated and deleted inside the job. Production signing was not configured. |
| Localisation approval blocked | **PASS.** The l10n approval gate (`scripts/l10n_approval_gate.py`, unit-tested in required CI) is unchanged. 1,584 Swiss drafts remain unapproved. CI-3 (the full enabled-locale check is not in CI) remains open. |
| Pixel product01 vc4 not modified | **PASS by abstention.** MI-PRODUCT-12 made no adb, device or tablet access of any kind. The last verified state is MI-PRODUCT-11B: product01 vc4 installed and stopped, all protected packages identical. |
| Protected checkout byte-identical | **PASS.** Fingerprint `6ffe17451c970287` at the start of this milestone, and re-verified before the commit (§8). |

## 4. Phase 4: development merge policy (owner decisions recorded)

| Item | Owner decision / status |
|---|---|
| Lenovo physical testing | **NOT TESTED.** The tablet is not connected. Owner authorisation (2026-12-17): not required for merging PR #15 into the development branch; outside the development-merge acceptance scope. Not approved as a completed test. No device access or connection was requested. |
| Human TalkBack acceptance | **NOT TESTED; explicitly deferred by the owner.** Not required for the development merge; outside the development-merge acceptance scope. Not approved as a completed test. Accessibility testing was not repeated, and automated semantics checks do not substitute. |
| Production signing | Separate release requirement. Not configured, not accepted. |
| 1,584 Swiss translation drafts | **Not approved.** |
| OB-8 (Continue Learning card cannot resume its session) | Open product-navigation defect. **Blocks learner release.** Does not block the development-line merge. |
| L-1 (retained graphics memory) | Open, characterised. Budgets unchanged. |
| Experimental features | **No automatic activation.** The 3D lab and candidate viewer stay behind compile-time flags that are off by default and forced off in release builds. The verified tutor is excluded. |
| Also tracked | OB-7 (Learning Mode preference not saved), P-1 (KS4 pack re-parse), R-3 (about 8.6 MB of unused 3D assets), CI-3 (localisation check not in CI), F-2 to F-4 from MI-11B, P-OBS-1 (§3). Educational review: 60 candidates pending; GCSE Counting sign-off. |

### 4.1 Merge strategy

**Merge commit**, now the only method the rulesets allow for this branch. The repository-wide settings still allow squash and rebase for other branches; they were not changed.

Why:
- The range contains a real merge commit, `f972c34` (GCSE Counting lineage, MI-10 mapping `2196ba6` → `f972c34`). A rebase merge would linearise or rewrite it.
- A squash merge would collapse all 65 commits into one, which would invalidate every SHA cited in the reports and the MI-10 old-to-new map.
- A merge commit keeps all 65 source SHAs reachable from the development line.

### 4.2 Rollback point and commit mapping

| Item | Value |
|---|---|
| Rollback point | `5f21fa25568b4517b08e05b1a313bc40e7c848bb`, the current target head and first parent of the future merge commit. Also held locally as ref `pre-mi-product-08-5f21fa2`. |
| Rollback method after the merge | `non_fast_forward` now forbids resetting the branch. Rollback is a pull request containing `git revert -m 1 <merge-commit>`, which must pass the same required checks. This is deliberate: it keeps the protection free of bypasses. |
| Old-to-new commit map | `docs/integration/MI_PRODUCT_10_GITHUB_PR_READINESS.md` §8: 60 pairs (9 identical, 51 rewritten only in two documentation lines). Its tip `faf9e44` is an ancestor of `ab196a1` (verified). |
| Commits after the map | `387df9f` (MI-10), `5fccfd0` and `1e22373` (MI-11A CI), `942f14e` (MI-11A report), `ab196a1` (MI-11B report), plus this report. All were authored directly on the sanitised public branch and need no mapping. 60 + 5 = 65 commits in the PR before this report. |

## 5. PR review status

| Item | Value |
|---|---|
| Reviews submitted | **0** |
| Approvals | 0. No independent reviewer exists (single collaborator, §2.3). |
| Mergeable state | `blocked` (approval rule) |
| Required checks on `ab196a1` | 3/3 success (run `49956693816`). They must be re-run on the head that includes this report. |

## 6. Remaining blockers

**Development-line merge:**
- The required CI must pass on the final head, including this report commit. This is enforced.
- The approval requirement can only be satisfied by an explicit admin bypass. That is an owner act, and it is not independent review.

**Learner release** (all open): OB-8; Lenovo testing (NOT TESTED); human TalkBack acceptance (NOT TESTED, deferred); production signing; approval of the 1,584 Swiss drafts and closure of CI-3; L-1; OB-7; R-3.

**Educational acceptance** (open): educator review of the 60 candidate items; GCSE Counting sign-off.

**Public release:** all of the above.

## 7. Recommendation

**Is a development-line merge now technically safe?** Yes, subject to the conditions below. The checks the owner required are enforced with no bypass. History cannot be rewritten or deleted. The merge method is restricted to the one that keeps the commit map valid. The source contains no device serials or credentials. Experimental features remain gated, the tutor work is excluded, candidates remain pending, and the protected checkout and WIP are intact. The owner has explicitly placed Lenovo and human TalkBack outside the development-merge acceptance scope. Both are recorded as NOT TESTED, not as passed.

**Final recommendation: GO for the development-line merge of PR #15, when all of the following hold:**
1. All three required checks are green on the final PR head, including this report commit.
2. The owner performs the merge personally, as a **merge commit**, using the admin bypass of the approval ruleset only. In doing so, the owner acknowledges that no independent review took place.
3. The protected checkout fingerprint and the WIP ref are re-verified immediately before the merge.
4. The bypass is used only for this approval rule. It is not extended to the CI and history ruleset, and it is not given to any app or integration.

**NO-GO** for learner release, production signing, localisation approval, educational acceptance and public release.

PR #15 was **not merged** in this milestone. **Educational acceptance: NO-GO. Public release: NO-GO.**

## 8. Preservation at commit time

Recorded in the commit for this report: protected checkout fingerprint `6ffe17451c970287`, WIP `4f7d9f4` local only and byte-identical for all 24 files, 34 evidence seals OK, worktree clean apart from this file.

**Release considerations kept separate from the development merge:** production signing, localisation approval (1,584 drafts), curriculum educator review (60 candidates), OB-8 and L-1.
