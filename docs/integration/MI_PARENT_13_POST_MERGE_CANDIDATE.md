# MI-PARENT-13: Parent Intelligence Post-Merge Candidate

| Field | Value |
|---|---|
| Milestone | MI-PARENT-13, post-merge integration preparation (local only) |
| Date | 2026-12-20 |
| Development baseline | `feature/math-intelligence-v2` @ `0e3bc7fc5db04ebec4563e6c9e487880e79d43d3` (PR #16 merge commit; parents `fc4eb96` and `6cf6674`) |
| Source candidate | `integration/mi-parent-12-candidate` @ `e5ccc7969e67c478a63795b4a1493fd74d2f9356` (accepted MI-PARENT-12 technical PASS; unchanged) |
| New candidate branch | `integration/mi-parent-13-post-merge` (local), worktree `unified_math_tutor_parent13` |
| Replayed tip (code + prior reports) | `a66e370d73ff2009947b2affd36cf006691d630f` |
| Candidate head | The MI-PARENT-13 report commit on top of `a66e370`; see `MI_PARENT_13_PR_READINESS.md` |
| **Technical result** | **PASS** |
| Development merge | Not authorised (no push, PR or merge) |
| Educational acceptance | NO-GO |
| Public release | NO-GO |

## 1. Baseline verification (Phase 1)

| Check | Result |
|---|---|
| Remote development HEAD | `refs/heads/feature/math-intelligence-v2` = `0e3bc7f…` (`main` = `bd513c6`, untouched) |
| PR #16 | closed, merged, merge commit `0e3bc7f…` |
| Source candidate | `e5ccc79`, worktree `unified_math_tutor_parent12` clean |
| Tree equivalence of old and new base | `6cf6674^{tree}` = `0e3bc7f^{tree}` = `b1e259be32edd06d9cdd4d0c14e0ab4a3b0c1c86`, identical source trees |
| Existing post-merge work | None: no `*parent-13*` or `*post-merge*` branches, worktrees or directories. Only open PRs on GitHub are #2 and #4 (unrelated) |
| Protected checkout | HEAD `5f49c50`, 24 uncommitted files; fingerprint `6ffe17451c970287` (computed with `-c core.autocrlf=true`; see section 5) |
| WIP backup | `wip/fmiv2-5f49c50-20261216` @ `4f7d9f4` |

## 2. Reconstruction (Phase 2)

- **Method.** A new worktree was created at `0e3bc7f` on the new branch `integration/mi-parent-13-post-merge`. Every commit of `6cf6674..e5ccc79` (24 commits) was then replayed in order:
  - `git cherry-pick --no-commit <c>`;
  - `git commit -C <c>` with `GIT_COMMITTER_NAME/EMAIL/DATE` taken from `<c>`.
- **What carries over.** Messages, authors, author dates, committers and committer dates are kept, so the replay is deterministic.
- **No re-sanitising needed.** The source commits are already the privacy-sanitised MI-PARENT-12 history, so no further rewriting was needed.
- **Originals untouched.** No original branch was rewritten or force-updated.

**Results:**
- No conflicts, which is expected because the base trees are identical.
- The tree of `a66e370` equals the tree of `e5ccc79` (`82b6071bcf33d3ce8d9aa3dfa5de3e73e9383bbb`). The candidate's file content is therefore byte-for-byte the accepted MI-PARENT-12 candidate.
- **Reproducibility.** A second replay in a throwaway detached worktree at `0e3bc7f` produced the identical tip `a66e370d73ff…`, with all 24 commit SHAs identical. That worktree was removed.
- `a66e370` descends from `0e3bc7f`, the actual development HEAD.

| Source (MI-PARENT-12) | Candidate (MI-PARENT-13) | Subject |
|---|---|---|
| `7482b63` | `c91c36d` | feat(parent): add developer-only Parent Intelligence pilot |
| `3573777` | `29f9b85` | Prepare isolated Parent Intelligence Android readiness lab |
| `4fed161` | `a79a9ac` | Record blocked MI-PARENT-04 Pixel preservation preflight |
| `c691b94` | `66ead1e` | Add gated five-topic Parent Maths Help pilot |
| `ff641f7` | `1dea9fc` | Record MI-PARENT-05 host acceptance and exact source pin |
| `8a7a660` | `4f55272` | Add read-only synthetic learner evidence matching to Parent Intelligence |
| `cf53cf6` | `75cbccd` | Record MI-PARENT-06 host acceptance and verified source pin |
| `5b80abd` | `cae2f6f` | feat(parent): connect the Parent Intelligence learning journey |
| `6c55099` | `f715769` | docs(parent): record MI-PARENT-07 journey integration and host acceptance |
| `efc4faa` | `15ecf10` | fix(parent): evidenced guide mapping and algebra content corrections |
| `5af5451` | `067b69b` | docs(parent): record MI-PARENT-08 educational mapping and host acceptance |
| `07853f3` | `417585f` | docs(parent): record MI-PARENT-09 isolated Pixel acceptance |
| `2960fd2` | `12ffa98` | test(parent): add MI-PARENT-09B synthetic no-guide lab fixtures |
| `bef8583` | `086ebd4` | docs(parent): record MI-PARENT-09B no-guide Pixel acceptance |
| `adf2a2b` | `9e6ebf0` | docs(parent): MI-PARENT-10 integration readiness audit and plan |
| `683d5ae` | `061121b` | fix(parent): treat PR #16 final-question checkpoint as current evidence (**11A repair**) |
| `222ffdd` | `bc9f73e` | test(flight-path): make compass source assertion line-ending independent |
| `67ceada` | `dc92cbb` | docs(parent): record MI-PARENT-11A last-question repair and regression acceptance |
| `db101a8` | `5b4532c` | ci(parent): exercise gated pilot and verify release exclusion |
| `d739da4` | `f4c3d30` | docs(parent): record blocked MI-PARENT-11 candidate and asset exclusion finding |
| `465a78e` | `c498786` | fix(release): exclude unapproved curriculum assets before signing (**11B repair**) |
| `1e5584a` | `df72c0a` | ci(parent): verify exact head and parent progress/lab contracts (**MI-12 CI**) |
| `ff5891a` | `cee246d` | docs(parent): record MI-PARENT-12 consolidated candidate, regression and privacy/CI readiness |
| `e5ccc79` | `a66e370` | docs(parent): note external protected-config change in MI-PARENT-12 preservation |

The replay script and both replay logs are kept in private evidence (`qa_evidence_private/MI_PARENT_13`).

## 3. Preserved behaviour

| Requirement | How it is preserved | Verified by |
|---|---|---|
| MI-PARENT-11A last-question evidence repair | `061121b` (identical content to `683d5ae`/`d04306b`) | `test/parent_last_question_evidence_test.dart`, in the full suite, pilot, lab and default regression runs |
| MI-PARENT-11B release asset exclusion | `c498786`: Gradle filters `copyFlutterAssetsRelease` via `scripts/production_asset_policy.py` before signing | Release APK inspection (regression report §3); `test_production_asset_policy`; `production_asset_manifest_test.dart` |
| MI-PARENT-12 CI integration | `df72c0a`: exact-head checkout and verification in all 3 jobs; pilot-on progress/resume/profile step; parentlab03 guard step | YAML present; gate unit test `test_ci_verifies_exact_head_and_parent_contracts` (60 OK) |
| Profile isolation | Unchanged parent progress and storage code; profile-scoped storage keys | Pilot-on progress/resume/profile run (154 passed) |
| Developer-only access controls | `BuildFlags.parentIntelligencePilot` gating; prod and UAT refusal; isolated parentlab03 identity guards | Prod/UAT refusal (177/177); 13/13 Android build guards; release isolation scanner (14 markers absent) |
| PR #16 session resume and Back behaviour | Base is the merged PR #16; the candidate does not modify the PR #16 files except the additive `router.dart` route and the `profile_screen.dart` dev entry | Back/resume runs with default settings (109) and pilot on (154); full suite |

## 4. Validation summary

See `docs/qa/MI_PARENT_13_REGRESSION_ACCEPTANCE.md`.

| Check | Result |
|---|---|
| Analyzer | no issues |
| Full suite | 6,175 passed / 9 skipped / 0 failed |
| Pilot / lab / prod refusal / UAT refusal | 270 / 282 / 177 / 177 |
| Release APK | ten payloads excluded, approved assets intact, Parent Intelligence absent |

## 5. Shared Git configuration discrepancy (recorded, not modified)

- **The change.** The shared repository `.git/config`, last written 2026-12-19 18:01:30 local time (outside these milestones), sets `core.autocrlf=false` and `extensions.worktreeconfig=true`. That overrides the system `core.autocrlf=true`.
- **Fingerprint effect.** With the effective config, the protected-checkout fingerprint formula gives `40e46937cfdc9c84`. With `-c core.autocrlf=true` it reproduces `6ffe17451c970287`. The working files are unchanged.
- **Worktree effect.** New worktrees, including this one, check out with LF line endings.
- **Status.** The owner has not yet confirmed whether this change was intended. This milestone ran no `git config` command.
