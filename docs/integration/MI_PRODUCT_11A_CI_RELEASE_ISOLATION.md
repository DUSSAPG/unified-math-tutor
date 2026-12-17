# MI-PRODUCT-11A: CI and release isolation

| | |
|---|---|
| Date | 2026-12-17 |
| PR | #15, `integration/mi-product-10-pr` → `feature/math-intelligence-v2` (base `5f21fa2`). **Open, unmerged.** |
| Commits added | `5fccfd0` (CI and release-isolation check), `1e22373` (CI correction), plus this report |
| Toolchain | Flutter 3.47.7, Dart 3.13.5, on `ubuntu-latest` runners |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |
| Merge | **NO-GO** (see §8) |

MI-CURR-04 was not repeated. The curriculum pipeline was not rebuilt. No device was accessed and no APK was installed. Production signing was not used.

## 1. What was added

**`.github/workflows/flutter-ci.yml`** runs on pull requests to `feature/math-intelligence-v2`, and on manual dispatch. It has `permissions: contents: read`, and every action is pinned to a full commit SHA. It runs three jobs:

| Job | Steps |
|---|---|
| Analyze and test (Flutter 3.47.7) | Assert the Flutter version is exactly 3.47.7. Run `flutter pub get`, then require that `pubspec.lock` and `lib/l10n` are unchanged. Check that the excluded dependencies are absent (`mi_verified_tutor`, `flutter_secure_storage`, `sqlcipher`). Check that `flutter_scene` is pinned at `855a0d5`. Run `flutter analyze`, then `flutter test`. |
| Release and localisation gate scripts | Unit tests for the l10n approval gate (22), the Flutter GPU manifest check (5) and the release-isolation checker (7) |
| Release build isolation (throwaway signing) | Build `flutter build apk --release --target-platform android-arm64 --dart-define=ENV=prod` with a keystore generated on the runner and deleted after the build. Then run `check_release_isolation.py --expect-package com.quantumlab.mathtutor.gb`, run `check_flutter_gpu_apk.py --expect absent`, and confirm the Gradle guard rejects `-PmiProduct01=false`. |

**`scripts/check_release_isolation.py`**, with 7 unit tests in `scripts/test_check_release_isolation.py`, checks a built APK for four things:
- It is a release AOT build: `lib/arm64-v8a/libapp.so` is present and there is no `kernel_blob.bin`.
- No entry names a candidate package, `dev_content/`, `mi_curr`, `research_private` or `qa_evidence_private`.
- None of 8 developer-only strings appears in the compiled Dart:
  - the 3 curriculum candidate viewer strings;
  - the Flight Path 3D lab banner and the 2 challenge prompts;
  - the 2 verified-tutor boundary types.
- 3 production controls are present.

## 2. CI results (exact)

### Run 1: `49943726807` on `5fccfd0`, conclusion **failure**

| Job | Result | Detail |
|---|---|---|
| Analyze and test (Flutter 3.47.7) | **PASS** | Flutter 3.47.7 / Dart 3.13.5 asserted. Lockfile and l10n unchanged. Excluded dependencies absent, and `flutter_scene` resolved-ref `855a0d5` (2 entries). `flutter analyze`: **No issues found**. `flutter test`: **5,963 passed, 8 skipped, 0 failed**, the same as the local MI-09 run. Job duration 15 min 32 s. |
| Release and localisation gate scripts | **FAIL** | `Gate unit tests`: `unittest discover -s scripts` also imported the unrelated package `scripts/asset_pipeline`, which needs Pillow, and Pillow is not on the runner (`ModuleNotFoundError: No module named 'PIL'`). The 22 l10n gate tests ran and passed. Because the shell stops on the first error, the GPU and isolation test modules did not run. |
| Release build isolation (throwaway signing) | **PASS** | APK 60,585,478 bytes. `RESULT: PASS - release AOT, no forbidden entries, 8 developer-only markers absent, 3 controls present`. `EnableFlutterGPU absent`. The Gradle guard rejected `miProduct01=false` with the expected message. |

**Correction `1e22373`:** this was the minimum fix. CI now names the three gate test modules (`python3 -B -m unittest -v test_l10n_approval_gate test_check_flutter_gpu_apk test_check_release_isolation`) instead of running discovery. No test, expectation or guard changed, and all 34 gate tests still run. A local check confirmed that neither `PIL` nor `asset_pipeline` is imported.

The same commit pins the shared-packages checkout (see §3).

