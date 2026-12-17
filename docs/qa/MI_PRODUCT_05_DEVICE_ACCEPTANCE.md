# MI-PRODUCT-05: device acceptance of the MI-PRODUCT-04 development build

| Item | Value |
|---|---|
| Date | 2026-12-16 (device session 05:19–05:37 device time) |
| Build under test | `mi_product04_4b66613_debug.apk`, SHA-256 `723de42fb4863ceb2ba5685c13c0e82e9631a86f1825f323a3124cd8efb3fd86`, `com.quantumlab.mathtutor.gb.product01`, vc2 `1.0.0-dev.product04.4b66613` (built in MI-PRODUCT-04; not rebuilt) |
| Plan | `docs/qa/MI_PRODUCT_04_DEVICE_ACCEPTANCE_PLAN.md` |
| Devices | **Pixel 6a** (1080×2400, 420 dpi): tested. **Lenovo tablet:** **NOT TESTED**, because it was not connected at any point in the session. |
| Result | **Pixel 6a: PASS.** All executed cases pass. No defects. One plan erratum (§4). |
| Preservation | **PASS.** Production R1, MI-19, MI-22, learner data, device settings and all other apps are unchanged (§6). |
| Educational acceptance | **NO-GO** (all 60 candidates educator-pending) |
| Public release | **NO-GO** |

No device serial is recorded in this document.

## 1. Preconditions

| # | Check | Result |
|---|---|---|
| H1 | APK SHA-256 against the sealed MI-PRODUCT-04 evidence | `sha256sum -c` of `MI_PRODUCT_04/SHA256SUMS`: OK. The full hash matched again immediately before installing. |
| H2 | `deliver_candidate_archive.sh --check` (run as part of the delivery) | Archive matches pin `e9788bdf…17fe` |
| H3 | Badging | `package: name='com.quantumlab.mathtutor.gb.product01' versionCode='2' versionName='1.0.0-dev.product04.4b66613'` |
| Exclusive access | `adb devices`, device shell processes, foreground app, host processes | Only the Pixel was attached. The only device shell sessions were this session's own. The launcher was in the foreground. The running adb server's parent process had exited (a normal detached daemon). The VS Code Flutter daemon only lists devices. The Codex desktop app was running but had no adb child processes. Rechecked before installing and before delivery. |

## 2. Install and archive delivery

| # | Step | Result |
|---|---|---|
| D1 | `adb install -r` (in-place upgrade of product01 only) | **PASS.** "Success". vc1 → vc2, lastUpdateTime 2026-12-16 05:19:39, **firstInstallTime 2026-12-15 05:45:32 kept**. product01's data was byte-identical immediately after the upgrade (6 files, including `FlutterSharedPreferences.xml`). The production app was not addressed. |
| D2 | Viewer before delivery | **PASS.** "No candidate package at /data/user/0/com.quantumlab.mathtutor.gb.product01/files/mi_curr/candidate-package.zip". No crash. |
| D3 | `tool/mi_product04/deliver_candidate_archive.sh <serial>` (from `fe25399`, clean worktree) | **PASS.** Exit 0: "delivered to com.quantumlab.mathtutor.gb.product01 private storage: files/mi_curr/candidate-package.zip (e9788bdf…17fe)". On device: `-rw-------`, owner = app UID, 1,514,337 bytes, `sha256sum` equals the pin. |
| D4 | Read-only search of `/sdcard/Download`, `/sdcard/Documents`, `/data/local/tmp` and the external app folder | **PASS.** 0 matches for candidate, partial or mi_curr files. `/sdcard/Android/data/<product01>` does not exist. |
| D5 | Viewer after delivery | **PASS.** "Development candidates only. Mathematically verified: 60 of 60 (bounded host verification, 714 intermediate claims). Educator review: pending for all 60. Mathematical verification is not educator approval. … Educational acceptance: NO-GO. Public release: NO-GO." The archive is shown as `e9788bdf…17fe (pinned)`. |
| I3 | `run-as … ls files/mi_curr` | Only `candidate-package.zip`. No `.partial` file. |

