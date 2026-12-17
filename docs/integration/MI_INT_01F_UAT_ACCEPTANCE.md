# MI-INT-01F — Consolidated UAT Upgrade and Targeted Device Acceptance

Date: 2026-12-09
Branch: `integration/mi-int-01f-uat` (worktree `unified_math_tutor_int01f`)
Status: targeted device checks **PASS** (see §6).
**Educational acceptance: NO-GO. Public release: NO-GO.** Nothing was pushed, merged or deployed.

## 1. Source and ancestry

| Item | Value |
|---|---|
| Starting integration commit | `8e9caa5` (MI-INT-01D report on `integration/mi-int-01c-uat`) |
| Accepted MI-INT-01E commit | `2f207fc` (`fix/mi-int-01e-learner-polish`) |
| Ancestry | `8e9caa5` is the parent of `2f207fc`. `2f207fc` was **not** yet on `integration/mi-int-01c-uat`. |
| Integration | New branch `integration/mi-int-01f-uat` fast-forwarded to `2f207fc` in an isolated worktree. No merge commit, no conflicts. |
| APK source commit | **`2f207fc`** (this report is a docs-only commit on top of it) |
| App changes vs. accepted 01C APK (efd73fc) | Only the five MI-INT-01E learner-polish fixes (O-1..O-5) and their tests. `8e9caa5..2f207fc`: 9 files, +842/−91. |

**Exclusions confirmed:**
- **No Flutter 3.47.7 migration.** The build uses Flutter 3.41.2 (framework 90673a4eef), and the SDK constraint is unchanged.
- **No 3D flight prototype.** `lib/` contains none of its code.
- **No GCSE lessons enabled for production.** `production.enabledLessons` is `[]`, and `approvals.json` has no records.

## 2. Build identity

| Field | Value |
|---|---|
| Command | `flutter build apk --debug --no-pub --dart-define=ENV=prod --build-name=1.0.0-uat.mi01f.2f207fc --build-number=2` (Flutter 3.41.2) |
| **versionName / versionCode** | **1.0.0-uat.mi01f.2f207fc / 2**. Incremented from 1.0.0-uat.mi01c.efd73fc / 1. |
| **SHA-256** | **6df407eb1c63559b0a1472069c3c45908773ff079b695bef2c359ca5b2e8e317** |
| Size | 202,176,391 bytes |
| Package | `com.quantumlab.mathtutor.gb`, the existing consolidated identity. No new package identity was introduced. |
| Label / launcher | Math Intelligence / `com.quantumlab.mathtutor.gb.MainActivity` |
| SDK | min 24, target 36, compile 36 |
| Signer | Android Debug (APK Signature Scheme v2), SHA-256 `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763`. This is the same key as the accepted 01C APK and every installed regression app. |
| Copies (outside Git) | Session scratchpad `apks/MI_INT_01F_uat_2f207fc_debug.apk`, and `qa_evidence_private/MI_INT_01F_2026-12-09/apk/` with a `SHA256SUMS` file |

**Rollback:** because versionCode is now 2, reinstalling the 01C APK (versionCode 1) requires `adb install -r -d`. Debug builds allow this, and app data is kept.

**Preserved regression APK:** `1.0.0-uat.mi01c.efd73fc` still hashes to `f081cf2508e118b303b9501616ac4fd4ce225d933d36de13a77a10e041c882d7`. It was checked in the scratchpad copy, and the same file is now also stored with a SHA256SUMS file under `qa_evidence_private`. Its signer is unchanged.

## 3. Host verification (worktree at 2f207fc, Flutter 3.41.2)

| Check | Result |
|---|---|
| `flutter analyze` | **No issues** |
| Full regression suite | **3,996 passed, 0 failed** |
| Production lesson gate (`scripts/lesson_release_gate.py --env prod`) | **PASS**: 0 lessons enabled, 0 approvals |
| Fractions and sports-maths group (58 files matching fraction, football, sport, pitch, dino, cricket, precision, maze, flight or lab) | **729 passed** |
| Parent, PIN, analytics, lesson-availability, family and MI-INT-01E group (20 files) | **218 passed** |
| APK hash and signer | As in §2. `aapt` badging shows the expected package, version, label and SDKs. |

