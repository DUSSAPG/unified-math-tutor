# MI-PARENT-03 — Android readiness and access review

Engineering preparation only. Educational acceptance: **NO-GO**. Public release: **NO-GO**. Device testing requires separate authorisation.

## Baseline and worktree

Verified MI-PARENT-02 HEAD `3e91aa1f5726652809c8251b371c51018327660a`, branch `codex/mi-parent-02-pilot`, clean. Both implementation/host-acceptance reports were read; its recorded 39 focused tests, 5,980 full-suite passes / 8 skips, compiled prod/UAT exclusions and clean analyzer were inspected. No MI-PARENT-03 implementation/reports existed.

New isolated LF worktree: `<user-home>/.codex/worktrees/mi-parent-03/unified_math_tutor`, branch `codex/mi-parent-03-android-readiness`, based on that exact commit and attached to this chat. MI-PARENT-02 and the original protected checkout remain unchanged. This milestone neither updates the development line nor changes Flutter Scene sources, dependencies or GPU configuration.

## Access findings

| Boundary | Evidence / finding | Disposition |
|---|---|---|
| Onboarding roles | Student/Parent/Teacher are local preferences, not authenticated relationships | Parent and Teacher may enter the existing developer viewer after its PIN; Student is refused. No claim of verified parentage |
| Managed profiles | Stable IDs distinguish profiles; the roster itself is device-wide | Explicit selection required; not proof that the adult owns/manages a child legally |
| Shared PIN | Existing local Parent/Teacher tools switch and session grant | Lightweight local gate, not strong authentication, per-parent credentials, verified family access or brute-force resistance |
| Scoped lesson evidence | `lesson_evidence_v1_learner:<id>` records carry matching scope/version | Viewer reads only the explicit owner, excludes malformed/conflicting records, never rewrites them |
| Unfinished practice | Matching `continue_learning_checkpoint_v1_learner:<id>` | One saved checkpoint; no automatic resume, discard or progress mutation |
| Legacy history / Cheat Sheet | SessionHistoryService has no owner field; ParentCheatSheetScreen loads it without a profile filter | Confirmed structural exposure risk: synthetic A history is returned while B is active. Not used or reachable in this lab; production legacy redesign is outside this milestone |
| Profile/account/lifecycle changes | Existing profile listener and request-generation checks; account notifier previously only rebuilt the outer gate | Added immediate selection clearing on account-state notification even while the PIN grant remains true. Existing profile/removal/background clearing and stale A→B→A protection retained |
| Storage | App-private SharedPreferences, no cloud auth or storage adapter | No encrypted/secure-storage acceptance, rooted-device/debugger protection or real parental ownership claimed |

The legacy history finding is not evidence that any real person's data was accessed: a synthetic host test creates A's unowned record, selects B and demonstrates the existing loader still returns it; the scoped viewer correctly excludes it. The isolated router exposes no Cheat Sheet, PDF export, account sign-in or normal learning routes. Unknown routes return to the lab home.

## Independent Android application

- Application ID: **com.quantumlab.mathtutor.gb.parentlab03**; label **MI Parent Lab 03**.
- Distinct from production `com.quantumlab.mathtutor.gb`, product01 `.product01`, MI-19 `.mi19` and MI-22 `.mi22`.
- Dedicated entrypoint: `lib/main_parent_intelligence_lab.dart`. The normal application bootstrap/router is not run.
- Native package identity from PackageInfo is checked before preparing any preferences. Dart requires debug + exact ENV=dev + MI_PARENT_PILOT=true + MI_PARENT_ANDROID_LAB=true.
- Android `miParent03=true` is explicit and mutually exclusive with product01. Only one `assembleDebug` task and that exact entrypoint/define set is allowed. Profile/release, unexpected/duplicate/missing flags, prod/UAT, wrong entrypoint and mixed identities are refused. MI_PARENT_* defines outside this isolated native identity are refused. Existing product01, curriculum-asset, release-signing and GPU guards are preserved. The opt-in `mi_parent03_debug.gradle` module supplies only the isolated debug manifest/resources; normal builds do not apply it. Existing GPU variant logic and Scene files/tests remain unchanged.
- No sharedUserId, external-storage dependency, production data import or account migration. Backup disabled; full backup disabled; both cloud-backup and device-transfer rules exclude private storage. Cleartext traffic disabled. The debug VM-service INTERNET permission is inspected separately in the resulting APK; this is not a claim of zero permission or secure storage.

The guard runner `tool/mi_parent03/check_build_guards.ps1` exercises actual Gradle configuration in **dry-run only**, never requests installation tasks, and checks specific rejection reasons. Existing cached Gradle 8.14 is used because the clean repository does not track a wrapper launcher/JAR; no wrapper/toolchain download is needed. Flutter/AGP/Kotlin warnings about future supported versions are baseline warnings, not a reason to upgrade or bypass the guards.

