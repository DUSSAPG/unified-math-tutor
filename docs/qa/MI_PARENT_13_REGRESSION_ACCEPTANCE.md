# MI-PARENT-13: Regression Acceptance

| Field | Value |
|---|---|
| Date | 2026-12-20 |
| Tested commit | `a66e370d73ff2009947b2affd36cf006691d630f` (clean tree; based on `0e3bc7f`) |
| Toolchain | Flutter 3.47.7 (stable), Android Studio JBR, cached Gradle 8.14 (offline), build-tools 36.1.0 |
| Dependencies | `flutter pub get --enforce-lockfile`: exit 0, `pubspec.lock` unchanged |
| **Result** | **PASS** (all host regressions, guards and release-asset checks) |

No device was used and no APK was installed. Commands are the same as the CI steps in `.github/workflows/flutter-ci.yml`.

## 1. Host regressions

| Suite | Command | Result |
|---|---|---|
| Analyzer | `flutter analyze` | **No issues found** |
| Full suite | `flutter test --no-pub` | **6,175 passed, 9 skipped, 0 failed** (3:18); same as MI-PARENT-12 |
| Parent pilot | `ENV=dev MI_PARENT_PILOT=true`, `test/parent*_test.dart` (18 files) | **270 passed** |
| Parent isolated lab | `ENV=dev MI_PARENT_PILOT=true MI_PARENT_ANDROID_LAB=true`, `test/parent*_test.dart` | **282 passed** |
| Production refusal | `ENV=prod` + all parent opt-in defines | **177 passed** (feature refused) |
| UAT refusal | `ENV=uat` + all parent opt-in defines | **177 passed** (feature refused) |
| Practice, resume and profile isolation, pilot on | `ENV=dev MI_PARENT_PILOT=true`, 10 files: `continue_learning_checkpoint`, `continue_learning_service`, `continue_learning_destination_resolver`, `mi_product14_session_resume`, `mi_product15_parent_progress_compat`, `mi_product15_resume_usability`, `mi_product17_system_back`, `mi_product18_framework_back`, `practice_screen_continue_learning`, `practice_screen_continue_learning_resume` | **154 passed, 1 skipped** |
| Back and resume, default settings | `mi_product17_system_back`, `mi_product18_framework_back`, `mi_product14_session_resume`, `mi_product15_resume_usability`, `practice_screen_continue_learning`, `practice_screen_continue_learning_resume`, `parent_last_question_evidence`, `production_asset_manifest` | **109 passed, 1 skipped** |
| Governance and release-gate scripts | `python -B -m unittest test_l10n_approval_gate test_check_flutter_gpu_apk test_check_release_isolation test_production_asset_policy` | **60 tests OK** (the FAIL lines in the output come from deliberate negative fixtures) |
| Android build guards | `tool/mi_parent03/check_build_guards.ps1` (Gradle `--offline --dry-run`) | **13/13 PASS** (below) |

- **Build guard cases.** One allowed: `valid_debug`. Twelve refused with the exact MI-PARENT-03 messages:
  - `property_false`, `normal_identity`, `wrong_target`;
  - `production_env`, `uat_env`;
  - `extra_feature`, `missing_lab_flag`, `duplicate_flag`;
  - `mixed_identities`;
  - `release`, `profile`, `mixed_tasks`.
- **How the guard script was run.** It was run as a script block with `ErrorActionPreference=Continue`, because Windows PowerShell 5.1 turns native stderr into terminating errors under `Stop`. The script's case logic and expected messages were not changed.
- **Worktree state.** The tree was clean after every run. The build regenerates `untranslated_messages.txt`, which was restored from Git.

## 2. Flight Path line-ending test

- `test/flight_path_3d/compass_annotation_test.dart` (the MI-PARENT-11A normalisation, carried over as `bc9f73e`) passed inside the full suite.
- This worktree was checked out LF because of the shared `core.autocrlf=false` (see the candidate report §5).
- The CRLF case was proven in MI-PARENT-12 with a fresh `-c core.autocrlf=true` worktree: 37/37, no manual adjustment. The test file and the renderer source are byte-identical in this candidate, because the candidate's tree equals `e5ccc79`'s.

## 3. Release APK (fresh, throwaway-signed, production identity)