`pub get` regenerated desktop plugin registrants and `untranslated_messages.txt`. These were reverted, so the worktree was clean before the build.

## 4. Device preservation (before any install)

- **Exclusivity.** One Pixel 6a was attached; an unrelated emulator (another project's AVD) was also attached. Every command targeted the Pixel by serial, which is not recorded here.
  - The foreground app was Math Intelligence, and the last app change had been at 06:33 (end of MI-INT-01D).
  - No foreign shell, install or run-as commands were found in the device log before or during the session.
  - Two `adb reverse` forwards (tcp:6149 and tcp:6150), set up at 21:44 by another tool, were present. No commands followed them. They were left untouched and are still present.
- **Read-only inventory** (`qa_evidence_private/.../inventory/`): 17 `com.quantumlab.*` packages.
  - The installed `com.quantumlab.mathtutor.gb` was `1.0.0-uat.mi01c.efd73fc` / 1, and its APK hash was **f081cf25…** (the accepted 01C build).
  - Dino Polo, GCSE Counting (`.c1duat`), `.f1euat` and the Geometry Frontier spike are **byte-identical** to the MI-INT-01D inventory.
  - All five apps are signed with `e9fbc282…`.
- **No parent PIN exists.** No PIN key is present in prefs, and none was created.
- **Learner-data snapshot:**
  - `FlutterSharedPreferences.xml` (38 keys, sha256 `9ad70552…`);
  - per-file hashes of the app data directory;
  - device settings.

## 5. Upgrade

`adb install -r` → `Success`. No uninstall, no `pm clear`, no `-d` flag, and no `flutter run`, `flutter test` or `flutter drive` against the device.

| Field | Before | After |
|---|---|---|
| versionName / versionCode | 1.0.0-uat.mi01c.efd73fc / 1 | **1.0.0-uat.mi01f.2f207fc / 2** |
| firstInstallTime | 2026-10-11 15:10:27 | **2026-10-11 15:10:27 (unchanged)** |
| lastUpdateTime | 2026-12-09 05:50:05 | 2026-12-09 22:23:27 |
| Installed APK SHA-256 | f081cf25… | **6df407eb…** (matches the build) |
| Prefs immediately after install | — | **byte-identical** to the snapshot |

## 6. Targeted Pixel acceptance

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | **Fractions of a Set: auto-scroll at 200% text, landscape** | **PASS** | See the steps below. |
| 2 | **Related chips show readable labels** | **PASS** | **Fraction Builder:** "How does a bar model show a ratio like 2 : 3?", "What is the quickest way to convert a fraction to a decimal?", "Mixing the Liquids", "Fractions". **Football Precision:** "How do you calculate the mean of a set of values?", "What are the rules for measuring and writing a bearing?", "Shot Conversion Rate", "Pass Completion", "Statistics & Probability" (01D showed `statistics_probability`), "Geometry & Measures". No raw IDs. |
| 3 | **Fraction Builder feedback follows the current mission** | **PASS** | **Next:** Mission 1 solved ("That's it! …"), then Next. Mission 2 shows "Tap segments to fill the fraction, then check your answer." **Try again:** Mission 2 solved ("That's it!"), then Try again. The intro line is restored. |
| 4 | **Algebra KS3 uses readable terminology** | **PASS** | Topics → Algebra → KS3 → Explore card: "Algebra Balance / Keep both sides equal to solve for x". No `algebraBalance` text. Practise and Learn cards render normally. |
| 5 | **Learning Analytics: landscape cut-out and card height** | **PASS** | See the details below. |
| 6 | **Learner data survives the upgrade** | **PASS** | Prefs were byte-identical straight after install. After the session and a force-stop and relaunch, all 38 keys are present, with no additions or removals. The only changes are `labs_attempts_default_fractionBuilder` 3→5 and `labs_completed_default_fractionBuilder` 2→4, from the two missions played in check 3. The Home "5 Day Streak" still shows. |
| 7 | **Version identity** | **PASS** | Profile shows "Version 1.0.0-uat.mi01f.2f207fc", and `dumpsys` matches. Profile has no dev-only rows, and the KS3 hub offers no structured lessons, which is consistent with `ENV=prod`. |

**Check 1 steps** (font_scale 2.0, landscape, light theme):
- **Answer step (item 1, one third of 18).** With the answer at 0, "Confirm my answer" was cut off at the panel's bottom edge (the O-1 state). The first tap on + scrolled the panel so the button was fully visible (y 891–1017, panel bottom 1017).
- **Grouping step.** After five deals, the panel was scrolled so "These groups are ready" and "Deal" were below the fold. The last counters were placed by tapping the left trays, which stay visible. The panel then scrolled automatically and "These groups are ready" was fully visible (891–1017).
- **Take step.** The panel content fits on this item, so "Take these groups" was already on screen (817–943) and could not be pushed below the fold. It enabled when a tray was chosen. Auto-scroll for this step was therefore not exercised on the device; it is covered by host tests.
- **Feedback.** After Take, "one third of 18 is 6.", "Yes, that's correct." and Next were fully visible.

**Check 5 details:**
- Portrait: the card is sized to its content, at left x=42.
- Landscape: the card's left edge is at about x=175. This clears the camera cut-out and lines up with the Back button (x=143). In 01D it was at x=42, under the cut-out.
- Landscape at 200% text, light and dark: the same alignment, and the card wraps and stays sized to its content with no full-screen stretch.

**Not tested in this session:**
- **Human TalkBack:** NOT TESTED. adb cannot drive TalkBack gestures or speech. The O-1 auto-scroll is visual only and does not move accessibility focus.
- **Parent-PIN flows** (unlocked analytics, parent-led tools): NOT TESTED. No PIN may be created, and there is no safe reset or removal mechanism.
- **Portrait FoS at 200%:** NOT TESTED in this session. By design, the group and take steps do not auto-scroll in portrait.
- **Dark theme for checks 1–4:** NOT TESTED on the device. It is covered by host tests, and dark mode was checked on the device for check 5.

**Device restored:**
- font_scale 1.0, rotation free (accelerometer 1, user_rotation 0), night mode off, animation scales 1.0.
- The settings snapshot matches the pre-session values exactly.
- The temporary UI-dump file was removed from `/sdcard`.
- Math Intelligence was left in the foreground on Home, as found.

**Protected apps after the session:**
- Dino Polo, `.c1duat`, `.f1euat` and the Geometry Frontier spike are unchanged (versionName, firstInstallTime and lastUpdateTime are identical).
- All 17 QuantumLab packages are still installed. Nothing was uninstalled.

Private evidence (screenshots, prefs snapshots, pulled APKs, dumpsys output) is in `qa_evidence_private/MI_INT_01F_2026-12-09/`, outside Git.

## 7. Preservation evidence (host)

| Item | State |
|---|---|
| Protected checkout `unified_math_tutor` | HEAD 5f49c50, 24 pending entries, fingerprint 6ffe17451c970287: unchanged |
| Cockpit Math checkout | 5d3a134, 159 entries: untouched |
| `unified_math_tutor_int01c` | 8e9caa5, clean |
| `unified_math_tutor_int01e` | 2f207fc, clean |
| Accepted 01C APK | f081cf25…82d7: intact |

## 8. Remaining issues

1. **Human TalkBack listening pass:** NOT TESTED. This needs a person.
2. **Parent-PIN flows:** NOT TESTED until a safe PIN reset or removal path exists.
3. **FoS take-step auto-scroll** was not exercisable on the device, because the content fits. Portrait group and take steps intentionally do not auto-scroll.
4. **Remaining MI-INT-01E limitations:**
   - Recall Card body related links still show raw IDs.
   - Football Precision and Maze Driver subtitles are hardcoded English.
   - Other hub cards use English diagnostic `reason` strings.
5. **Debug build:** JIT with assertions on, so it is not a performance reference. `ENV=prod` is confirmed only by the recorded command and the on-device checks.
6. **Rollback** to the 01C APK needs `install -r -d` (§2).
7. **Educational acceptance remains NO-GO:** there are no lesson approvals. **Public release remains NO-GO.**
