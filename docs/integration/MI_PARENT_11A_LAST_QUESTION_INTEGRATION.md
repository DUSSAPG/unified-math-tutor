# MI-PARENT-11A — Last-Question Evidence Repair (F-10-1 / B-1)

Date: 2026-12-19. Host-only. Nothing was merged, pushed or installed, and no device was accessed.

## 1. Revisions

| Role | Revision |
|---|---|
| Development branch (remote) | `origin/feature/math-intelligence-v2` @ `fc4eb96` (re-fetched 2026-12-19, unchanged) |
| PR #16 head | `6cf6674` (open, unmerged, independent approval outstanding) |
| Accepted parent line | `integration/mi-parent-09-pixel` @ `9c9c534` |
| MI-PARENT-10 audit | `integration/mi-parent-10-readiness` @ `dc5faef` (= `9c9c534` + audit report) |
| **This work** | Local branch `integration/mi-parent-11a-last-question` in worktree `unified_math_tutor_parent11a`: fix `d04306b`, Flight Path test `5d4d237`, reports (next commit) |
| Integration base | `4bdcfdd` = local `--no-ff` merge of `dc5faef` into `6cf6674`. Tree equals the MI-PARENT-10 trial merge `1ce8e19` plus the MI-10 report. |

No original branch was changed. The merge into `6cf6674` was conflict-free (only `lib/app/router.dart` overlapped, with an identical hunk).

## 2. Problem, as reproduced (Phase 1)

PR #16 saves a resumable checkpoint at the final question once its answer is checked: `currentStep == totalSteps`, `restorationPayload.answerChecked == true`. Parent support treated only `currentStep < totalSteps` as unfinished. Such a checkpoint was skipped, and evidence selection fell through to completed lesson history.

The MI-PARENT-10 probe was re-run unchanged on `4bdcfdd` with the fix temporarily stashed:

| Case | Before the fix | After the fix |
|---|---|---|
| A: 1/2 algebra, mid-session | `active`, algebra guide | unchanged |
| **B: 2/2 algebra, `answerChecked`, no history** | **`missing`**, no guide | `active`, algebra guide, source `continue_learning_checkpoint_v1`, session `cp-a` |
| **C: 2/2 algebra, `answerChecked`, plus a 3-day-old ratio completion** | **`completed`, ratio guide**, source `lesson_evidence_v1` | `active`, algebra guide, source `continue_learning_checkpoint_v1` |
| D: 1/2 algebra plus the same ratio completion | `active`, algebra guide | unchanged |

The same audit also showed that a fresh unfinished checkpoint which could not be interpreted still fell back to older lesson history. That covered a session with no topic (unfiltered) and one whose current practice content was unavailable. These fall under the same brief rule and are fixed as well.

## 3. Fix (Phase 2)

The fix touches `lib/dev/parent_intelligence/parent_support.dart` and `parent_progress.dart`. It is developer-only code behind the existing compiled gate; no production code is touched. It is read-only and deterministic.

### 3.1 Every saved step count is classified

Payload validation runs for every checkpoint, including the final step. The existing rules apply: question count equals the total, answer count equals the step, and no duplicate IDs.

A fresh checkpoint (30 days or newer) is then classified as follows:

| Checkpoint state | Result |
|---|---|
| `currentStep < totalSteps` | Unfinished. Existing MI-PARENT-06/08 matching. |
| Final step, `answerChecked`, completion not committed | **Unfinished** (feedback showing). Same matching: exact stage, canonical topic, every saved question resolves in the current stage pack, every `subtopicId` covered by the MI-PARENT-08 mapping. |
| Final step, completion committed to practice history | **Not unfinished.** Treated exactly as the cleared checkpoint, as Home and the PR #16 resolver already do. |
| Final step, no `answerChecked`, not committed | `unavailable`. Recorded topic shown, no guide, no older topic. |
| Final step, practice history unreadable | `unavailable`. Recorded topic shown, no guide, no older topic. |
| No exact canonical topic/stage coordinate (e.g. unfiltered) | `unsupported`. Returned instead of falling back to older history. |
| Current practice content unavailable | `unavailable`. Returned instead of falling back. |
| Covered topic and stage, unmapped subtopic, or topic without a guide | `unsupported` with the recorded topic (existing behaviour). |

Only a checkpoint more than 30 days old may yield to completed lesson evidence. That is the existing contract, and it is unchanged.

### 3.2 Committed versus answered final question

