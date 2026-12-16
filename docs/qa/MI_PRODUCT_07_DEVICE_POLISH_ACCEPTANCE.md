# MI-PRODUCT-07: device polish re-check (Pixel 6a)

| Item | Value |
|---|---|
| Date | 2026-12-16 |
| Worktree / branch | `unified_math_tutor_product01` / `integration/mi-product-01` |
| Source | `2084be5` (HEAD). Product code is identical to `53152f3`; `2084be5` adds documents only. |
| Device | Pixel 6a, Android 17, 1080×2400 at 420 dpi. Serial kept out of this report. |
| Lenovo tablet | **NOT TESTED.** Not connected (`adb devices` listed only the Pixel at start and end). |
| Private evidence | `qa_evidence_private/MI_PRODUCT_07/` (61 files, `SHA256SUMS`) |
| Result | **PASS.** The three MI-PRODUCT-06 corrections work on the Pixel. Product regressions pass. All preservation checks pass. |

## 1. Gate 1: host and APK verification

**Baseline**
- HEAD `2084be5`, clean working tree.
- MI-PRODUCT-06 host results stand: full suite 5,922 pass, 8 skip, 0 fail; analyzer clean. Nothing changed since.
- `sha256sum -c` passes for `MI_PRODUCT_04` (14), `MI_PRODUCT_05` (72) and `MI_PRODUCT_06`.
- The accepted MI-PRODUCT-04 APK is unchanged in evidence: `723de42f…3fd86`.
- The host curriculum archive `dev_content/mi_curr_03/candidate-package.zip` matches the viewer pin `e9788bdf…0e17fe`.

**Build.** Built with the accepted guarded Gradle path. `flutter build apk` was not used, because it drops the product01 property. `build/app/outputs` was deleted first. The version came from the git-ignored `android/local.properties`. The build regenerated `untranslated_messages.txt`, which was restored with `git checkout`, so the tree is clean.

```
gradlew.bat -q -PmiProduct01=true -Ptarget=lib/main.dart -Ptarget-platform=android-arm64 \
  -Pdart-defines=<b64 ENV=prod>,<b64 FLIGHT_PATH_3D_PROTOTYPE=true>,\
<b64 MI_CURR_CANDIDATE_VIEWER=true>,<b64 MI_CURR_CANDIDATE_PACKAGE=/data/user/0/com.quantumlab.mathtutor.gb.product01/files/mi_curr/candidate-package.zip> \
  assembleDebug
```

| Property | Value |
|---|---|
| File (private evidence) | `mi_product07_2084be5_debug.apk` |
| SHA-256 | `c58a7b537a9e5d8425604241650fae50bff9b305a6a39a9548034fa2552c4e40` |
| Size | 143,076,134 bytes |
| Application ID | `com.quantumlab.mathtutor.gb.product01` (output metadata and badging) |
| Label | "MI Product 01 (dev)" |
| Version | `1.0.0-dev.product07.2084be5`, versionCode **3**. The installed version was 2, so this is an upgrade. |
| SDK / build type | min 24, target 36; debug, `application-debuggable` |
| Signing | APK Signature Scheme v2, verifies. "CN=Android Debug", cert SHA-256 `e9fbc282…130763`, **identical** to the MI-PRODUCT-04 APK, so the update keeps product01 data. Not a release key. |
| Manifest | `aapt2 dump xmltree` is **identical to MI-PRODUCT-04 except versionCode and versionName**. The permissions and exported components are unchanged. `EnableFlutterGPU` is present, as in MI-04 (developer 3D variant). |
| Entries | 755. The entry names are **identical** to MI-PRODUCT-04's. **0** entries match `dev_content`, `candidate`, `lesson_bank`, `mi_curr`, `contract.schema` or `package_manifest`. |
| MI-06 code present | `kernel_blob.bin` contains `joinSubtitleFields`, `profile-curriculum-settings`, `curriculumSettingsStage-` and `homeHeroSubtitle`. The app-private package path appears once and the archive pin twice, as in MI-04. |
| Feature gates | `ENV=prod`, the 3D prototype and the candidate viewer are on, exactly as in the MI-04 build. The verified tutor, encrypted store, GCSE draft lessons and any release route are not enabled. |

Gate 1: **PASS.**

## 2. Gate 2: Pixel preflight

| Check | Result |
|---|---|
| Connected and authorised | Yes. The Pixel was the only device, served by one adb server (port 5037). No other adb server process was running. |
| Exclusive use | No foreign activity was seen: the launcher was in the foreground and there were no recent `am start` or `run-as` entries. The foreground app was checked before each input batch. |
| Port mappings | `adb reverse` tcp:6149 and tcp:6150, the same pair recorded after MI-PRODUCT-05. Unused, and not touched. |
| Production R1 vc3 `com.quantumlab.mathtutor.gb` (`1.0.0-uat.mi02.daae342`) | Present. Data fingerprint (6 files) **identical to MI-PRODUCT-05 "after"**. |
| MI-19 (22 files), MI-22 (24 files) | Identical to MI-PRODUCT-05 "after" |
| product01 (vc2, 7 files) | Identical to MI-PRODUCT-05 "after". Saved stage `selected_curriculum = ks3`; fuel 21; mission 3/5. |
| Settings | 505 lines and the key settings identical to MI-PRODUCT-05 "after" |
| Third-party packages | 52. Two packages were added since MI-PRODUCT-05 by other projects (`com.example.nclex_academy_pro.ali01`, `…illicitwhispers.uat.coachv1gemmadev`, installed 06:23). They were not touched. |

Gate 2: **PASS.**

## 3. Gate 3: targeted verification

The APK was installed with `adb install -r`, only on product01. `firstInstallTime` was kept (2026-12-15 05:45:32). The prefs file was **byte-identical** before and after the install. The curriculum archive was retained, with SHA-256 equal to the pin.

Unless stated, all checks ran in portrait, light theme, font 1.0. The evidence is uiautomator dumps (`ui/`) and screenshots (`shots/g3_*`). The dumps show the accessibility node text that TalkBack is given.

| # | Check | Result |
|---|---|---|
| 1 | Profile shows the saved KS3 stage | **PASS.** Profile shows "Curriculum Settings \| KS3". The placeholder "KS2 · School Support · ks2" is gone. |
| 2 | Practice uses the same stage | **PASS.** Practice setup chip KS3 is `selected="true"` (KS2/4/5 false), at font 1.0 and 2.0. A Quick Start question was KS3 Algebra. |
| 3 | Curriculum Settings opens at KS3 | **PASS.** KS3 is highlighted on opening (`g3_03`). |
| 4 | A stage change persists through restart | **PASS.** Tapped KS4: prefs `selected_curriculum=ks4`. After force-stop and relaunch, Profile showed KS4. Tapped KS3: prefs `ks3`. After another restart, Profile showed KS3 and Settings opened on KS3. The stage is left at the original `ks3`. |
| 5 | Home subtitle | **PASS.** "10 minutes to hit your streak goal", with no leading "·". At font 2.0 it wraps onto two lines, still without a separator (`g3_19`). |
| 6 | Fuel-card semantics (automated evidence) | **PASS.** The mission card node is "Captain Number needs fuel! \| Solve 5 questions to power today's mission. \| 3 / 5 completed", later "4 / 5 completed". The mascot card node is "Ready to power up your maths? \| Captain Number Fuel \| 21 / 100". Neither begins with a number, and neither has a separate bare-percentage node. **This is not human TalkBack acceptance.** |
| 7 | No new overflow at default and 200% text | **PASS.** Home, both fuel cards, Profile, Curriculum Settings and Practice were checked at font 1.0 and 2.0 (`g3_19`–`g3_23`). Nothing was clipped; chips wrap. Logcat since install shows **0** `RenderFlex`, overflow, `EXCEPTION CAUGHT`, `FATAL EXCEPTION` or `E/flutter` lines. |
| 8 | Mathematics practice | **PASS.** Quick Start Q1: "A sequence starts at −7 and increases by 5 each time. What is the 6th term?" Answered D = 18, Check gave "Great calculation! Fuel added.", and fuel went from 21 to 25. Next Question showed Q2. Exit → "Exit session?" → Exit returned to setup. |
| 9 | Airplane challenges | **PASS.** Interactive Labs → "Developer preview: Flight Path Lab 3D" opened. **A:** 180° gave "Not quite: 180° points south…" and the plane did not move; then 090° gave "Correct. A quarter turn clockwise…", East 200 / North 0, with Continue to B and Try again. **B:** 7 gave "Not quite. 7 km is the distance flown along both legs…"; then 5 gave "Correct: 5 km." with the Pythagoras explanation, and the diagram label changed from "?" to "5 km". |
| 10 | Curriculum viewer | **PASS.** The only entry is at the foot of Profile ("Developer preview: curriculum candidates… Not learner content"). It is not in More or Home. The viewer loaded the retained archive: "Mathematically verified: 60 of 60", Objective-linked practice (40), Worked examples (20). Practice 1 of 40 shows "MI.ENG.KS3.ALG.07 \| Maths verified \| Educator review pending". The archive hash equals the pin before and after testing. |