## 3. Pixel 6a results

Variants run: portrait and landscape, light and dark, font 1.0 and 2.0, keyboard open and closed. The variant used is noted for each case.

### 3.1 O-1 to O-4 closure

| # | Case | Variant | Result |
|---|---|---|---|
| A1 (O-1) | Home streak on a profile with no sessions | portrait, light, 1.0 | **PASS.** "0 day streak", not the old "5 Day Streak" placeholder. Stored prefs had no streak or session keys. After one completed session: "1 day streak" on Home, `learning_streak_days=1`, and Journey shows a "1-day streak". |
| A2 (O-2) | Challenge A: tap 180° | portrait, light, 1.0 | **PASS.** The panel scrolled itself to show "Not quite: 180° points south. Bearings are measured clockwise from north. Try again." The plane did not move (East 0 / North 200). Retry appeared. |
| A3 (O-2) | Challenge B: type 7 → Check | portrait, light, 1.0, keyboard open | **PASS.** The whole "Not quite. 7 km is the distance flown along both legs…" feedback was visible above the open keyboard. The typed "7" stayed in the field after grading. |
| A4 (O-3) | Challenge A typed "90" with the keyboard open | **landscape**, light, 1.0 | **PASS.** About 170 px of the controls column is visible above the keyboard: the field and "90" show. The keyboard's Done key ran Check and closed the keyboard, and "Correct. A quarter turn clockwise…" was fully visible. Content is inset 132 px from the camera-cutout edge. |
| A4b (O-3) | Challenge B typed answer with the keyboard open | portrait, light, 1.0 | **PASS.** The field **and** Check were both above the keyboard without any manual scroll (MI-PRODUCT-02 needed one scroll). Done ran Check. |
| A5 (O-4) | Bearing chips and buttons at font 2.0 | portrait, **dark**, **2.0** | **PASS.** All four chips fit one row at 129 px high (≥ 48 dp). No clipped labels. A clear gap between the chip row and the field. Check is 126 px (48 dp). After tapping 180°, the feedback was revealed. |

### 3.2 Practice journey

| # | Case | Variant | Result |
|---|---|---|---|
| B1 | Practice → KS3 → Topic Drill → Fractions → Start Practice → Q1 | portrait, dark, 2.0 | **PASS.** "Work out 3 1/4 − 1 5/6." Options scroll in their own area. Check Answer is pinned. |
| B2 | Answer → Check Answer | same | **PASS.** "Great calculation! Fuel added." Explanation: "3 1/4 = 39/12 and 1 5/6 = 22/12. The difference is 17/12, which is 1 5/12." Next Question fully visible. |
| B3 | Next → … → Finish Session → progress | same | **PASS.** Questions 2–10 each graded, with Next Question, then "Finish Session" on question 10. Summary: "Session Complete, 30% accuracy, 3 / 10 correct". Home: "1 day streak"; Journey: "1-day streak", "This week 1/7". Stored: one `practice_session_history` entry with stage KS3. |
| B4 | Long question at 2.0 | same | **PASS.** The question area scrolls and Check Answer stays reachable (B1–B3 were run at 2.0). |
| B5 | Exit mid-session | same | **PASS.** The "Exit session?" dialog fits. Cancel keeps Question 1. Exit returns to practice setup. |

### 3.3 Airplane challenges

