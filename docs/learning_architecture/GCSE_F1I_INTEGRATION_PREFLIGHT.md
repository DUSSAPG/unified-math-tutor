# GCSE-F1I: final integration preflight and pull request preparation

**Date:** 2026-12-05
**Scope:** local preparation and verification only. Nothing was pushed, no remote PR was opened, and nothing was merged.
**Educational acceptance:** NO-GO. **Public release:** NO-GO.

## 1. Remote HEAD verification

| Item | Value |
|---|---|
| Repository | `DUSSAPG/unified-math-tutor` (`origin`, HTTPS) |
| Shared destination | `feature/math-intelligence-v2` |
| Remote HEAD (`git ls-remote`, read-only, at the start and again at the end) | `cfa385c1d35a48d541bd4a2e5f1823760ca3151e` |
| Advanced since the last verification? | No |

No `git fetch` was run. The protected checkout was not touched.

## 2. Open pull requests (public GitHub API, read-only)

| PR | Head | Base | Last updated | Overlap with this candidate |
|---|---|---|---|---|
| #4 `feat/topic-hub-coverage-truth-repair-v1` | `cf01b22` | `feature/math-intelligence-v2` | 2026-11-14 | 16 files: `lib/app/router.dart`, `lib/screens/topics/topic_learning_hub_screen.dart` and 14 l10n files |
| #2 `feat/early-maths-lane-foundation-v1` | `0cc3d3c` | `feature/math-intelligence-v2` | 2026-11-07 | 14 l10n files |

There is no pending PR for this candidate. The most recent merged PR is #13 (`feat/lc2rb-ratio-content`), merged 2026-12-02 as `cfa385c`. PRs #11, #12 and #13 were each merged with a merge commit.

Whichever of #2, #4 or this PR is merged second will need its conflicts resolved and the suite re-run. The `router.dart` overlap with #4 matters most, because F1G changed the Hub route builder.

## 3. Git graph and ancestry

| Ref | Commit |
|---|---|
| Source (documentation branch) `docs/gcse-f1h-talkback-merge-plan` | `f6b0ae508076bcc5b3b53d95ac8462301c70b462` |
| Code branch `fix/gcse-f1g-navigation-acceptance` | `48c6e29da97bbaf069939b7477f745de7e7b56af` (an ancestor of `f6b0ae5`) |
| Destination | `cfa385c1d35a48d541bd4a2e5f1823760ca3151e` (an ancestor of `f6b0ae5`) |
| Ahead / behind | 19 ahead, 0 behind |
| Commits | 15 non-merge commits and 4 internal integration merges (`fe21144`, `138a3d8`, `8e8b018`, `b8c72bb`) |
| Duplicate patches (`git patch-id --stable`) | 0 |
| Diff `cfa385c..f6b0ae5` | 102 files, +13,200 / −239 |

Each workstream appears exactly once:

| Workstream | Commits |
|---|---|
| LC-3.1 Algebra | `66bba04`, `9b7bce3`, `92f63ce` |
| LC-4.1 Coordinates | `ae36c68` |
| GCSE-F1A capability safeguards | `502042e` |
| GCSE-F1B regression reliability | `f91cc24` |
| GCSE-F1C/F1D integration corrections | `9436f6a`, `938966f`, `d5458d4` |
| GCSE-F1E evidence protection | `a46d20e`, `e7ce034` |
| GCSE-F1F Coordinates route repair | `c4126b9` |
| GCSE-F1G navigation correction | `37312fb`, `48c6e29` |
| GCSE-F1H acceptance documentation | `f6b0ae5` |

## 4. Candidate tree identity

The destination is an ancestor of the source. I made a new disposable worktree, `unified_math_tutor_f1i_final_rehearsal`, detached at `cfa385c`, and ran `git merge --no-ff f6b0ae5` there:

| Item | Value |
|---|---|
| Rehearsal merge commit (local, discarded) | `ad4db14`, parents `cfa385c` and `f6b0ae5` |
| Merged tree | `7e872deb107f8e05ac13db8e2d396537be711b85` |
| `f6b0ae5^{tree}` | `7e872deb107f8e05ac13db8e2d396537be711b85` (identical) |
| Conflicts | none |

The shared-branch pointer was not changed.

