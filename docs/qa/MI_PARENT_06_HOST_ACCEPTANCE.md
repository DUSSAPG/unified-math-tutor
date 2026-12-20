# MI-PARENT-06 — Host acceptance

**Host engineering only. Educational acceptance: NO-GO. Public release: NO-GO.**

Branch: `codex/mi-parent-06-evidence-support`. Worktree: `<user-home>/.codex/worktrees/mi-parent-06/unified_math_tutor`. Base: `5c9c2c1`, including MI-PARENT-05 source `9d60984ec5694032948d0b2a9b323c1e95bfb1b4`. Exact verified source commit and final check totals follow below.

## Implemented scope

Five developer parent source files (two new), two new test files and one adapted existing lab test file extend the existing progress/help workspace. A read-only versioned recommendation prefers a valid scoped unfinished session, otherwise the latest supported completed lesson practice, with exact topic/stage/version checks and explicit missing/stale/unsupported/ambiguous/unavailable states. It reuses all five existing guides and their coaching/activity text. Fresh synthetic-lab fixture creation uses real current content coordinates; existing saved stores remain unchanged.

No attempt/answer/completion writer is called by parent evidence access. The only fixture-writer changes are inside the inherited fresh-empty dedicated-lab seed path. There are no production, authentication, billing, dependency, new-route, tutor-engine, curriculum-content or approval changes.

## Acceptance evidence

| Area | Meaningful controls |
|---|---|
| Active matching | Real current pack IDs through actual checkpoint writer; exact topic/stage/payload/answer bounds; active takes precedence |
| Completed matching | Existing lesson writer emits genuine synthetic scoped session; actual loaded lesson content version required; most recent valid completion |
| No unsafe inference | Unknown/display-name topic, wrong stage/version, missing guide, undated/future evidence, old versions and unfiltered sessions produce no guessed guide |
| Integrity/ambiguity | Exact duplicate replay; conflicting session IDs, equal-latest timestamps, duplicated/missing/cross-stage pack references and malformed JSON fail closed |
| Scope | Cross-profile/guest records rejected; unowned legacy history excluded; non-synthetic IDs unavailable; stale A→B→A replies discarded |
| Read-only | All preference keys/values byte-compared around reads and browsing, including saved answers/checked-feedback metadata and resume count; progress serial unchanged |
| Restart | Preferences/cache reinitialised, new source/model reconstructs identical result; no persistence migration or device claim |
| Existing lab | Fresh fixture active support; old ready incompatible checkpoint remains unchanged; restart/PIN/namespace/native identity regressions retained |
| UI/navigation | Existing guide opens; switch clears; Back/Close return; optional activity reachable; empty/stale/unsupported states |
| Accessibility | Actual application fonts; 320×640/200%, 915×412/200% and 412×915/100%, scroll/hit-testable controls, no rendering exception; inherited guide/layout cases |
| Gates | Direct role/tools/PIN refusal; compiled default-off, prod and UAT with opt-ins deliberately true; inherited debug/profile/release decision matrix |

The first real-completion test deliberately exposed an obsolete test version (1 versus current ratio version 6); it was corrected to obtain the version from the catalogue, retaining the refusal. Asset I/O in widget tests runs outside the simulated animation clock and is explicitly awaited. Lazy guide titles at 200% are reached by ordinary scrolling before assertions. Coarse-clock tied seeded completions remain ambiguous; no tie rule was weakened. Analyzer style findings were corrected before acceptance. Impossible calendar dates, overflowed time fields and invalid UTC offsets are rejected rather than normalised into fresh evidence. The existing lab widget tests now await fresh content asset I/O outside their simulated clock; their assertions and gate coverage remain intact.

## Reproduction

Flutter 3.47.7 / Dart 3.13.5, existing dependencies resolved offline, Git Bash bin/usr-bin on PATH and an LF checkout for inherited shell regressions. No dependency added or updated.