- **Build.**
  - **Command:** `flutter build apk --release --target-platform android-arm64 --dart-define=ENV=prod`, as CI runs it, at `a66e370`.
  - **Signing:** a temporary PKCS12 key (`CN=MI-PARENT-13 test only, O=not for distribution`, validity 1 day) created in a session scratch directory.
  - **Cleanup:** `android/key.properties` and the keystore were deleted after the build, and their absence was verified.
- **Distribution.** Not installed, not distributed.

| Property | Value |
|---|---|
| SHA-256 | `46c42f60825ed15818ba7e6f7537cbf289d96ecc17473c410146ffd11dc5675b` (`apk/release` and `flutter-apk` copies identical) |
| Size | 60,542,808 bytes |
| Package / version | `com.quantumlab.mathtutor.gb`, versionCode 1, versionName 1.0.0 |
| SDK | min 24, target 36, compile 36; not debuggable |
| Signature | APK Signature Scheme v2 verified; signer cert SHA-256 `30e512173793df4b0741f8635e442f837397e01d05f1994b2db65c273bc8c2b3` |

| Check | Result |
|---|---|
| `check_release_isolation.py --expect-package com.quantumlab.mathtutor.gb` | **PASS**: "release AOT, no forbidden entries, 14 developer-only markers absent, 3 controls present; trusted curriculum asset policy PASS" |
| `check_flutter_gpu_apk.py --expect absent` | **PASS** (`EnableFlutterGPU` absent) |
| Ten unapproved payloads: by path | **absent** (0 of 10) |
| Ten unapproved payloads: alternate copies | **none**: no entry matches raw, LF/CRLF-normalised or canonical-JSON hashes of any of the ten; 553 entries, no nested archives |
| `assets/lessons/` in the APK | only `index.json` (empty lesson list) and `approvals.json` |
| Approved assets | 0 declared assets missing; 110 byte-identical + 1 canonical-JSON-identical to source. The only intentionally filtered files are `assets/config/lesson_availability.json` and `assets/lessons/index.json`. The 6 files never declared in `pubspec.yaml` (branding sources, a build id, one translation report) are not expected to be packaged |
| Parent Intelligence inaccessible | Probes absent: `/dev/parent-intelligence`, `MI Parent Lab`, `parentlab03`, `ParentIntelligenceScreen`, `Parent Maths Help`, `synthetic-p09b`, `MI.PARENT05.`, `parent_lab_storage`, `Development candidates only`, `InMemoryAttemptRecorder`. The one hit, "What Your Child Is Learning", is the existing production Family Studio string (`familyStudioSectionLearningTitle`), not a Parent Intelligence surface |
| Controls present (the search is valid) | `Curriculum Settings`, `ContinueLearningProgress` |
| Signing material inside the APK | none |

**Comparison with the MI-PARENT-12 release APK (`ae0ef768…`).**
- Same size. 492 of the 493 non-signature entries are byte-identical, including every asset.
- The only differing entry is `lib/arm64-v8a/libapp.so`, which has the same length.
- The Dart AOT snapshot embeds the absolute file URI of Flutter's generated `.dart_tool/flutter_build/dart_plugin_registrant.dart`. That URI contains the build worktree's directory name, so the snapshot differs by build location.
- This is long-standing toolchain behaviour, present in the MI-PARENT-12 APK as well. It is not a candidate change, because the source trees are identical. See risk R-4 in the PR readiness report.

## 4. Preservation

| Item | Result |
|---|---|
| Protected checkout | HEAD `5f49c50`, 24 uncommitted files; fingerprint `6ffe17451c970287` (with `-c core.autocrlf=true`) |
| WIP backup | `wip/fmiv2-5f49c50-20261216` @ `4f7d9f4`, 24/24 blob parity |
| Earlier candidates and sources | `integration/mi-parent-12-candidate` `e5ccc79`, `integration/mi-parent-09-pixel` `9c9c534`, `integration/mi-parent-10-readiness` `dc5faef`, `integration/mi-parent-11a-last-question` `9053284`, `codex/mi-parent-11b-asset-exclusion` `9b0a157`: unchanged |
| Earlier APKs | MI-PARENT-12 release APK still `ae0ef768…` |
| Remote | `feature/math-intelligence-v2` `0e3bc7f`, `main` `bd513c6`; no parent branches on the remote; nothing pushed |
| Git configuration / branch rules | Not modified |
| Devices | Not accessed |
