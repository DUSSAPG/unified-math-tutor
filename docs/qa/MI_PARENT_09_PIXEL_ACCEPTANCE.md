# MI-PARENT-09 — Parent Intelligence isolated Pixel acceptance

**Result: DEVICE ACCEPTANCE PASS (conditional).** Eleven of twelve journey steps passed on the isolated parent-lab package. Step 9 (no-guide states for KS3 coordinates and unsupported algebra subtopics) could not be exercised on the device, because the lab's fixed synthetic fixtures contain no such evidence. It remains covered by host tests only. Learner records and unrelated device state were preserved.

Human TalkBack: **NOT TESTED (deferred)**. Lenovo: **NOT TESTED (deferred)**. Educational acceptance: **NO-GO**. Public release: **NO-GO**. No push, merge or deployment.

## Baseline and tested source

| Item | Value |
|---|---|
| Branch built | `integration/mi-parent-08-mapping` at `23713d7` (reports only on top of source) |
| Source commit (tested code) | `1a7e467d5e82d86e8855bd0e403743cece1fe68c` |
| MI-PARENT-08 host baseline | 6,060 passed / 8 skipped / 0 failed; 235 parent checks; analyzer clean |
| Worktree | clean before and after the build (the generated `untranslated_messages.txt` was restored byte-for-byte) |
| Report branch | `integration/mi-parent-09-pixel` (local, from `23713d7`) |

**Equivalent prior work.** MI-PARENT-03 prepared the isolated lab identity and a twelve-case plan. MI-PARENT-04 stopped before installing anything, because private data of non-debuggable apps cannot be fingerprinted through ordinary ADB (see the preservation criterion below). No earlier device run of the parent journey exists, so this is the first one.

## Isolated APK

Built with the MI-PARENT-03 reproducible Gradle method:
- offline cached Gradle 8.14 and the Android Studio JDK;
- `:app:assembleDebug -PmiParent03=true -Ptarget=lib/main_parent_intelligence_lab.dart`;
- exactly `ENV=dev`, `MI_PARENT_PILOT=true` and `MI_PARENT_ANDROID_LAB=true`;
- arm64.

Before the build, the MI-PARENT-03 Gradle guard matrix ran in dry-run mode and passed **13/13**: the valid debug configuration was accepted, and prod, UAT, release, profile, wrong-entrypoint, missing-flag, extra-flag, duplicate-flag and mixed-identity configurations were all refused. The guard and inspector scripts were executed unchanged except for running with error preference `Continue`. Windows PowerShell 5.1 otherwise treats Gradle's stderr deprecation warning as fatal; outcomes are judged by each case's expected message, as the script defines.

| Property | Verified value |
|---|---|
| File | `build/mi_parent09/MI_PARENT_09_debug.apk` (ignored), 127,184,033 bytes |
| **SHA-256** | `dcabb8ad6f2e99fdb870cfbea032d9e0dca4cf6a1623b440d15471d52888ddca` |
| Application ID / label | `com.quantumlab.mathtutor.gb.parentlab03` / MI Parent Lab 03 (existing isolated identity) |
| Version | 1.0 (versionCode 1) |
| Signer | Android Debug, certificate SHA-256 `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763` (the same debug signer as MI-PARENT-03), v2 verified |
| SDK / engine | minSdk 24, targetSdk 36, Flutter engine arm64-v8a |
| Manifest | debuggable; no sharedUserId; allowBackup, fullBackupContent and cleartext all false; cloud-backup and device-transfer exclusions present; provider authorities lab-scoped |
| Permissions | INTERNET (debug VM service) and the lab-scoped receiver permission only |
| Content | Dedicated synthetic entrypoint; MI-08 strings present in the kernel (`mi-parent-guide-mapping/v1`, the corrected algebra explanation, the 23-counter materials); no private-book or candidate assets |

**Developer-only gating.**
- At build time, the Gradle guards above enforce the isolated identity.
- At run time, the lab requires all of the following: debug build, the exact defines, the native package-identity check, Parent/Teacher role, the Tools switch and a local PIN.
- On device, an empty PIN was refused, the student role was refused ("A Parent or Teacher role is required"), and a wrong PIN was refused ("PIN not recognised").
- Leaving the workspace re-locks it, and re-entry clears the learner selection.

**No production learner-content activation.** The lab router exposes only the lab home and `/dev/parent-intelligence`. There is no production navigation, import, reset or sign-in.

**No unrestricted tutor integration.** No verified-tutor identifiers are present in the kernel. The pre-existing mock `TutorBot` class is linked transitively, but no lab route reaches it.

## Device and exclusivity

- **Device:** Pixel 6a, Android 17, arm64-v8a. The serial is held privately and is not recorded here.
- **ADB clients:** exactly one Pixel was attached. Host processes were checked before device access:
  - the ADB server, plus a second idle ADB server on another port with no established connections;
  - the IDE's idle `flutter daemon` device watcher;
  - no flutter run, drive or attach;
  - no Appium, Maestro or scrcpy;
  - no on-device instrumentation, uiautomator, monkey or scrcpy process.
