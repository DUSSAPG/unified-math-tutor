# GCSE-F1H — TalkBack Acceptance Record and Shared-Branch Merge Plan

| | |
|---|---|
| Branch | `docs/gcse-f1h-talkback-merge-plan` (local only) |
| Parent | `48c6e29` (the GCSE-F1G report), on `fix/gcse-f1g-navigation-acceptance` |
| Date | 2026-12-05 |
| Scope | Documentation and integration planning only. No merge, push, release, lesson enablement or approval. |

**Recommendation:** **GO** for a *separate, owner-authorised, controlled* merge execution under the conditions in §6. This document does not execute it.

- Educational acceptance: **NO-GO.**
- Public release: **NO-GO.**

## 1. Preflight

| Check | Finding |
|---|---|
| Repository | `origin` = `https://github.com/DUSSAPG/unified-math-tutor.git` |
| Candidate branch | `fix/gcse-f1g-navigation-acceptance` at `48c6e29da97bbaf069939b7477f745de7e7b56af`, clean worktree. `37312fb` and `48c6e29` both exist. |
| Shared branch | `feature/math-intelligence-v2` on `origin`, at `cfa385c1d35a48d541bd4a2e5f1823760ca3151e` ("Merge pull request #13", 2026-12-02). Checked live with `git ls-remote`; nothing was fetched. |
| Local branch of the same name | `feature/math-intelligence-v2` = `5f49c50`. This is the protected checkout's branch. It is an **ancestor** of `cfa385c`: 60 commits behind, with 0 of its own. It is not the shared head. |
| Protected checkout | `D:\AI\Quantumlab\apps\edex\unified_math_tutor`, HEAD `5f49c50`, 24 pending changes, fingerprint `6ffe17451c970287`. Checked before and after this work; unchanged. |
| Existing F1H work | None (no branch, commit or document) |
| Branches and worktrees | All preserved. Only the new local branch `docs/gcse-f1h-talkback-merge-plan` was created. |

## 2. Manual TalkBack acceptance record

| Field | Value |
|---|---|
| **Result** | **PASS, owner-reported** |
| Source | The owner's explicit confirmation, given in ChatGPT: "talk back pass". It was relayed into this session in the GCSE-F1H brief; this session did not receive it directly. |
| Evidence type | Owner attestation |
| Platform | Pixel 6a (Android 17) |
| Application | `com.quantumlab.mathtutor.gb.f1euat`, the GCSE-F1G isolated UAT build (§3) |
| Date | 2026-12-05 |
| Tester and observer | The owner. No independent observer is recorded. |

### What each kind of evidence covers

| Evidence | Origin | Covers |
|---|---|---|
| Automated semantics-tree checks | Widget tests in the 3,952-test suite (F1F/F1G) | Spoken maths replaces the visual maths for worked examples (`problemSpoken`, `workingSpoken`, `answerSpoken`; for example "Solve 5 x minus 3 equals 27."); `LessonMathText` announces the original text; text scaling sweeps |
| Device accessibility tree (uiautomator, F1G) | Read from the Pixel, not TalkBack | Each worked-example step is one merged node with spoken maths ("Step 2 / … / 17 plus box equals 21"). The Coordinates supporting objective and its note form one node. Learn-screen coordinate pairs are exposed as written, for example "(−4, 1)". |
| Physical navigation and visual checks (F1G) | adb-driven on the Pixel | Navigation items 1–7 and 200% text in light/dark and portrait/landscape (F1G report §4–§5) |
| **Manual TalkBack** | **Owner attestation only** | An overall PASS. No transcript, screenshots, focus sequence or per-item results were supplied, and this document does not invent any. |

### Not separately documented

The owner's overall PASS covers these, but no per-item evidence exists for them:

- How TalkBack voiced spoken maths in Learn and in worked examples, including how Learn-screen coordinate pairs such as "(−4, 1)" were read, since they have no spoken form;
- heading navigation;
- reading of objectives and supporting ideas;
- labels of activity controls (Open activity, Worked examples, Finish lesson);
- focus order;
- focus placement after Back, including after a direct link.

