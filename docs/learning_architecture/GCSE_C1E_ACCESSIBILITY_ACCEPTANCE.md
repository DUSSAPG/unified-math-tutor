# GCSE-C1E: primary-button accessibility and isolated UAT acceptance

**Status:**
- The primary-button contrast defect (F-C1D-1) is fixed with a shared theme-token change.
- Host accessibility of the isolated GCSE Counting UAT journey is verified for both review alternatives.
- Pixel: at first **NOT TESTED**, because another session was using the device (section 5). The later physical-device
  pass on 2026-12-06 is recorded in `GCSE_C1E_DEVICE_ACCEPTANCE_APPENDIX.md`:
  - every adb-driven check passed;
  - TalkBack T1 to T3 passed, as reported by the owner;
  - TalkBack T4 and T5 are NOT CONFIRMED, because a guided re-walk found **F-DEV-2**: TalkBack swipe navigation cannot
    reach the content below the first screen of Learn (TalkBack journey FAIL);
  - Switch Access is NOT TESTED.
- Educational acceptance: **NO-GO**. Public release: **NO-GO**.

GCSE-C1E builds on C1D (`23d3489`) → C1C (`ba05744`) → C1B (`9e5e217`) → C1A (`39e2898`), from the shared baseline
`5f21fa2`. No curriculum content, lesson asset, UAT assembly or production configuration changes.

## 1. Files changed

| File | Change |
|---|---|
| `lib/shared/theme/app_theme.dart` | The token fix and two button-theme changes, below. |
| `test/primary_action_contrast_test.dart` | New: 19 contrast regressions read from the real `ThemeData`. |
| `test/gcse_c1e_host_accessibility_test.dart` | New: 14 host accessibility tests over both review alternatives. |
| `test/gcse_c1e_uat_guard_test.dart` | New: 5 UAT isolation re-checks. |
| `test/gcse_c1d_uat_journey_test.dart` | `textContrastGuideline` restored; it was skipped in C1D because of F-C1D-1. It now also runs on Learn, Worked examples and Recap. No assertion was removed or weakened. |
| `docs/learning_architecture/GCSE_C1E_ACCESSIBILITY_ACCEPTANCE.md` | This report. |

Changes in `app_theme.dart`:
- **Light `primaryAction`:** `0xFF3D7EFF` → `0xFF0053FA`. The hue (220°) and saturation (100%) are the same; only the
  lightness changes.
- **Dark `onPrimaryAction`:** white → the brand navy `0xFF0B1120`. The dark theme keeps the brand blue fill.
- **`FilledButton` and `ElevatedButton` themes:**
  - a white state overlay;
  - a 3 dp focus ring in the primary text colour, shown only while the button has focus and is enabled.

There is no GCSE-specific styling. Every primary button in the app takes the fix from the shared theme, including
screens that set only `backgroundColor: colors.primaryAction`. Their text colour comes from the theme's
`onPrimaryAction`.

### Why each theme is fixed differently

- **Light:** darkening the blue raises white text from 3.73:1 to 5.80:1. It also lifts the blue's own use as text and
  links on light surfaces above 4.5:1 (it was 2.97 to 3.30).
- **Dark:** darkening the blue cannot work. A blue dark enough for white text (luminance ≤ 0.183) is too dark to read as
  text on the navy background (which needs ≥ 0.204). The navy text follows the Material 3 dark-scheme convention. The
  blue's existing use as text and icons on dark surfaces stays at 5.05:1.
- **State overlays:** the default overlay colour is the text colour. In dark mode that would darken the fill under navy
  text (4.30:1 when pressed). A white overlay lightens the fill instead, so every interactive state stays above 4.5:1 in
  both themes.

## 2. Contrast before and after (WCAG 2.2 relative luminance)

Light theme:

| Pair | Before | After |
|---|---|---|
| Button text, enabled | 3.73 | **5.80** |
| Button text, hovered (8% overlay) | 3.34 | **5.10** |
| Button text, pressed or focused (10% overlay) | 3.24 | **4.94** |
| `primaryAction` as text on background | 3.29 | **5.12** |
| `primaryAction` as text on elevated surface | 2.97 | **4.62** |
| `primaryAction` as text on card | 3.30 | **5.13** |
| `onPrimaryAction` on accent selections | 6.51 | 6.51 |
| Focus ring against the page | none | **15.21** |
| Focus ring against the button fill | none | 2.97 |
| Disabled (text colour on disabled fill) | 2.34 | 2.34 (unchanged) |

