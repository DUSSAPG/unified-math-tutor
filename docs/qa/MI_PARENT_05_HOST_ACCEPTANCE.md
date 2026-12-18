# MI-PARENT-05 — Host acceptance

**Host-only engineering candidate. Educational acceptance: NO-GO. Public release: NO-GO.**

Implementation source commit: `9d60984ec5694032948d0b2a9b323c1e95bfb1b4`. Worktree `<user-home>/.codex/worktrees/mi-parent-05/unified_math_tutor`, branch `codex/mi-parent-05-maths-help`; source base `0dbbc3b703c1661316a941fec0f5034945d09a60`. See `docs/integration/MI_PARENT_05_MATHS_HELP.md` for the complete baseline/duplication audit, strict schema, five-topic content and integration limits.

## Implemented functionality

One Maths Help area extends the existing parent workspace, with five manually selectable original topic guides, seven expandable teaching/coaching areas, prerequisite recaps and explicit verification/review notices. The original dashboard, five general coaching cards, five general activities, route, PIN/role checks and scoped progress contract remain. Guide state survives scrolling; changing learner context clears it. Optional guide links use only matching current-version scoped lesson evidence and never infer mastery or weakness.

## Mathematical results

| Candidate | Independently checked numerical result | Status |
|---|---|---|
| Fractions | 3/4 of 12 = 9 | Existing exact helper + independent enumeration; educator/stage review pending |
| Percentages | 25% of 80 = 20 | Existing exact helper + independent count; educator/stage review pending |
| Ratio | 30 split 2:3 = 12 and 18 | Existing ratio simplifier + exhaustive split check; educator/stage review pending |
| Algebra | 3x + 4 = 19 gives x = 5 | Existing exact solver/substitution + separate enumeration; educator/stage review pending |
| Rectangle measurement | Area 24 cm², perimeter 20 cm for 6×4 | Independent arithmetic/grid checks only; mathematical/geometry and educator/stage review remain pending |

Four records are existing-helper-backed exact-check candidates. Geometry is deliberately not promoted to verified geometry instruction; its numerical arithmetic is checked and its broader mathematical review is pending. All five remain unapproved for learner distribution. Misconception/activity arithmetic is checked separately; correctness does not establish instructional effectiveness.

## Host verification matrix

| Area | Evidence / acceptance scope |
|---|---|
| Strict schema/IDs | Five unique versioned records, canonical IDs, deterministic round trip, immutable nested data, unknown/missing/version/mapping/review/provenance negative controls |
| Mathematics | Every claimed intermediate/result is recomputed; corruption of every claim rejected; independent fraction/percentage/ratio/algebra/grid enumerations; geometry approval promotion rejected |
| Topic association | Existing real catalog/contentVersion, scope and supported stage required; no link for unknown/historical/conflicting/cross-profile/unanswered evidence |
| Isolation | A→B→A pending responses, explicit selection changes, wrong-role/PIN refusal, no inherited guide selection for B; preferences and checked-answer checkpoint bytes unchanged |
| Navigation | Existing Back and Close return to the caller; no additional dashboard or route |
| Readability | All five topics and every teaching area at 412×915/100% Light, 412×915/200% Dark, 915×412/200% Light, 320×640/200% Dark; actual app fonts |
| Existing parent UI | Inherited dashboard/progress/coaching/activity, account/profile/lifecycle, PIN, route and 16 viewport/theme/text combinations retained |
| Production/UAT | Actual compiled prod and UAT with opt-in flags deliberately true refuse parent help and route/entry; inherited non-debug gate contract remains |
| Isolated lab | Existing synthetic storage/PIN/navigation/manifest contract and lab home regressions; no APK build/device claim |
| Practice/resume | Existing baseline checkpoint/resolver/service/Practice regressions plus no writes to saved answers/extra checked-feedback metadata while browsing; not PR #16 combined acceptance |

Initial host runs exposed a test helper that did not fully scroll newly laid-out lazy content and an actual guide-state loss when the panel was disposed off-screen at 200% small width. Tests now use ordinary scroll gestures and hit-testable controls; the implementation retains panel state and owns the selected guide in the workspace, resetting by learner. Pending-request tests use bounded pumps rather than waiting for an intentionally unresolved spinner. Final successful results below are authoritative; no profile, mathematics or layout assertion was disabled.

## Reproduction

Installed Flutter 3.47.7 / Dart 3.13.5; existing dependencies resolved offline. Use an LF checkout and Git Bash bin/usr-bin on PATH for inherited shell tests. No downloads, new packages or model use.