PR #16's `_finishSession` commits the practice result to `practice_session_history`, tagged with `sessionId` (equal to the checkpoint ID) and `learnerScopeId`. Only then does it clear the checkpoint. It returns early, leaving the checkpoint in place, if the screen unmounts or the learner scope changes.

Resumable modes complete only from the final question, after the checkpoint was saved with `answerChecked: true`. A committed but uncleared checkpoint is therefore byte-identical in shape to "final question, feedback showing", and only the history can tell them apart.

`parentCommittedPracticeSessionIds(rawHistory, scope)` returns this profile's committed session IDs:
- entries of other profiles are ignored;
- legacy entries without both IDs are ignored;
- it returns `null` (unknown) if the stored value cannot be decoded.

The history is consulted only at the final step, so corrupt shared history cannot affect mid-session evidence. Its answers and counts are never projected into parent views; PC-2 is unchanged.

### 3.3 Progress snapshot

`projectParentProgress` no longer lists a committed but uncleared checkpoint as an unfinished practice checkpoint. A final-question checkpoint with feedback showing is still listed (for example "3 of 3 steps recorded").

### 3.4 Invariants preserved

- **Profile separation:** explicit per-profile keys; committed IDs are filtered to the same scope.
- **Personalised support:** synthetic profiles only, behind the compiled gate.
- **No writes:** no write, remove, migration or quarantine of checkpoints, lesson evidence or practice history; verified byte-for-byte in tests.
- **No fabrication:** no completion or mastery is invented.
- **Guide mapping:** the MI-PARENT-08 fail-closed guide mapping is unchanged.

## 4. Regression hardening

- `test/parent_last_question_evidence_test.dart` adds 27 tests: Phase 3 items 1–10, plus the MI-PARENT-10 probe kept verbatim as a permanent regression.
- The full method and results are in `docs/qa/MI_PARENT_11A_REGRESSION_ACCEPTANCE.md`.

### Flight Path line-ending test (investigated separately)

**Root cause.** `test/flight_path_3d/compass_annotation_test.dart` reads `scene_flight_renderer.dart` as text and asserts on a substring containing `\n`. The repository uses `core.autocrlf=true` and has no `.gitattributes`, so on-disk line endings depend on how a worktree was created:
- in parent08 and product17 this file is LF (0 CR);
- in every fresh `git worktree add` it is CRLF (304 CR).

The blob is LF, so CI on Linux is unaffected.

**Fix.** The fix is test-only: one `.replaceAll('\r\n', '\n')` after reading. It passes with both the CRLF and the LF checkout, and it requires no manual step in new worktrees.
- No Flight Path production file changed, and there is no `.gitattributes` policy change.
- A scan of every test that reads source text found **no other** assertion that depends on newline bytes.

## 5. Residual items (not changed here)

- **F-11A-1 (pre-existing PC-2, for product/educator decision).** After a practice session completes, parent support falls back to the most recent completed **lesson** evidence, which can be older and on a different topic. Completed plain practice is not parent evidence.
  - This is unchanged and labelled truthfully ("most recent valid completed lesson practice").
  - A committed but uncleared checkpoint now reads identically, rather than being shown as unfinished.
- **F-09B-1:** "no matching guide yet" wording for subtopic mismatches (unchanged).
- **ED-07-1 to ED-07-5:** educator items (unchanged).

## 6. Blockers after MI-PARENT-11A

| ID | Status |
|---|---|
| B-1 (F-10-1) | **Closed on the local integration branch.** Device behaviour is not retested (no device access in this brief). |
| B-2 | **Open.** PR #16 still needs independent approval and merge. The strict up-to-date rule then requires this work on the post-PR #16 target, CI 3/3, and a separate independent approval. `4bdcfdd` is a local merge base, not a PR head. |
| B-3 | **Open.** CI still runs no pilot or lab parent tests (now 273 and 282), has no Parent Intelligence release-isolation markers, and has no `miParent03` guard step. |
| B-4 | **Open.** The six Codex commits (`3e91aa1`, `9535123`, `0dbbc3b`, `9d60984`, `5c9c2c1`, `52ecc0d`) still carry local user-profile paths and need a sanitised replay before any push. This branch contains them through `dc5faef`, so it must not be pushed as is. |

## 7. Recommendation

- **MI-PARENT-11A: PASS (host).** F-10-1 is eliminated under the combined PR #16 + Parent Intelligence code, with deterministic regressions and learner data preserved.
- **Development integration: still NO-GO**, on B-2, B-3 and B-4. This result does not authorise integration.
- Educational acceptance: **NO-GO**. Public release: **NO-GO**.