This report is committed on its own branch, `docs/gcse-f1i-integration-preflight`, on top of `f6b0ae5`. That commit adds only this Markdown file (§13). The verified code tree is therefore unchanged by the report.

## 5. Test results (on the rehearsal merge)

| Check | Result |
|---|---|
| `flutter pub get` | OK |
| `flutter analyze` | No issues found |
| Full Flutter suite | **3,952 passed, 0 failed**. This is the same count as the F1G and earlier F1I runs, so no tests were lost. It includes the Ratio, Algebra and Coordinates content and journey tests, the Pitch and studio route tests, capability, compatibility and evidence-version tests, the `pumpUntil` failure test, direct-link Back tests and text-scaling sweeps. |
| `scripts/test_release_build_gate` | 43 OK |
| `scripts/test_l10n_approval_gate` | 22 OK |
| `scripts/test_lesson_capabilities_integration` | 3 OK |
| `scripts/test_lesson_capabilities_legacy_policy` | 4 OK |
| `scripts/test_autofill_ch_translation_csv` | 3 OK |
| `scripts/test_generate_ks5_premium` | 3 OK |
| `scripts/test_split_ch_translation_template` | 3 OK |
| `scripts/test_translate_ch_packs` | 4 OK |
| `scripts/lesson_release_gate.py --env prod` | PASS: 0 enabled for production, 0 approvals |
| `docs/content/review/verify_lc2re_pack.py` | PASS (1,762 checks) |

## 6. Content integrity and boundaries

| Check | Result |
|---|---|
| Ratio `lc1_ks3_ratio_foundations` contentHash | `e9c87a2bdbd9d10a484c03b33c89b87ee1e4ae8960bc5ee2eac5a4cd63fd16e8`, unchanged; no Ratio lesson or structure file changed since `cfa385c` |
| Algebra `lc3_ks3_linear_equations` contentHash | `c0fe3373ec6bab2b14b6cdc8c79f645540e9f6ccbdc563b1014fd154a1e49f6b` (matches the pin in `lesson_lc31_algebra_content_test.dart`) |
| Coordinates `lc4_ks3_coordinates_translation` contentHash | `b34334030f090ee0363c48d547a139fe100db501b2a0f147aeca9e3b1982195e` (as recorded in F1F) |
| Production lessons | `production.enabledLessons` is `[]` and `allowPendingReview` is `false`. Development and UAT list Ratio, Algebra and Coordinates, pending review. |
| `scripts/lesson_release_gate.py --env prod` | PASS: 0 lessons enabled for production, 0 with valid educational approval |
| Evidence policy | The index declares policy 3 (Ratio) and policy 1 (Algebra, Coordinates). No `evidenceProfiles` field and no policy 4 anywhere in `assets/` or `lib/`. GCSE counting policy v4 is not activated. |
| Educator approvals | `assets/lessons/approvals.json` is unchanged from `cfa385c` (`records: []`). The LC-3.2 Algebra decision form is blank, including its signature. |
| Historical learner records | No storage key, record schema or migration changed in `lib/`. Records written under policy 3 are read unchanged. |
| Source governance | No governance, source or licence file is in the diff. The WSL curriculum lab (`c955220`) was not touched. |
| Localisation approvals | No approval records are added. |

## 7. Pixel and TalkBack evidence (from earlier reports; no device operations in F1I)

- **GCSE-F1G, Pixel 6a, Android 17**, isolated UAT package `com.quantumlab.mathtutor.gb.f1euat`. These all passed:
  - the Coordinates "Open activity" opens Pitch Coordinates;
  - Back returns to the Coordinates Hub;
  - Back after a direct link to a lesson returns to that lesson's topic Hub;
  - teaching-only actions behave correctly;
  - progress recovers after a restart;
  - no unintended records were written.

  200% text was checked in light and dark, portrait and landscape.
- **GCSE-F1H APK provenance:** the tested APK's compiled Dart sources match `37312fb`. It is byte-identical to the installed UAT build.
- **TalkBack: PASS, owner-reported** (2026-12-05). This is the owner's attestation, not independent verification. No transcript, screenshots or per-item focus results exist. Automated semantics tests cover spoken maths in worked examples.

## 8. Proposed pull request (not opened)

**Title:** Math Intelligence: Integrate Algebra, Coordinates and lesson compatibility safeguards

