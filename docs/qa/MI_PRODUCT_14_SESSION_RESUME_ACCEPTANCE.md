# MI-PRODUCT-14 — Continue Learning session resume acceptance

Educational acceptance: **NO-GO**. Public release: **NO-GO**. This is host engineering verification only; device testing and development-line merging require separate authorisation.

## Baseline and isolation

Accepted merged development ref: `origin/feature/math-intelligence-v2` at `fc4eb963097d8b2a8cf01953b0d9f4db052f0f31` (the supplied accepted merge). The protected checkout's local `feature/math-intelligence-v2` remains at `5f49c50d97c035bafa04aacbb13f9a81f0c1cb45`; its 24 uncommitted files were hash-checked before work and were not used as a base or modified. No fetch, reset or development-branch update was performed.

New clean LF worktree (separate local worktree; path withheld), branch `codex/mi-product-14-session-resume`, created from the exact accepted merged ref and attached to this chat. The WIP backup worktree remains at `4f7d9f45d103a307ce08bd050eefac409b0a973d`, clean. Parent Intelligence and verified-tutor worktrees were not used as implementation bases.

Relevant history and baseline files were searched for equivalent OB-8 work. Existing checkpoint persistence, typed outcomes, governed resolver and PracticeScreen restoration tests already existed. They were reused. The baseline Home card nevertheless called `go('/practice')` without restoration and displayed a sample lesson selected from the global curriculum. No completed Home-resume connection or MI-PRODUCT-14 acceptance report was present.

## Resulting behaviour

- Home displays the checkpoint's saved stage and catalog-resolved topic, not a global-stage sample lesson. With no checkpoint it retains the truthful no-session message and no Resume action. Before evidence loads it makes no saved-session claim.
- A read-only validation loads the saved pack, checks the exact ordered IDs and submitted option indices, rejects unsupported coordinates, duplicates, missing content and topic mismatches, and checks for an already-recorded completion in the same learner scope. Resume appears only after validation succeeds.
- Resume revalidates on activation, then passes the typed resolved object to the existing `/practice` route. A distinguishing checkpoint/resume-count key creates the appropriate PracticeScreen state rather than reusing an unrelated setup screen. A stale or wrong-profile handoff is refused; failure never navigates to a replacement session or silently calls Start.
- The existing shuffled question-ID order is retained exactly. Previously checked choices are reconstructed without replaying submissions, fuel or mission effects. Stage and topic survive subsequent checkpoint updates.
- Checked answers are now saved immediately, including the feedback state. Next saves the transition to the following question. A cold restart while feedback is visible restores that feedback and Next/Finish, including the final question, rather than asking for another submission or indexing beyond the list.
- Exit confirmation offers Cancel and **Save & Exit** for resumable Quick Start/Topic Drill. Cancel leaves the live question unchanged; Save & Exit retains checked answers and returns to existing practice setup, with normal Home navigation available. Unsubmitted option selections are not represented as attempts. Timed Challenge/Exam Simulator remain outside the existing resume contract.
- Home's progress is the real checked-answer count over the same saved session length. It is not mastery, topic coverage or an assessment judgement. The final feedback can truthfully show all answers recorded while Finish is still pending.
- Scope revisions prevent A→B→A async resolution from being treated as a valid current handoff. Profile changes clear the visible practice state without overwriting the previous owner's checkpoint. Saves/removals do not publish stale state into a different current profile after awaiting persistence.
- Completion is guarded against repeated Finish callbacks. New history records carry a learner-scoped session identity, and repeated insertion of the same identity is ignored. A retained completed identity cannot be resumed; the same opaque ID in another learner scope does not suppress that learner's session.

## Persistence and compatibility

Existing checkpoint namespace remains `continue_learning_checkpoint_v1_<scope>`; outer schema remains 1. Existing v1 payloads are accepted with `answerChecked=false` when absent. The additive practice payload is:

```json
{
  "questionIds": ["stable-question-id-1", "stable-question-id-2"],
  "selectedIndices": [0],
  "answerChecked": true
}
```

`currentStep` remains the submitted-answer count, equal to selectedIndices length. With `answerChecked=true`, the visible question index is currentStep−1 and that answer cannot be submitted again. Otherwise the visible index is currentStep. The true flag requires at least one checked answer; a fully answered payload without pending feedback is not an unfinished resumable session. No question/answer/explanation text is added to the checkpoint.

