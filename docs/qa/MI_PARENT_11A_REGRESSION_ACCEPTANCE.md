# MI-PARENT-11A — Regression Acceptance

Date: 2026-12-19. Host-only (Windows, Flutter 3.47.7). No device, APK, push or merge.

| Item | Value |
|---|---|
| Branch | `integration/mi-parent-11a-last-question` (local) |
| Integration base | `4bdcfdd`: local merge of `dc5faef` (parent `9c9c534` + MI-10 report) into PR #16 `6cf6674` |
| Target | `origin/feature/math-intelligence-v2` @ `fc4eb96` (unchanged) |
| Fix and test commits | `d04306b` (fix + 27 tests), `5d4d237` (Flight Path test-only) |

## 1. Reproduction (before the fix)

The MI-PARENT-10 probe was run unchanged on `4bdcfdd` with the fix stashed, in pilot mode (`ENV=dev MI_PARENT_PILOT=true`):

- **B:** final-checked 2/2 algebra with no records → `missing`, no guide.
- **C:** final-checked 2/2 algebra plus a 3-day-old ratio completion → `completed`, **ratio guide**, source `lesson_evidence_v1`.

After the fix, both return `active`, the algebra guide, source `continue_learning_checkpoint_v1`, session `cp-a`. Controls A and D are unchanged.

## 2. New regression tests: `test/parent_last_question_evidence_test.dart` (27)

