# MI-PARENT-11 — Regression acceptance

**Overall technical acceptance: BLOCKED / NO-GO.** Application regressions PASS; strict release curriculum asset exclusion FAIL (R11-1). Development merge remains separately authorised and must wait for the packaging correction. Educational acceptance: **NO-GO**. Public release: **NO-GO**.

## Source pins

Accepted parent `9c9c53453066f0aa5386a30d3937aed006f37c63`; current target `fc4eb963097d8b2a8cf01953b0d9f4db052f0f31`; candidate source/test/CI `706ab14d47af7767766b015fd41b7ebd0fb5611a` on codex/mi-parent-11-integration-candidate. The subsequent report-only commit does not alter runtime or test inputs. Final report-head test records and exact SHA are saved in local `head-summary.json`; the delivery response identifies that commit. No baseline-only test result is substituted for a candidate run.

## Executed results

| Run | Outcome | Evidence under build/mi_parent11 |
|---|---|---|
| host-prerequisites | 47 passed | `candidate-host-prerequisites.log` |
| analyze | No issues | `candidate-analyze.log` |
| full-suite | 6067 passed / 8 existing skips | `candidate-full-suite.log` |
| parent-default | 150 passed | `candidate-parent-default.log` |
| parent-pilot | 243 passed | `candidate-parent-pilot.log` |
| parent-lab | 255 passed | `candidate-parent-lab.log` |
| parent-prod | 150 passed | `candidate-parent-prod.log` |
| parent-uat | 150 passed | `candidate-parent-uat.log` |
| progress-resume-profiles | 158 passed | `candidate-progress-resume-profiles.log` |
| Python release/governance | 79 passed | `governance.log` |
| Actual Android guard dry-run | 13/13 cases pass | `android_guards.log`, sibling mi_parent03/guards/results.json |
| CI YAML parse | PASS: three jobs, all new parent steps | `ci-yaml-validation.log` |
| Accepted lab marker positive control | 6/6 parent markers present | `parent_marker_positive_control.json` |
| Release AOT marker/private-entry check | PASS: 14 absent markers, 3 present controls | `release-isolation.log` |
| Release GPU absence | PASS | `release-gpu-isolation.log` |
| APK package and signature | PASS; throwaway only, not installed | `release-artifact.json`, `release-signer.log` |
| Strict curriculum payload omission | **FAIL: ten payload files, zero approval records, prod enabled=[]** | `release-curriculum-asset-audit.json` |
| Protected source/APK/shared dependencies | PASS | `preservation-before.json`, shared/evidence integrity records |

Suites overlap. Full-suite skips are the eight existing skips, not hidden failures. Governance tests deliberately print failures for malformed synthetic APKs/configurations; their final unittest result is OK with exit 0. Expected production approval refusal is not a passed public-release gate: it remains blocked on 1,584 drafts.

## Coverage of the requested behaviour

Enabled pilot/lab tests cover the original five guides, corrected examples, no-guide exclusions, all profile owners, stale response rejection, additive v1-to-v2 lab storage, preserved evidence/PIN/checkpoints and unknown/interrupted marker refusal. Default/prod/UAT tests supply opt-ins and still refuse the feature where required. Full and dedicated 158-test progress/resume/profile runs preserve current question position/order, answers, ownership and read-only parent projections. Existing navigation, Back, keyboard, theme/200%/small/landscape and 3D/curriculum gates run in the full suite and parent matrices. No separate experimental tutor or PR #16 functionality is claimed.

Android guards use --dry-run, never installation: exact dedicated identity/entrypoint/defines allowed; normal identity, wrong target, prod/UAT, missing/duplicate/extra flags, mixed identities/tasks, profile and release rejected. The guard script's last native process is an expected refusal; final caller acceptance is derived from all thirteen case records, not that last process exit code.

## Reproduction

Use a correctly laid out sibling checkout so ../../../packages resolves to the existing shared directories, verified against fa43770a6f9f4525f89391e7fd18c394025fd6a4. Use Flutter 3.47.7, Dart 3.13.5, installed Windows Python 3.13, Git Bash with sha256sum, Android Studio JBR and cached Gradle 8.14. No dependencies were added or lockfile changed. For a fresh Windows worktree, create it with core.autocrlf=false from the outset; do not alter the protected checkout's config. The current candidate has worktree-scoped LF configuration.