New optional `sessionId` and `learnerScopeId` fields are appended to new practice history records. Old records still decode without them; no migration, reassignment of legacy records or clearing of existing history is performed. The existing global history storage and twenty-record retention remain; this work does not claim to solve ownership for legacy unscoped history or redesign Parent reports. Completion matching uses both new fields, never another learner's record or raw learner answers as a navigation source.

Existing quarantine rules for malformed/unsupported outer checkpoints remain unchanged. Read-only Home validation does not delete an incompatible checkpoint. The existing explicit attempt API invalidates an unresolvable checkpoint and reports unavailable; it never creates another session. No real learner store is accessed by host tests.

This is not an Android power-loss/atomic multi-key transaction guarantee. History/checkpoint/reward writes retain their existing storage architecture; interrupted platform-write durability and older-APK downgrade behaviour are not certified. Deduplication checks retained completion history, not an unlimited permanent ledger. Pack IDs/options must remain stable; there is no general content migration or proof against a future pack changing mathematical content under the same ID.

## Regression evidence

The added `test/mi_product14_session_resume_test.dart` uses three real bundled KS3 Algebra questions in a deliberately reversed order and synthetic A/B profiles. It verifies:

| Requirement | Host evidence |
|---|---|
| Saved stage/topic, order and next position | Legacy payload resolves exactly despite global KS2 selection |
| Real Home-to-Practice navigation | Existing production router consumes typed resume and opens question 2 |
| Checked answers and pause | Question 2 feedback/choices survive Cancel, Save & Exit and cold restart |
| Home agreement | Same stored state renders KS3, two of three checked answers |
| No replayed effects | Restoring checked feedback leaves fuel and completion history unchanged |
| Final-question restart | Restores final feedback/Finish safely, then completes with all three original choices |
| Duplicate finish/history | Repeated Finish and repeated identity insertion produce one retained result |
| Profile separation | A→B→A race rejected; active session clears on switch; B cannot overwrite A; identical opaque IDs across scopes remain independent |
| Invalid/missing/completed content | Missing IDs, duplicates, bad indices/flags/version, topic mismatch and completed identity refuse resume without a new session |
| Corrupt/missing storage | Honest empty state, no Resume and no replacement session |
| Large text/keyboard | Home Resume at 200% text in 412×915 and 915×412, reached and activated with keyboard focus |

Existing checkpoint/service/resolver/Practice tests remain. Older Home polish assertions that required the fabricated sample lesson were updated to the real card/empty-state contract; no mathematical, renderer or evidence-policy assertions were weakened. The resolver's topic-preservation fixture now selects an actual Fractions record rather than assigning a Fractions label to an arbitrary record.

## Localisation

Four source English UI messages were added to `app_en.arb`, with generated localization accessors. Non-English classes currently use generated English fallback for those new keys; this is not linguistic approval. Other locale ARBs and approval records are unchanged. Existing translation/release approval blockers are not bypassed. The unrelated generated untranslated-messages report is excluded from the implementation commit.

## Reproduction

Installed Flutter 3.47.7 / Dart 3.13.5 and the existing dependencies are used. Bootstrap is `flutter pub get --offline`. Git Bash bin/usr-bin must be on PATH for baseline shell-driven tests; use an LF checkout. No tooling or models were downloaded.

```text
flutter analyze --no-pub
flutter test --no-pub test/mi_product14_session_resume_test.dart --reporter expanded
flutter test --no-pub test/mi_product14_session_resume_test.dart test/continue_learning_checkpoint_test.dart test/continue_learning_destination_resolver_test.dart test/continue_learning_service_test.dart test/practice_screen_continue_learning_test.dart test/practice_screen_continue_learning_resume_test.dart test/mi_product06_polish_test.dart test/mi_product09_polish_test.dart --reporter expanded
flutter test --no-pub --concurrency=4 --reporter expanded
```

Final observed totals and preservation results are recorded below after verification. Raw logs remain ignored in `build/mi_product14/`. No Pixel/ADB access, APK build/installation, protected-checkout edits, renderer changes, curriculum activation, verified-tutor integration, push, merge or deployment is part of this milestone.