**Base:** `feature/math-intelligence-v2` at `cfa385c1d35a48d541bd4a2e5f1823760ca3151e`
**Compare:** `integration/gcse-f1i-candidate`, pushed from `docs/gcse-f1i-integration-preflight` (`f6b0ae5` plus this report)
**Merge method:** create a merge commit

The proposed description is in Appendix A.

## 9. Exact proposed remote operations (each needs explicit owner authorisation)

Run from an isolated worktree, never the protected checkout:

1. `git ls-remote origin refs/heads/feature/math-intelligence-v2`: it must still return `cfa385c1d35a48d541bd4a2e5f1823760ca3151e`; otherwise stop and repeat the preflight. Re-check open PRs #2 and #4.
2. `git tag backup/f1i-pre-merge-feature-mi-v2 cfa385c1d35a48d541bd4a2e5f1823760ca3151e` (local only).
3. `git push origin docs/gcse-f1i-integration-preflight:refs/heads/integration/gcse-f1i-candidate`
4. Open a PR from `integration/gcse-f1i-candidate` into `feature/math-intelligence-v2`, with the title in §8 and the description in Appendix A.
5. Once CI and review are complete and the owner explicitly approves, merge with **Create a merge commit**.
6. Check the merge: its first parent is `cfa385c`, and its tree equals the candidate branch tree.
7. Re-check the protected checkout's fingerprint.

## 10. Rollback

- **Before the merge:** close the PR and delete the remote `integration/gcse-f1i-candidate` branch. The shared branch is unaffected.
- **After the merge:** open a revert PR with `git revert -m 1 <merge commit>`. Never force-push the shared branch. The local tag `backup/f1i-pre-merge-feature-mi-v2` records `cfa385c`.
- **Learner data:** nothing is migrated. A revert removes the Algebra and Coordinates lessons from development and UAT builds. Any `lesson_viewed` records already written for them stay on the device and are ignored.

## 11. Outstanding approvals and follow-ups

- **Educational review:** every lesson is pending review. Ratio has the LC-2R.E pack, Algebra the LC-3.2 form and Coordinates the F1F hash. Educator decisions E-1 to E-15 are open.
- **Release owner sign-off:** the 45-row authority sign-off is unauthenticated (the trust key is pending registration).
- **Swiss translations:** pending linguistic review.
- **Follow-ups:**
  - Learn-screen maths speech and wrapping;
  - the Android backup and children's learning-record privacy decision (the manifest declares no backup rules);
  - independent TalkBack verification;
  - resolving conflicts with PRs #2 and #4.

## 12. Recommendation

- **Engineering integration:** GO for the operations in §9, **subject to explicit owner authorisation** and step 1 still returning `cfa385c`.
- **Educational acceptance:** NO-GO.
- **Public release:** NO-GO.

## 13. Protected checkout and local artefacts

| Item | Result |
|---|---|
| Protected checkout `D:/AI/Quantumlab/apps/edex/unified_math_tutor` | HEAD `5f49c50`, 24 pending changes, fingerprint `6ffe17451c970287`, the same at the start and the end. Not fetched, reset, stashed or modified. |
| Other worktrees and branches | The worktree list and every branch and tag ref match the snapshot taken at the start, apart from the one new branch below |
| New local branch | `docs/gcse-f1i-integration-preflight` (this report on top of `f6b0ae5`) |
| Temporary artefacts | The disposable worktree `unified_math_tutor_f1i_final_rehearsal` and its discarded merge `ad4db14` were removed after verification. Logs are in the session scratchpad only. |
| Not done | No push, remote PR, merge, deployment, Pixel/ADB operation, WSL lab change, question generation, policy-v4 activation or sign-off change |

## Appendix A: proposed PR description

### Summary

This merges the verified GCSE-F1 integration candidate into the shared Math Intelligence branch. It adds two teaching-only lessons (KS3 Algebra and Coordinates), safeguards so that lessons with answer formats the app cannot handle yet fail closed, test-reliability fixes, and the Coordinates and navigation repairs found during device acceptance. Every lesson stays **disabled in production** and **pending educational review**.

- **Destination:** `feature/math-intelligence-v2` at `cfa385c1d35a48d541bd4a2e5f1823760ca3151e`.
- **Source:** `f6b0ae508076bcc5b3b53d95ac8462301c70b462`, plus one commit that adds only the GCSE-F1I preflight report.
- **Shape:** 19 commits and 102 files before the report (+13,200 / −239). That is 15 non-merge commits and 4 internal integration merges, with no duplicate patches.

