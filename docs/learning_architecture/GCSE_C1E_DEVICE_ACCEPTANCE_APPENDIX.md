# GCSE-C1E appendix: physical-device acceptance (Pixel 6a, 2026-12-06)

Appendix to `GCSE_C1E_ACCESSIBILITY_ACCEPTANCE.md`. No application code, curriculum content, educator decision,
production availability or evidence policy was changed.
- Educational acceptance: **NO-GO**.
- Public release: **NO-GO**.

## Setup

| Item | Value |
|---|---|
| Repository | `feat/gcse-c1e-accessibility-acceptance` at `b8b7c0e`, clean tree |
| Device | Pixel 6a (serial in private evidence only), Android 16 (SDK 36) |
| App | `com.quantumlab.mathtutor.gb.c1duat` 1.0.0-c1euat |
| APK SHA-256 | `d15b0840…e898`, the same on the host and as installed on the device |
| Signing | Debug key `e9fbc282…` |
| Device availability | The owner confirmed the device was free. The last foreign adb activity was at 16:32, with nothing between then and the 16:46 start. Another project's app (`…illicitwhispers.uat.coachconfirmedfacts`) was in the foreground; it was only backgrounded, never stopped. |
| Other installations | `com.quantumlab.mathtutor.gb` and `.f1euat` were not installed over or updated (`lastUpdateTime` unchanged). Only `.c1duat` was installed, with `adb install`; it is left installed for further UAT. |
| Method | `adb` input with uiautomator and screenshot evidence, plus the owner's manual TalkBack pass. No `flutter test` or `flutter drive` was run on the device. |

## Results

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Launcher: draft status, `enabledForReviewTesting`, both alternatives, no default, zero records | **PASS** | `01_launcher.png` |
| 2 | Alternative A, five examples: full journey Learn → Worked examples → Recap → Finish | **PASS**. Five examples and five diagrams, each diagram one accessibility node. | `04_A_we_top.png`, `06_A_recap.png` |
| 3 | Alternative B, seven examples: full journey, in dark theme | **PASS**. Seven examples and seven diagrams, each one node. | `12_…`, `13_…` |
| 4 | Finish records completion exactly once | **PASS**. Each journey added exactly one `lesson_completed`; there were three journeys (A, B, keyboard A). | `08_launcher_after_A.png` |
| 5 | Completion saved after app restart (force-stop, relaunch) | **PASS**. "Viewed: 4. Completed: 2." and the dark theme choice were kept. | `15_after_restart.png` |
| 6 | Maximum system font (2.0×) plus larger display size (density 525, default 420) | **PASS**. Text wraps and buttons stay usable. Only the UAT launcher's own title is cut off with "…". | `16_launcher_max.png` |
| 7 | Grid scrolling at maximum scaling | **PASS**. The 4-column grid scrolls sideways and the 2-column grid fits. **Observation O-1:** the row headings scroll away with the cells. | `19_…`, `20_…` |
| 8 | Tree wrapping and numbered leaves at maximum scaling | **PASS**. The indented outline wraps, and leaves 1 to 12 appear in order. | `18_max_tree.png` |
| 9 | Two-circle counts and contrast | **PASS**. Counts 7, 4, 5 and 2 match the legend and the arithmetic. Contrast is clear in dark mode; marked cells use a tick and a heavier border, not colour alone. | `13_B_twocircle_dark.png`, `12_B_totals_grid_dark.png` |
| 10 | Dark and light appearance | **PASS**. Light uses the new button blue `#0053FA`; dark uses the brand blue with navy text. | `01_…`, `12_…`, `13_…` |
| 11 | Portrait and landscape navigation (landscape at maximum scaling) | **PASS** | `21_landscape_max_we.png` |
| 12 | External keyboard focus (adb key events: Tab and Enter) | **PASS** (detail below) | `26_kbd_focus_finish.png` |
| 13 | Switch Access | **NOT TESTED**. It is not set up on the device and was not configured by adb. | n/a |
| 14 | Back and exit | **PASS** (detail below) | uiautomator logs |
| T1 | TalkBack: launcher reading order and headings | **PASS**, as reported by the owner | owner observation |
| T2 | TalkBack: Learn, draft notice, maths speech | **PASS**, as reported by the owner. Opening Learn under TalkBack was confirmed on the device by a `lesson_viewed` record at 17:12:25Z. | owner observation and stored record |
| T3 | TalkBack: each diagram one item, its reading order, one swipe moves past it, "marked" cells, probability in words | **PASS**, as reported by the owner | owner observation |
| T4 | TalkBack: recap heading, and Finish completes once | **NOT CONFIRMED** (detail below) | `31_now.png`, stored records |
| T5 | TalkBack: Back to the launcher, records line shows Completed: 4 | **NOT CONFIRMED** (detail below) | as T4 |

**Row 12, keyboard:** Tab reached each step in turn: the launcher button, Worked examples, Continue to recap, then
Finish. Focus moved straight past all the diagrams. The focused Finish button showed the C1E focus ring, and Enter
completed the lesson.

**Row 14, Back and exit:**
- Back went from Worked examples to Learn, and from Learn to the launcher.
- Back on the launcher exits the app.
- The previously open app then resumed.