### Run 2: `49946396964` on `1e22373`, conclusion **success**

This run tested the PR merge ref `d860201` (head `1e22373` merged onto base `5f21fa2`).

| Job | Result | Detail |
|---|---|---|
| Analyze and test (Flutter 3.47.7) | **PASS** | Shared packages checked out at `fa43770` and the revision assertion passed. Flutter 3.47.7 / Dart 3.13.5. `flutter analyze`: **No issues found**. `flutter test`: **5,963 passed, 8 skipped, 0 failed**. 11 min 44 s. |
| Release and localisation gate scripts | **PASS** | **Ran 34 tests, OK** (l10n gate 22, GPU check 5, isolation check 7). The `UNEXPECTED` and `RESULT: FAIL` lines in the log come from negative-case tests, which passed. |
| Release build isolation (throwaway signing) | **PASS** | Shared packages checked out at `fa43770` and the assertion passed. APK 60,585,478 bytes. `RESULT: PASS - release AOT, no forbidden entries, 8 developer-only markers absent, 3 controls present`. `EnableFlutterGPU absent`. Gradle identity guard step passed. 6 min 6 s. |

**Final CI state for PR #15 at the `1e22373` head: 3 of 3 jobs PASS.** This report changes only documentation and triggers its own run, which is recorded on the PR.

## 3. Dependency provenance

`pubspec.yaml` is **unchanged**. It resolves `flutter_shared_models`, `flutter_shared_ui` (which depends on `flutter_shared_theme`) and `coachsuite_exam_engine` through `path: ../../../packages/<name>`. Locally these come from a parent folder that is not under version control.

| Item | State |
|---|---|
| Mirror | Private repository `DUSSAPG/quantumlab-shared-packages` (visibility `private`, confirmed by API) |
| Content | 118 files: byte copies of the 4 local packages plus a README. The 132 copied source files were verified byte-identical before IDE folders were removed. `.dart_tool` and `build` are excluded. A secret scan of the mirror found nothing. |
| Revision | `fa43770a6f9f4525f89391e7fd18c394025fd6a4` |
| Run 1 | Checked out the default branch, which resolved to `fa43770` per the job log |
| From `1e22373` | Checked out at `ref: fa43770…` (env `SHARED_PACKAGES_REV`), followed by a step asserting `git rev-parse HEAD` equals that SHA. A later push to the mirror cannot change what CI builds until this pin is bumped deliberately. |
| Credential | Deploy key id `173504398`, **read-only** (`read_only: true`), scoped to the mirror only. Its private half exists only as the Actions secret `SHARED_PACKAGES_DEPLOY_KEY`; the local copies were deleted after upload. |
| Exposure in CI logs | The secret is masked (`ssh-key: ***`). Logs contain no `BEGIN`/private-key text and no keystore password. SSH runs with `StrictHostKeyChecking=yes`. `persist-credentials: false`, and the checkout action removes the SSH command after use. |
| Forks | Secrets are not passed to workflows from forked pull requests, so fork PRs cannot resolve the shared packages (fail closed). First-time contributor runs need approval. |

## 4. Release isolation evidence

There are two independent builds, both signed with **throwaway keys**. **Neither is production signing acceptance.** Neither APK was uploaded, distributed or installed.

| Build | APK | Result |
|---|---|---|
| Local, Windows, Flutter 3.47.7 (from `387df9f` plus the uncommitted checker, later committed as `5fccfd0`) | 60,579,674 bytes; sha256 `937089248a537ce9d8f0df50648c6b07c09ca58c3c89e15914ab5381e80bbf09`; `com.quantumlab.mathtutor.gb` versionCode 1 / 1.0.0; label "Math Intelligence" | Isolation **PASS**; Flutter GPU **absent**. Keystore and `key.properties` deleted after the build, and build outputs deleted. |
| CI runs 1 and 2, Linux | 60,585,478 bytes each | Isolation **PASS**; Flutter GPU **absent**; Gradle identity guard **PASS** |

Verified absent from both release builds:
- the developer-only curriculum candidate viewer;
- the Flight Path 3D lab;
- the unfinished verified-tutor boundary;
- the candidate archive.

The local evidence (build log, results) and the CI job logs are kept in the private QA evidence store, which is not in this repository.

### R-3 (new, open): unused 3D assets in the release APK

The release APK contains **7 entries, 8,642,336 bytes (~8.6 MB)** of Flight Path 3D / `flutter_scene` assets (`flight_path_3d*`, `flutter_scene_generated*`).

