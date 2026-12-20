# MI-PARENT-12 — Consolidated Parent Intelligence Integration Candidate

Date: 2026-12-20. Local only. Nothing was pushed or merged, no PR was created, no device was used and no APK was installed.

**Technical result: PASS. The candidate is ready for future independent review.**

| | |
|---|---|
| Development merge | **NO-GO**: not authorised, and dependent on PR #16 (§6) |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

## 1. Candidate identity

| Item | Value |
|---|---|
| Branch | `integration/mi-parent-12-candidate` (local), worktree `unified_math_tutor_parent12` |
| Base | PR #16 head `6cf66749b4a52b562f82674f94ba9231e9c512a7` (open, unmerged, independent approval outstanding; rechecked 2026-12-20) |
| Development target | `origin/feature/math-intelligence-v2` @ `fc4eb963097d8b2a8cf01953b0d9f4db052f0f31` (unchanged) |
| Sanitised replay tip | `465a78e4590bae196c45f3da3e2efd52eacb0d32`, reproduced bit-for-bit by a second, independent replay |
| **Tested code/CI head** | **`1e5584a`** (MI-PARENT-12 CI commit). All regressions and the release APK in this milestone were run at this tree. |
| Final branch head | The documentation-only successor that adds these three reports. A commit cannot contain its own SHA, so it is recorded in the delivery note and the private evidence seal. |

The candidate is linear: 22 commits on top of `6cf6674`, plus the report commit. It contains no merge commits, and nothing in it was cherry-picked from the protected checkout, the WIP branch, verified-tutor branches or private research.

## 2. Included sources

### 2.1 Accepted Parent Intelligence line (MI-PARENT-02 to 09B), replayed and sanitised

| Candidate | Source | Subject |
|---|---|---|
| `7482b63` | `3e91aa1` | feat(parent): add developer-only Parent Intelligence pilot |
| `3573777` | `9535123` | Prepare isolated Parent Intelligence Android readiness lab |
| `4fed161` | `0dbbc3b` | Record blocked MI-PARENT-04 Pixel preservation preflight |
| `c691b94` | `9d60984` | Add gated five-topic Parent Maths Help pilot |
| `ff641f7` | `5c9c2c1` | Record MI-PARENT-05 host acceptance and exact source pin |
| `8a7a660` | `8de792f` | Add read-only synthetic learner evidence matching to Parent Intelligence |
| `cf53cf6` | `52ecc0d` | Record MI-PARENT-06 host acceptance and verified source pin |
| `5b80abd` | `098e992` | feat(parent): connect the Parent Intelligence learning journey |
| `6c55099` | `f14e490` | docs(parent): MI-PARENT-07 journey integration and host acceptance |
| `efc4faa` | `1a7e467` | fix(parent): evidenced guide mapping and algebra content corrections |
| `5af5451` | `23713d7` | docs(parent): MI-PARENT-08 educational mapping and host acceptance |
| `07853f3` | `ef452e1` | docs(parent): MI-PARENT-09 isolated Pixel acceptance |
| `2960fd2` | `4bce0ea` | test(parent): MI-PARENT-09B synthetic no-guide lab fixtures |
| `bef8583` | `9c9c534` | docs(parent): MI-PARENT-09B no-guide Pixel acceptance |
| `adf2a2b` | `dc5faef` | docs(parent): MI-PARENT-10 integration readiness audit and plan |

### 2.2 MI-PARENT-11A: last-question evidence repair (F-10-1 / B-1)

| Candidate | Source | Subject |
|---|---|---|
| `683d5ae` | `d04306b` | fix(parent): treat PR #16 final-question checkpoint as current evidence |
| `222ffdd` | `5d4d237` | test(flight-path): make compass source assertion line-ending independent |
| `67ceada` | `9053284` | docs(parent): MI-PARENT-11A repair and regression acceptance |

### 2.3 MI-PARENT-11 / 11B (Codex): parent CI hardening and release asset exclusion

| Candidate | Source | Subject |
|---|---|---|
| `db101a8` | `706ab14` | ci(parent): exercise gated pilot and verify release exclusion |
| `d739da4` | `78612df` | docs(parent): blocked MI-PARENT-11 candidate and asset exclusion finding |
| `465a78e` | `9b0a157` | fix(release): exclude unapproved curriculum assets before signing |

### 2.4 MI-PARENT-12

| Candidate | Subject |
|---|---|
| `1e5584a` | ci(parent): verify exact head and parent progress/lab contracts |
| (report commit) | These three documents |

Every replayed commit carries a `Replayed-from: <source>` trailer and keeps its original author identity and date. The 11A and 11B source branches, and every earlier branch, are unchanged.

## 3. Reconciliation (Phase 1)