**Not repeated, by instruction:** the flight-memory investigation. **L-1 remains OPEN WITH CHARACTERISATION.** No budget was changed.

### New observations (not fixed; for a later milestone)

| ID | Observation |
|---|---|
| OB-4 | Recorded in MI-06: the Home Continue Learning bar has a fixed value (0.35). Not re-tested here. |
| OB-5 | The Curriculum Settings stage chips expose **no selected state** to accessibility: `selected="false"` on all four, including the highlighted KS3. The Practice chips do expose it. A screen-reader user cannot tell which stage is chosen there. This predates MI-06 (the chips are plain `GestureDetector`s). |
| OB-6 | On Curriculum Settings at font 1.0, the Key Stage card sits about 400 px below the app bar and is narrower than the Learning Mode card (`g3_03`). This is a cosmetic layout of the former mock screen. Nothing is clipped or overflowing. |
| Process | Two screenshots (`g3_10`, `g3_11`) were first written into `MI_PRODUCT_05/shots` by a helper default. They were moved to `MI_PRODUCT_07/shots` straight away. `MI_PRODUCT_05` again verifies 72/72 with no extra files. |

## 4. Gate 4: Lenovo tablet

**NOT TESTED.** It was not connected. Host viewport tests (MI-PRODUCT-06: 1333×800 / 800×1333, light and dark, 1× and 2×) are **not** physical tablet acceptance.

## 5. Gate 5: preservation (after testing)

product01 was force-stopped and the launcher returned to Home. The "after" snapshot was compared with "before":

| Item | Result |
|---|---|
| Production R1 vc3 data | **Identical** (6 files) |
| MI-19, MI-22 data | **Identical** |
| All packages (`pm list packages`) | **Identical**. In the third-party list, only product01's versionCode changed (2 → 3). |
| Package identities | Only product01's line changed (vc3, new APK hash, `lastUpdateTime`). `firstInstallTime` was kept. |
| Settings | 505 lines and the key settings **identical**. `font_scale` was changed to 2.0 during the test and restored to 1.0. |
| Port mappings | `adb reverse` list identical |
| product01 data | Changed only by testing: new APK runtime files (`kernel_blob.bin`, resource timestamp, `profileInstalled`); prefs fuel 21→25, mission 3→4, a new Continue Learning checkpoint. **`selected_curriculum` is still `ks3`.** The curriculum archive is unchanged. |
| product01 | **Left installed** (vc3) with its data, stopped |

Gate 5: **PASS.**

## 6. Results summary

| Area | Result |
|---|---|
| OB-1 Home subtitle | **PASS (device)** |
| OB-2 learner stage (Profile, Practice, Settings, restart) | **PASS (device)** |
| OB-3 fuel-card semantics | **PASS (automated semantics on device).** Human TalkBack: **NOT TESTED** |
| Practice, airplane challenges, curriculum viewer | **PASS** |
| 200% text | **PASS** (screens listed in item 7) |
| Lenovo | **NOT TESTED** |
| Preservation | **PASS** |

Educational acceptance: **NO-GO.** Public release: **NO-GO.** The merge decision is in `docs/integration/MI_PRODUCT_07_FINAL_MERGE_GATE.md`.
