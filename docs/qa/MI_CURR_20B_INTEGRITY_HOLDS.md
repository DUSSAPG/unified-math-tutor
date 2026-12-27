# MI-CURR-20B: question-integrity holds and family-test suitability

Status: **host implementation complete, committed locally only**. Not pushed or
merged. No device was accessed and nothing was installed.

Educational approval and public release remain **NO-GO**.

## 1. Source and derivation

### Base

This work sits on top of the MI-DEVICE-12 integration candidate.

| Item | Value |
| --- | --- |
| Base | integration candidate `003c980` (MI-DEVICE-12; APK source `f6ed927`) |
| Branch / worktree | `feature/mi-curr-20b-integrity-holds` / `unified_math_tutor_curr20b` |
| Commits | `c159f94` (implementation), `876ca35` (stage-wide pool pins), followed by this report |

### MI-CURR-20A inputs

The hold manifest was used exactly as delivered.

| Item | Value |
| --- | --- |
| 20A lab commit | `30e8b8a150a1dc33e230ba00168c6f04626fbc39` |
| 20A hold package SHA-256 | `9467108de998875b9c554d80778948ef8c5ca9d493a5e80639c87c33ce41f06e` |
| 20A manifest file SHA-256 | `bd44d1e09c4e371035dda46a3e00c7da870ffd6a33e4ef62872c87b8233a1f7e` |
| 20A internal `manifest_sha256` | `d5845bfbe43ac7be4551e21d6042bc274248d2b1bd67884636f57bbf636dd158` |
| 20A bound app source | `08aa19d` |

### Holds

| Item | Value |
| --- | --- |
| Logical holds | 68, all `review_state: PENDING`: 36 confirmed mathematical errors, 19 with multiple valid answers, 13 requiring educator judgement |
| Exact selectors | 340 across 9 assets: 68 English scored, 204 Swiss scored (gated), 68 unscored corpus |

### Why 08aa19d is a valid binding

The packs in `003c980` are byte-identical to those in `08aa19d`: there is no
asset, pubspec or lockfile difference between the two.

### How the app copy is produced

`scripts/integrity_holds.py build` produces the app's copy of the holds. It
first refuses to run unless the manifest file SHA-256 matches, then re-verifies
both the manifest checksum and every entry checksum.

It then writes two files:

- **`tool/integrity_holds/mi_curr20b_hold_list.json`**: a reduced,
  self-checksummed hold list (`hold_list_sha256` `670cb3c8…`). It contains
  exact identities and provenance only, and is not bundled into the app.
- **`lib/core/integrity_holds/mi_curr20_hold_selectors.g.dart`**: the
  compiled constant the app enforces. It is not loaded at runtime, so the
  failure mode "the hold file is missing" cannot occur.

## 2. Exact question identities

`scripts/integrity_holds.py check` runs locally and in the CI `python-gates`
job as `test_integrity_holds`. It proves that each of the 340 selectors names
exactly one row in the bundled asset. A selector matches only when all of the
following agree:

- the pack's SHA-256;
- the source line;
- the question id;
- the full-row SHA-256, using 20A's canonical encoding;
- the row's `packId` and `curriculumVersion`.

The result is 340 of 340 resolved across 9 assets, with 0 ambiguous identities.

The following cases are blocked with a named error and are never fuzzy-matched.
Each has its own negative test.

| Case | Error |
| --- | --- |
| Unknown identity | `missing_exact_question` |
| Duplicated selector | `duplicate_exact_selector` |
| Duplicated row | `duplicated_identity` |
| Drifted row | `row_version_mismatch` |
| Moved row | `row_line_mismatch` |
| Changed pack | `pack_version_mismatch` |
| Tampered list | `hold_list_checksum` |
| Generated Dart drifted from the list | `dart_constant_out_of_sync` |

**Answer keys.** No pack file was modified, which the unchanged pack SHA-256
values prove. Each held row is still present at its pinned line with its
original answer index. The rows are not served while their review is pending.