This record does **not** certify that each accessibility criterion was individually verified. It is not educational approval, and it is not public-release accessibility certification.

### Device observations made while preparing this record (read-only)

- TalkBack is currently enabled on the device (`enabled_accessibility_services` = TalkBack), and Android Settings was in the foreground. This is consistent with a TalkBack session having taken place. Device settings were left as found.
- The isolated app's lesson store holds no records later than 16:59:02 UTC, which is the end of the F1G automated checks. All earlier records are intact.
  - This neither confirms nor contradicts the attestation. Reopening the app from Recents resumes the screen already open, which writes no record.
  - It does show that the TalkBack session added no learner records: no completions, answers or evidence.

## 3. APK identity and acceptance boundary

| Check | Result |
|---|---|
| Package identifier | `com.quantumlab.mathtutor.gb.f1euat` (aapt badging of the local APK; `dumpsys package` on the device) |
| Version and build | `versionName 1.0.0-f1g`, `versionCode 1`, minSdk 24, targetSdk 36, debug build with `--dart-define=ENV=uat` |
| Signing certificate | `CN=Android Debug, O=Android, C=US`; SHA-256 `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763`; APK Signature Scheme v2. A debug key, not a release key. |
| Local APK | `build/app/outputs/flutter-apk/app-debug.apk`, SHA-256 `3a720858ac4be35c849f50cb72534add0576515d366d515449c163f4c08d5292`, built 2026-12-05 16:40:34. That is after `37312fb` (committed 16:38:09) and before `48c6e29` (17:00:51). |
| Installed package | The device's `base.apk` SHA-256 is `3a720858…08d5292`, **byte-identical** to the local APK. `lastUpdateTime` is 2026-12-05 16:41:22, the F1G install; nothing has been reinstalled since. |
| Source provenance | **VERIFIED against `37312fb`.** The debug kernel (`kernel_blob.bin`) embeds full Dart source. Every library compiled into the APK matches `37312fb` exactly: 372 of 409 `lib/` files, the other 37 being uncompiled (unreachable) files, with **0 compiled-but-different**. `lib/app/router.dart` matches `37312fb` but not `c4126b9`, so the build includes the F1G fix. Lesson assets in the APK match the commit (Coordinates byte-identical; Ratio and Algebra identical apart from line endings). The Pitch route is the corrected `/math-studio/interactive-labs/…`. |
| Non-Dart build input | The temporary, uncommitted debug `applicationIdSuffix ".f1euat"` and `versionNameSuffix "-f1g"` in `android/app/build.gradle.kts`, reverted after the build (recorded in F1G §3). It is not part of any commit. |
| Boundary | The tested build is the F1G code (`37312fb`). `48c6e29` and this F1H commit add documentation only, so no rebuild is required. Nothing was installed, uninstalled or changed on the device for F1H. |

## 4. Git ancestry and integration inventory

```
merge-base(candidate 48c6e29, shared cfa385c) = cfa385c
commits only in candidate (cfa385c..48c6e29) = 18   (+1 with this F1H commit)
commits only in shared    (48c6e29..cfa385c) = 0
=> the shared head is an ancestor of the candidate: fast-forward possible, no conflicts
```

Diff `cfa385c..48c6e29`: 101 files, +12,987 / −239.

### Candidate-only commits

| Workstream | Commits |
|---|---|
| LC-3.1 KS3 Algebra | `66bba04` foundation, `9b7bce3` assessment contracts, `92f63ce` educator decision form; merged at `fe21144` |
| LC-4.1 Coordinates | `ae36c68`; merged at `138a3d8` |
| GCSE-F1A compatibility safeguards | `502042e` |
| GCSE-F1B regression reliability | `f91cc24`; merged at `8e8b018` |
| GCSE-F1C/F1D integration corrections | `9436f6a` legacy-policy fallback (merged at `b8c72bb`), `938966f` lesson capabilities, `d5458d4` F1D report. F1C was a disposable rehearsal (`bf226b6`), deliberately not included. |
| GCSE-F1E supporting-objective evidence protection | `a46d20e` fix, `e7ce034` report |
| GCSE-F1F Coordinates route and test fixes | `c4126b9` |
| GCSE-F1G navigation repair | `37312fb` fix, `48c6e29` report |
| GCSE-F1H (this) | documentation only |