Dark theme:

| Pair | Before | After |
|---|---|---|
| Button text, enabled | 3.73 | **5.05** |
| Button text, hovered | 3.34 | **5.63** |
| Button text, pressed or focused | 3.24 | **5.81** |
| `primaryAction` as text on background | 5.05 | 5.05 |
| `primaryAction` as text on elevated surface | 4.88 | 4.88 |
| `primaryAction` as text on card | 4.30 | 4.30 (unchanged, existing) |
| `onPrimaryAction` on accent selections | 3.11 | **6.06** |
| Focus ring against the page | none | **18.83** |
| Focus ring against the button fill | none | **3.73** |
| Disabled | 2.03 | 2.03 (unchanged) |

Notes:
- **Disabled controls:** WCAG 1.4.3 and 1.4.11 exempt inactive components. The disabled colours are unchanged, and a
  test pins them.
- **Focus:** WCAG 2.4.7 (AA) requires focus to be visible. Before C1E it was shown only by a 10% overlay; it now also
  has the ring. In light mode the ring is 2.97:1 against the fill, which would matter only under the AAA criterion 2.4.13
  (focus appearance). Its contrast against the page is 15.21:1.
- **Dark cards:** blue text on dark cards is still 4.30:1. This existed before C1E and is not on a primary button. It is
  recorded as a follow-up for the design owner.

## 3. UAT guard verification

| Check | Result | Where |
|---|---|---|
| Only the UAT entry point launches the draft | `lib/main.dart` cannot reach `lib/uat/`. The only `void main(` files are `lib/main.dart` and the UAT entry. | `gcse_c1d_isolated_uat_test.dart`, `gcse_c1e_uat_guard_test.dart` |
| The Topic Hub guard exception covers only the launcher | The exception lists exactly the hub and `lib/uat/gcse_c1d/gcse_c1d_uat_app.dart`. The launcher calls `lessonPath` once, for the draft only. | `lesson_availability_routes_test.dart`, `gcse_c1e_uat_guard_test.dart` |
| All lesson loading goes through the gated loader | Learn, Worked examples, Practice and Recap all build through `LessonLoader`. | as above |
| No question bank, practice or evidence policy | `hasQuestions` is false. There is no practice, no assessment and no `assessment` index row. The capability declaration is evidence policy 1, so policy 4 is not activated. | `gcse_c1e_uat_guard_test.dart` |
| No production lesson enabled | Production `enabledLessons` is empty and `allowPendingReview` is false. No approval names the draft. The prod lesson gate reports 0 enabled and 0 approved. | guard test, `lesson_release_gate.py` |
| Fails closed outside UAT | The UAT services return not available in development and production. There is no default profile, and without one the draft does not load. | guard test |

## 4. Host accessibility (both alternatives; neither is selected)

`test/gcse_c1e_host_accessibility_test.dart` runs the real UAT shell and lesson screens for `c1a_five_slots` and
`c1b_seven_examples`:

- **200% text, portrait:**
  - Outcome grids scroll sideways inside their own scroll view (at least one grid needs to and does), and no diagram is
    wider than the screen.
  - Trees show every numbered leaf ("Leaf 1…n") in vertical reading order, within the screen width.
  - Two-circle counts show the authored numbers inside the drawing, and no two counts overlap.
- **Screen reader:**
  - Each diagram is one node whose label is its full reading, with no child nodes.
  - Diagrams appear in example and step order.
  - The recap heading is a heading with the authored text.
  - Finish is a labelled, enabled button with a tap action, at least 48 dp tall.
  - The Android tap-target and labelled-tap-target guidelines pass.
- **Keyboard** (the host analogue of Switch Access sequential focus):
  - Tab reaches each step in turn and Enter activates it: the launcher button, Worked examples, Continue to recap, then
    Finish.
  - Focus never stops inside a diagram.
  - The focused Finish button shows the focus ring.
  - Completion is recorded.
- **Themes and orientation:** `textContrastGuideline` passes on Worked examples (top and bottom) and on the Recap, in
  portrait and landscape, light and dark.