The 3D lab code is not compiled into release, so these files cannot be reached. However, they increase the download and install size.

- **Risk:** size only. No developer feature is reachable.
- **Proposed fix:** move the 3D assets out of the release asset set, or gate them per flavour. This must not change the developer build or the L-1 budgets.
- **Status:** not changed in MI-11A.

## 5. Curriculum candidates and labels

- `dev_content/mi_curr_03/candidate-package.zip` is unchanged (sha256 `e9788bdf…0e17fe`).
- Its manifest is unchanged: 40 practice questions and 20 worked examples; `educator_review: pending`; `explanation_review: pending`; `educational_acceptance: NO-GO`; `approved_for_learner_distribution: false`.
- The candidate archive is not an app asset.
- MI-11A changed nothing under `lib/`, `assets/`, `dev_content/`, `pubspec.yaml` or `pubspec.lock`.
- Educator-pending labels in the app are unchanged.

## 6. Localisation: unresolved CI coverage gap

`scripts/check_enabled_l10n.py` is **not run in CI**:
- even in report-only `--env dev` mode it exits 1, because the Swiss locales have untranslated keys (66–67 per locale);
- it regenerates `untranslated_messages.txt` as a side effect.

CI does run the l10n approval-gate unit tests (22), and it checks that `lib/l10n` matches a fresh `pub get` generation.

**This is a coverage gap, not acceptance.** Localisation acceptance is **not complete**:
- 1,584 Swiss drafts (de_CH 568, fr_CH 546, it_CH 470) are pending linguistic approval;
- the production wrapper `build_release.ps1` will stop at that gate.

## 7. Privacy controls

- Before each push (`5fccfd0`, `1e22373` and this report), the commit range was scanned for:
  - the device serial;
  - the owner's email;
  - Windows user and local drive paths;
  - private-key headers, GitHub tokens and keystore passwords.

  The only hits were the checker's own forbidden-name list and the `storePassword=%s` template, which contains no value.
- Public commits use the GitHub no-reply author address.
- No private QA evidence, research sources, device serials, signing material or `key.properties` was committed.
- Every push was a normal fast-forward; there were no force-pushes.

## 8. Remaining blockers (merge NO-GO)

| # | Blocker | Status |
|---|---|---|
| CI-1 | CI exists and passes on the PR head | **Met** at `1e22373` (run `49946396964`, 3 of 3 jobs). Recheck on any new head. |
| CI-2 | Nothing makes CI required: the branch has no protection and there are no rulesets | **Open.** This is an owner decision; until it is made, a red CI does not block a merge. |
| CI-3 | Localisation check not in CI (§6) | **Open** |
| CI-4 | Shared packages come from a mirror pinned to `fa43770`; changes to the local packages must be re-mirrored and the pin bumped deliberately | **Open (process)** |
| CI-5 | Actions use Node 20 and are forced onto Node 24 (runner warning) | Informational |
| S-1 | Production signing: the real release key and `build_release.ps1` run were not exercised. The CI and local keys are throwaway and not distributable. | **Open** |
| S-2 | `build_release.ps1` is blocked by the l10n approval gate (1,584 pending) | **Open** |
| D-1 | Controlled Pixel re-check of the MI-09 fixes (OB-4, OB-5, OB-6) | **Open** |
| D-2 | Lenovo physical testing; human TalkBack acceptance | **Open** |
| R-3 | ~8.6 MB of unreachable 3D assets in the release APK | **Open** |
| T-1 | OB-7 (Learning Mode preference not saved), P-1 (KS4 pack re-parse), L-1 (retained graphics memory) | **Open, tracked** |
| E-1 | Educator review of the 60 candidates; GCSE Counting sign-off | **Open.** Educational acceptance **NO-GO**. |

## 9. Protection confirmation

| Item | State |
|---|---|
| Protected checkout | `5f49c50`, fingerprint `6ffe17451c970287`, unchanged; not modified, not pushed |
| `wip/fmiv2-5f49c50-20261216` (`4f7d9f4`) | Local only, not pushed; 24 of 24 files byte-identical |
| `integration/mi-product-08-dev`, tutor-security branches, local tags | Not pushed |
| Existing private evidence seals | Unchanged; MI-11A evidence sealed separately |
| Devices | Not accessed; installed apps untouched |
| PR #15 | **Open, unmerged** |