- **Other sessions:** none local; the only peer was an idle cloud session.
- **Foreground:** the launcher, stable across a 30-second sample.

This is evidence at the sampled times, not a claim of permanent exclusivity.

**Pre-install state.** The lab package was absent, and absence was re-checked immediately before installation, because current Android `pm install` replaces by default. The fresh install succeeded, and the installed `base.apk` SHA-256 matched the artifact exactly. No other package was installed, replaced, cleared, stopped or uninstalled.

## Preservation criterion

The criterion is the brief's Phase 4 list (production MI, MI-19, MI-22, product01 vc8), plus "no unrelated device state altered", within "do not bypass Android sandbox permissions". MI-PARENT-04's stricter requirement, a private-data fingerprint for every app including non-debuggable ones, cannot be met through ordinary ADB and was not pursued by any bypass. This interpretation is recorded here explicitly. If the owner still requires the MI-PARENT-04 standard, this run's preservation result applies to the 27 readable apps and to metadata only.

## Device journey results (synthetic profiles Ada and Ben only)

| # | Step | Outcome | Evidence summary |
|---|---|---|---|
| 1 | Enter developer-only workspace | **PASS** | Fresh launch shows the synthetic-only and review-pending banner with no auto-unlock. Empty PIN, student role and wrong PIN were refused; the correct disposable PIN opened the workspace. |
| 2 | Select a synthetic learner | **PASS** | No learner is preselected ("No profile is selected automatically"). The selector lists only Ada (synthetic) and Ben (synthetic). |
| 3 | Recorded practice evidence | **PASS** | Ada: completed lesson practice, Ratio and proportion · Key Stage 3 (KS3), 2 completed sessions, 5 recorded answers, 3 correct. Ben: active (unfinished) practice, 0 / 1 / 0, checkpoint 1 of 3 steps. Matches the fixtures. |
| 4 | Open matching guide | **PASS** | "Open Parent Maths Guide" opens the KS3 ratio guide with "Guide opened from Ada (synthetic)'s recorded practice", the suggested route and a top return. Ada matched through the MI-08 **lesson** mapping (`lc1_ks3_ratio_foundations`). Ben matched through the MI-08 **active-practice subtopic** check (all saved questions are `ratio_proportion`). |
| 5 | Explanation and worked example | **PASS** | Understand This Topic is expanded. Worked example: 30 counters in 2:3 → 5 units, 6 each, 12 and 18, with both checks. Every section is labelled "Draft · Educator review pending". |
| 6 | Coaching prompts and home activity | **PASS** | Questions to Ask shows three prompts. Try It Together shows materials (30 beans), three steps, a check question and the "optional, no score" boundary. The Coach My Child and Maths at Home areas open with their "not a judgement / pause, skip or stop" framing. |
| 7 | Return to learner's progress | **PASS** | The bottom "Back to Ada (synthetic)'s progress" returns to the overview with Ada still selected. The top return also works. |
| 8 | Back, Close, repeated navigation | **PASS** | Hardware Back returns to the overview from the guide, Coach and Maths Help. AppBar Back from Maths at Home returns to the overview. Back from the overview leaves to the lab home inside the app. Close from Coach leaves in one step. Three guide cycles (hardware Back / top return / hardware Back) each landed on the overview. A rapid double Back went guide → overview → lab home. The app stayed in the foreground throughout. |
| 9 | No-guide states (KS3 coordinates `lc4`; algebra `sequences_linear`, `algebra_simplify_substitute`) | **NOT EXERCISED** | The lab seeds only ratio evidence for Ada and Ben, and the brief requires building from the verified source without changes. These states are covered by MI-08 host tests (real-content matcher cases and the workspace "recorded topic, no guide" test), not by device evidence. |
| 10 | Geometry browse-only, KS2 | **PASS** | Maths Help → Geometry and measurement shows "Proposed refresher audience: Key Stage 2 (KS2)" with no "opened from recorded practice" context. Neither learner's overview offers a geometry link. |
| 11 | Read-only progress after navigation | **PASS** | The lab's private data tree (6 files) was fingerprinted before the journey and after the full journey, including 200% and landscape. It was **byte-identical**, and every SharedPreferences key value (both learners' evidence and Ben's checkpoint) was unchanged. Parent Intelligence wrote nothing. |
| 12 | 200% text and small-screen scrolling | **PASS** | System font scale was set to 2.0. Portrait: overview controls wrap and are reachable; guide link → arrival → scroll to end (4 swipes) → bottom return works; progress counts are readable; the lab-home PIN field and Unlock button are reachable. Landscape at 200% (smallest viewport height): unlock, select learner, open guide, scroll to end, return all work. No overflow or exception in the lab's own log. |