```text
flutter analyze --no-pub
flutter test --no-pub --dart-define=ENV=dev --dart-define=MI_PARENT_PILOT=true <all test/parent*_test.dart files> --reporter expanded
flutter test --no-pub --dart-define=ENV=dev --dart-define=MI_PARENT_PILOT=true test/continue_learning_checkpoint_test.dart test/continue_learning_service_test.dart test/continue_learning_destination_resolver_test.dart test/practice_screen_continue_learning_test.dart test/practice_screen_continue_learning_resume_test.dart test/lesson_progress_service_test.dart test/lesson_objective_evidence_test.dart test/lesson_evidence_v3_test.dart test/lesson_evidence_policy_test.dart test/lesson_evidence_contract_compat_test.dart --reporter expanded
# Repeat the following for ENV=prod and ENV=uat:
flutter test --no-pub --dart-define=ENV=prod --dart-define=MI_PARENT_PILOT=true --dart-define=MI_PARENT_ANDROID_LAB=true test/parent_intelligence_gate_test.dart test/parent_maths_help_screen_test.dart test/parent_support_screen_test.dart --reporter expanded
flutter test --no-pub --dart-define=ENV=dev --dart-define=MI_PARENT_PILOT=true --dart-define=MI_PARENT_ANDROID_LAB=true test/parent_lab_storage_test.dart test/parent_lab_android_contract_test.dart test/parent_lab_access_audit_test.dart --reporter expanded
flutter test --no-pub --concurrency=4 --reporter expanded
```

Raw evidence stays ignored under `build/mi_parent06/`. The final report records successful log names and source hashes; earlier failed development logs are not acceptance evidence. Generated localisation/report artifacts are excluded/restored to baseline. No real learner records, private book text, screenshots from a device, APKs or source chunks are committed.

## Limitations and ownership

Completed matching is supported only for dated, current-version lesson practice with session IDs. General Practice completion history has no safe topic evidence established here. The 30-day window is engineering policy; no mastery, diagnosis, ability or exam readiness is inferred. Topic/stage match is coarse and is not educator-approved objective alignment. All five guides remain pending review; geometry retains broader mathematics review pending.

The synthetic profile convention and a local PIN are not verified parental authority. No real-family activation is accepted. Host preference/cache restart is not Android process-death or secure-storage acceptance. No Pixel/Lenovo, APK installation, production/UAT activation, PR #16 change, push, merge or deployment. Protected checkout/WIP preservation and final local commits are recorded below.

## Final recorded results

**Host engineering acceptance: PASS.** Verified implementation commit: **`8de792fd115db2780d67097a758eb919f41c1a4a`**, branch `codex/mi-parent-06-evidence-support`. Reports are committed separately after this source pin. Source scope: five developer Dart files and three test files (two new, one existing lab setup adaptation). No other source file is part of the implementation commit.

| Check | Final result |
|---|---|
| Analyzer | **No issues found**, 7.0 seconds |
| All enabled `parent*_test.dart` checks | **188 passed**, zero failures, including **35 new** matcher/storage/UI checks |
| Relevant Practice / Continue Learning / lesson evidence regressions | **154 passed**, zero failures |
| Actual compiled production gates with opt-ins true | **6 passed**, feature refused |
| Actual compiled UAT gates with opt-ins true | **6 passed**, feature refused |
| Existing isolated synthetic lab compatibility | **22 passed**, zero failures |
| Full Flutter suite | **6,051 passed, eight existing skips, zero failures**, 5m20s |
| Frozen source | All **eight** tested source/test hashes match after validation and source commit |
| Protected checkout | All **24** pre-existing file hashes, dirty-path list and HEAD unchanged |
| WIP backup / MI-PARENT-05 | Backup HEAD unchanged and clean; original parent worktree clean |
| Checkout audit | **72** actual worktrees inventoried read-only; no claim that unrelated worktrees are clean |

Authoritative logs: `analyze.log`, `parent_suite.log`, `practice_progress.log`, `gate_prod.log`, `gate_uat.log`, `lab_compatibility.log`, `full_suite.log`, plus `source_seal.json`, `preservation_before.json`, `preservation_final.json`, `worktree_audit.json`, `verification_results.json` and `SHA256SUMS`, under ignored `build/mi_parent06/`. Source hashes were frozen before the final full run; compiled production/UAT and isolated-lab checks also passed against that final source. Localisation files have no Git differences and were left untouched; only the newly generated `untranslated_messages.txt` artifact was restored to this isolated worktree's accepted baseline.

**GO:** developer-only, synthetic-profile, read-only host candidate and independent review. **NO-GO:** verified parent ownership, real-family production/UAT activation, educational acceptance and public release. No Pixel/Lenovo/device access, APK build/installation, tutor integration, new dependencies, PR #16 modification, push, merge or deployment occurred. Cold restart evidence is host preference/cache reconstruction only.