- **Duplicate check:** the shared branch has no commits outside the candidate, so nothing is duplicated and no cherry-pick is needed. The LC-3.1, LC-4.1 and F1x branches exist only locally (not on `origin`), so no other path can bring them in twice.
- **Uncommitted work:**
  - The candidate and F1H worktrees are clean.
  - The protected checkout has 24 pending changes on a local branch that is behind the shared head. These are outside the merge. Of their files, 14 (`lib/l10n/app_en.arb` and 13 `app_localizations*.dart`) are also changed by the candidate, and 20 were already changed upstream after `5f49c50`.
  - This is a **later reconciliation risk for the owner**, not a conflict for this merge. The merge never touches that checkout.
- **Compatibility rehearsal:** the shared head has not moved since the candidate's base (`cfa385c`), so the merged tree equals the candidate tree that already passed 3,952/0. **No new isolated compatibility rehearsal is needed** unless `origin/feature/math-intelligence-v2` has moved when the merge is executed (see step 1 below).
- **Open pull requests** against the shared branch could not be listed (the `gh` CLI is unavailable here). They must be checked at execution (step 1).

## 5. Proposed merge procedure (not executed)

| | |
|---|---|
| Source | `docs/gcse-f1h-talkback-merge-plan` at the F1H commit, which contains `48c6e29` → `37312fb` → … → `cfa385c` |
| Destination | `origin/feature/math-intelligence-v2` at `cfa385c1d35a48d541bd4a2e5f1823760ca3151e` |
| Common ancestor | `cfa385c` (verified) |
| Strategy | **Pull request with a merge commit**, matching the branch's convention (PRs #5–#13 were merged as "Merge pull request #N"). The merge commit's tree equals the source tree. A local `--ff-only` merge plus push is equally conflict-free, but leaves no PR record. |
| Anticipated conflicts | **None**, because the destination is an ancestor of the source. If the destination has moved, stop and run a new isolated rehearsal (step 1). |

### Steps (owner-authorised execution only; never in the protected checkout)

**1. Re-verify the destination.**
- Run `git ls-remote origin refs/heads/feature/math-intelligence-v2`. It must equal `cfa385c1d35a…`.
- List open PRs against `feature/math-intelligence-v2`. If the destination has moved, or a PR is about to land, stop: a fresh isolated merge rehearsal plus the full suite is required.

**2. Record a local backup ref.** Run `git tag backup/f1h-pre-merge-feature-mi-v2 cfa385c` (local only).

**3. Rehearse the merge in a new isolated worktree.**
```
git worktree add ../unified_math_tutor_f1h_merge cfa385c   (detached)
git -C ../unified_math_tutor_f1h_merge merge --ff-only <F1H commit>
```
Expect a fast-forward. Confirm `git diff <F1H commit> HEAD` is empty.

**4. Post-merge verification,** in that worktree:
- `flutter pub get`, `flutter analyze`: expect no issues.
- `flutter test`: expect 3,952 passed, 0 failed.
- `py -3 test_*.py` in `scripts/`: all OK.
- `py -3 scripts/lesson_release_gate.py --env prod`: expect `lessons enabled for production: 0`, PASS.
- `py -3 docs/content/review/verify_lc2re_pack.py`: expect 1,762 PASS.
- Content hashes: Ratio `e9c87a2b…fd16e8`, Algebra `c0fe3373…49f6b`, Coordinates `b3433403…1982195e`.
- Restore registrant churn: `git checkout -- linux/flutter macos/Flutter windows/flutter untranslated_messages.txt`.

