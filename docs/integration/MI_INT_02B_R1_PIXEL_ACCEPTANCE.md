# MI-INT-02B R1: Flutter 3.47.7 Pixel acceptance (3D off)

**Result: R1 PASS**, with one sub-item NOT TESTED (see check 8). There were no failures.

| Field | Value |
|---|---|
| Date | 2026-12-10, 12:03–12:33 device time |
| Device | Pixel 6a, Android 16 (serial withheld) |
| Branch / commit | `integration/mi-int-02-flutter-flight` at `daae342` (worktree `unified_math_tutor_int02`) |
| Plan | MI-INT-02A §6.2–6.3 (R1) |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

## 1. Candidate

| Field | Value |
|---|---|
| Build | `flutter build apk --debug --no-pub --dart-define=ENV=prod --dart-define=FLIGHT_PATH_3D_PROTOTYPE=false --build-name=1.0.0-uat.mi02.daae342 --build-number=3` |
| Toolchain | Flutter 3.47.7. Built from a clean `build/app/outputs`. |
| APK | `MI_INT_02_uat_daae342_debug.apk`, 216,172,275 bytes |
| SHA-256 | `bbdea951687610103dc94d3bdc435f42d3bfe4b51a3d2b445dc456700c219e88` |
| Identity | `com.quantumlab.mathtutor.gb`, versionCode 3, versionName `1.0.0-uat.mi02.daae342`, minSdk 24, targetSdk 36 |
| Signer | SHA-256 `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763`, the same as the installed 01F build |
| Lesson gate | Production `enabledLessons: []`, 0 approvals: **PASS** |
| 3D | Flag off. The route is not registered, and the default-build route test passes. |

## 2. Device exclusivity

- **Before the session.** The other session (MI-AI-14D) was active until 08:11:14. It uninstalled its own temporary `…mathtutor.gb.mi14c` package. Device work waited until the owner confirmed that the session had finished.
- **At resume (12:03).** There were no adbd requests from 08:11 to 12:03. Only one host adb server was running, which was this session's. The two existing `adb reverse` forwards (tcp:6149 and tcp:6150) were left untouched.
- **During the session.** Every adbd request in the session came from one adbd process, and each matches this session's own commands. No foreign client was seen.

## 3. Preflight (read-only)

| Item | Result |
|---|---|
| Installed app | MI-INT-01F: versionCode 2, `1.0.0-uat.mi01f.2f207fc`, base.apk `6df407eb…e8e317`, signer `e9fbc282…`. Matches the 01F acceptance. |
| Inventory | 373 packages. 19 Quantum Lab and Coach Suite apps recorded with versionCode, versionName, base.apk SHA-256, firstInstallTime and lastUpdateTime. These include Dino Polo, GCSE Counting (`.c1duat`), `.f1euat` and the Geometry Frontier spike. |
| Learner data | `FlutterSharedPreferences.xml`: 38 keys, SHA-256 `be648a0f…41a50`. The hash matches on the device and on the host. No PIN keys are present. |
| Settings baseline | Font scale 1.0, auto-rotate on, user_rotation 0, all animation scales 1.0, no accessibility services, night mode off, density 420, screen-off 30 min, stay-awake 2. These values were taken as the restoration baseline, including the text size. |

## 4. In-place upgrade

`adb install -r` was run without `-d`, and returned **Success** at 12:07:30.

- versionCode 3 and versionName `1.0.0-uat.mi02.daae342`.
- **firstInstallTime unchanged** (2026-10-11 15:10:27).
- The installed base.apk hash equals the built hash (`bbdea951…`).
- The prefs straight after the install are **byte-identical** to the preflight (`be648a0f…`).