Core commands, within the isolated candidate:

```text
flutter analyze --no-pub
flutter test --no-pub --concurrency=4 --reporter expanded
flutter test --no-pub --dart-define=ENV=dev --dart-define=MI_PARENT_PILOT=true <all test/parent*_test.dart>
flutter test --no-pub --dart-define=ENV=dev --dart-define=MI_PARENT_PILOT=true --dart-define=MI_PARENT_ANDROID_LAB=true <all test/parent*_test.dart>
flutter test --no-pub --dart-define=ENV=prod --dart-define=MI_PARENT_PILOT=true --dart-define=MI_PARENT_ANDROID_LAB=true <all test/parent*_test.dart>
flutter test --no-pub --dart-define=ENV=uat --dart-define=MI_PARENT_PILOT=true --dart-define=MI_PARENT_ANDROID_LAB=true <all test/parent*_test.dart>
python -B -m unittest -v test_l10n_approval_gate test_check_flutter_gpu_apk test_check_release_isolation test_release_build_gate
```

Run unittest from scripts; enumerate parent globs in PowerShell. Dedicated progress selection is the eleven continue_learning*, learner_profiles_service, learner_scope_resolver, lesson_evidence*, lesson_progress_service and practice_screen_continue_learning* test files. The private serial runner records args/logs/SHA per stage. All enabled modes run after each other to avoid generated platform metadata collisions.

For the engineering release proof, first resolve existing dependencies offline, then run Flutter's release configuration step with normal tooling preparation:

```text
flutter build apk --release --config-only --target-platform android-arm64 --dart-define=ENV=prod
```

Use an ignored one-day throwaway key (as existing CI does), never a production key. The existing cached Gradle launcher is used with --offline; its ignored local wrapper does not change tracked build configuration. After release-mode preparation, the no-pub release command builds successfully; remove key.properties/private keystore afterward:

```text
flutter build apk --release --no-pub --target-platform android-arm64 --dart-define=ENV=prod
python -B scripts/check_release_isolation.py --expect-package com.quantumlab.mathtutor.gb build/app/outputs/apk/release/app-release.apk
python -B scripts/check_flutter_gpu_apk.py --expect absent build/app/outputs/apk/release/app-release.apk
```

APK SHA-256 `e114644c7d2a526ed960308a4ca4d76175cc55a4e0f469cf9d1201a0c6e94d1f`, production identity vc1/1.0.0, certificate SHA-256 `3f2153c95dd68c86ca692feba155595faa8993fc6162ccd6ab4f77fa01c49d43`. Engineering-only, never installed/distributed. This is not the production release wrapper and does not waive its linguistic/educational approvals. The normal required CI release command prepares plugins automatically; --no-pub alone after a debug bootstrap does not.

## Failed attempts retained, not hidden

Initial full-suite attempts were stopped after (1) a missing Bash executable in PATH caused an inherited test to fail loading and (2) CRLF working-tree source caused an inherited exact-LF source assertion to fail. No test or renderer logic was changed: Git Bash was put on PATH and files were normalised only to exact committed blob bytes. The two affected files pass 47 unchanged tests and the fresh full suite passes 6,067/8.

Initial raw-Gradle and no-pub release attempts failed because debug-generated plugin registration still referenced a dev-only splash plugin excluded by release dependencies. Normal Flutter release preparation reduced those registrations to zero and the build then passed. No plugin dependency, Kotlin/AGP version or source code was changed, and no dependency-validation bypass was used. Failed logs remain alongside the successful release-final-build.log. SDK future-version warnings are baseline warnings, not an approval or a suppressed error.

R11-1 is different: an actual unmet requirement, not a host-tooling failure. The scanner's developer-marker pass and disabled production lesson navigation do not establish omission of the ten bundled payload files. A correct follow-up must implement trusted-policy-based release asset omission and strengthen artifact/manifest checks, without source content deletion or invented approval. Until then no technical PASS or merge GO is issued.

No device access, APK install, protected source/WIP change, learner-data mutation, educator approval, push, PR, merge or branch-protection override occurred. Existing physical 09/09B evidence remains intact; human TalkBack/Lenovo/dark-mode limitations remain unchanged.