## 3. Enforcement point and question availability

### Where holds are enforced

Every practice-stage pack read goes through `JsonlPackLoader.load`. This
covers:

- Quick Start;
- Topic Drill;
- Continue Learning resume;
- the developer-only Parent Intelligence lab.

The loader now records `QuarantineReason.integrityHold` for every occurrence
of a held id in that exact asset. The hold check runs before the duplicate-id
rule, so later copies of a held id cannot slip through.

The unscored corpus (`ALL_merged_deduped.jsonl`) is filtered the same way,
although nothing in the app currently reads it. Assets with no holds are
returned unchanged; `build_confidence` is tested to confirm this.

### Pool sizes

All figures below were measured by host tests and match the 20A eligibility
simulation exactly.

| Pool | Raw | Previously quarantined | Before | Held | After |
| --- | ---: | ---: | ---: | ---: | ---: |
| en-GB KS2 | 10,030 | 0 | 10,030 | 0 | 10,030 |
| en-GB KS3 | 10,042 | 0 | 10,042 | 0 | 10,042 |
| en-GB KS4 | 18,462 | 541 | 17,921 | 36 | 17,885 |
| en-GB KS5 | 8,987 | 0 | 8,987 | 32 | 8,955 |
| de/fr/it-CH KS4 (gated) | 18,432 | 541 | 17,891 | 36 | 17,855 |
| de/fr/it-CH KS5 (gated) | 8,987 | 0 | 8,987 | 32 | 8,955 |

Every per-topic pool equals 20A's `after` figure.

- **Newly unfillable configurations (10, 20 or 30 questions): 0.** The 37
  thin-pool shortfalls that already existed are unchanged.
- **Quick Start and Topic Drill** for KS4 and KS5 never return a held id, and
  every affected topic still has questions.
- **The Year 7 entrance pack** is not affected (12/24, unchanged).

## 4. Saved sessions

### Previous behaviour

Before this change, tapping Resume on a session whose saved question had
disappeared called `invalidate()`, which deleted the checkpoint.

### New behaviour

`ContinueLearningDestinationResolver.referencesIntegrityHold` checks whether
the checkpoint's own saved question list includes a held question. This is a
pure check: it reads only the checkpoint and loads no pack. When it is true,
`attemptResumePracticeSession` returns the new typed outcome
`ContinueLearningResumeOnHold` and does **not** invalidate anything.

| Guarantee | How it is proven |
| --- | --- |
| Checkpoint kept byte-for-byte | The full SharedPreferences snapshot is identical before and after the attempt |
| No replacement question, no cleared answers | The resolver never builds a session that includes a held question |
| No new session started | Session history stays empty |
| Unrelated stale checkpoints behave as before | A checkpoint missing a non-held id is still invalidated, following the existing fail-closed rule |
| Sessions with only served questions still resume | Questions return in the same order |

### What the learner sees

Home shows a dedicated message (`homeResumeOnHold`) and no Resume button:

> "This saved session includes a question that is being reviewed, so it can't
> be resumed right now. Your saved answers are kept and no new session was
> started."

The Swiss locales use an explicit English fallback marked PENDING LINGUISTIC
REVIEW. `required_keys.json` and the gate pin are updated to 597 / 575 / 499.

Starting a new practice session remains the learner's own choice; this is the
existing behaviour.

## 5. ALI compatibility

`aliTopicEvidence` skips answers to held questions before they are counted,
so they never take up places in the 10-most-recent-answers window.

The hold lookup is exact by stage: the same id under another stage is not
held. Tests cover three behaviours:

- A learner whose only mistakes were on held questions is not sent to
  remedial practice because of them.
- Answers to questions that are still served keep counting.
- Repeated mistakes on held questions are not reported as repeated mistakes.

Legacy answers that have no `questionId` cannot be identified as held. They
are kept exactly as before; there is no guessing.