The C1D journey test also now asserts `textContrastGuideline` on the launcher, Learn, Worked examples and Recap.

## 5. Physical device

> **Update, 2026-12-06:** the Pixel pass this section was waiting for has been done. See
> `GCSE_C1E_DEVICE_ACCEPTANCE_APPENDIX.md`. The text below records the original session.

**NOT TESTED** (original session).
- 15:05: another session ran an inventory of `illicitwhispers` app builds and a model file. My C1D device testing stopped
  at that point.
- 15:34: the device was quiet.
- 15:48–15:49: the other session was active again. It listed packages, hashed a model file, and checked airplane mode,
  Wi-Fi and mobile data. The foreground app changed from Chrome to the launcher.

Following the shared-device rule, nothing was installed, tapped or changed. No TalkBack or Switch Access check was done.

The UAT APK was built and checked on the host only:

| Item | Value |
|---|---|
| Package | `com.quantumlab.mathtutor.gb.c1duat` (separate from `com.quantumlab.mathtutor.gb` and `.f1euat`) |
| Version | 1.0.0-c1euat (versionCode 1), debug |
| Build | `flutter build apk --debug --dart-define=ENV=uat -t lib/uat/gcse_c1d/main_gcse_c1d_uat.dart` with a temporary, uncommitted debug `applicationIdSuffix ".c1duat"` (reverted; a test forbids committing it) |
| APK SHA-256 | `d15b08405e4a13ac26c2d41234ab6b57a91659f33a36917e1f29b5907384e898` |
| Signing | v2 verified; `CN=Android Debug`; certificate SHA-256 `e9fbc282…4130763` (the same debug key as `.f1euat`) |

Still to do on the Pixel once it is free:
- install with `adb install` only, never `flutter test` or `flutter drive`;
- the full journey for both alternatives;
- contrast in light and dark;
- 200% font plus maximum display size;
- restart persistence of the records;
- a genuine TalkBack pass and Switch Access reachability, done by a person, because adb cannot drive TalkBack.

## 6. Verification

- Full Flutter suite: **4,158/0**. That is C1D's 4,120 plus 38 new tests (19 contrast, 14 host accessibility,
  5 guard). No existing test failed with the theme change.
- `flutter analyze`: no issues.
- Release gates:
  - `lesson_release_gate.py --env prod`: PASS, 0 enabled, 0 approved;
  - capabilities integration: 3 OK;
  - legacy policy: 4 OK;
  - release-build gate: 43 OK;
  - l10n approval gate: 22 OK.
- Capability and evidence-version tests, and the Ratio, Algebra and Coordinates regressions, all pass inside the full
  suite.
- Historical content hashes are unchanged, checked by the C1C suite.
- C1A–C1D sources are unchanged: there is no diff against `23d3489` outside the theme file and tests.
- The protected checkout is unchanged: `5f49c50`, 24 pending changes, fingerprint `6ffe17451c970287`.

## 7. Remaining educator decisions

- E-1, E-6 and E-8 are blank.
- R-1 to R-13 are open, notably:
  - R-3 (five or seven examples; both stay reviewable and neither is selected);
  - R-4 (two-circle reading order);
  - R-8 ("with" or "then");
  - R-11 (wording);
  - R-12 (a diagram for Example 1);
  - R-13 (recap as Finish).
- B-2: owner policy on AI-drafted text.
- G-2: curriculum mapping. The placeholder ID is kept.
- No production approval for any content hash.

New design-owner items:
- **D-C1E-1:** confirm the light-mode button blue `0xFF0053FA` and the dark-mode navy button text as the brand
  direction.
- **D-C1E-2:** blue text on dark cards is 4.30:1 (existing).

## 8. Recommendation

- **Further UAT: GO**, for the isolated `.c1duat` build on the Pixel once it is free. Host accessibility, contrast and
  isolation are verified, so the next useful evidence is the physical journey and a genuine TalkBack and Switch Access
  pass.
- **Merge into shared branches: NOT YET.** It waits for a confirmed Finish under TalkBack (appendix T4 and T5) and the design owner's confirmation of the
  token change, which affects every primary button in the app.
- **Educational acceptance: NO-GO. Public release: NO-GO.**
