# MI-3D-06 — Regression acceptance

## Scope and exact revision

**Local technical PASS.** Target `473d42f841fa25ab9e15a2ca6f727e2f3639258e`; validated code/CI commit `b9937024324ac8865942c09a576af922d73410ca` on `codex/mi-3d-06-integration-candidate`. Full suites ran on its identical source/CI content before commit creation; file hashes were rechecked. The later report commit changes only the two reports. Final branch-head identity and evidence hashes are supplied in the delivery response/private seal, avoiding a self-referential document hash.

No device access or installation. No merge, push, deployment, branch-rule/config change, new camera control/challenge or curriculum activation. Educational acceptance and public release remain NO-GO.

## Results

Counts overlap; do not sum them as unique tests.

| Suite | Pass / existing skip | Evidence under ignored `build/mi_3d06/` |
|---|---:|---|
| Full Flutter suite | 6,180 / 9 | `full-suite.log` |
| Analyzer | No issues | `analyze.log` |
| 3D components, heading/orientation/path, cameras, Challenge A/B, responsive layouts | 225 / 3 | `3d-enabled.log` |
| Real host-GPU paired capture harness | 1 / 0 | `gpu-capture.log` |
| Real host-GPU lifecycle, resize/exit/re-entry | 2 / 0 | `gpu-lifecycle.log` |
| Parent pilot compiled in | 270 / 0 | `parent-pilot.log` |
| Parent isolated lab compiled in | 282 / 0 | `parent-lab.log` |
| Parent refused in production / UAT | 177 / 0 each | `parent-prod-refused.log`, `parent-uat-refused.log` |
| Progress, Back, profile/parent compatibility and cold resume with pilot enabled | 154 / 1 | `progress-parent-enabled.log` |
| Native Parent Android guard matrix, dry run | 13 / 0 | `native-guards.log`; generated guard JSON |
| Native product01 valid/false/release/wrong-environment guards, dry run | 4 / 0 | `product-native-guards.json` and case logs |
| CI Python localisation/GPU/APK/asset-policy unit suites | 60 / 0 | `governance.log` |
| Existing production release-build gate unit suite | 43 / 0 | `release-build-gates.log` |
| Diorama geometry/clearance/determinism and aircraft integrity | 7 + 6 / 0 | `diorama-tests.log`, `aircraft-tests.log` |
| Same geometry/aircraft tests on installed Linux Python | 7 + 6 / 0 | `linux-asset-tests.log` |
| Linux pinned diorama byte check | PASS | `diorama-linux-check.json` |
| Fresh throwaway release APK build | PASS | `release-build.log` |
| Actual packaged AOT/marker/asset isolation | PASS | `release-isolation.log`, `release-artifact.json` |
| Actual release Android GPU overlay | Absent / PASS | `release-gpu-overlay.log` |

The default full suite intentionally skips real-GPU cases; the explicit GPU runs close that gap. The one existing progress skip is retained, not silently counted passed. Expected negative-control unit-test output can contain FAIL text while the unittest suite itself passes; its summaries and exit status are authoritative.

## GPU and geometry evidence

The exact accepted diorama is1,612 triangles,4,836 flat-shaded vertices, one mesh/primitive/material and zero textures. Aircraft triangles remain28,648; its binary geometry and non-material metadata match the original fixture. New candidate GPU capture loads the real aircraft/diorama with zero asset failures and no fallback/widget exception.

Observed host draw calls remain15, matching MI-3D-04. Portrait retained render targets are47,543,328 bytes; landscape102,422,880; inspection/scene-only102,325,440. These match accepted counters. Lifecycle exit returns transient bytes to zero, resize targets are reused/released under the existing bounded policy, and abandoned startup is safely refused. No new per-interaction geometry pool or simulation behaviour.