```text
flutter analyze --no-pub
flutter test --no-pub --dart-define=ENV=dev --dart-define=MI_PARENT_PILOT=true test/parent_maths_help_screen_test.dart test/parent_maths_help_contract_test.dart test/parent_intelligence_screen_test.dart test/parent_intelligence_progress_test.dart test/parent_intelligence_gate_test.dart --reporter expanded
# Repeat ENV=prod / ENV=uat with MI_PARENT_PILOT=true and MI_PARENT_ANDROID_LAB=true:
flutter test --no-pub --dart-define=ENV=prod --dart-define=MI_PARENT_PILOT=true --dart-define=MI_PARENT_ANDROID_LAB=true test/parent_intelligence_gate_test.dart test/parent_maths_help_screen_test.dart --reporter expanded
flutter test --no-pub --dart-define=ENV=dev --dart-define=MI_PARENT_PILOT=true --dart-define=MI_PARENT_ANDROID_LAB=true test/parent_lab_storage_test.dart test/parent_lab_android_contract_test.dart test/parent_lab_access_audit_test.dart --reporter expanded
flutter test --no-pub --dart-define=ENV=dev --dart-define=MI_PARENT_PILOT=true test/continue_learning_checkpoint_test.dart test/continue_learning_service_test.dart test/continue_learning_destination_resolver_test.dart test/practice_screen_continue_learning_test.dart test/practice_screen_continue_learning_resume_test.dart --reporter expanded
flutter test --no-pub --concurrency=4 --reporter expanded
```

Raw logs and the seven-source SHA-256 seal remain ignored under `build/mi_parent05/`. Synthetic host renders are in `build/mi_parent05/screenshots/`: Algebra and Geometry at `phone`, `phone200`, `landscape200` and `small200` targets. They are scrolled example excerpts, not full-page or physical-device captures. Large-text screenshots show the complete answer with surrounding scrollable text. No serials, real identities or private book text are included.

## Remaining blockers

- All educator and stage suitability decisions remain pending. Geometry requires mathematical review beyond its independently checked arithmetic. No formal coverage, learning efficacy or learner validation is claimed.
- English-only draft UI/content; linguistic review and other languages are outstanding.
- Human TalkBack and all Pixel/Lenovo/device behaviour: NOT TESTED. MI-PARENT-04's earlier preservation blocker is not resolved here; no MI-PARENT-04R acceptance is inferred.
- Local roles/PIN do not prove parental authority; real parent-child identity and secure storage are unaccepted.
- Parent milestone dependencies and PR #16 remain separate unmerged review/integration work. No production/UAT activation, push, merge or deployment.

Final numerical test totals, source pin and preservation verification follow after the frozen run completes.

## Final recorded results

**Host engineering acceptance: PASS.** This does not grant educational acceptance, production/UAT activation, device acceptance or development-line merging.

| Verification | Observed result |
|---|---|
| Enabled parent/Maths Help/schema/progress/gates | **94 passed**, zero failures (20s): 31 new contract/mathematical controls, 23 new enabled UI cases and 40 inherited parent checks |
| Actual compiled prod / UAT, opt-in flags deliberately true | **4 passed each**; no parent help/entry/route exposure |
| Existing isolated lab compatibility | **22 passed**, zero failures |
| Existing baseline practice/resume compatibility | **74 passed**, zero failures |
| Full Flutter suite | **6,025 passed, 8 existing skips, zero failures** (5m33s) |
| Analyzer | **No issues found** (8.2s) |
| Frozen source | All seven source/test SHA-256 hashes match the seal used for final validation |
| Canonical topic membership | All five IDs independently confirmed against the actual topic_catalog asset, without relying on unknown-ID display fallback |

The protected checkout retains all 24 pre-existing file hashes, the same dirty-file count and HEAD. The WIP backup remains clean at `4f7d9f45d103a307ce08bd050eefac409b0a973d`; the original parent worktree remains clean. Development and PR #16 remote heads match the preflight refs. The pinned 60-item candidate archive remains SHA-256 `e9788bdfd5f70802be34a6555e0b5f17b947ea8541624ea214623402400e17fe`.

No Android, dependency, question-pack, curriculum, practice/resume-engine, translation or approval-record changes. All localization files are byte-identical to the accepted parent base. The unrelated generated untranslated-messages report was restored exactly and is excluded from the commit. Implementation scope is five parent Dart files, two test files and the two requested reports. No generated logs/images, private books, chunks or learner records are staged.

Additional ignored evidence: `preservation.json`, `remote_refs_final.txt`, `topic_catalog_membership.json`, `source_seal.json`, `focused.log`, `gate_prod.log`, `gate_uat.log`, `lab_compatibility.log`, `resume_compatibility.log`, `analyze.log` and `full_suite.log`, all under `build/mi_parent05/`. Source and report commits are local only.
