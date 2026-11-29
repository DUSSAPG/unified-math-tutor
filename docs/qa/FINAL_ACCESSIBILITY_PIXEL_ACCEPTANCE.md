# Final accessibility acceptance: Pixel 6a

| | |
|---|---|
| Git commit | `f24e9b4a7d552defa5bef00bbe94b68bc4e2d8bc` (`origin/feature/math-intelligence-v2`, PR #11 merge), confirmed on the remote on 2026-11-28 |
| Checkout | Isolated detached worktree `unified_math_tutor_final_a11y_acceptance`, clean apart from this report and its evidence |
| Device | Pixel 6a, Android 17 (SDK 37), 1080×2400, 420 dpi; TalkBack 17.1.0.1003738110 |
| Run | 2026-11-28, about 20:27–21:05 local time |
| State | Uncommitted. Awaiting review. |
| **Result** | AF-3, SW-1, HL-1 and D-1: **PASS**. Large text: **PASS with a finding** (labels hidden). L-1 landscape practice at 2.0×: **FAIL**. New finding: **the practice screen does not expose selected state**. |
| **Recommendation** | **Release-gate corrections: GO. Public release: NO-GO** (L-1, F-3; see §9) |

## 1. Preflight

| Check | Result |
|---|---|
| Remote baseline | PASS: `f24e9b4`, fetched on 2026-11-28 |
| Isolated checkout | PASS: detached worktree at `f24e9b4`, clean |
| Protected checkout | PASS: `5f49c50`, 24 uncommitted changes, fingerprint `6ffe17451c970287`, not touched |
| Device ownership | PASS: one device; the launcher was in front; no other ADB shell, uiautomator or monkey process on the device. The foreground app was checked before every batch of taps |
| Starting device settings | Font scale 1.0; density 420 (none forced); auto-rotate off, rotation 0; accessibility off, no service enabled, touch exploration off; animator scales 1.0. TalkBack "Display speech output" was off |
| Starting app preferences | Reading Size 1.0; Reduce Motion off; Quiet Study Mode off; Sound Cues at its default (no key stored); Early Maths lane **KS1 Maths Foundations**; onboarding completed. The snapshot is kept outside Git |

## 2. Build and installation

| Item | Value |
|---|---|
| Build | `flutter build apk --debug` (Flutter 3.41.2) in the isolated checkout. No production tooling, no store build |
| APK SHA-256 | `bb8fb5a8a8a9ba9cb51d719e81f49936c2855eb63f36b001703249e078bf3bf3` (198,082,171 bytes) |
| Package, version | `com.quantumlab.mathtutor.gb`, 1.0.0 (versionCode 1) |
| Signer | `CN=Android Debug, O=Android, C=US`, certificate SHA-256 `e9fbc282…84130763` |
| Installed app before | 1.0.0 (1), last updated 2026-11-22, first installed 2026-10-11. The installed APK was pulled and checked: **same signer certificate** |
| Installation | `adb install -r`: Success. The installed APK hash equals the built APK. The first-install date is kept (2026-10-11). No uninstall, no data clearing |
| Data preserved | **PASS:** the app preferences were byte-identical before and after the install |

## 3. How the checks were made, and their limits

- **Spoken output** was recorded with TalkBack's "Display speech output" captions: bursts of screenshots, read by OCR and checked by eye. The caption strips and the OCR transcript are in the evidence folder.
- **ADB cannot drive TalkBack.**
  - Once TalkBack has settled, it ignores injected taps completely: no focus change and no activation.
  - Each `uiautomator dump` briefly suspends TalkBack ("TalkBack on" in the captions). When it resumes, TalkBack announces the screen and focuses the first item. The Back-button speech below was captured that way.
  - Speech for switches, lanes, Reading Size and bottom navigation therefore came from the **human pass** (§8).
- **State and persistence** (checked flag, selected flag, stored preference) were checked through the accessibility tree and the app's preferences, with TalkBack off.
- Accessibility-tree labels are reported as such, never as proof of speech.

## 4. Scenario results

### AF-3: Back-button names

| Screen | Spoken (captured captions, in order) | Back nodes in the tree | Back action | Result |
|---|---|---|---|---|
| Math Studio | "Math Studio" → **"Back. Button"** → "Double-tap to activate" | 1, named "Back", Button | Returns to Home | **PASS** |
| Discovery Library | "Discovery Library" → **"Back. Button"** → "Double-tap to activate" | 1 | Returns to Math Studio | **PASS** |
| Visual Maths | "Visual Maths" → **"Back. Button"** → "Double-tap to activate" | 1 | Returns to Math Studio | **PASS** |
| Interactive Labs | "Interactive Labs" → **"Back. Button"** → "Double-tap to activate" | 1 | Returns to Visual Maths | **PASS** |
| Settings | "Settings" → **"Back. Button"** → "Double-tap to activate" | 1 | Returns to Home | **PASS** |
| Accessibility settings | "Accessibility" → "Adjust for comfort and readability" → **"Back. Button"** | 1 | Returns to Profile (human check) | **PASS** |

- No duplicate or unnamed Back control appeared in the top bar of any of the six screens.
- The Back action was checked with an injected tap on five screens.
- The TalkBack double-tap on Back was checked by the human tester on Accessibility settings (§8).

### SW-1: settings switches (Accessibility screen)

| Switch | Accessibility nodes | Name | State in the tree | Toggle → stored preference | Back to original | Other settings | Result |
|---|---|---|---|---|---|---|---|
| Reduce Motion | 1 Switch | "Reduce Motion, Minimise animations and transitions" | off → on → off | `reduce_motion` true, then false | Yes | Unchanged | **PASS** |
| Quiet Study Mode | 1 Switch | "Quiet Study Mode, Inspired by Nyepi…" | off → on → off | `quiet_study_mode` true, then false | Yes | Unchanged | **PASS** |
| Sound Cues | 1 Switch | "Sound Cues, Short, optional sounds…" | on → off → on | `sound_enabled` false, then true | Yes | Unchanged | **PASS** |

- **Persistence:** Reduce Motion was turned on, the app was force-stopped and relaunched, and the switch showed On. It was then turned off again. **PASS.**
- **Spoken On/Off:** confirmed by the human tester (§8).
- **Onboarding Reduce Motion switch: NOT TESTED.** Onboarding is complete, and reaching it would need a profile reset, which the brief forbids.
- **Finding F-4 (minor):** see §6.

### HL-1: Early Maths lanes

| Check | Evidence | Result |
|---|---|---|
| One focus target per lane | Each lane is a single Button node with its whole description; there are no separate text nodes | **PASS** |
| Meaningful names | "Early Maths Play. Typical ages 4–5 · Reception", "KS1 Maths Foundations. Typical ages 5–7 · Years 1–2", "I'm not sure. No test needed. We'll suggest one gentle first step." | **PASS** |
| Selected state | Exactly one lane has `selected=true`, and it follows every switch (16 switches across portrait and landscape). Spoken "selected" confirmed by the human tester | **PASS** |
| I'm not sure → Feed the Panda only | The only suggestion under "A gentle first step" is Feed the Hungry Panda | **PASS** |
| Early Maths Play → Panda Portions | The activities are Feed the Hungry Panda and Panda Portions | **PASS** |
| KS1 Foundations → Abacus pathway | The activity is Abacus ("An interactive place-value tool…") | **PASS** |
| Original lane kept | The run ended on KS1 Maths Foundations; the stored lane is unchanged | **PASS** |

### D-1: visual stability (Early Maths hub)

| Orientation | Switches | Intro text bounds after every switch | Pixel check of the top area | Result |
|---|---|---|---|---|
| Portrait | 9 (Play, Not sure, KS1 and so on) | Always `[42,300][1038,465]` | y 140–690 identical in all 10 screenshots | **PASS** |
| Landscape | 7 | Always `[416,242][2117,352]` | y 60–580 identical in all 8 screenshots | **PASS** |

The before and after screenshots are in `screens/` (`D1_p_before`, `D1p_*`, `D1_l_before`, `D1l_*`).

### Large-text navigation (Android font size)

| Font scale | Five destinations reachable | Visible labels | Screen-reader names | Overlap or clipping | Text not reduced | Result |
|---|---|---|---|---|---|---|
| 1.0× | Yes | Shown | "Home, Tab 1 of 5" … "More, Tab 5 of 5" | None | Greeting height 76 px | **PASS** |
| 1.6× | Yes | **Hidden (icons only)** | Unchanged and correct | None (5 equal 216 px slots) | Greeting height 97 px | **PASS with finding F-2** |
| 2.0× | Yes: Topics, Practice, Journey and More each opened and showed as selected; Home returned | **Hidden (icons only)** | Unchanged and correct | None | Greeting height 120 px | **PASS with finding F-2** |

### L-1: landscape practice at 2.0×

Session: Practice → KS3 → Quick Start → Start Practice, at Android font scale 2.0, rotated to landscape.

| Check | Observation | Result |
|---|---|---|
| Question readable | Yes: "Solve for x: 6x −9 = 33" in full | PASS |
| Answer options reachable | Only by scrolling a band about **30 px** tall between the question and the fixed Check Answer button. Option A was visible as a **29 px** strip. On question 2 (a longer stem), **no option was visible** until scrolled | **FAIL** |
| Check and Next | Check Answer is enabled after a choice, and feedback appears ("Great calculation! Fuel added."). "Next Question →" loads question 2 | PASS |
| Question stays visible while choosing a lower option | **No.** When options B, C or D are scrolled into view, the question scrolls out of view | **FAIL** |
| Comprehension | The learner sees either the question or about one option at a time, never both. They have to scroll back and forth to compare options | **FAIL** |

The app's text scale was not changed to make this pass. Screenshots: `L1_l_q1`, `L1_l_scroll1`, `L1_l_scroll2`, `L1_l_selectedA`, `L1_l_checked`, `L1_l_q2`, `L1_l_q2_scrolled`.

## 5. Spoken output recorded

The full transcript is `talkback/captions_ocr.txt`, and the strips are `talkback/AF3_*_strip.png`. Every Back button was spoken as **"Back. Button"**, followed by "Double-tap to activate".

The lines reading "spatial Cube Lab…" in the Interactive Labs transcript are card text under the caption, picked up by OCR. They were not spoken.

## 6. Findings

| ID | Severity | Finding | Evidence |
|---|---|---|---|
| **F-1 (L-1)** | **High** | In landscape at 2.0×, the practice answer area shrinks to about 30 px. The question and the options are never visible together, and on longer questions no option is visible at all. The fixed Check Answer button and the stacked header take the remaining height | §4 L-1; `screens/L1_l_*` |
| **F-3** | **High (new)** | On the practice screens, the **stage chips (KS2–KS5), the mode cards (Quick Start and others), the question-count chips (10/20/30) and the answer options do not expose a selected state**. They are visibly selected, but the tree reports `selected=false` and `checked=false`. A screen-reader user cannot tell which stage, mode or answer is chosen. Not covered by the human pass | `logs/lq5.xml`, `screens/L1_stage_chips`, `L1_l_selectedA` |
| **F-2** | Medium (needs a decision) | From font scale 1.6×, the bottom-navigation labels are hidden and only icons show (by design, `_navLabelHideTextScaleThreshold`). The screen-reader names stay correct. Recorded as a finding, not passed automatically | `screens/LT_nav_compare.png` |
| F-4 | Low | On the Accessibility screen, tapping a card's label does not toggle its switch; only the switch control does. The accessibility node covers the whole card, so TalkBack's double-tap works | §4 SW-1 |
| F-5 | Low | The learner-facing practice header shows the raw skill ID (for example `linear_equations_basic`). "Exit" is exposed as a plain View rather than a Button | `logs/lq0.xml` |

## 7. Data preservation and restoration

| Item | Start | End |
|---|---|---|
| Android font size | 1.0 | 1.0 |
| Display size | 420 dpi (none forced) | 420 dpi |
| Rotation | auto-rotate off, 0 | auto-rotate off, 0 (it was reset after showing 1 following the rotation commands) |
| TalkBack | off | off; "Display speech output" restored to off |
| Reduce Motion / Quiet Study Mode | off / off | off / off |
| Reading Size | 1.0 (Default) | 1.0 (Default) |
| Sound Cues | on (default, no key) | on; key `sound_enabled=true` now stored (same behaviour) |
| Early Maths lane | KS1 Maths Foundations | KS1 Maths Foundations |
| Foreground | launcher | launcher |

**Unavoidable incidental changes:**
- **Practice:** one KS3 practice question was answered (correct), and the session was exited at question 2.
- **Mission:** Captain Number fuel went from 8 to 12, and the daily mission rolled over to 2026-11-28 with progress 1.
- **Checkpoint:** the continue-learning checkpoint was updated.
- **Nothing else:** no other learner data changed, and nothing was deleted.

The preference snapshots are kept outside Git.

## 8. Human TalkBack traversal

On 2026-11-28 the device owner did a guided TalkBack pass on the Pixel. They reported **"done all good"** for every step:
1. Back on Accessibility settings: announced, and double-tap goes back.
2. Reading Size: Default announced as selected.
3. Reduce Motion, Quiet Study Mode and Sound Cues: On/Off announced, and the settings were left as they started.
4. All five bottom tabs: names with "Tab x of 5".
5. Early Maths lanes: selected state announced on switching, and KS1 restored.
6. No unnamed, duplicate or unreachable items.

This is the tester's own summary. Individual utterances were not transcribed for steps 2–6. The practice screens (F-3) were not part of the human pass.

## 9. Remaining accessibility blockers and recommendation

**The release-gate corrections are verified on the device.** AF-3, SW-1, HL-1 and D-1 pass, with captured speech for AF-3 and a human pass for the rest.

**Public release: NO-GO** for accessibility, because of:
1. **F-1 / L-1:** landscape practice at large text.
2. **F-3:** practice selections not announced as selected (stage, mode, count and answer options).
3. **F-2:** decide whether hiding the bottom-navigation labels above 1.5× is acceptable, or keep the labels.
4. **Onboarding switches:** still NOT TESTED (they need a profile reset).
5. **Human check of the practice screens:** none yet, once F-3 is fixed.

## 10. Evidence

`docs/qa/evidence/FINAL_A11Y_PIXEL_2026-11-28/` holds 43 files, about 6 MB: screenshots, caption strips, the OCR transcript, accessibility-tree dumps and device settings before and after. `SHA256SUMS.txt` lists a hash for every file.

The built APK is `build/app/outputs/flutter-apk/app-debug.apk` (SHA-256 above; not in Git).

The app preference snapshots and the pulled APK stay outside Git, in the session scratchpad.
