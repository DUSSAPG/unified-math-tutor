# MI-INTEGRATION-01: development branch consolidation

**Host result: PASS.** One reproducible, regression-tested local candidate
contains all of the accepted functionality. It adds no duplicate integration
commits.

This candidate is committed locally only. It has not been pushed or merged.
Publishing it as a PR needs separate authorisation. Educational approval and
public release remain **NO-GO**.

No device was accessed and no APK was installed or removed during this sprint.

## 1. Candidate

| Item | Value |
| --- | --- |
| Branch / worktree | `integration/mi-integration-01` / `unified_math_tutor_int01` |
| Base | `origin/feature/math-intelligence-v2` = `08aa19deab10af3f70942fe0fdb710e0a2c992d0`, verified unchanged via `ls-remote` |
| Tested head | `fd3a8b3e5b1af757d9d0517cf46dcd07bb33599a` (followed by this report, which is a docs-only commit) |
| Commits since base | 13, of which 2 are merges (the existing `b05151f` and `4c65b34`) |
| New merges made in this sprint | 0. The candidate is a fast-forward of the MI-CURR-20B chain (`2ecc383`), plus 1 docs redaction and this report. |

## 2. Branch ancestry and integration matrix

### Ancestry

The candidate's history from the base is:

```
08aa19d  (origin dev; PR #18: 3D aircraft and terrain)
├─ b05151f  merge MI-PRODUCT-22 c95fb77
├─ 4c65b34  merge MI-PRODUCT-23 8c787ad + MI-PRODUCT-23A 09363be
├─ 6cc8b5e, f6ed927, 003c980  MI-DEVICE-12
├─ c159f94, 876ca35, 82aef93  MI-CURR-20B
├─ 2ecc383  MI-DEVICE-13 report
├─ fd3a8b3  MI-INTEGRATION-01 redaction (docs)
└─ this report
```

### Completed candidates

| Candidate | Head | Status | Contained? | Notes |
| --- | --- | --- | --- | --- |
| PR #18 3D aircraft and terrain | `eee538e` | Accepted, merged | **Included** (via the base `08aa19d`) | `lib/features/flight_path_3d` and `assets/flight_path_3d` are byte-identical to `eee538e` |
| MI-PRODUCT-22 history integrity and truthful availability | `c95fb77` | Host-accepted | **Included** (`b05151f`) | — |
| MI-PRODUCT-23 ALI recommendations | `8c787ad` | Host-accepted | **Included** (`4c65b34`) | — |
| MI-PRODUCT-23A results and profile hardening | `09363be` | Host-accepted | **Included** (`4c65b34`) | Conflicts with MI-22 were resolved in MI-DEVICE-12 (`f6ed927`) |
| MI-DEVICE-12 truthful copy and family identity | `003c980` | Accepted | **Included** | — |
| MI-CURR-20B 68 integrity holds | `82aef93` | Host-accepted | **Included** | — |
| MI-DEVICE-13 report | `2ecc383` | Owner PASS (partial) | **Included** | — |

### Branches not integrated, and why

| Branch | Head | Content | Reason |
| --- | --- | --- | --- |
| `codex/mi-3d-01` / `-02` | `cb48de4` / `0db7f2d` | Earlier renderer versions, QA capture tools and docs | Superseded by 3D-04/06, which are already in the base |
| `codex/mi-3d-04` / `-05` / `-07` | `acffc40` / `7b7972d` / `750eef8` | Codex QA docs and capture tools only | The product code is already in the base. The workflow differs only by the 20B gate addition. These are device-evidence reports owned by Codex. |
| `codex/mi-device-01` | `e372b91` | 4 device QA and inventory docs | Docs only; Codex device evidence |
| `docs/mi-product-21-review` | `0625d77` | Review and backlog docs | Docs only; not a functional change |
| `docs/mi-parent-15-merge-acceptance` | `e345a24` | 1 doc | Docs only |
| `docs/mi-pr18-post-merge-verification` | `e9e60d7` | 1 doc | Docs only |
| `feature/mi-core-01-fractions-journey` | `473d42f`, plus WIP | Paused work | **Not resumed**, by owner decision |
| Pending KS2 educator-review candidates | — | — | **Not activated** |

None of the excluded branches carries accepted product functionality.
Including the docs-only reports would need a separate decision and a privacy
review first.

### Conflicts

None remain. The only real conflict, between MI-22 and MI-23/23A over session
history scoping, was already resolved and re-tested in MI-DEVICE-12.

### Preserved

| Item | State |
| --- | --- |
| Protected checkout | Fingerprint `6ffe17451c970287` unchanged |
| WIP `4f7d9f4` | 24/24 blob parity |
| MI-CORE-01 | Untouched (dirty=2, as expected) |
| Candidate heads | `c95fb77`, `8c787ad`, `09363be`, `003c980` and `2ecc383` all unchanged |
| Worktrees | 99, none overwritten. The 18 worktrees with uncommitted changes are all older ones, and none was touched. |