## Synthetic lifecycle and persistence

Fresh **empty** app-private storage receives exactly Ada (synthetic) and Ben (synthetic), fixed lab-only IDs and records through the existing scoped lesson writer:

| Fixture | Completed sessions | Recorded answers | Correct | Checkpoint |
|---|---:|---:|---:|---|
| Ada | 2 | 5 | 3 | None |
| Ben | 0 | 1 | 0 | 1 of 3 steps |

These are fixtures, not assessed learners or approved curriculum evidence. The existing ratio lesson ID provides only a topic label; fixture objective references explicitly say synthetic/not curriculum evidence. Guidance/activity content remains the MI-PARENT-02 original drafts, all educator review pending. No private parent books, research chunks or curriculum-candidate archive are newly bundled.

No PIN is seeded. The tester chooses a disposable four-digit PIN through the existing LocalPreferencesService methods. Ready storage is not reseeded on restart; the PIN and synthetic evidence persist while session access is cleared. The viewer still requires a fresh explicit learner selection. Student/Parent/Teacher can be chosen only as synthetic local-role experiments, not authentication.

A preparing/unknown/future marker, unknown namespace or changed roster causes a safe unavailable state without reset, import, migration or erasure. The seed is deliberately not claimed to be a multi-key atomic transaction: an interruption during first setup fails closed on restart and preserves the partial store for review. There is no app reset button. This marker/allowlist is a compatibility boundary, not protection against adb/root tampering in a debuggable APK.

## Host verification and reproducible build

Use installed Flutter 3.47.7 / Dart 3.13.5, JDK from Android Studio and cached Gradle 8.14 / existing Android SDK. Existing relative shared-package links are unchanged from MI-PARENT-02. Dependencies are resolved offline; no new package or model is introduced.

```powershell
$env:JAVA_HOME='C:\Program Files\Android\Android Studio\jbr'
# Pass the path to the installed/cached Gradle 8.14 executable:
./tool/mi_parent03/check_build_guards.ps1 -GradleExecutable <cached-gradle-8.14/bin/gradle.bat>
# Only after host gates pass, build using an argument array and quoted properties:
$encoded=(@('ENV=dev','MI_PARENT_PILOT=true','MI_PARENT_ANDROID_LAB=true') |
  ForEach-Object {[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($_))}) -join ','
$arguments=@('-p','android','--offline','--daemon','--console=plain',':app:assembleDebug',
  '-PmiParent03=true','-Ptarget=lib/main_parent_intelligence_lab.dart',
  "-Pdart-defines=$encoded",'-Ptarget-platform=android-arm64','-Pbuild-mode=debug')
& <cached-gradle-8.14/bin/gradle.bat> @arguments
```

No release or installation command is part of this preparation. Host validation covers the inherited parent regression/layout matrix, synthetic storage creation/restart/refusal, legacy unowned-history audit, account-change clearing, isolated routing, native manifest policy and real Gradle guard refusals. Analyzer/full-suite/build/inspection results and exact artifact identities are recorded below after completion.

## Remaining blockers

Real parental ownership and human TalkBack: **NOT TESTED**. No live parent identity, child profile, educational approval, real-device lifecycle, platform secure-storage assurance or human acceptance is inferred. All coaching/activity drafts still need educator, parent-language, maths/stage and accessibility review. Device rendering, native startup, installation coexistence, physical PIN interactions and restart behaviour remain for separately authorised synthetic-device testing. No production/UAT activation, push, merge or deployment.

## Recorded host results

- Flutter 3.47.7 / Dart 3.13.5; existing JDK/SDK/cached Gradle 8.14, offline dependency resolution.
- Enabled focused run: **67 passed**, including parent progress/gates/screens, synthetic storage, access audit, Android contract and the existing GPU manifest isolation tests. Includes 16 inherited viewer layout combinations (four viewports × light/dark × 100/200% text) and eight lab-home viewport/text combinations.
- Actual compiled prod and UAT runs, deliberately supplying both parent flags: **11 passed each** (`parent_intelligence_gate_test.dart` + `parent_lab_storage_test.dart`). Normal/default full-suite build covers flag-off refusal.
- Analyzer: **No issues found** (9.3s).
- Full Flutter regression: **5,993 passed, 8 existing skips, zero failures** (4m51s). No Scene tests/assertions were modified.
- Actual offline Gradle configuration guard matrix: **13/13 passed**; valid debug dry-run accepted, all twelve invalid configurations refused for the expected reason. Profile/release cases were configuration dry-runs only.
- Early broad runs exposed the existing GPU manifest source-structure contract; the parent overlay was moved into its separate opt-in debug module. The final suite above is clean. Initial logs remain available; no GPU assertion was weakened.
- Protected original: all 24 pre-existing dirty/untracked files retain their hashes; dirty-file count remains 24. MI-PARENT-02 is clean at `3e91aa1f5726652809c8251b371c51018327660a`.
- Pinned 60-item candidate archive unchanged: SHA-256 `e9788bdfd5f70802be34a6555e0b5f17b947ea8541624ea214623402400e17fe`.