**Additional device check (ED-07-1/2).** The algebra guide shows the corrected text:
- "3x means 3 × x. If x = 5, then 3x = 15; it is not the two-digit number 35";
- the subtract-4-then-divide-by-3 method;
- the balance activity with three bags, 4 + 19 counters, removing 4 from each side, sharing 15 among 3 bags, and checking in the original equation.

**Cross-profile isolation.** Switching Ben → Ada showed only Ada's records once settled. A deliberate frame-level capture during the switch failed (operator command error), so no stale-flash claim is made either way. The host deterministic race tests remain the controlled evidence. No unexpected cross-profile exposure was observed.

**Operator incident (no effect).** During 200% scrolling, two swipe gestures landed on the on-screen keyboard and typed two digits into the lab PIN field. Nothing was submitted; the digits were deleted and the keyboard closed. No state changed (see step 11 and preservation).

**Logs.** The lab's own process log since install had 229 lines, with zero RenderFlex, overflow, exception, FATAL or ANR entries. No other app's logs were collected.

## Preservation (before vs after)

| Check | Result |
|---|---|
| Third-party packages | 52 before → 53 after; the **only** difference is the new lab package (vc1, installed hash = artifact hash) |
| Package metadata (version, first install, last update) | all 52 pre-existing entries identical |
| Production Math Intelligence `com.quantumlab.mathtutor.gb` | vc3, base.apk hash and private data (6 files) unchanged |
| MI-19 / MI-22 | vc19 / vc22, hashes and private data (22 / 24 files) unchanged |
| product01 | vc8 `1.0.0-dev.product17.6cf6674`, hash and private data (7 files) unchanged |
| All run-as-readable third-party apps | **27/27** private-data fingerprints identical (excluding cache and code_cache) |
| Non-debuggable apps (25, including NCLEX) | private data **NOT VERIFIED**; metadata unchanged; no access attempted beyond the refused `run-as` |
| Settings | font scale 2.0 → restored to 1.0; rotation locked for the landscape check → restored (auto-rotate 1, user_rotation 0); 505-line system/secure/global settings snapshot identical; TalkBack untouched (off) |
| ADB mappings | iVCam reverse tcp:6149/6150 unchanged; no forwards added |
| Foreground | returned to the launcher (Home), as at the start |
| Lab package | **left installed** (removal was not authorised); contains only synthetic data and a disposable PIN |
| Protected checkout | `5f49c50`, 24 dirty files, fingerprint `6ffe17451c970287` unchanged |
| WIP backup | `wip/fmiv2-5f49c50-20261216` @ `4f7d9f4`, 24/24 blob parity |
| Other worktrees | MI-07 `f14e490`, MI-08 `23713d7` and product17 `36975bf` all clean; PR #16 branch still `6cf6674`; private resume branch untouched |

Private evidence (screenshots, package and settings snapshots, data fingerprints, own-process log, build-guard logs, artifact identity) is in `qa_evidence_private/MI_PARENT_09/`, outside Git. It is sealed with `SHA256SUMS` (152 files, digest prefix `bec0e223`), and the device serial does not appear in it.

## Remaining accessibility limitations

- Human TalkBack: NOT TESTED (deferred). uiautomator labels show merged, descriptive nodes (for example "Questions to Ask | Draft · Educator review pending, Expanded"), but this is not a spoken-maths acceptance.
- Lenovo / tablet hardware: NOT TESTED (deferred). Host viewport tests only.
- Keyboard (hardware) navigation: host-tested only.
- At landscape 200%, returning to the overview lands at the top, where only the banner is visible; the learner context is one scroll away. This is usable, but a candidate polish item.
- Dark theme on device was not exercised (the device is in light mode, and it was not changed).

## Educational-review blockers (unchanged from MI-PARENT-08)

1. Corrected algebra explanation and activity: educator sign-off pending.
2. Geometry relabelled KS2 and browse-only: stage confirmation pending.
3. Ratio retained at KS3 with Year 6 overlap: educator decision pending.
4. Algebra sequences and simplify/substitute practice excluded from the guide: confirmation pending.
5. All five guides remain "Draft · Educator review pending"; no curriculum objective assigned.

There is also a separate content defect: some KS2 percentage stems show U+FFFD in place of £. These are not used by the lab.

## GO / NO-GO

| Gate | Decision |
|---|---|
| Isolated device acceptance (MI-PARENT-09) | **PASS (conditional)**. The 11 exercised steps pass, and preservation is clean for all verifiable apps. Step 9 is NOT EXERCISED on device. |
| Recommended follow-up | A separate, authorised lab build adding a third synthetic fixture (completed `lc4_ks3_coordinates_translation` and active `sequences_linear`), so step 9 can be observed on device. |
| Merge into main learner app | **NO-GO** (not requested; not performed) |
| Human TalkBack / Lenovo | **NOT TESTED (deferred)**, not passed |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |
