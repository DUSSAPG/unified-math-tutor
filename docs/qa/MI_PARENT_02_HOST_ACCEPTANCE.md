# MI-PARENT-02 — Host acceptance

Engineering pilot only. Educational acceptance: **NO-GO**. Public release: **NO-GO**. No Pixel, Lenovo or other device was accessed. These are host widget viewports, not device acceptance or human acceptance.

## Acceptance matrix

| Requirement | Host evidence |
|---|---|
| Empty dashboard | Explicit selection, no automatic profile, zero-data state and missing-data language |
| Genuine synthetic progress | Existing LessonProgressService writer creates isolated test records; read-only adapter returns only those records |
| Two distinct profiles | Separate counts and a zero-data second profile; no global history attribution |
| Switch/stale rejection | Immediate clear, A→B→A request-generation control, mismatched-owner refusal and disposed response safety |
| Real practice evidence | Completion and answer events counted separately, exact replays deduplicated, conflicts/unknown schemas rejected |
| No invented mastery | Observed counts/timestamps only; explicit no mastery/coverage/diagnosis copy |
| Draft coaching | All five cards show Draft / Educator review pending; no hidden answer revealed |
| Draft activities | Five concepts expose materials/steps/prompts/check requirements and unapproved audience/review labels |
| Development gates | Pure combination matrix plus actual compiled route/entry/screen checks; debug + exact dev + opt-in |
| PIN/role controls | Existing ParentGate blocks a direct screen hit; role loss removes data; grace access is not enabled |
| Read-only preservation | Test snapshots all mock preferences before/after loads, including corrupt checkpoint and global-history sentinel |
| Responsive navigation | All three areas scroll; expanded cards, Back and Close reachable with no framework overflow exception |

## Viewport matrix

Every combination of these four logical sizes × Light/Dark × 100%/200% text is exercised (16 layout cases), traversing all three areas and expanding long coaching/activity copy:

- 412 × 915 — Pixel 6a-sized portrait.
- 915 × 412 — Pixel-sized landscape.
- 800 × 1333 — accepted Lenovo-sized logical portrait target.
- 1333 × 800 — accepted Lenovo-sized logical landscape target.

The tablet dimensions match the accepted candidate-viewer host tests (2000 × 1200 physical target at approximately 1.5× pixel ratio). They are host engineering targets, not a claim to have queried a Lenovo device's actual display metrics. Test fonts are loaded from the app's existing assets. Screenshots are written to ignored `build/mi_parent02/screenshots/` for light/100% and dark/200% at every size. Actual TalkBack/VoiceOver, physical-device rendering, platform storage/access security and human educational suitability remain **NOT TESTED**.

## Commands and evidence

Use the installed Flutter 3.47.7 executable. After resolving the existing dependencies offline:

```sh
flutter test --no-pub --dart-define=ENV=dev --dart-define=MI_PARENT_PILOT=true test/parent_intelligence_progress_test.dart test/parent_intelligence_gate_test.dart test/parent_intelligence_screen_test.dart --reporter expanded
flutter test --no-pub test/parent_intelligence_gate_test.dart test/parent_intelligence_screen_test.dart
flutter test --no-pub --dart-define=ENV=prod --dart-define=MI_PARENT_PILOT=true test/parent_intelligence_gate_test.dart
flutter test --no-pub --dart-define=ENV=uat --dart-define=MI_PARENT_PILOT=true test/parent_intelligence_gate_test.dart
flutter analyze --no-pub
flutter test --no-pub --concurrency=4 --reporter expanded
```

The enabled screen tests execute only in the explicitly opted-in dev run. The normal full suite instead verifies the disabled screen, so it cannot accidentally exercise unreviewed content as a production feature. Gate unit cases also cover non-debug/profile/release and unknown environments; compiled prod/UAT runs check the actual route/entry exclusion. No release APK or platform security acceptance is claimed.

Raw logs are in ignored `build/mi_parent02/`. The exact final totals, analyzer outcome and protected-file comparison are recorded after completion below. No tests use real learner profiles or mutate the protected checkout. No translation drafts are approved to satisfy a gate.


## Final recorded verification

- Enabled developer pilot: **39 tests passed**, including 16 layout combinations at Pixel 412×915 / 915×412 and accepted Lenovo 800×1333 / 1333×800 logical viewports, Light/Dark and 100%/200% text. All three areas are exercised, with expanded copy and Back/Close actions.
- Actual compiled prod gate: **3 passed** with the opt-in flag deliberately true. Actual compiled UAT gate: **3 passed** with the flag true. The default full suite covers the no-opt-in entry/route/screen refusal as well.
- Full Flutter suite: **5,980 passed, 8 existing skips**, zero failures (4m58s). The skips remain visible in the log; GPU/device/human acceptance is not claimed.
- Final analyzer: **No issues found** (7.7s). Offline bootstrap used existing local packages; pubspec.yaml, pubspec.lock, translations, generated baseline files, the Scene renderer and host-delivery script have no Git-content changes.
- Protected checkout: all **24 dirty/untracked files** retain their preflight hashes; the dirty file set and original HEAD are unchanged. Original 60-item archive remains SHA-256 `e9788bdfd5f70802be34a6555e0b5f17b947ea8541624ea214623402400e17fe`.
- Host renders with actual app fonts: `build/mi_parent02/screenshots/412x915_light_1x.png`, `915x412_dark_2x.png`, `800x1333_dark_2x.png`, `1333x800_light_1x.png`, plus the opposite light/100% or dark/200% variants for all four sizes. These are synthetic host images, not Pixel/Lenovo captures.

The first broad invocation found a missing Git Bash process PATH and a CRLF-sensitive existing source-text assertion. Git Bash was exposed to the test process; the affected baseline files were materialised as their exact accepted Git blobs with LF. A restoration-command failure was corrected from Git, and byte identities were checked before rerunning. The 47 checks in the two affected test files passed, followed by the clean full-suite run above. No assertion was weakened and no Scene logic changed. For reproduction, use Git Bash on PATH and an LF checkout (e.g. transient `core.autocrlf=false` when creating a clean worktree).

Durable local evidence: `build/mi_parent02/{focused.log,gate_prod.log,gate_uat.log,host_setup_recheck.log,full_suite.log,analyze.log,preservation.json,verification.json}`. The initial setup-failure log is retained separately. Build evidence is ignored by Git. No device access, APK build/installation, protected checkout edit, learner-data migration, translation approval, book processing, production activation, push or merge occurred.