## Source change inventory

The intended local commit contains the files below. Generated localization changes contain accessors/fallbacks for the four new English messages; they are not translation approvals.
- `docs/qa/MI_PRODUCT_14_SESSION_RESUME_ACCEPTANCE.md`
- `lib/app/router.dart`
- `lib/l10n/app_en.arb`
- `lib/l10n/app_localizations_ar.dart`
- `lib/l10n/app_localizations_da.dart`
- `lib/l10n/app_localizations_de.dart`
- `lib/l10n/app_localizations_en.dart`
- `lib/l10n/app_localizations_es.dart`
- `lib/l10n/app_localizations_fr.dart`
- `lib/l10n/app_localizations_id.dart`
- `lib/l10n/app_localizations_it.dart`
- `lib/l10n/app_localizations_ko.dart`
- `lib/l10n/app_localizations_nb.dart`
- `lib/l10n/app_localizations_pt.dart`
- `lib/l10n/app_localizations_sv.dart`
- `lib/l10n/app_localizations.dart`
- `lib/models/continue_learning_checkpoint.dart`
- `lib/models/practice_session_restoration_payload.dart`
- `lib/screens/home/home_shell.dart`
- `lib/screens/practice/practice_screen.dart`
- `lib/services/continue_learning_destination_resolver.dart`
- `lib/services/continue_learning_service.dart`
- `lib/services/session_history_service.dart`
- `test/continue_learning_destination_resolver_test.dart`
- `test/mi_product06_polish_test.dart`
- `test/mi_product09_polish_test.dart`
- `test/mi_product14_session_resume_test.dart`
- `test/practice_screen_continue_learning_test.dart`
- `test/practice_topic_drill_heading_real_content_test.dart`

Development-mode linguistic gate: exit 0, reporting **1,584 existing pending drafts** (de_CH 568, fr_CH 546, it_CH 470), no approval records created or changed. This is the existing non-blocking dev policy, not a production-release pass. Other locale ARBs are unchanged; the new messages still need non-English translation/review.

## Final observed verification

**Host engineering acceptance: PASS.** Device acceptance: **NOT TESTED**; development-line merge requires separate authorisation. Educational acceptance and public release remain **NO-GO**.

- Focused resume/Home/localisation regressions: **155 passed**, zero failures (14s), including **18 new MI-PRODUCT-14 cases** and all three real-content heading tests.
- Full Flutter suite on frozen final source: **5,981 passed, 8 existing skips, zero failures** (4m47s). Includes existing navigation, lesson/evidence, content-integrity, themes, accessibility, large-text/landscape and renderer-isolation tests. Skips are not device acceptance.
- Final analyzer: **No issues found** (7.3s).
- All **28** changed Dart/ARB source hashes match the seal taken for final verification. No source/test changes occurred during the successful full run.
- The first broad run overlapped the final scope-field change and was invalidated by cached compilation; it also exposed an old real-content display fixture with an arbitrary owner. That fixture now uses the actual synthetic current owner while retaining its original Swiss German heading assertions. Final focused/full runs above are authoritative. The initial log is retained separately as `full_suite_initial.log`.
- Protected original: all **24** pre-existing uncommitted-file hashes match; original HEAD and dirty-file count remain unchanged. WIP backup remains clean at `4f7d9f45d103a307ce08bd050eefac409b0a973d`.
- Pinned candidate archive unchanged: SHA-256 `e9788bdfd5f70802be34a6555e0b5f17b947ea8541624ea214623402400e17fe`.
- No dependency, other-locale ARB, translation-approval, Android, question-pack, curriculum, renderer or verified-tutor changes. The unrelated generated translation report was restored byte-for-byte to its accepted Git blob and is not part of this commit.

Evidence: ignored `build/mi_product14/{offline_bootstrap.log,analyze.log,focused_final.log,new_final.log,heading_regression.log,full_suite.log,l10n_gate_dev.log,preservation.json,source_hashes_before.json,intended_files.txt}`. The exact source/test/report list above is the local commit scope; generated logs and lesson data are not staged. No device or APK was accessed or built in this milestone. No push, merge or deployment was performed.