### Engineering changes

| Area | Commits |
|---|---|
| LC-3.1 KS3 Algebra: teaching-only lesson, signed-integer input, assessment contracts prepared, blank educator decision form | 66bba04, 9b7bce3, 92f63ce |
| LC-4.1 Coordinates: teaching-only lesson | ae36c68 |
| F1A: fail closed on unsupported answer contracts (capability gating) | 502042e |
| F1B: lesson-resume test hang fixed; policy record handling hardened | f91cc24 |
| F1C/F1D: packs with no evidence policy are treated as policy 2; lesson capabilities declared for Algebra and Coordinates | 9436f6a, 938966f, d5458d4 |
| F1E: external evidence never counts for a supporting objective (guard restored) | a46d20e, e7ce034 |
| F1F: Coordinates "Open activity" opens Pitch Coordinates; `pumpUntil` fails loudly; worked-example maths keeps expressions together at large text sizes | c4126b9 |
| F1G: Back after a direct link to a lesson returns to that lesson's topic Hub | 37312fb, 48c6e29 |
| F1H and F1I: TalkBack acceptance record, merge plan and integration preflight | f6b0ae5 and the report commit |

### Verification

All checks ran on a disposable rehearsal: `cfa385c` merged with `--no-ff f6b0ae5`. The merged tree equals `f6b0ae5`'s tree (`7e872deb…`), with no conflicts.

- **Flutter:** 3,952 passed, 0 failed. `flutter analyze` found no issues.
- **Python release-gate suites:** 43 + 22 + 3 + 4 + 3 + 3 + 3 + 4 tests, all OK.
- **Production lesson gate:** PASS. **LC-2R.E review-pack verifier:** PASS (1,762 checks).

### Lesson-content integrity

- **Ratio** contentHash `e9c87a2b…fd16e8`: unchanged, and no Ratio file changed.
- **Algebra** `c0fe3373…49f6b`; **Coordinates** `b3433403…1982195e`.
- **Production:** `enabledLessons` is empty. The production lesson gate passes, with 0 lessons enabled and 0 approvals.
- **Evidence policy:** lessons declare policy 3 (Ratio) or policy 1 (Algebra, Coordinates). GCSE counting policy v4 is not active.
- **Records and approvals:**
  - `approvals.json` is unchanged and empty.
  - The Algebra educator decision form is blank.
  - No storage key, record schema or migration changed.
  - No source-governance file changed.

### Device acceptance

- **Pixel 6a, Android 17, isolated UAT package.** These all passed:
  - the Pitch route;
  - Back to the Coordinates Hub;
  - Back after a direct link;
  - teaching-only actions;
  - progress recovery after a restart;
  - no unintended records.

  200% text was checked in light and dark, portrait and landscape.
- **APK provenance:** the tested build's compiled Dart sources match `37312fb`.
- **TalkBack: PASS, owner-reported.**
  - This is the owner's attestation, not independent verification. There is no transcript, screenshot or per-item focus record.
  - Spoken maths, headings, focus order and focus after Back are covered only by that overall statement.
  - Automated semantics tests cover spoken maths in worked examples.

### Known follow-ups

- **Open PRs #4 and #2** also target this branch. #4 overlaps `lib/app/router.dart`, `topic_learning_hub_screen.dart` and the l10n files; #2 overlaps the l10n files. Whichever merges second must resolve conflicts and re-run the suite.
- **Learn-screen maths** speech and wrapping improvements.
- **Android backup and privacy:** no decision yet on backing up children's learning records. The manifest declares no backup rules.
- **TalkBack:** independent verification.

### Educational and release restrictions

- **No educational approval:** every lesson is pending review. Educational acceptance is **NO-GO**.
- **Not released:** no production enablement and no public release.
- **Educator decisions:** E-1 to E-15 are open.
- **Owner sign-off:** the 45-row authority sign-off is unauthenticated.
- **Swiss translations:** pending linguistic review.

### Recovery

- **Undo after merging:** open a revert PR with `git revert -m 1 <merge commit>`. Do not force-push.
- **Backup:** a local tag `backup/f1i-pre-merge-feature-mi-v2` points to `cfa385c`.
- **Learner data:** nothing is migrated, so a revert needs no data recovery.