Evidence is local/ignored in `build/mi_parent03/`: `focused.log`, `gate_prod.log`, `gate_uat.log`, `analyze.log`, `full_suite.log`, `guards/results.json` (individual native logs alongside), `preservation.json`, and subsequent build/inspection files. Synthetic host renders remain in `build/mi_parent02/screenshots/`; these are not device captures. No translations or curriculum decisions are approved.

## Inspected debug artifact (not installed)

- File: `build/mi_parent03/MI_PARENT_03_debug.apk`, **127,025,417 bytes**. Exact byte copy of the successful Gradle output; build completed in 51s.
- SHA-256: `9f7b0bc79bbc8c4e6810b5abbaef4383b82e1a61782d1a7206c7211b8878ef06`.
- Package: `com.quantumlab.mathtutor.gb.parentlab03`; label `MI Parent Lab 03`; versionName **1.0**, versionCode **1** (actual artifact values).
- One signer: Android Debug, RSA 2048; APK v2 signature verified. Certificate SHA-256: `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763`. This is a development certificate, not production signing acceptance.
- minSdk **24**, targetSdk **36**. Flutter engine is **arm64-v8a only**. Badging also lists armeabi-v7a/x86_64 because other native plugin libraries exist; that does not establish a runnable Flutter engine on those ABIs. Later acceptance must use ARM64 Android 24+.
- Compiled manifest: debuggable=true, allowBackup=false, fullBackupContent=false, usesCleartextTraffic=false; no sharedUserId. Compiled cloud-backup/device-transfer rules each exclude all five storage domains. No external storage permission or dependency.
- Requested permissions: INTERNET (debug tooling) and the lab-scoped `com.quantumlab.mathtutor.gb.parentlab03.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (signature permission). No contacts/location/audio/storage permissions. No runtime sensitive-permission grant is required by this pilot.
- Provider authorities: `com.quantumlab.mathtutor.gb.parentlab03.flutter.printing` and `com.quantumlab.mathtutor.gb.parentlab03.androidx-startup`, both app-specific; providers are not exported. Existing printing plugin is retained but the lab has no export route. No new account/sign-in, custom deep-link or normal learning route is introduced.
- Inspected ZIP: dedicated synthetic entrypoint and IDs present in the debug kernel; no candidate archive, private-research directory or PDF/EPUB/DJVU book asset. Debug source visibility is expected; this is not a secrecy or anti-tampering claim.
- Inspection evidence: `inspection/{artifact_identity.json,signing.txt,badging.txt,manifest.txt,backup_rules.txt,apk_entries.txt}`; rerun `tool/mi_parent03/inspect_apk.ps1` with installed build-tools 36.1.0.

### Reproduction commands for completed host runs

```powershell
# Installed Flutter 3.47.7 on PATH; Git Bash bin/usr-bin also on PATH for existing shell tests.
flutter test --no-pub --dart-define=ENV=dev --dart-define=MI_PARENT_PILOT=true --dart-define=MI_PARENT_ANDROID_LAB=true test/parent_lab_storage_test.dart test/parent_lab_access_audit_test.dart test/parent_lab_android_contract_test.dart test/parent_intelligence_progress_test.dart test/parent_intelligence_gate_test.dart test/parent_intelligence_screen_test.dart test/flight_path_3d/flutter_gpu_manifest_isolation_test.dart --reporter expanded
# Repeat for ENV=prod and ENV=uat, both flags deliberately true:
flutter test --no-pub --dart-define=ENV=prod --dart-define=MI_PARENT_PILOT=true --dart-define=MI_PARENT_ANDROID_LAB=true test/parent_intelligence_gate_test.dart test/parent_lab_storage_test.dart --reporter expanded
flutter analyze --no-pub
flutter test --no-pub --concurrency=4 --reporter expanded
```

No pubspec/lockfile, production router/bootstrap, main manifest, Scene code/tests, curriculum approvals, learner records, private research or translation content changes. Unrelated generated localisation output was restored to its exact baseline blob; all localisation files were checked byte-identical. Build artifacts and raw logs are ignored, not committed. Source, tests, tools and these two reports are the local deliverable.

**Recommendation:** request separate, bounded ARM64-device authorisation using this exact hash, certificate and the twelve-case plan. Stop if the lab package already exists or preservation cannot be demonstrated. No device work is authorised or performed here. Real parental ownership, educator approval, human TalkBack, secure storage and public release remain unresolved.