| # | Case | Result |
|---|---|---|
| C1 | Interactive Labs → "Developer preview: Flight Path Lab 3D" | **PASS.** The 3D scene rendered, not the 2D fallback: terrain, aircraft, start ring with ticks and red north tick, dashed path to the yellow target pin, compass, formula card. |
| C2 | Challenge A: 180°, then Retry, then 090° | **PASS.** "Correct. A quarter turn clockwise from north is 090°, so the aircraft now flies east." East 200 / North 0. Continue to B and Try again appeared. |
| C3 | Challenge B: 7, then 5 | **PASS.** "Correct: 5 km.", "Pythagoras: distance² = 3² + 4² = 9 + 16 = 25. distance = √25 = 5 km. This is the 3-4-5 right triangle." The hypotenuse label changed from "?" to "5 km". |
| C4 | Rotate portrait → landscape → portrait | **PASS.** No errors. The scene kept heading 090. Landscape shows the scene on the left and a scrollable controls column on the right. |
| C5 | Memory, for information only | Lab at font 2.0, dark: TOTAL PSS 705,530 kB, Graphics 196,252 kB, Native Heap 69,720 kB (`mem_lab_font2_dark.txt`). **L-1 is unchanged and not waived.** |

### 3.4 Curriculum candidate viewer

| # | Case | Variant | Result |
|---|---|---|---|
| V1 | Entry point | — | **PASS.** Only at the foot of Profile: "Developer preview: curriculum candidates. MI-CURR-03 package. Educator review pending. Not learner c[ontent]…". Not seen in the bottom bar, Home, Practice, Topics, Journey or the More list. |
| V2 | Coverage and topics | portrait, light, 1.0 | **PASS.** "40 of 60 items carry a proposed curriculum objective (practice questions only): MI.ENG.KS3.ALG.07 — KS3 candidate: 20; MI.ENG.KS3.PRB.03 — KS3 candidate: 4; MI.ENG.ALEVEL.D1 — Beyond-GCSE enrichment; outside pilot formal coverage: 16." "20 of 60 items (worked examples) have no objective or stage binding in v1. None is inferred." |
| V3 | Objective-linked practice (40) | same | **PASS.** Item 1 of 40 (ALG.07, "KS3 candidate") and item 25 of 40 (ALEVEL.D1, "Beyond-GCSE enrichment; outside pilot formal coverage") each show separate "Maths verified" and "Educator review pending" chips, and a Review status block: "Mathematical verification: verified (bounded; N intermediate claims). Educator review: pending. Verification is not educator approval. Not approved for learners." No enrichment item is labelled KS3. |
| V4 | Worked examples (20) | same | **PASS.** Worked example 1 of 20: "No curriculum binding", "Awaiting curriculum mapping…". Answer "x = 8", steps ("Step 1. Subtract 7 from both sides…") and a misconception card are readable after "Show answer and explanation". |
| V5 | Font 2.0 + landscape | landscape, light, 2.0 | **PASS.** All three section selectors are reachable by scrolling. Chips wrap without clipping. Item detail with Previous/Next is usable. |
| V-dark | Dark theme | portrait, dark, 1.0 | **PASS.** Status card, list and item detail are legible. Chips keep distinct colours. |
| V6 | TalkBack | — | **NOT TESTED.** It needs owner-operated gestures. adb taps are not evidence. |

### 3.5 Isolation

| # | Case | Result |
|---|---|---|
| I1 | Learner navigation | **PASS.** More shows Explore Math Intelligence, Interactive Studios, Formula Library, Tutor, Profile, Help, Learning Analytics and Settings. "Tutor" is the existing TutorBot hints screen ("Free tips left today: 3", Explain this / Give me a hint / Show steps / Check my mistake). There is no verified-tutor, PIN, encrypted-store or security surface, and no GCSE draft lesson. |
| I2 | Production app | **PASS.** Not opened, launched or installed (§6). |
| Logs | product01 process log for the whole session | 0 Flutter exceptions, RenderFlex overflows, `E/flutter` or FATAL lines. Only routine Android system messages (`logcat_product01_session.txt`). |

## 4. Plan erratum (not a defect)

The plan's A3 row said "Retry clears feedback, not the field". On device, **Retry restarts the challenge and clears the field.** This is the designed behaviour:

- `retry()` calls `start(active!)`, unchanged since MI-PRODUCT-01;
- MI-PRODUCT-03 states "Retry, Try again and Continue are unchanged";
- MI-PRODUCT-02 P3 recorded the same behaviour.

