# MI-INTEGRATION-02: privacy-clean development integration

**Result: technical PASS.** One privacy-clean, regression-tested squashed
commit on the remote development head. Its application source is equivalent
to the accepted MI-INTEGRATION-01 candidate.

Date: 2026-12-27. Committed locally only: nothing pushed, no PR opened,
nothing merged. PR publication requires separate owner authorisation.
Educational approval and public release remain **NO-GO**.

No device was accessed, and no APK was installed or removed.

## 1. Baseline and inputs

| Item | Value |
| --- | --- |
| Remote `feature/math-intelligence-v2` | `08aa19deab10af3f70942fe0fdb710e0a2c992d0`, verified with `ls-remote`; unchanged |
| Remote `main` | `bd513c6` (not a target) |
| Accepted candidate | `integration/mi-integration-01` @ `97aae13`, unchanged |
| Existing sanitised candidate | None found, so one was created |

The accepted candidate's history includes MI-PRODUCT-22 commit `c95fb77`.
Line 3 of that commit's `docs/product/MI_PRODUCT_22_INTEGRITY_AND_AVAILABILITY.md`
contains an absolute local workstation path. MI-INTEGRATION-01 redacted it at
the tip (`fd3a8b3`), but it remains in history. That is why this sprint
builds a fresh history.

## 2. Clean branch

| Item | Value |
| --- | --- |
| Branch | `integration/mi-integration-02-clean` |
| Integration commit | `3d16ff2` (parent `08aa19d`), one non-merge commit |
| `c95fb77` in history | **No.** Nothing was cherry-picked. |
| Construction | Tree of `97aae13` staged onto `08aa19d` with `read-tree`, then one publication redaction (§4) |

## 3. Equivalence with MI-INTEGRATION-01

`git diff 97aae13 3d16ff2` touches exactly one file: the MI-DEVICE-13
report (§4). Every application area has the same Git tree object:

| Area | Result |
| --- | --- |
| `lib/` | Identical |
| `assets/` (question banks, curriculum, holds inputs) | Identical. The question banks are also unchanged from `08aa19d`, because holds are applied at runtime. |
| `android/`, `pubspec.yaml`, `pubspec.lock`, `l10n.yaml`, `analysis_options.yaml` | Identical |
| `test/`, `scripts/`, `tool/`, `tools/`, `.github/` | Identical |

All the accepted features are carried with the same source, none missing and
none duplicated:

- ALI and topic-practice routing;
- learner-profile isolation;
- results feedback and accessibility corrections;
- question-integrity hold enforcement;
- saved-session protection;
- 3D aircraft and terrain;
- Parent Intelligence gates;
- original question banks;
- release asset exclusions.

No lesson, explanation or curriculum-approval file changed. The pending KS2
educator-review candidates stay inactive.

## 4. Documentation redactions

| File | Redaction | Reason |
| --- | --- | --- |
| `docs/qa/MI_DEVICE_13_FAMILY_ACCEPTANCE.md` | Replaced with a publication-safe version. Withheld: the device model and configuration, the installed-app inventory, the details of existing learner data and app identifiers on the device, and household references. Kept: the result, APK identity and checksum, install method, preservation outcome, test outcomes, limitations and recommendation. | Household device; not needed for review. The full report remains in private QA evidence and in the local MI-CURR-20B and MI-INTEGRATION-01 branches. |
| `docs/product/MI_PRODUCT_22_INTEGRITY_AND_AVAILABILITY.md` | Local path replaced (carried from `fd3a8b3`) | Workstation path |

## 5. Regression results

All checks were run on the committed `3d16ff2` with Flutter 3.47.7. Logs are
kept in private QA evidence.

| Check | Result |
| --- | --- |
| Flutter analyzer | No issues |
| Full Flutter suite | **6,274 passed / 9 skipped / 0 failed** |
| Progress, resume, ALI, profile-isolation, MI-22/23/23A, family identity, holds and KS4 integrity set | 260 passed / 1 skipped |
| Parent Intelligence: pilot / lab / refused under prod / refused under uat | 270 / 282 / 177 / 177 passed |
| 3D aircraft and terrain (`test/flight_path_3d`) | 226 passed / 2 skipped |
| Diorama and material checks | PASS |
| Python governance gates (l10n, GPU, release isolation, asset policy, integrity holds) | 69/69 |
| Question-hold selectors | 340/340 resolved; 9 assets; 0 ambiguous |
| Release build and isolation (throwaway signing, CI parity) | PASS: release AOT, no forbidden entries, 14 developer-only markers absent, 3 controls present, trusted curriculum asset policy PASS |
| Flutter GPU absent (release and family) | PASS |
| Holds compiled into the release app; no hold sources packaged | PASS |
| Gradle identity guards (7) | All refused correctly |
| family01 vc2 debug build | PASS |
| **Swiss localisation gate** | **FAIL** (expected): 1,671 pending drafts (de_CH 597, fr_CH 575, it_CH 499), 0 approved |

**Reproducibility.** A family01 vc2 rebuild from `3d16ff2` matches the
accepted MI-CURR-20B APK in 756 of 757 entries. The one difference is
`assets/flutter_assets/kernel_blob.bin`, which embeds the build directory
path. This is the same result as MI-INTEGRATION-01.

## 6. Privacy and publication assessment

| Check | Result |
| --- | --- |
| Pattern scan, full proposed history `08aa19d..3d16ff2` (patches and commit metadata) | **0 hits** |
| Heuristic scan of the changed blobs (absolute paths, emails, device or household identifiers) | Clean after the §4 redaction |
| Binary blobs added | None |
| Device serials, credentials, private evidence, research sources | None in the proposed history |
| Commit identity | Same author identity as already-published commits |
| Relative mentions of the private evidence folder and of worktree names | Present. This is an existing convention in the published docs, and they contain no content. |

## 7. Preservation

| Item | Result |
| --- | --- |
| Protected checkout | `5f49c50`, 24 entries, fingerprint unchanged |
| WIP `4f7d9f4` | 24/24 parity |
| Previous candidates | `97aae13`, `2ecc383` and `bc23d5f` unchanged |
| MI-CORE-01 | Paused; worktree unchanged |
| Existing worktrees | None modified. One new worktree was added for this branch. |

## 8. GitHub PR readiness and remaining blockers

**PR readiness: technically ready.** The branch is a single privacy-clean
commit directly on the remote development head, so it fast-forwards.
Publication, as a push plus a PR into `feature/math-intelligence-v2`, still
needs separate owner authorisation. CI on GitHub has not run yet.

Remaining release blockers (not PR blockers):

1. The Swiss localisation gate FAILS: 1,671 translations are pending
   linguistic approval.
2. All 68 integrity holds are pending educator review, including 13
   precision items.
3. Educational approval is NO-GO.
4. Public release is NO-GO.
5. Most on-device learner checks for family01 are NOT TESTED.