Fresh source-only captures are in ignored `build/mi_3d04/integration/` (the retained QA tool's relative output convention). They include the same initial090 heading,000/225 headings, above/behind/isometric inspections and portrait/landscape100/200% views. Host test font placeholders in some surrounding labels are not presented as a device typography test. No Pixel screenshot was newly taken.

Expected diagnostics remain the empty warm-up layer, original aircraft wing/aileron overlaps, and the deliberate lifecycle startup-timeout test. Render-target counters and retained geometry byte envelopes are not total device VRAM/RSS or GPU timestamp measurements. The accepted MI-3D-05 debug memory/jank observations remain profiling limitations, not a performance guarantee.

## Actual release artifact

SHA-256 `b38111ab2d8034ba783313baa053fae0e68f3033d9f8495e4130d896945062c7`; 60,581,304 bytes; production application ID used only for inspection, signed with `CN=CI throwaway, O=not for distribution`. Signature verified. Native APK and Flutter's copied APK have identical hashes. Output metadata matches the expected package.

All ten unauthorised curriculum payloads are physically absent. Trusted asset policy also checks alternate copies and asset-manifest references. Fourteen developer-only strings (3D challenges, Parent pilot, curriculum viewer, unconnected tutor boundary) are absent from AOT, with all three ordinary-product positive controls present. No debug kernel or GPU manifest activation. The existing source lesson payloads/approvals were not deleted, rewritten or approved; only the generated release bundle is filtered by the unchanged policy. The original decorative GLBs are not curriculum assessment candidates and may remain assets while their developer entry/code is unreachable.

The disposable keystore and ignored signing properties were removed after the build. No real release key, deployment, app installation or device operation. This APK is a CI validation artifact, not a distributable release.

### Build preparation finding

A direct native Gradle attempt and an initial Flutter retry with `--no-pub` retained a debug-generated plugin registrant. The SDK excludes dev-only native dependencies in release but skips platform-plugin regeneration when pub is disabled. Running the exact CI command, without `--no-pub`, after the debug checks regenerated the correct release registration and passed. No tracked Java, dependency or Android build patch was made. Release builds and debug generators should be serialized within one checkout; parallel CI jobs already use separate checkouts.

The future Gradle/AGP/Kotlin support warnings are inherited toolchain maintenance notices. No skip-validation flag or toolchain change was used.

## Reproduction

Use the pinned Flutter3.47.7 toolchain and the existing CI shared-package layout/pin. No host-absolute paths are needed in the published commands.

```text
flutter pub get --offline
flutter analyze --no-pub
flutter test --no-pub --concurrency=4 --reporter expanded
flutter test --no-pub --dart-define=ENV=prod --dart-define=FLIGHT_PATH_3D_PROTOTYPE=true test/flight_path_3d
flutter test --no-pub --enable-impeller --enable-flutter-gpu --dart-define=MI3D_LABEL=integration tool/qa/mi_3d04_visual_capture_test.dart
flutter test --no-pub --enable-impeller --enable-flutter-gpu test/flight_path_3d/gpu_resource_lifecycle_test.dart
python -B -m unittest discover -s tools -p test_build_flight_diorama.py
python -B -m unittest discover -s tools -p test_refine_flight_trainer_materials.py
python -B tools/build_flight_diorama.py --check
python -B tools/refine_flight_trainer_materials.py --check
```

The Parent matrix uses all18 `test/parent*_test.dart` files, expanded explicitly on Windows. Defines: dev+pilot; dev+pilot+Android-lab; prod/uat+pilot+Android-lab. The progress matrix uses the same ten shared-contract files and dev+pilot defines as the unchanged CI workflow. Native Parent guards use `tool/mi_parent03/check_build_guards.ps1`; native product cases exercise valid debug and refusals without compiling/installing those identities.

For Python governance, run the four named modules from `scripts`: `test_l10n_approval_gate`, `test_check_flutter_gpu_apk`, `test_check_release_isolation`, `test_production_asset_policy`; separately `test_release_build_gate`. Synthetic approval fixtures do not touch genuine registers.

After all debug checks, use the existing workflow's disposable-signing preparation and exact release command:

```text
flutter build apk --release --target-platform android-arm64 --dart-define=ENV=prod
python -I -B scripts/check_release_isolation.py --expect-package com.quantumlab.mathtutor.gb build/app/outputs/apk/release/app-release.apk
python -I -B scripts/check_flutter_gpu_apk.py --expect absent build/app/outputs/apk/release/app-release.apk
```

The native APK path has the required `output-metadata.json`; Flutter's copied APK has identical bytes but no adjacent metadata. Do not replace the canonical production-governance build entrypoint for a real distribution: this throwaway inspection follows the established CI exception only. Production localisation/educator approvals are not granted here.

## Source, privacy and preservation

The16 selected accepted files remain byte-identical to `acffc40`. The only auxiliary change is the existing CI job's deterministic-asset step. All other asset/content, storage/Parent, Android, dependency and approval sources match the target. All6180 default-suite tests and the actual filtered release support preservation of existing eligible content; no pending book/candidate data was introduced.

The retained physical report and196 sealed evidence files, plus vc11 artifact identity, were reverified through local hashes only. Protected checkout HEAD/status/all24 dirty-file hashes, WIP ref, paused core work, accepted 3D worktrees and repository Git configuration are checked against their existing seals. No protected or prior candidate source is altered. Generated translation diagnostics were restored without approvals. Temporary fixture/config/cache files are outside the proposed history.

The final complete proposed-history privacy scan and clean-worktree/file hashes are sealed privately after the report commit. Only the reviewed consolidated source/CI commit and these two sanitized reports are proposed for publication. Historical private milestone reports, device identifiers, APKs/media/logs/preferences and signing material stay out of that history. No fresh remote CI success is claimed before authorised publication.