## 6. Historical learner results (not migrated)

Stored session history is never rewritten. Tests show that both the raw
`practice_session_history` bytes and the decoded records (question id and
selected answer) are unchanged after resume attempts and ALI reads.

**Limitation (disclosed, not changed):** history screens that already existed
still show each past answer as it was originally marked. A held question with
a wrong answer key may therefore show a correct past answer as incorrect.
Correcting this would require an owner decision to re-mark history, which is
out of scope here.

For family01 this has no effect: it is a separate package with no prior data,
so it cannot hold history that involves a held question.

## 7. Profile ownership

Holds are global content state. `QuestionIntegrityHolds` reads no learner
data, preferences, identity or scope.

A test with two learner profiles shows that each keeps its own checkpoint:

- A's checkpoint, which includes a held question, is reported as on hold and
  kept.
- B's checkpoint, which has served questions only, resumes.

Neither profile's checkpoint key nor the shared history bytes change when the
other profile is used. MI-PRODUCT-22 per-learner history scoping is unchanged.

## 8. Release isolation

All checks below were run on the host. Nothing was installed.

### Release build

The release build is the CI-parity build: `ENV=prod`, arm64, signed with a
throwaway key that was created and deleted during the run. It is never
distributed.

| Check | Result |
| --- | --- |
| `check_release_isolation.py --expect-package com.quantumlab.mathtutor.gb` | PASS: release AOT, no forbidden entries, 14 developer-only markers absent, 3 controls present, trusted curriculum asset policy PASS |
| `check_flutter_gpu_apk.py --expect absent` | PASS |
| Holds compiled into the release `libapp.so` | PASS: held question id present |
| Hold sources not packaged (`tool/integrity_holds`, the hold list, the 20A manifest) | PASS: absent from the APK |

### family01 vc2 candidate (built, **not installed**)

This candidate is built from `c159f94`. The only commit after it (`876ca35`)
changes test files only; there is no change under `lib/`, `android/`,
`assets/` or pubspec.

| Item | Value |
| --- | --- |
| File | `qa_evidence_private/MI_CURR_20B/apk/MI_CURR_20B_family01_vc2_c159f94_debug.apk` |
| SHA-256 | `a20c2faba3ccc6c48243b946d5e31b06a87cd8e0b3367876a65e20b16cc4927c` |
| Package | `com.quantumlab.mathtutor.gb.family01`, versionCode 2, versionName `1.0.0-family.c20b.c159f94` |
| Label | "MI Family Test" |
| SDK | minSdk 24, targetSdk 36 |
| Defines | `ENV=prod` only |
| Signer SHA-256 | `e9fbc282…a84130763` (host Android Debug key, the same as earlier family01/product01 builds) |
| Holds compiled in (`kernel_blob.bin`) | PASS |
| Flutter GPU overlay | absent (PASS) |

### Gradle guards

Every guard refused its invalid request:

- `miProduct01=false`
- `miParent03=false`
- a `MI_PARENT_*` define
- `miFamily01=false`
- family01 combined with product01: "isolated identities are mutually exclusive"
- family01 with the 3D prototype define: on `assembleDebug`, "family test requires exactly ENV=prod"
- family01 with `MI_CURR_CANDIDATE_VIEWER`

The developer-only 3D preview therefore remains excluded from family builds.

## 9. Host regressions

Everything below was run on the host; no device was used. Logs are in
`qa_evidence_private/MI_CURR_20B/logs`.

### Final results at `876ca35`

| Run | Result |
| --- | --- |
| `flutter analyze` | No issues |
| Full suite (`flutter test`) | **6,274 passed, 9 skipped, 0 failed** |

### Results at `c159f94`, with the same app source

