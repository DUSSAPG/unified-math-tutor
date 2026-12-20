# MI-PARENT-11B — Production release asset exclusion

**Technical acceptance: PASS / GO for this Android packaging repair. Development merge requires separate authorisation, independent review and fresh remote CI. Educational acceptance: NO-GO. Public release: NO-GO.**

## Baseline and scope

Isolated branch `codex/mi-parent-11b-asset-exclusion`, worktree `<workspace>/Quantumlab/apps/edex/unified_math_tutor_parent11b`, created from exactly `78612df8de4451a95b4315d51618ad158e5ed5d6`. The MI-PARENT-11 branch/worktree is preserved unchanged. Accepted parent source remains `9c9c53453066f0aa5386a30d3937aed006f37c63`; recorded target reference remains `fc4eb963097d8b2a8cf01953b0d9f4db052f0f31`. No fetch, merge, PR #16 change, push or device operation occurred.

Read both MI-PARENT-11 reports. Reproduced the sealed failing release APK (`e114644c7d2a526ed960308a4ca4d76175cc55a4e0f469cf9d1201a0c6e94d1f`), then confirmed the strengthened scanner rejects it. All ten source Git blobs already exist unchanged at target fc4eb96: this is inherited packaging, not Parent-authored curriculum content.

## Root cause and exact inventory

`pubspec.yaml` declares the whole `assets/lessons/` directory. Flutter includes these files and their logical keys in AssetManifest.bin. Its `copyFlutterAssetsRelease` task copies the unfiltered bundle into AGP's merged assets; compression and signing package it. Neither the generated manifest nor Gradle previously applied educational approval. These are direct app assets, not package assets or an Android source-set injection. Runtime lesson availability alone cannot remove their bytes.

`assets/lessons/approvals.json` has zero records; production enabledLessons is empty. The six structure/registry files declare pending educational review. The four text companions are bound to the same lesson/pack approval identity; none has an independent approval. No status was promoted.

Exact source SHA-256 below refers to the canonical Git checkout bytes; the old APK used CRLF for some assets. The private inventory also records old APK bytes, canonical JSON hashes and both identical target/base Git blob IDs.

| Exact old APK entry | Source path | Content identifier | Source SHA-256 |
|---|---|---|---|
| `assets/flutter_assets/assets/lessons/ks3_algebra_structures.json` | `assets/lessons/ks3_algebra_structures.json` | `algebra/registryVersion=1` | `648af7a857f7210cc579d334624cda5e1f8f2b3f214029b73e67ca4ea985fd96` |
| `assets/flutter_assets/assets/lessons/ks3_ratio_structures.json` | `assets/lessons/ks3_ratio_structures.json` | `ratio_proportion/registryVersion=1` | `8f8e217f5ad879621f4a0979d2db9655712fef286bc505bffdea8b608c08e41e` |
| `assets/flutter_assets/assets/lessons/lc1_ks3_ratio_foundations.en-GB.json` | `assets/lessons/lc1_ks3_ratio_foundations.en-GB.json` | `lc1_ks3_ratio_foundations` | `4ae17b3830c1d439288dbb4fe8f3ed3048ca101cacb9642dc7b650281db004a0` |
| `assets/flutter_assets/assets/lessons/lc1_ks3_ratio_foundations.json` | `assets/lessons/lc1_ks3_ratio_foundations.json` | `lc1_ks3_ratio_foundations` | `c0a9eea5a535cd5d20b82237537aa3288c284b664ef4456777119804018e0622` |
| `assets/flutter_assets/assets/lessons/lc2_ks3_ratio_assessment.en-GB.json` | `assets/lessons/lc2_ks3_ratio_assessment.en-GB.json` | `lc2_ks3_ratio_assessment` | `3731125c13e4b9ce3196e7443d3a434d330f83ca2e8e2f7bf596bbe43661a068` |
| `assets/flutter_assets/assets/lessons/lc2_ks3_ratio_assessment.json` | `assets/lessons/lc2_ks3_ratio_assessment.json` | `lc2_ks3_ratio_assessment` | `a9ee2ed740af94145ebd4a20154b84c6492a6609bed319626d73b94298185592` |
| `assets/flutter_assets/assets/lessons/lc3_ks3_linear_equations.en-GB.json` | `assets/lessons/lc3_ks3_linear_equations.en-GB.json` | `lc3_ks3_linear_equations` | `0375a218b9abd32f0eeac104041baaea482294666e24a308d42a3d1de2d5b580` |
| `assets/flutter_assets/assets/lessons/lc3_ks3_linear_equations.json` | `assets/lessons/lc3_ks3_linear_equations.json` | `lc3_ks3_linear_equations` | `2f974583841a8a89d08f327f83adf6daf773aa1aa3b077b75e78953273a3a79e` |
| `assets/flutter_assets/assets/lessons/lc4_ks3_coordinates_translation.en-GB.json` | `assets/lessons/lc4_ks3_coordinates_translation.en-GB.json` | `lc4_ks3_coordinates_translation` | `47335039d1c0fd266e41486025d2720031c1dfa186d23cb4e05ad36ef45c261e` |
| `assets/flutter_assets/assets/lessons/lc4_ks3_coordinates_translation.json` | `assets/lessons/lc4_ks3_coordinates_translation.json` | `lc4_ks3_coordinates_translation` | `6e1c1dd77f2d0a22ac89cde3f9fc5dc9eee46b5e4eb4617400398e715abf4759` |

All ten entries are absent from the new APK. Only the filtered index and approvals metadata remain under assets/lessons; neither contains lesson payloads.

## Minimal boundary

1. Keep pubspec, source lesson JSON, review records, question/answer keys and all pinned exports unchanged. Flutter directory assets have no build-mode exclusion setting; adding an ENV flag would not solve packaging.
2. On the pinned Flutter 3.47.7 Android `copyFlutterAssetsRelease` task only, run the stdlib-only Python policy against its generated `build/**/flutter_assets` output. AGP compression/signing depends on that task. Force a fresh copy each invocation; fail closed if tooling/policy/source bytes/manifest are invalid or the release task is missing. There is no command-line bypass and no release-ENV exemption.
3. Reuse `lesson_release_gate.evaluate` as authority. Retain only production-enabled lessons with valid exact-content educator approvals and their explicitly indexed structure/text/assessment/registry dependencies. Unindexed files are denied. No approval is inferred from a payload's own reviewStatus.
4. Filter generated index, approvals and availability metadata to that authorised set, without changing source metadata or any educational decision. With the current empty set, generated index/records/enabled lists are empty.
5. Rewrite the generated binary asset manifest using a bounded StandardMessageCodec implementation, validated with Flutter's independent codec. Preserve URI-encoded Android filenames and logical keys. Prune only stale .gitignore tooling references omitted by Gradle Copy; missing learner assets still fail. Unknown/legacy manifest formats fail closed.
6. Inspect the actual finished APK against the same trusted source policy: required assets must match, unauthorised lesson paths fail, raw/canonical JSON fingerprints catch renamed/reformatted copies, structured-payload signatures catch unregistered lesson/pack/registry data, nested archives fail, and manifest references must resolve. Scan bundled assets as well as AOT for developer markers. All scanner entrypoints enforce policy; CI invokes it on the actual built APK.

Debug/profile/lab copy tasks are unchanged. Authorised labs retain the original assets and existing opt-in gates; normal production/UAT/release Parent navigation stays closed. No runtime content download, new dependency package, learner-storage write or progress migration was introduced. Python 3 is now explicitly needed for Android release packaging (`py -3` on Windows, `python3` elsewhere); unavailable tooling blocks the build.

## Exact tracked changes

- `.github/workflows/flutter-ci.yml`
- `android/app/build.gradle.kts`
- `scripts/check_release_isolation.py`
- `scripts/flutter_asset_manifest.py`
- `scripts/production_asset_policy.py`
- `scripts/test_check_release_isolation.py`
- `scripts/test_production_asset_policy.py`
- `test/production_asset_manifest_test.dart`
- `docs/integration/MI_PARENT_11B_ASSET_EXCLUSION.md`
- `docs/qa/MI_PARENT_11B_RELEASE_ISOLATION_ACCEPTANCE.md`

No lib/, pubspec, lockfile, lesson/pack assets, localisation approvals, curriculum approvals, renderer or protected checkout changes. Generated translation inventory was restored to its exact committed bytes, without approving translations. Only the added Dart test was formatted.

## Fresh artifact

- Path: `build/app/outputs/apk/release/app-release.apk` (Flutter copy: `build/app/outputs/flutter-apk/app-release.apk`). Never installed or distributed.
- SHA-256: `75ace9ba92551f9cea670b374f03be313e8a884fac3e41b601c3b0ee652fba2b`.
- Identity: `com.quantumlab.mathtutor.gb`, versionCode 1, versionName 1.0.0, minSdk 24, target/compileSdk 36.
- Throwaway certificate: CN=MI-PARENT-11B test only, O=Not for distribution; SHA-256 `392d91359d1f05f3e8f8236e5795c45af8e396899835a97d53cd8bcbfad74eca`. APK Signature Scheme v2 verifies. No live release credentials accessed. Private key and temporary key.properties removed in finally.
- Flutter 3.47.7 / Dart 3.13.5, cached Gradle 8.14, Android Gradle Plugin 8.11.1. Resolved dependencies offline. Ran normal release/config-only preparation, then `flutter build apk --release --no-pub --target-platform android-arm64 --dart-define=ENV=prod`. Local ignored wrapper selects the installed cached Gradle with --offline; no tracked toolchain changes or dependency-validation bypass.
- Exactly ten payload ZIP entries removed; no new ZIP paths. All 154 unaffected asset entries retained: 76 byte-identical, 78 EOL/canonical-JSON equivalent, zero other differences. Source asset bytes: 129/129 unchanged.
- AssetManifest.bin: 151 logical entries, all valid; four stale .gitignore tooling references pruned in addition to ten payload references. Flutter decodes the actual extracted APK manifest successfully. Filtered lesson metadata agrees with the empty production allowlist.
- Fourteen AOT developer markers absent, three positive controls present; no Parent/tutor/developer marker leakage through alternate asset routes. Flutter GPU manifest opt-in absent. Existing lab positive controls and negative synthetic injections are retained.
- A disposable copy of the fresh APK with a renamed/reformatted draft injected under a package asset path is rejected. The disposable copy was removed and never installed; it is not a signed acceptance artifact.

## Verification and preservation

See the companion acceptance report for exact commands/counts. Fresh repair runs pass: analyzer, full Flutter 6068 passed / 8 existing skips, all Parent states, progress/resume/profile 158, governance 102, native guards 13, actual-manifest Flutter tests 2, strict artifact and GPU checks. Counts overlap and must not be summed.

Repair code/test/CI input seal: `f26e32d080be4291433dc9e388746e2618976de9f43057e4f99ca53ca1003cbc`. Individual hashes and complete logs are ignored under build/mi_parent11b. These runs tested the repair working tree before the authorised local commit; their HEAD fields record the baseline. Final delivery/evidence identifies the resulting commit. The artifact's packaging inputs and all verified Flutter inputs match the committed repair; the reports do not change runtime inputs.

Preserved all 129 source assets byte-for-byte, the protected checkout's 24 sealed files, its HEAD and WIP reference, the accepted 09B APK and the MI-PARENT-11 base. No protected/pinned export was edited or regenerated. No device, learner records, source-book processing, PR #16, release-key access, merge or remote write.

## Remaining boundaries and integration gates

R11-1 is closed for the tested Android release path. A separate development merge authorisation, current-target compatibility check, fresh required remote CI and independent review remain. No remote CI result is claimed here. The 1,584 pending translation drafts still block the real production release gate; zero educator approvals remain. Parent ownership limitations, pending guide review and previously deferred device accessibility checks are unchanged.

This is not web/iOS artifact acceptance or a toolchain-upgrade certification. No Android flavours were introduced; changes to Flutter/AGP copy-task or manifest contracts require revalidation. Synthetic approval tests prove retention mechanics, not educational approval of any current lesson. The artifact scanner checks defined paths, structured payloads, canonical copies and markers, not arbitrary adversarial obfuscation.

Do not merge or distribute this test-signed APK. Any later rollback must be reviewed and keep release distribution blocked if it would restore the original leak; never reset the protected checkout or alter learner data.