## 5. Regression checks

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Cold start and Profile version | **PASS** | `am start -W`: Status ok, 2,359 ms cold and 1,804 ms on relaunch (recorded only). Home shows the 5-day streak. Profile shows "Version 1.0.0-uat.mi02.daae342". No Flutter errors in logcat. |
| 2 | Early Maths Playground | **PASS** | The hub loads with its three starting points. Feed the Hungry Panda completes a round: select, feed, "How many are left?" answered 4, then "You counted brilliantly!". The parent-PIN tile was not opened. |
| 3 | Learning Analytics card and cut-out | **PASS** | The card fits its content in portrait. In landscape at 1.0× and 2.0×, content starts at x=143, clear of the left camera cut-out. The card is the same as in 01F. |
| 4 | Fractions of a Set and Fraction Builder | **PASS** | Fraction Builder: Mission 1 is checked correct. After Next, Mission 2's guide resets, so the O-3 fix holds. Related chips show display names, so the O-2 fix holds. Fractions of a Set in portrait at 1.0× (one fifth of 30) and landscape at 2.0× (one sixth of 24): answer, deal, rebalance, take, then "Yes, that's correct". |
| 5 | Football Precision and Pitch Coordinates | **PASS** | Precision Round kick 1 is scored (attempts 1, total 41). Pitch Coordinates with a corner start: (7, 4) is correct. Create the Angle (§02A 6.3 #8): a 30° target is created. |
| 6 | Football Studio → Dino Polo | **PASS** | More → Interactive Studios → Open Football Studio brings Dino Polo to the foreground (its title screen). |
| 7 | Back and restart | **PASS** | Back from Dino Polo returns to Interactive Studios, then to Home. A force-stop and cold relaunch lands on Home with the streak and Captain Number data intact. |
| 8 | Settings icons, ripple and focus | **PASS (icons, ripple); NOT TESTED (focus)** | The lucide icons render in light, dark and 2.0× landscape. A press-and-hold on a toggle row shows the ink highlight (e07e66e). The gesture was cancelled, so the switch did not toggle. **Focus:** with keys injected by adb (Tab, D-pad, keyboard-source Tab) no Flutter focus indicator appeared, and uiautomator showed only the FlutterView as focused. This cannot tell an app defect from an injection limit, so it needs a hardware keyboard or a 3.41.2 baseline. |
| 9 | Reduce Motion and 200% text | **PASS** | With OS animation scales at 0 and font scale 2.0: Home and Settings in landscape, and Feed the Hungry Panda in portrait, complete a round. No overflow and no Flutter errors. As known since Gate B, nav labels hide above 1.3× and the icons remain. |
| 10 | Light and dark | **PASS** | System night mode yes: Home and Settings are legible, with cards, icons and switches correct. Light mode is covered by all the other shots. |
| 11 | No 3D entry | **PASS** | The full Interactive Labs list has 12 entries with no 3D or "three-d" text. The one Flight Path Lab entry opens the 2D lab (Mission 1 of 5, bearing map, Replay and Skip). The 3D prototype was not enabled or opened. |
| 12 | No pending KS3 lessons | **PASS** | Algebra KS3: Practise, Learn (Formula Library, Recall Cards) and Explore (Algebra Balance) only. Ratio KS3: only the long-standing "Ratio scaling foundations" slice card, the same as 01D Gate G. Geometry & Measures KS3: "No activities are available". |

**Fractions of a Set note (O-1).** At 200% landscape the answer step starts with "Confirm my answer" below the fold of the right panel, which is the known O-1 state. I scrolled the panel by hand before tapping +, so the answer-step auto-scroll was **not exercised** this time. After dealing, "These groups are ready" was in view without scrolling. Feedback and Next were on screen.

## 6. Preservation and restore

| Item | Result |
|---|---|
| Learner data | 38 keys before and after: 0 removed, 0 added. Of the 14 values that changed, 13 are activity counters and one is a date, all caused by this session's test actions. They cover Panda rounds 5 → 7, Fraction Builder attempts and completions, one Football Precision attempt, and `captain_number_mission_date` moving to today. Streak, profile and settings keys are unchanged. Final SHA-256 `fdd4c2b8…f979`. |
| Learner preference | Tapping the lane in check 2 changed the Playground starting point from `ks1_maths_foundations` to `early_maths_play`. I set it back to `ks1_maths_foundations` through the same UI, and the final prefs confirm it. |
| Other apps | Every other Quantum Lab and Coach Suite app has the same version, base.apk hash, firstInstallTime and lastUpdateTime as at preflight. Dino Polo was opened (check 6) but not changed. Nothing was uninstalled, and the package list is identical (373). |
| Settings | Identical to the preflight snapshot: font 1.0, auto-rotate on, rotation 0, animations 1.0, accessibility off, night off, density and size unchanged. |
| adb reverse | tcp:6149 and tcp:6150 unchanged |
| Final device state | Launcher in the foreground, Math Intelligence force-stopped. The Pixel is released. |
| Repositories | Protected checkout `unified_math_tutor`: HEAD 5f49c50, 24 entries, fingerprint 6ffe17451c970287, unchanged. Cockpit `coachsuite_cockpit_math`: 5d3a134, 159 entries, unchanged. `int02` was clean at daae342 before this report. |

## 7. Observations (non-blocking)

| ID | Observation |
|---|---|
| R1-O1 | The Settings toggle-row press highlight is a square-cornered rectangle inset inside the rounded card, not clipped to the card radius. This is cosmetic. The ink is visible, which was the aim of e07e66e. |
| R1-O2 | While landscape was locked with `cmd window user-rotation lock 1`, a force-stop and relaunch through the launcher reset `user_rotation` to 0. This is device and launcher behaviour, not app behaviour. I locked landscape again before continuing. |
| R1-O3 | Feed the Hungry Panda answer buttons report `clickable=false` to uiautomator, yet they respond to taps. The semantics may not expose a tap action. Whether TalkBack users can activate them needs the human TalkBack pass. |
| R1-O4 | The Android keyboard-navigation window border stays visible after the injected key events in check 8 and clears on touch. This is system UI. |

## 8. Not tested

- **Keyboard focus visibility in Settings** (check 8; see above).
- **Human TalkBack:** NOT TESTED. No manual TalkBack session was performed.
- **Parent-PIN flows:** NOT TESTED by design. No PIN was created or changed, and the parent-led tile was not opened.
- **3D prototype (R2):** not built into this APK. Not enabled or tested.
- **Fractions of a Set answer-step auto-scroll** at 200% landscape: not exercised (see the note in §5).

## 9. Evidence (private, outside Git)

`qa_evidence_private/MI_INT_02B_2026-12-10/` holds the following.

- `apk/`: the candidate APK, `SHA256SUMS` and `build_command.txt`.
- `pre/`: `settings.txt`, `packages.txt` and `app_identities.txt`; `learner_data/`, holding the prefs and per-file hashes; and `inventory/`, holding the pulled 01F APK and `signers.txt`.
- `install/`: `install_output.txt`, `install_time.txt` and `dumpsys_after.txt`.
- `post/`:
  - `settings.txt`, `settings_final.txt`, `packages.txt` and `app_identities.txt`;
  - `interactive_labs_entries.txt` and `adbd_requests_session.txt`;
  - `learner_data/`, holding the prefs, the diffs and the final prefs.
- `shots/`: 01–27, covering each check.

## 10. Recommendation

- **R1: PASS.** The Flutter 3.47.7 build `1.0.0-uat.mi02.daae342` with 3D off can replace MI-INT-01F as the consolidated UAT build on this Pixel. It upgrades in place, keeps learner data, and shows no regression in the 12 checks or the extra 02A §6.3 items.
- **R2 (3D validation): GO to plan, not to execute.** R1 meets 02A's precondition for R2. Before an R2 session starts, it needs:
  - separate written authorisation;
  - a 3D-on APK built from the approved commit, with `FLIGHT_PATH_3D_PROTOTYPE=true` and `FLIGHT_PATH_3D_PERF_LOG=true`;
  - an agreed debug-only way to open the route, which has no hub tile (02A §6.1);
  - the exclusivity preconditions in §6.2 checked again;
  - rollback to this R1 APK with `install -r`.

  **R2 was not started.**
- **Before main promotion:** a hardware-keyboard focus check in Settings, the human TalkBack pass (including R1-O3), and the owner's decision on PIN flows.
- **Educational acceptance: NO-GO. Public release: NO-GO.**