**Why T4 and T5 are not confirmed:**
- The owner twice reported that the launcher read "Completed: 4".
- Each time, the device showed the Learn page, not the launcher. At 17:14 TalkBack's focus was on Back (`31_now.png`).
- The stored records stayed at Viewed 8, Completed 3.
- Finish would have written a `lesson_completed` record and a second `lesson_viewed` record; neither exists.
- The "Lesson completed" line on Learn comes from the earlier completions.
- So Finish was not activated under TalkBack during this session. This is **not** recorded as an app fault, because
  there is no evidence that Finish was activated and failed. The keyboard check (row 12) and the automated semantics
  tests show Finish works as a labelled button with a tap action.
- A further TalkBack attempt should double-tap "Finish lesson, button" (after the fifth key point) and then check that
  the records line on the launcher changes.

## TalkBack re-walk of Learn (17:36–17:41)

The owner reported that TalkBack works but that it is hard to navigate away from a page, and offered a guided walk. The
Learn page was chosen because both earlier attempts ended on it.

**Setup:**
- The app was on Learn, scrolled to the top, with TalkBack on.
- A watcher logged the stored records and the foreground app, with a screenshot every 6 s (36 frames).
- The task: swipe right from the top until "Worked examples, button", then double-tap.

**What the device recorded:**
- **The page never scrolled.** In all 36 frames the first screen of Learn is unchanged.
- TalkBack focus moved only among the items on screen: Back at 17:39:00, the summary at 17:40:29 and 17:41:06, the
  fourth objective at 17:40:36–17:40:59, and finally "Before you start: Listing the possible outcomes…" at 17:41:14,
  which is the last item visible.
- At 17:41:21 the app gave way to the home screen. At 17:41:55 the production app (`com.quantumlab.mathtutor.gb`) was
  opened.
- The stored records stayed at Viewed 8, Completed 3. The UAT app never reached Worked examples.
- The owner's account ("reached Worked examples after many swipes") therefore refers to something other than this app's
  Learn → Worked examples step. The production app is the likely candidate.

**Structure:**
- Learn is one long `SingleChildScrollView` of about seven screens.
- The only control that moves forward is the "Worked examples" button at the very end.
- The uiautomator tree ends at the bottom edge of the screen (y = 2337). Content below the fold is not exposed to
  accessibility services until the page is scrolled.

**F-DEV-2 (accessibility, blocks merge):**
- Under TalkBack, swiping right on Learn does not reach the content below the first screen, and focus leaves the app
  instead of scrolling the page.
- So Learn → Worked examples, and with it Recap and Finish, cannot be completed by TalkBack linear navigation in this
  build.
- Keyboard Tab traversal does reach every step (row 12), so this is specific to screen-reader navigation.
- Not observed: whether a two-finger scroll followed by exploring by touch would have reached the button.
- Likely area, not confirmed and not changed here: how the lesson pages' scroll view exposes off-screen children and
  scroll actions to TalkBack. It probably affects Worked examples and Recap too, and any other long page built the
  same way.
- Fixing it needs its own engineering brief.

**Updated TalkBack results:**

| # | Check | Result |
|---|---|---|
| T1–T3 | As above | PASS, as reported by the owner, for the content on the first screen of each page |
| T6 | Learn → Worked examples by TalkBack swipe navigation | **FAIL** (F-DEV-2) |
| T4, T5 | Finish and the records update under TalkBack | **NOT CONFIRMED**: blocked by T6, which also explains the earlier attempts |

Evidence:
- screenshots `40_tb_learn_start_173648.png`, `41_tb_focus_back_173900.png`, `42_tb_focus_midlist_174044.png` and
  `43_tb_last_visible_174114.png`;
- the watcher log `44_tb_watcher_log.txt`.

**Restoration:** TalkBack was switched off afterwards and the accessibility settings are back to baseline (`Enabled
services:{}`). Font scale, density, size, rotation and night mode are unchanged. The production app was left in the
foreground as the owner opened it; it was not touched.

## Findings

- **F-DEV-1 (content, for the educator):** in Alternative A the example titles read "Example 1, 2, 4, 5, 6". The titles
  carry their numbers from the seven-example draft, so the five-example alternative skips 3. Resolving it belongs with
  R-3 and R-11 (example selection and wording). Nothing was changed.
- **O-1 (usability, low):** at maximum scaling the grid's row headings scroll out of view with the cells.
- **O-2 (cosmetic, UAT tool only):** the launcher title "GCSE Counting: isolated UAT" is cut off at maximum scaling.

## Device restoration

`device_settings_before.txt` and `device_settings_after.txt` are identical, apart from two expected differences:
- `enabled_accessibility_services`: empty before, `null` after. Both mean no service is enabled; `dumpsys` shows
  `Enabled services:{}`.
- `.c1duat` is now installed.

Font scale 1.0, density 420, rotation (auto, natural), night mode, TalkBack (off), airplane mode, screen timeout and
stay-awake are all as before. The device was returned to its home screen.

Evidence is in `docs/qa/evidence/GCSE_C1E_PIXEL_2026-12-06/`: 14 screenshots, the settings before and after, and
`SHA256SUMS.txt`.

## Recommendation

- **Further UAT: GO.**
- **TalkBack acceptance: FAIL** (F-DEV-2). Content below the first screen of Learn cannot be reached by swipe
  navigation, so the journey cannot be completed with TalkBack.
- **Switch Access:** not tested.
- **Merge: NO.** It waits for an engineering fix for F-DEV-2 (separate brief), a TalkBack re-test through to Finish,
  and the design owner's confirmation of the C1E token change.
- **Remaining educator decisions:** unchanged, plus F-DEV-1.
- Educational acceptance: **NO-GO**. Public release: **NO-GO**.