## 3. Safeguards preserved

| Safeguard | Evidence |
| --- | --- |
| ALI recommendations and routing | MI-23 ALI recommendation and journey tests inside the full suite and the progress set |
| Learner-profile isolation | MI-22 history-integrity, MI-23A hardening and MI-CURR-20B A/B ownership tests |
| Results-screen fixes | MI-23A tests (feedback bands, fitted headline) |
| 68 enforced integrity holds | `integrity_holds.py check`: 340/340 selectors, 9 assets, 0 ambiguous. Holds are compiled into both the release and family APKs. |
| Saved-session integrity | Continue-learning resume tests, MI-14/15/17/18 tests and the MI-CURR-20B on-hold tests |
| Parent Intelligence gates | Pilot 270, Android lab 282, refused under prod 177 and under uat 177, all passing |
| 3D aircraft and terrain | Flight 3D 226 passed, 2 skipped; diorama checks PASS; source identical to PR #18 |
| Question-bank immutability | No pack, pubspec or lockfile change since `08aa19d`. 20A row hashes verified. |
| Release asset exclusions | `check_release_isolation.py` PASS; GPU overlay absent; hold sources not packaged |

## 4. Regression report

All results are for head `fd3a8b3`. Logs are in
`qa_evidence_private/MI_INTEGRATION_01/logs`.

| Run | Result |
| --- | --- |
| `flutter analyze` | No issues |
| Full suite | **6,274 passed, 9 skipped, 0 failed** |
| Progress, resume, ALI and family set | 260 passed, 1 skipped |
| Parent pilot / lab / refused under prod / refused under uat | 270 / 282 / 177 / 177 |
| Flight 3D | 226 passed, 2 skipped |
| Diorama | PASS |
| Python gate unit tests (l10n, GPU, release isolation, asset policy, integrity holds) | 69/69 |
| Integrity manifest check | 340/340 |
| Release build with throwaway signing, then isolation, GPU-absent, holds-compiled and no-hold-sources checks | All PASS |
| Gradle identity guards (7 negative cases) | All refused correctly |

### Swiss localisation gate (separate, expected FAIL)

`check_enabled_l10n.py` blocks a production release.

- **Pending drafts:** 1,671 (de_CH 597, fr_CH 575, it_CH 499).
- **Approved:** 0. Unapproved, invalid and config problems: 0.
- **Why it fails:** no linguistic approval records exist yet. This is the
  intended gate behaviour, not a defect introduced here. The figure is
  unchanged since MI-CURR-20B.
- **Unit tests:** the gate's own unit tests pass.

## 5. Source and build reproducibility

### Source

The candidate tree is `7cd9734edf5b`. App source (`lib`, `android`, `assets`,
pubspec and lockfile) is identical between `c159f94` and the candidate head.
Everything since then is docs and tests.

### Build

family01 was rebuilt from the candidate with the same version properties
(vc2, `1.0.0-family.c20b.c159f94`, `ENV=prod`, the same debug key) and
compared with the accepted MI-CURR-20B vc2 APK (`a20c2fab…`).

| Measure | Result |
| --- | --- |
| APK entries | 757 in both |
| Entries byte-identical | **756** |
| Entries differing | 1: `assets/flutter_assets/kernel_blob.bin` |
| Cause of the difference | The debug kernel embeds the absolute build-directory path (414 occurrences, worktree name `curr20b` vs `int01`), together with the string lengths and offsets that depend on it |
| Rebuilt APK SHA-256 | `2083c42c86b4d5d1…` |

The installed family01 vc2 corresponds to this source. A bit-identical rebuild
needs the same checkout path. The release AOT build was not compared against
a reference, because no reference release APK exists.

## 6. Privacy scan

| Check | Result |
| --- | --- |
| Patch scan `08aa19d..HEAD` | 2 hits, both the same local worktree path. It appears in Codex's commit `c95fb77` (MI-PRODUCT-22 report) and in the removed line of the redaction commit. |
| Tip contents | 0 new exposures. The only tip matches are a throwaway-keystore `printf` line in the CI workflow, already present in the published `08aa19d`, which is a false positive. |
| Device serials | None in this range |

## 7. PR readiness

**Technically ready, with one condition.**

What is ready:

- The head is reproducible and regression-tested.
- It is a fast-forward of `origin/feature/math-intelligence-v2`.
- There are no new merges.

The condition: the local path in `c95fb77`'s history means a sanitised
publication copy is needed before any push. That could be either:

- a single squashed commit on `08aa19d` with an identical tree; or
- a rewrite of the inherited commit.

This follows the earlier MI-10 practice. Merge commits `b05151f` and
`4c65b34` would also be published as they are, unless the publication is
squashed.

PR publication and merge remain subject to separate authorisation. CI will run
the new `test_integrity_holds` gate. Educational approval and public release
remain **NO-GO**.