| Check | Result |
|---|---|
| Worktrees clean | 11A (`9053284`), 11 (`78612df`) and 11B (`9b0a157`) were all clean, and remain unchanged |
| Existing MI-PARENT-12 | None: no branch, worktree or report existed before this milestone |
| PR #16 | Open, unmerged, head `6cf6674`, CI 3/3 green on that head (MI-PARENT-10 record), 0 reviews, blocked on independent approval |
| 11B ancestry | 11B is on `fc4eb96`, not on PR #16. Its 14-commit parent replay is tree-identical to `9c9c534` (tree `fd1e970e19`) but unsanitised (17 hits); its 11/11B docs add 3 more |
| Conflicts | **None.** Only `lib/app/router.dart` auto-merged (PR #16 and the parent pilot share an identical re-indent hunk) |
| Code equivalence | Against 11A `9053284`, the candidate's non-doc files differ only by the 8 MI-11/11B CI and packaging files. Against 11B `9b0a157`, they differ only by PR #16's files plus the 11A fix. |
| Doc equivalence | All 22 parent reports equal `sanitise(source)` byte-for-byte; 10 were actually rewritten. All 21 replayed messages equal `sanitise(source message)`. |

**Preserved:**
- protected checkout (`5f49c50`, 24 dirty, fingerprint `6ffe17451c970287`);
- WIP `4f7d9f4` (24/24 blob parity);
- pinned content exports and `pubspec.lock`;
- the accepted 09B lab APK hash `2d747a90…`;
- Codex's MI-11 APK (`e114644c…`, read only, for comparison).

## 4. Runtime behaviour in the candidate

### Parent Intelligence

- **Gating:** developer-only and unchanged. It needs a debug build, `ENV=dev` and `MI_PARENT_PILOT`; the lab additionally needs `MI_PARENT_ANDROID_LAB`.
- **Production surfaces:** prod, UAT, default and release builds have no route, Profile entry or screen.
- **Personalised support:** synthetic profiles only, using the MI-PARENT-08 fail-closed mapping.
- **Last-question evidence:** treated as current, unfinished evidence (11A). A committed completion is treated as cleared, and no older unrelated guide is substituted.

### Release packaging (11B)

- The Flutter release asset copy is filtered before signing by `scripts/production_asset_policy.py`, using the existing lesson release gate.
- With zero educator approvals, the ten unapproved lesson payloads are excluded, and the generated lesson index and availability are filtered to empty production sets.
- Debug, profile and lab builds are unchanged.

### Other

- **Learner data:** no new learner-data writes, migrations, approvals or curriculum activation.
- **Verified tutor:** no verified-tutor code or dependency is included (the CI dependency check is unchanged).

## 5. Verification summary

The full method and results are in `docs/qa/MI_PARENT_12_REGRESSION_ACCEPTANCE.md`. Privacy and CI details are in `docs/integration/MI_PARENT_12_PRIVACY_AND_CI_READINESS.md`.

| Area | Result |
|---|---|
| Analyzer, full suite, parent matrices, PR #16 Back and resume | PASS (see QA report) |
| Throwaway-signed production release APK | Built and inspected: the ten payloads are excluded with no alternate copies, approved assets are intact and Parent Intelligence markers are absent. **PASS** |
| CI configuration | Parent-enabled, exact-head verified, and the existing required jobs are retained. **PASS** (configuration and local equivalents; no remote run) |
| Publication privacy | **0 hits** over the full proposed range `6cf6674..HEAD` (`fc4eb96..6cf6674` is PR #16, already public, also 0) |

## 6. Remaining review and merge dependencies

1. **PR #16 first.** It needs an independent approving review, then a merge commit into the target. The ruleset requires a merge commit and a strict up-to-date head.
2. **Re-base the candidate.** After PR #16 merges, the target advances to its merge commit, so this candidate (based on `6cf6674`) is no longer up to date. Re-run the documented replay (`replay.sh`, see the privacy report) onto the new target head, then re-run this regression set and the privacy scan. Until then, a PR from this branch would also show PR #16's 11 commits.
3. **Remote CI.** CI must pass on the exact candidate head, with the three required contexts unchanged, including the new parent steps. No remote CI result is claimed here.
4. **Independent review.** A separate independent approving review of the parent PR is required, plus explicit owner authorisation for any push, PR creation and merge.

Unchanged non-blocking items:
- educator review of all five guides, plus ED-07-1 to ED-07-5;
- F-09B-1 wording;
- F-11A-1 (PC-2 post-completion lesson fallback);
- real-family identity design;
- the 1,584 pending translation drafts, which still block the production release gate;
- deferred human TalkBack and Lenovo testing;
- no device retest of the final-question state (recommended after the PR #16 merge, using the lab package only).

## 7. Recommendation

- **MI-PARENT-12 technical acceptance: PASS.** One clean combined candidate passes host regressions, has a parent-enabled CI configuration, has zero private-path findings in its proposed publication history, and has verified release-asset exclusion.
- **Development merge: NO-GO / not authorised.** It depends on items 1 to 4 above.
- **Educational acceptance: NO-GO. Public release: NO-GO.**
