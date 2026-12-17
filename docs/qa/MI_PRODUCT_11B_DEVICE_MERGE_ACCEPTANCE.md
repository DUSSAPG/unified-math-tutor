# MI-PRODUCT-11B: device acceptance for the Math Intelligence development merge

| Item | Value |
|---|---|
| Date | 2026-12-17 |
| Worktree / branch | `unified_math_tutor_product08` / `integration/mi-product-10-pr` |
| Source | `942f14e` (PR #15 head). Its product code is the MI-PRODUCT-09 code (`5e9f367` after sanitisation); MI-11A added CI files and documents only. |
| Device | Pixel 6a, Android 17, 1080×2400 at 420 dpi. The serial is kept out of this report. |
| Lenovo tablet | **NOT TESTED.** It was not connected at the start or at the end. The owner instructed: Pixel only. |
| Human TalkBack | **NOT TESTED** |
| Private evidence | `qa_evidence_private/MI_PRODUCT_11B/`: APK, inspection files, before/after snapshots, uiautomator dumps, screenshots, logcat; sealed with `SHA256SUMS`. Not in Git. |
| Result | **Pixel PASS.** OB-4, OB-5 and OB-6 work on the Pixel. Practice, the airplane challenges and the curriculum viewer pass the regression checks. The production installation and all protected data are unchanged. |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

## 1. Gate 1: build and inspect

**Baseline**
- HEAD `942f14e` on `integration/mi-product-10-pr`; clean working tree; local HEAD equals the remote branch.
- PR #15 is open, unmerged and mergeable, with 64 commits.
- CI on `942f14e`: Analyze and test (Flutter 3.47.7), Release and localisation gate scripts, and Release build isolation all report **success**. This is run `49948500275`, recorded in `docs/integration/MI_PRODUCT_11A_CI_RELEASE_ISOLATION.md`.
- All existing private evidence seals verify: MI-04 (14), MI-05 (72), MI-06 (8), MI-07 (61), MI-08 (15), MI-09 (15), MI-10 (6) and MI-11A (9). The MI-07 APK is still in evidence (`c58a7b53…4c40`).

**Build.** This used the accepted guarded Gradle path, the same as MI-PRODUCT-07. `flutter build apk` was not used, because it drops the product01 property and would produce the production ID.
- `build/app/outputs` was deleted first.
- The version came from the git-ignored `android/local.properties`.
- The build regenerated `untranslated_messages.txt`; it was restored with `git checkout`, so the tree is clean.
- The build outputs were deleted afterwards. The APK is kept only in private evidence.

```
gradlew.bat -q -PmiProduct01=true -Ptarget=lib/main.dart -Ptarget-platform=android-arm64 \
  -Pdart-defines=<b64 ENV=prod>,<b64 FLIGHT_PATH_3D_PROTOTYPE=true>,\
<b64 MI_CURR_CANDIDATE_VIEWER=true>,<b64 MI_CURR_CANDIDATE_PACKAGE=/data/user/0/com.quantumlab.mathtutor.gb.product01/files/mi_curr/candidate-package.zip> \
  assembleDebug
```

| Property | Value |
|---|---|
| File (private evidence) | `mi_product11b_942f14e_debug.apk` |
| SHA-256 | `97ee13da0c89be752471baed2e77555750cbf977f95dd340e75cc0bc35119ead` |
| Size | 143,098,894 bytes |
| Application ID | `com.quantumlab.mathtutor.gb.product01` (output metadata and badging). It is **not** the production ID. |
| Label | "MI Product 01 (dev)" |
| Version | `1.0.0-dev.product11b.942f14e`, versionCode **4**. The installed version was 3, so this is an in-place upgrade. |
| SDK / build type | target 36, compile 36; debug, `application-debuggable` |
| Signing | APK Signature Scheme v2, verifies. "CN=Android Debug", cert SHA-256 `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763`, **identical** to MI-PRODUCT-04 and 07, so the upgrade keeps product01 data. Not a release key. |
| Manifest | `aapt2 dump xmltree` is **identical to MI-PRODUCT-07 except versionCode and versionName**. Permissions, exported components and the developer `EnableFlutterGPU` flag are unchanged. |
| Entries | 755. The entry names are **identical** to MI-PRODUCT-07's. **0** entries match `dev_content`, `candidate`, `lesson_bank`, `mi_curr`, `contract.schema` or `package_manifest`. |
| MI-09 code present | `kernel_blob.bin` contains `ContinueLearningProgress`, `homeContinueProgressLabel`, `homeContinueProgressBar`, `homeContinueNoSession`, `curriculumSettingsSection-` and `curriculumSettingsStage-` |
| Feature gates | `ENV=prod`, with the 3D prototype and candidate viewer on (developer variant), exactly as in MI-04 and MI-07. The app-private archive path appears once and the archive pin twice, as before. **Absent:** `InMemoryAttemptRecorder`, `VerifiedPracticeBoundary` and `EncryptedAttemptStore`. The verified tutor, the encrypted store and tutor security are not integrated. |

Gate 1: **PASS.**

## 2. Gate 2: Pixel preflight

| Check | Result |
|---|---|
| Connected | One adb server (tcp:5037). The Pixel was the only device. |
| Exclusive use | **First attempt STOPPED before installation.** Another project's app was in the foreground, and its adb client had made `run-as` reads 47 minutes earlier. The owner then confirmed Pixel-only testing. A re-check found no foreign adb or `am start` activity after the stop. The foreground app was checked before each input batch. |
| Port mappings | Identical to the MI-PRODUCT-07 "after" record; unused and not touched |
| Production R1 vc3 `com.quantumlab.mathtutor.gb` (`1.0.0-uat.mi02.daae342`) | Data fingerprint (6 files) **identical to MI-PRODUCT-07 "after"** |
| MI-19 (22 files), MI-22 (24 files) | Identical to MI-PRODUCT-07 "after" |
| product01 vc3 (7 files) | Identical to MI-PRODUCT-07 "after". Stage `ks3`. Prefs are identical (the earlier comparison differed only in line endings from the capture method). |
| Settings | 505 lines. The key settings are identical. The only full-list difference from MI-07 is `global remaining_time_millis`, a device counter. |
| Third-party packages | 53; not touched |

Gate 2: **PASS** (after the owner's confirmation).

## 3. Gate 3: targeted Pixel tests

The APK was installed only on product01 with `adb install -r`. Result: `Success`, versionCode 4, `firstInstallTime` kept (2026-12-15 05:45:32). The prefs file was **byte-identical** before and after the install. The curriculum archive was retained, and its SHA-256 equals the pin `e9788bdf…0e17fe`. Unless stated otherwise, checks ran in portrait, light theme, font 1.0.

### OB-4: Continue Learning progress

| # | Check | Result |
|---|---|---|
| 4.1 | Partial session (existing checkpoint: KS3, `currentStep` 1, `totalSteps` 10) | **PASS.** "KS3 practice in progress: 1 of 10 questions answered", with the bar at about 10%. Before the fix, the bar was fixed at 35% (`g3_02`). |
| 4.2 | Progress survives a restart | **PASS.** After force-stop and relaunch, the card still says "1 of 10" (`g3_04`). |
| 4.3 | A live session updates the count | **PASS.** A new KS3 Quick Start replaced the checkpoint (new id). After two answered-and-advanced questions and Exit, Home showed "2 of 10" (`g3_07`), and still "2 of 10" after force-stop and relaunch (`g3_08`). A third answer was checked but not advanced past. It was not counted, matching the checkpoint (`currentStep` 2) and the "Your current progress may not be saved" exit warning (see F-3). |
| 4.4 | Completing the session removes the indicator | **PASS.** A full 10-question session finished at "Session Complete, 3 / 10 correct". The checkpoint key was removed from prefs. Home shows "No practice session in progress", with **no progress bar** in the card (`g3_10`). The three bars on Home belong to the Topics cards. |
| 4.5 | No change to unrelated learner progress | **PASS.** The product01 prefs keys that changed were: fuel 25→54, mission date and progress (5), streak (2) and last-completion date, practice history, and the removed checkpoint. All are direct results of the practice. `selected_curriculum`, identity, onboarding and the scope token are unchanged. No other app's data changed (§6). |
| 4.6 | 200% text | **PASS.** The empty-state card wraps without clipping (`g3_19`). |

### OB-5: Curriculum Settings semantics

| # | Check | Result |
|---|---|---|
| 5.1 | The current stage is selected | **PASS.** Opens with KS3 highlighted. uiautomator shows KS3 `selected="true"`, and KS2/KS4/KS5 `selected="false"`. Before the fix, all four were false (MI-07 OB-5). |
| 5.2 | Learning Mode selected state is exposed | **PASS.** School Support is `selected="true"`; Exam Prep and Self-Directed are `false`. |
| 5.3 | Pointer selection | **PASS.** Tapping KS4 gave KS4 `selected="true"` and prefs `selected_curriculum=ks4`. Tapping Exam Prep moved the Learning Mode selection to it. Both were restored to KS3 / School Support. |
| 5.4 | Keyboard | **PASS.** Tab moves focus Back → KS2 → KS3 → KS4 → KS5. Enter on KS5 selected it (prefs `ks5`). Tab then Space selected Exam Prep. Both were restored. |
| 5.5 | Target size | **PASS.** Stage chips are 48 dp high; Learning Mode cards are 67–69 dp. |
| 5.6 | 200% text (font_scale 2.0) | **PASS.** Every chip and card is reachable by scrolling and the text wraps (`g3_14`–`g3_16`). Stage chips are 59 dp; mode cards 139–141 dp. The selected state is correct. Selecting KS5 and Self-Directed at 200% worked; both were restored. No app overflow (§7). |

### OB-6: layout (Pixel only)

| # | Check | Result |
|---|---|---|
| 6.1 | Portrait | **PASS.** The Key Stage card now sits directly under the app bar (top 321 px) and has the same width as the Learning Mode card (87–993 px). In MI-07 it sat about 400 px lower and was narrower. |
| 6.2 | Landscape (`cmd window user-rotation lock 1`) | **PASS.** The cards are centred and top-aligned under the content max width (about 680 dp), and Learning Mode is reachable by scrolling. Selected states are correct. No overflow (`g3_20`, `g3_21`). |
| 6.3 | Real tablet | **NOT TESTED** (no Lenovo). The host 1333×800 viewport tests from MI-09 are **not** physical tablet acceptance. |

### General regression

| # | Check | Result |
|---|---|---|
| R-1 | Ordinary KS3 Practice | **PASS.** The setup chip is KS3 (`selected="true"`). Quick Start Q1–Q3 were KS3 Algebra, answered correctly (77, x = 7, 171) with "Great calculation! Fuel added." A full 10-question session reached Session Complete. Exit showed the "Exit session?" dialog. |
| R-2 | Airplane challenges (Visual Maths → Interactive Labs → "Developer preview: Flight Path Lab 3D") | **PASS.** **A:** 180° gave "Not quite: 180° points south…", and the plane did not move. 090° gave "Correct. A quarter turn clockwise from north is 090°…", with East 200 / North 0, plus "Continue to B" and "Try again". **B:** 7 gave "Not quite. 7 km is the distance flown along both legs…", with Check visible above the keyboard. 5 gave "Correct: 5 km.", the Pythagoras explanation, and the diagram labelled 5 km. |
| R-3 | Developer curriculum viewer (only at the foot of Profile) | **PASS.** "Mathematically verified: 60 of 60"; Objective-linked practice (40); Worked examples awaiting curriculum mapping (20). Practice 1 of 40 shows "MI.ENG.KS3.ALG.07 \| Maths verified \| Educator review pending". Worked example 2 of 20 shows "No curriculum binding \| Maths verified \| Educator review pending". Its long answer and explanation (steps, misconception) display completely and scroll without clipping. |
| R-4 | Clipping, overflow, unreachable controls | **PASS.** Logcat for product01 since install: **0** `RenderFlex`, `overflowed`, `EXCEPTION CAUGHT`, `FATAL EXCEPTION` or `E/flutter` lines. The only "overflow" line was the audio mixer (`AOC`). Nav labels hide above 1.3× text, as before; the tabs keep their tooltips. |

### New findings (not fixed; for a later milestone)

| ID | Finding |
|---|---|
| F-1 (**OB-8**) | **The Continue Learning card cannot resume the session it describes.** Its arrow does `context.go('/practice')` and opens Practice setup. `ContinueLearningService.attemptResumePracticeSession()` exists but has **no UI caller**, so `PracticeScreen(resumeFrom: …)` is never built. Starting a new session replaces the saved checkpoint. The progress text is truthful about the saved checkpoint, but a learner cannot continue that session. This predates MI-09 and is not a regression. **Recommend fixing it or changing the copy before learner release.** |
| F-2 | The card title "Algebra / Solving equations" is fixed per-stage copy (`homeContinueKs3Topic` / `Subtopic`). It does not describe the saved session, whose `topicId` is null in Quick Start. This predates MI-09. |
| F-3 | "N of 10 questions answered" counts questions the learner has advanced past. A checked answer that has not been advanced past is not saved, and the exit dialog warns about this. The behaviour is consistent; the wording could say "completed". |
| F-4 | After 5 of 5 questions, the mission card still reads "Captain Number needs fuel! Solve 5 questions…". `dailyMissionTitle` has no completed variant. This predates MI-09 and is cosmetic. |

## 4. Gate 4: Lenovo tablet

**NOT TESTED.** The Lenovo was not connected at the start or at the end (`adb devices`: Pixel only), and the owner instructed Pixel only. No tablet app or data was touched. Curriculum Settings card width, 200% text on the tablet, practice navigation, the airplane lab and the viewer's long explanations on a physical tablet all remain **open**.

## 5. Gate 5: accessibility

| Check | Result |
|---|---|
| OB-5 semantics (automated, uiautomator) | **PASS.** See 5.1–5.6. Selected state is exposed for the stage and Learning Mode; the controls are clickable and focusable, 48 dp minimum. |
| Fuel cards (automated) | **PASS.** Mascot card node: "Ready to power up your maths? \| Captain Number Fuel \| 25 / 100", later "54 / 100". Mission card node: "Captain Number needs fuel! \| Solve 5 questions to power today's mission. \| 0 / 5 completed", later "5 / 5 completed". Neither has a separate bare-percentage node. |
| Continue Learning (automated) | The card node reads "Algebra \| Solving equations \| KS3 practice in progress: 1 of 10 questions answered", or "… \| No practice session in progress". There is no spoken "35%". |
| **Human TalkBack** | **NOT TESTED.** No human TalkBack session was run, and no spoken output or traversal was recorded. **Human acceptance is not inferred from the semantics tree.** |

## 6. Gate 6: preservation

product01 was force-stopped and the launcher brought to the front. The "after" snapshot was compared with "before".

| Item | Result |
|---|---|
| Production R1 vc3 data | **Identical** (6 files). Package, version and APK hash unchanged. |
| MI-19 (22) / MI-22 (24) data | **Identical** |
| All packages (`pm list packages`) | **Identical** |
| Third-party list / identities | Only product01 changed: vc3 → vc4, new APK hash `97ee13da…`, new `lastUpdateTime`. `firstInstallTime` kept. |
| product01 data | Kept (7 files). Changes: code assets (`kernel_blob.bin`, `res_timestamp`), `profileInstalled`, and prefs (the practice keys in 4.5). Curriculum archive **unchanged**, matching the pin. |
| Settings | Full list (505 lines), key settings and port mappings **identical** to "before". font_scale was set back to 1.0. Rotation was set back to `free`, and `system user_rotation` back to 0 after the landscape lock had changed it to 1. |
| Host curriculum archive | `dev_content/mi_curr_03/candidate-package.zip` matches the pin `e9788bdf…0e17fe` |
| Protected checkout | `5f49c50`, fingerprint `6ffe17451c970287`, unchanged |
| WIP branch | `wip/fmiv2-5f49c50-20261216` = `4f7d9f4`, local only |
| Evidence seals | All 33 existing sealed sets verify |
| Uninstall / clear data | **None** |
| product01 | **Left installed** (vc4) with its data, stopped. Stage `ks3`, School Support. |

**Incidents (recorded, no data effect)**
1. One Back press on product01 Home left the app, and the previous task (another project's app) came to the front. No input was sent to it; one read-only UI dump was taken. product01 was relaunched with `am start`.
2. The landscape lock changed `system user_rotation` from 0 to 1. It was restored to 0 straight away.

Gate 6: **PASS.**

## 7. Outstanding merge gates

| # | Gate | Status |
|---|---|---|
| 1 | CI on Flutter 3.47.7 | **Met** on `942f14e` (3 of 3) |
| 2 | Release-build isolation | **Met** with throwaway-key builds (MI-11A). **Not** production signing acceptance. |
| 3 | Pixel re-check of OB-4, OB-5 and OB-6 | **Met** (this report) |
| 4 | Lenovo physical tablet | **Open, NOT TESTED** |
| 5 | Human TalkBack | **Open, NOT TESTED** |
| 6 | Production signing (real key, `build_release.ps1`) and the l10n approval gate (1,584 Swiss drafts) | **Open** |
| 7 | Branch protection / required checks on `feature/math-intelligence-v2` | **Open.** This is an owner decision; nothing enforces CI today. |
| 8 | Tracked items | OB-7, P-1, L-1, R-3, CI-3 (localisation check not in CI); **new:** OB-8 (Continue card cannot resume), F-2 to F-4 |
| 9 | Educational review | 60 candidates educator-pending; GCSE Counting sign-off. **Educational acceptance NO-GO.** |

## 8. PR merge recommendation

**Product readiness for a development-line merge: yes, on the tested Pixel.** The MI-PRODUCT-09 corrections pass on a physical device, the regression checks pass, and the production installation is unchanged.

**Merge recommendation: do not merge PR #15 yet.** Merge only after the owner has explicitly decided on:
1. branch protection and required checks (gate 7);
2. accepting, or completing, the Lenovo and human TalkBack checks (gates 4 and 5);
3. production signing (gate 6).

If the owner accepts gates 4–6 as outstanding for a **development-line** merge, the remaining technical evidence supports merging into `feature/math-intelligence-v2`. That merge should:
- use a merge commit;
- happen only after re-verifying that CI is green on the final head.

OB-8 should be fixed before any learner-facing release.

The PR remains **open and unmerged**. Nothing was merged or deployed. **Educational acceptance: NO-GO. Public release: NO-GO.**
