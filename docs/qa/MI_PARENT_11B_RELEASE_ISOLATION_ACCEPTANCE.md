# MI-PARENT-11B — Release isolation acceptance

**Technical PASS / GO: the fresh Android release APK physically excludes all ten unauthorised payloads and all required host regressions pass. No development merge is authorised. Educational acceptance: NO-GO. Public release: NO-GO.**

## Candidate identity

Branch codex/mi-parent-11b-asset-exclusion; isolated worktree <workspace>/Quantumlab/apps/edex/unified_math_tutor_parent11b; base `78612df8de4451a95b4315d51618ad158e5ed5d6`. The final locally committed SHA is recorded in delivery and private final-acceptance evidence; no self-referential SHA is embedded in this document. See [asset exclusion report](../integration/MI_PARENT_11B_ASSET_EXCLUSION.md) for the ten-entry/hash inventory, root cause and exact changed files.

Fresh tests below ran against the repair working tree, not just the unchanged base: source/test/CI input seal `f26e32d080be4291433dc9e388746e2618976de9f43057e4f99ca53ca1003cbc` in build/mi_parent11b/verification-inputs.json. The repair is committed only after verification; log HEAD fields describe the base existing during these runs.

## Executed regressions

Evidence paths in this table are under ignored build/mi_parent11b.

| Run | Result | Log |
|---|---|---|
| host-prerequisites | 47 passed | `repaired-host-prerequisites.log` |
| analyze | No issues | `repaired-analyze.log` |
| full-suite | 6068 passed / 8 existing skips | `repaired-full-suite.log` |
| parent-default | 150 passed | `repaired-parent-default.log` |
| parent-pilot | 243 passed | `repaired-parent-pilot.log` |
| parent-lab | 255 passed | `repaired-parent-lab.log` |
| parent-prod | 150 passed | `repaired-parent-prod.log` |
| parent-uat | 150 passed | `repaired-parent-uat.log` |
| progress-resume-profiles | 158 passed | `repaired-progress-resume-profiles.log` |
| Final Python release/localisation/governance/asset suite | 102 passed | `final-governance.log` |
| Android isolation guards, dry-run only | 13 passed | `android-guards.log`; build/mi_parent03/guards/results.json |
| Flutter actual-APK manifest / independent wire codec | 2 passed | `actual-manifest-flutter.log` |
| Actual release isolation, mandatory trusted policy | PASS | `final-release-isolation.log` |
| Actual GPU manifest isolation | PASS (absent) | `release-gpu.log` |
| Actual signature verification | PASS (throwaway v2 signer) | `apk-signature.log` |
| CI YAML / three required jobs and Parent matrices | PASS | `ci-yaml.log` |
| Existing lesson approval policy | PASS: 0 enabled / 0 approved | `lesson-policy.log` |
| Existing linguistic production approval | Expected refusal: 1584 pending drafts | `linguistic-refusal.log` |

Counts overlap. The full suite includes the new manifest golden test; enabled Parent matrices are intentionally separate. Full-suite coverage includes navigation/Back, 200% text/layout, themes, profile isolation, production gating and existing curriculum/3D tests. The explicit 11-file progress/resume/profile selection preserves previous scope. No new learner-facing functionality was enabled.

## Commands

- `flutter analyze --no-pub`.
- `flutter test --no-pub --concurrency=4 --reporter expanded`.
- Same test flags with test/parent*_test.dart, separately default, ENV=dev + MI_PARENT_PILOT=true, dev + both Parent flags, and prod/uat + both flags; same existing 11 progress/resume/profile files.
- From scripts/: installed Python 3 `-B -m unittest -v test_l10n_approval_gate test_check_flutter_gpu_apk test_check_release_isolation test_release_build_gate test_production_asset_policy`.
- Existing tool/mi_parent03/check_build_guards.ps1 with cached Gradle, all --dry-run.
- `flutter test --no-pub --dart-define=MI_RELEASE_ASSET_MANIFEST=build/mi_parent11b/AssetManifest.bin test/production_asset_manifest_test.dart`.
- `python -I -B scripts/check_release_isolation.py --expect-package com.quantumlab.mathtutor.gb build/app/outputs/apk/release/app-release.apk` and `scripts/check_flutter_gpu_apk.py --expect absent` on the same APK.

The current source input hashes, final artifact audit, preservation proof and evidence checksums are kept outside Git. No model/tool download or remote execution was needed.

## Actual artifact checks

APK SHA-256 `75ace9ba92551f9cea670b374f03be313e8a884fac3e41b601c3b0ee652fba2b`; package com.quantumlab.mathtutor.gb, vc1 / 1.0.0. Test certificate SHA-256 `392d91359d1f05f3e8f8236e5795c45af8e396899835a97d53cd8bcbfad74eca`. It is engineering evidence only, not a production-signed update.

All ten old payload entries absent. Zero new paths or equivalent copies found by the trusted path/signature/canonical-fingerprint scan. Index and approvals metadata remain, each empty of lessons/records. Availability metadata is filtered to the same empty authorised set. All 151 binary-manifest entries resolve (including Android URI encoding), and Flutter independently decodes the extracted manifest.

All 154 unaffected assets retained: 76 exact bytes, 78 EOL/canonical-JSON equivalents; zero other changes. All 129 source assets unchanged byte-for-byte. No approval, question ID, answer key or pinned export changed.

## Negative controls and preservation

- Sealed failing MI-PARENT-11 APK rejected by the new checker.
- Synthetic actual ZIPs reproduce ten leaks; deny renamed/reformatted/package copies, unregistered payloads, nested archives, metadata tampering, missing required assets and malformed/dangling manifests.
- A renamed/reformatted draft injected into a disposable copy of the fresh APK is rejected; copy removed.
- Temporary synthetic approved record retains exactly the LC1/assessment/registry closure byte-for-byte; stale approval/content changes and enabled-but-unapproved lessons block. These records exist only in disposable test directories.
- All developer markers tested in Latin-1/UTF-16 in compiled snapshots and alternate asset entries. The scanner API and CLI cannot skip curriculum policy.
- Preserve original source assets, protected 24 files/HEAD/WIP and original MI-PARENT-11 worktree/base. No learner storage, APK installation, device settings, release keys, merge, push or PR changes. Temporary signing material removed.

## Initial failures and final disposition

Earlier logs are retained: a new test compared the entire ByteData backing buffer rather than its view (fixed in the test); analyzer flagged its redundant typed_data import (removed); the first pre-sign runs safely refused URI-encoded filenames and stale .gitignore tooling references (handled with targeted regressions). No final failure was suppressed and no approval or verifier was weakened. Cached Android tooling reports inherited Gradle/AGP/Kotlin deprecation warnings; no validation-skip flags were used.

R11-1 is technically closed. Remote CI, independent review and a separately authorised current-target merge remain. Real production release stays blocked by existing educational/linguistic/product requirements. No physical-device or human educational acceptance is claimed.