**5. Publish** (needs the owner's explicit go):
- Push the source branch, for example `git push origin docs/gcse-f1h-talkback-merge-plan:integration/gcse-f1h-candidate`.
- Open a PR into `feature/math-intelligence-v2`, review it, and merge it with a merge commit.
- Do not force-push. Do not push to `main`.

**6. Confirm.**
- `git ls-remote` shows the new merge commit.
- `git diff <merge commit> <F1H commit>` is empty.

**7. Preserve the protected checkout,** before and after:
- `git -C <protected> rev-parse --short HEAD` = `5f49c50`;
- the pending count is 24;
- the fingerprint, from Git Bash in the protected checkout:
  `(git status --porcelain; git diff; git diff --cached; cat test/learning_analytics_responsive_layout_test.dart test/recall_cards_filter_selection_reveal_test.dart) | sha256sum | cut -c1-16` = `6ffe17451c970287`.
- Never run `pull`, `checkout`, `reset`, `stash` or `clean` there. Do not move the local `feature/math-intelligence-v2` ref; it is checked out in the protected checkout.

### Rollback and recovery

- **Before publishing:** delete the rehearsal worktree. Nothing shared has changed.
- **After a PR merge:** open a revert PR with `git revert -m 1 <merge commit>`. The shared history stays linear and auditable; do not force-push.
- **After an unintended fast-forward push:** a revert PR for the range `cfa385c..<F1H commit>`, or, only with explicit owner approval, a force-reset of the remote branch to the `backup/f1h-pre-merge-feature-mi-v2` tag.
- **Learner data:** the merge carries no data migration. Policy-3 records and lesson stores are untouched, so a rollback needs no data recovery.

### Required owner authorisation

Before execution, the owner must explicitly authorise:
1. pushing a branch to `origin`;
2. opening and merging the PR into `feature/math-intelligence-v2`, with the strategy chosen above;
3. accepting this TalkBack record as attestation-level evidence for the engineering merge.

None of these is given by this document.

## 6. Outstanding acceptance boundaries (unchanged by this merge)

- GCSE counting assessment policy v4 remains **proposed** (not activated).
- Fraction and unordered-list production validators are **not enabled** (the GCSE-F0 prototype is test-only).
- Educator decisions **E-1 to E-15 remain open**.
- The **45-row authority sign-off remains unauthenticated**: no owner signature, no registered fingerprint.
- **Swiss translations** remain pending linguistic review.
- **Learn-screen maths:** wrapping protection and spoken forms (for example for coordinate pairs) remain outstanding.
- **Android backup and children's learning-record privacy:** decisions are outstanding. The manifest declares no `android:allowBackup`, `fullBackupContent` or `dataExtractionRules`, so Android's default (backup enabled) currently applies to learner records.
- **No lesson is authorised for production:** the production `enabledLessons` list is empty and `approvals.json` has none.

The manual TalkBack PASS is **not** educational approval and **not** full public-release accessibility certification.

## 7. Validation (F1H)

| Check | Result |
|---|---|
| Files changed by F1H | This document only |
| Learner content, lesson assets, hashes | Unchanged: Ratio `e9c87a2b…`, Algebra `c0fe3373…`, Coordinates `b3433403…` |
| Grading behaviour and Flutter source | Unchanged (no `lib/` or `test/` changes) |
| Production lessons | 0 enabled (`lesson_release_gate.py --env prod`: PASS) |
| Educator and owner governance records | Unchanged (no changes under `docs/content/review/`, `assets/`, `scripts/`) |
| Protected checkout | `5f49c50`, 24 pending changes, `6ffe17451c970287`, unchanged |
| Full suite | Not re-run: no source change since the F1G run at `37312fb` (3,952/0) |

## 8. Recommendation

**GO for executing a separate, controlled merge** of this branch into `feature/math-intelligence-v2`, using the §5 procedure and only after the owner's explicit authorisation. The conditions are:

- the destination is still `cfa385c` at execution;
- no open PR conflicts;
- the post-merge verification in the isolated worktree reproduces 3,952/0, a clean analyze, PASS on all gates, and unchanged hashes.

Educational acceptance: **NO-GO.** Public release: **NO-GO.**