The O-2 requirement, that the answer is kept **after grading**, passed (A3). The plan wording was wrong, not the build.

## 5. Observations (pre-existing; none blocks a task)

| # | Observation |
|---|---|
| OB-1 | The Home subtitle begins with a stray "·" ("· 10 minutes to hit your streak goal"). |
| OB-2 | Profile shows "Curriculum Settings: KS2 · School Support · ks2", while the stored `selected_curriculum` is `ks3`. Practice still offered and used KS3 correctly. Worth a separate look. Not changed here. |
| OB-3 | The "Captain Number needs fuel!" card's accessibility label starts with a bare number ("0, …", "60, …"), its progress value. Visible text is correct. |

## 6. Preservation

Snapshots before (pre-install) and after (post-session, settings restored, product01 force-stopped). Raw files are in private evidence `before/` and `after/`.

| Check | Result |
|---|---|
| Production R1 `com.quantumlab.mathtutor.gb` | vc3 `1.0.0-uat.mi02.daae342`. APK hash, firstInstallTime 2026-10-11 15:10:27 and lastUpdateTime 2026-12-12 11:35:22 all unchanged. **Learner data: 6 files, fingerprint `21064bf503e2b3f0` before and after.** |
| MI-19 `…gb.mi19` | vc19, unchanged. Data 22 files `18d573b23802389d` before and after. |
| MI-22 `…gb.mi22` | vc22, unchanged. Data 24 files `a96bab174455dbf2` before and after. |
| product01 | vc1 → vc2 in place. On-device `base.apk` SHA-256 = `723de42f…3fd86`. firstInstallTime kept. Data: the same learner prefs file (updated by the test session), plus `files/mi_curr/candidate-package.zip` and the new engine resource timestamp. Left installed and force-stopped. |
| All other apps | 50 third-party packages before and after. The only difference in the list is product01's versionCode. `pm list packages` (all) is identical. The other 22 `com.quantumlab.*` identities are unchanged (version, APK hash, install times). |
| Device settings | All system, secure and global settings (505 lines, volatile keys excluded) are **identical**. During testing I changed font_scale (2.0), user_rotation (1), accelerometer_rotation (0) and night mode (yes), then restored them to 1.0, 0, 1 and "no". `adb reverse` is empty before and after. |
| Host | Protected checkout `5f49c50`, 24 entries, fingerprint `6ffe17451c970287`. product01 `fe25399` clean before this report. int02 `1d07776`, mi_ai15 `b2c6ddc`, Codex mi-ai-14 `4300876`, Codex mi-ai-25 `10a537a`: all clean and unchanged. |
| Not done | No production install. No uninstall. No data clear. No broad adb cleanup. No `flutter test`, `drive` or `run` on the device. No `logcat -c`. No push, merge or deployment. No rebuild. |

## 7. Evidence

Private: `qa_evidence_private/MI_PRODUCT_05/`, sealed with `SHA256SUMS`. It holds:

- 46 screenshots (`shots/`);
- the before and after snapshots;
- `delivery_run.txt` (serial redacted) and `delivery_checks.txt`;
- `logcat_product01_session.txt` and `mem_lab_font2_dark.txt`;
- `session_t0.txt`.

## 8. Recommendation

- **Pixel 6a device acceptance: PASS.** The integrated development build is accepted for further developer use on the Pixel.
- **Lenovo tablet: NOT TESTED.** Plan §5 (T1–T4 and the tablet repeats) remains open and needs the tablet connected for exclusive use.
- **TalkBack on the viewer (V6): NOT TESTED.**
- **Educational acceptance: NO-GO.** 60/60 candidates are educator-pending, worked examples are unmapped, and the 16 ALEVEL.D1 items stay outside the KS3 pilot.
- **Public release: NO-GO.** Debug-signed, debuggable, developer flags on. No mainline merge.