| Brief item | Test(s) | Expected and verified |
|---|---|---|
| Original probe | Group "MI-PARENT-10 probe": A, B, C, D (verbatim fixtures) | B and C active algebra; never the ratio guide |
| 1. Final answered, feedback visible, no history | `1: no history` | `active`, algebra guide, checkpoint source |
| 2. Older same-topic history | `2: …` | Active checkpoint, not the lesson record |
| 3. Older different-topic history | `3: …`; `a newer completion still does not outrank…` | Active algebra; the existing "active beats newer completion" rule is kept |
| (stale rule kept) | `over 30 days old…` | Stale final checkpoint yields to a recent completion; alone it is `stale` |
| 4. Completion committed | `committed but uncleared equals the cleared state` (3 history variants); `another session ID…`; `all answers saved, no feedback…`; `unreadable history at the final step…`; `unreadable history cannot affect a mid-session checkpoint`; `progress snapshot…` | Committed equals cleared (identical `toJson`). Other IDs do not complete it. Uncommitted with no feedback, or unknown history, is `unavailable` with no older topic. Mid-session is unaffected. The snapshot lists final feedback as unfinished, and committed as not |
| (scoping) | `committed session IDs are read for exactly one profile` | Own scope only; legacy and empty IDs ignored; corrupt values → `null` |
| 5. Save & Exit then resume | Real-writer journey | Real `PracticeScreen` (PR #16) writes 3/3 with `answerChecked`. Parent `active` with the algebra guide before and after Save & Exit, and after resume into the same final feedback (Finish visible) |
| 6. Cold-restart persistence | Real-writer journey | Services reset and re-initialised from the persisted map only. Parent still `active`; PR #16 resolver still resumes with `answerChecked` |
| 7. Unsupported active topic plus older supported history | 4 tests | Topic without a guide (decimals) and unmapped subtopic (`sequences_linear`) → `unsupported` with own topic. Unfiltered session (final and mid) → `unsupported`, null topic. Content unavailable → `unavailable`. Never the ratio guide or a `lesson_evidence_v1` source |
| 8. Corrupt or incompatible checkpoint | 6 variants: duplicate IDs, answer/step mismatch, non-boolean `answerChecked`, step beyond the total, another profile, future schema | `unavailable`, no guide, no older topic, input unchanged |
| 9. Profile switching | Real-writer journey | B never sees A's session, topic or guide. A's view is identical whichever learner is active |
| 10. No learner-progress writes | Real-writer journey (every parent read); input-unchanged checks | Full `SharedPreferences` map byte-identical before and after each parent load |
| (commit path) | Real-writer journey | Finish commits exactly one history entry and clears the checkpoint. Restoring the exact final JSON (PR #16's early-return state) makes Home offer no resume, and the parent view equals the cleared state (support, counts, no unfinished entry) |

In the default (gate-off) run, the same file passes 27/27. Personalised support is asserted `unavailable` while the projection still works.

### Mutation checks (temporary, reverted byte-for-byte)

| Mutation | Result |
|---|---|
| M1: treat every final-step checkpoint as committed (re-creates F-10-1) | **14 fail**: probe B and C, items 1–3, the stale rule, two item-4 tests, four item-7 tests, and the real-writer journey |
| M2: restore the pre-11A fallback for a fresh uninterpretable checkpoint | **2 fail**: unfiltered session; content unavailable |

## 3. Integration verification (Phase 4)

| Check | Result |
|---|---|
| `flutter analyze` (full) | **No issues found** |
| Parent pilot suite, `ENV=dev MI_PARENT_PILOT=true`, all `test/parent_*` plus `mi_product15_parent_progress_compat_test.dart` | **273 passed, 0 failed** (MI-10: 246; +27) |
| Parent lab suite, plus `MI_PARENT_ANDROID_LAB=true` | **282 passed, 0 failed** (MI-10: 255; +27) |
| Parent default run, no defines | **177 passed** (150 + 27) |
| Gate refusal: `ENV=prod` and `ENV=uat`, each with `MI_PARENT_PILOT=true` (gate test plus new file) | **30 / 30 passed** |
| PR #16 navigation and resume regressions (13 files: resolver, service, checkpoint, MI-06/09 polish, MI-14 resume, MI-15 compat and usability, MI-17 system Back, MI-18 framework Back, practice continue-learning ×2, Topic Drill heading) | **217 passed, 1 existing skip, 0 failed** |
| Full suite, CI-equivalent `flutter test --no-pub` | **6,174 passed, 9 skipped, 0 failed** (= MI-10 net 6,147 + 27 new). The Flight Path test passed with no manual line-ending step on this fresh CRLF worktree. |
| Flight Path compass test, after the test-only line-ending fix | 37/37 with a CRLF checkout and 37/37 with an LF checkout; renderer unchanged |

## 4. Protected data

| Item | Result |
|---|---|
| Protected checkout `unified_math_tutor` | Fingerprint `6ffe17451c970287`, HEAD `5f49c50`, 24 dirty: unchanged |
| WIP backup `wip/fmiv2-5f49c50-20261216` @ `4f7d9f4` | 24/24 blob parity: unchanged |
| PR #16 / target / parent / audit branches | `6cf6674` / `fc4eb96` / `9c9c534` / `dc5faef`: unchanged |
| Learner data | No device access. In tests, parent reads leave the full preference map byte-identical. Only the test harness writes (fixtures, and the explicit restore of the real writer's final JSON) |

Private evidence (reproduction output, mutation results, logs) is sealed in `qa_evidence_private/MI_PARENT_11A/` with `SHA256SUMS`. It is not part of the repository.

## 5. Decision

- **MI-PARENT-11A: PASS.** F-10-1 is eliminated under the combined PR #16 + Parent Intelligence code, with passing deterministic regressions and preserved learner data.
- **Development integration: NO-GO** until B-2 (PR #16 approval and merge, rebase, CI, independent approval), B-3 (parent CI coverage and release-isolation markers) and B-4 (sanitised replay of the six Codex commits) are closed.
- A bounded lab-only device retest of the final-question state is recommended after B-2.
- Educational acceptance: **NO-GO**. Public release: **NO-GO**.

## 6. Commits (local, unpushed)

- `4bdcfdd`: merge base (PR #16 + parent line + MI-10 report).
- `d04306b`: fix and regression tests for the last-question evidence.
- `5d4d237`: test-only Flight Path line-ending normalisation.
- These two reports.