| Run | Result |
| --- | --- |
| Parent pilot | 270/270 |
| Parent Android lab | 282/282 |
| Parent refused under `ENV=prod` | 177/177 |
| Parent refused under `ENV=uat` | 177/177 |
| Progress / resume / ALI / family identity set (now including `mi_curr20b_integrity_holds_test.dart`, `ks4_id_integrity_test.dart` and `jsonl_pack_loader_quarantine_test.dart`) | 260 passed, 1 skipped |
| Flight 3D | 226 passed, 2 skipped |
| Diorama checks | PASS |
| Python gate unit tests, now including `test_integrity_holds` | 69/69 |
| `integrity_holds.py check` | 340/340 selectors, 9 assets, 0 ambiguous |
| Release isolation and Gradle guards | All PASS (section 8) |

### What changed between the two commits

The first full run at `c159f94` had 4 failures. All four were stage-wide
pool-size pins that the holds change by exactly the 20A figures:

- KS4 Quick Start: 17,921 → 17,885
- KS5 Quick Start: 8,987 → 8,955

`876ca35` updates those pins only (tests, no app change). Every topic-level
pin was unchanged and still passed.

### Production localisation gate (expected FAIL)

`check_enabled_l10n.py` still blocks production release. Pending drafts are
1,671 (de_CH 597, fr_CH 575, it_CH 499), with 0 approved. This is the same
expected FAIL as MI-DEVICE-12 (596/574/498), plus the one new string per
locale.

### Tests added

| File | Tests |
| --- | --- |
| `test/mi_curr20b_integrity_holds_test.dart` | 26 |
| `scripts/test_integrity_holds.py` | 9, including 6 negative block cases |

## 10. Family-test suitability

### Decision

**family01 vc2 (built from `c159f94`): host suitability PASS.**

It is eligible for installation **only on your separate authorisation**. I have
not installed it. The on-device check is NOT TESTED because I have no Pixel
access.

**family01 vc1 (built from `f6ed927`): NOT SUITABLE.** It predates the holds
and must not be installed. It is preserved as an MI-DEVICE-12 artefact only.

### MI-DEVICE-12 findings

| Finding | MI-DEVICE-12 | MI-CURR-20B |
| --- | --- | --- |
| F-1: question-integrity holds not integrated (KS4/KS5) | REQUIRES FIX | **RESOLVED.** All 68 holds are enforced by exact identity in every build, including family01. Answer keys are unchanged and history is not migrated. Saved sessions are kept, not deleted. ALI evidence excludes held answers. |
| F-2: developer-only 3D preview | Excluded | **Still excluded.** The define is refused and the GPU overlay is absent. |
| No network, AI, purchase or analytics code; Parent Intelligence off; `enableDevUi` off | PASS | Unchanged (PASS) |
| MI-22 truthful availability; per-learner profile separation | PASS | Unchanged (PASS). Holds read no learner data. |
| KS2/KS3 holds | 0 | 0. KS2/KS3 serving is unchanged. |

### Disclosures that remain

These are not blockers:

1. **Auto-backup.** `allowBackup` uses Android's default, which is
   auto-backup on.
2. **Device-wide counters.** Streak and fuel counters are device-wide, not per
   learner.
3. **KS2/KS3 coverage rests on the MI-CURR-19 audit.** The 0 KS2/KS3 holds
   reflect the MI-CURR-19 integrity audit as consumed by 20A. KS2/KS3 were not
   re-audited here. Earlier MI-DEVICE-12 evidence remains: the sensitive-word
   scan found 0 hits.
4. **History screens show original marking.** Pre-existing history screens
   show past answers as originally marked (section 6). This does not apply to
   a fresh family01 install.
5. **Pending reviews.** All 68 holds remain `PENDING`. No correction, approval
   or replacement was made. The 13 precision/judgement items still need an
   educator decision.
6. **Approval status.** Educational approval: **NO-GO**. Public release:
   **NO-GO**.

### Not done, by instruction

- No Pixel access
- No APK installation
- No push
- No merge
- No modification of the protected checkout

The installation of product01 vc12 remains Codex's controlled task.
