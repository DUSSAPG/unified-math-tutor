# MI-PRODUCT-03: Pixel findings repair (host acceptance)

| Item | Value |
|---|---|
| Date | 2026-12-15 |
| Baseline | `integration/mi-product-01` at `fd49408` (clean worktree `unified_math_tutor_product01`) |
| Inputs | MI-PRODUCT-02 Pixel report (`docs/qa/MI_PRODUCT_02_PIXEL_PRODUCT_ACCEPTANCE.md`), findings O-1 to O-4 |
| Toolchain | Flutter 3.47.7, host `flutter test` and `flutter analyze` only |
| Device | **None.** No Pixel access, no APK built, installed or replaced. |
| Accepted APK | `.product01` `a18f1010…` is unchanged. Its evidence seals (MI_PRODUCT_01, MI_PRODUCT_02) were re-verified OK. |
| Merge plan | `docs/integration/MI_PRODUCT_03_SELECTIVE_MERGE_PLAN.md` |
| Outcome | All four findings fixed and host-tested. **Developer-only integrated product: CONDITIONAL GO.** |

## 1. Baseline checks

- **Branch and worktree:** HEAD `fd49408` on `integration/mi-product-01`, 0 uncommitted entries.
- **Evidence seals:**
  - `qa_evidence_private/MI_PRODUCT_01/SHA256SUMS`: OK. The APK hash `a18f1010dc69d89301fbe28f4502899f97982614bc532e70472eed52aa5bffef` matches.
  - `qa_evidence_private/MI_PRODUCT_02/SHA256SUMS`: OK (73 files).
- **Equivalent fixes already present:** none.
  - The challenge panel had no scroll-reveal logic.
  - Home still used the `homeStreakDays` fallback.
  - The protected checkout's WIP does not touch these files.
- **Other checkouts:** the protected original checkout and all other worktrees were not modified (§7).

## 2. Changed files

| File | Lines (+/−) | Finding |
|---|---|---|
| `lib/features/flight_path_3d/flight_math_challenges_panel.dart` | +130 / −16 | O-2, O-3, O-4 |
| `lib/screens/home/home_shell.dart` | +6 / −6 | O-1 |
| `lib/services/streak_service.dart` | +6 / −1 | O-1 (test-only clock seam; behaviour unchanged) |
| `test/flight_path_3d/flight_math_challenges_reveal_test.dart` | new, 28 tests | O-2, O-3, O-4 |
| `test/streak_fresh_install_test.dart` | new, 9 tests | O-1 |
| `docs/qa/MI_PRODUCT_03_UX_REPAIR_ACCEPTANCE.md` | new | this report |
| `docs/integration/MI_PRODUCT_03_SELECTIVE_MERGE_PLAN.md` | new | Phase 7 |

All of these are in one local commit on `integration/mi-product-01`, the commit that adds this report.

- **Not changed:**
  - no ARB or l10n file;
  - no `pubspec`;
  - no Flutter Scene dependency;
  - no memory limit;
  - no Gradle or build identity;
  - no tutor code.
- **Formatting:** `dart format` was not run on existing files. The edits are minimal patches, per repository practice.

## 3. Root causes and fixes

### O-2: challenge feedback hidden below the fold

- **Root cause:** the feedback block is added *below* the Check/Retry row when an answer is graded, and nothing scrolls it into view. On a phone, Check is usually near the bottom edge, so the feedback was created entirely outside the scroll viewport.
- **Fix:** after every grade (a chip tap, the Check button or the keyboard's Done key), the panel runs `_revealBelow` in a post-frame callback.
  - It scrolls the nearest scrollable forward **just enough** to show the bottom of the feedback.
  - It never goes past the feedback's top, so the first line of a long explanation is never scrolled away.
  - It **never scrolls backwards**.
  - It animates for 250 ms, or jumps immediately when the system's reduce-animations setting is on.
- **Behaviour kept:**
  - the typed answer stays in the field;
  - Retry, Try again and Continue are unchanged;
  - typing never scrolls;
  - when the feedback is already visible, the page does not move.

### O-3: Check behind the keyboard

- **Root cause:** when the keyboard opens, Flutter's `EditableText` reveals only the **caret**. The Check button sits below the field, so it stayed under the keyboard. The panel also could not see the keyboard: `Scaffold` (with `resizeToAvoidBottomInset`) removes the inset from its body's `MediaQuery`.
- **Fix:** the panel watches two things:
  - focus on the answer field (via a `FocusNode`);
  - window metrics (`WidgetsBindingObserver.didChangeMetrics`, reading `View.of(context).viewInsets`). This catches the keyboard opening, including each frame of its animation.

  On focus, or when the keyboard grows, it reveals Check **while keeping the field's top in view**. The viewport above the keyboard already respects the keyboard inset and the safe area, because the Scaffold resizes the body. This lab screen has no bottom navigation.
- **Narrow landscape** (Pixel 6a landscape: about 66 dp above the keyboard): the field and Check cannot both fit. The field stays visible, so the learner can see what they type, and the keyboard's **Done** key runs Check (`textInputAction: done` → `onSubmitted: check`). The resulting feedback is revealed by the O-2 logic.
- Nothing is clipped or hidden.

### O-4: "Bearing (degrees)" label crowding the chips at 200%

- **Root cause:** the outlined field's floating label straddles its top border and rises above it in proportion to text size. Measured: about 5 px at 1×, about 11 px at 2×. With a fixed 8 px spacer, the label **overlapped the chips by 3 px at 2×**: the pre-fix test measured a gap of −3.0 px.
- **Fix:** in Challenge A, the spacer becomes `8 + (textScaler.scale(12) − 12)`, clamped to +24. That is 8 px at 1× (unchanged design) and 20 px at 2×.
- **Result:** the label clears the chips by 3 px at 1× (unchanged) and 9 px at 2×. Chip tap targets stay at least 48 dp. Portrait and landscape were both checked.

### O-1: "5 Day Streak" on a fresh install

- **Investigated:**
  - **Demo/seed data:** no. Nothing writes the `learning_streak_*` keys outside `recordSessionCompletion`.
  - **Default model value:** no. `StreakService.days` starts at 0 and `init` reads `?? 0`.
  - **Persistence restoration:** correct.
  - **Stale view state:** no.
  - **Shared preference:** none involved.
- **Root cause: placeholder copy.** When the streak is 0, both Home widgets (the header chip and the Journey teaser) fell back to the localisation key `homeStreakDays`. Its template value is the literal design placeholder **"5 Day Streak"**, with matching "5 …" translations in ar, de_CH, fr_CH, it_CH and ko_KR. The pre-fix test found exactly two "5 Day Streak" widgets.
- **Fix:** Home always renders the real count through the existing `homeStreakCount(days)` ("{days} day streak", already translated in de_CH, fr_CH and it_CH; English fallback elsewhere).
  - A fresh learner now sees "0 day streak".
  - No new copy was added, so no translation review is triggered.
  - Stored history is read exactly as before. Nothing is rewritten or cleared.
- **Not changed (owner decision):**
  - **Streak scope:** the streak is **device-wide**, not per learner. Switching learner does not change or reset it (now pinned by a test).
  - **Lapsed streaks:** after a missed day, the old count still shows until the next completed session, which restarts it at 1. Hiding a lapsed streak, or changing the "0 day streak" wording, would be a product or copy decision and is outside this repair.
  - **The `homeStreakDays` key:** now unused, but left in the ARB files to avoid regenerating the l10n files in this milestone.

## 4. Regression tests added

### `test/flight_path_3d/flight_math_challenges_reveal_test.dart` (28 tests)

Visibility is judged against the **real scroll viewport rectangle**, not the screen. The keyboard is simulated through `tester.view.viewInsets`, so the Scaffold resizes exactly as it does on a device and the `didChangeMetrics` path runs.

| Group | Scenarios | Assertions |
|---|---|---|
| O-2 | Pixel 6a portrait and landscape, Lenovo landscape, each at 1× and 2× (6 tests). Each covers: A wrong via chip, A correct by typing, B wrong (typed answer preserved), B correct (3-4-5). Check is first placed at the bottom edge, as on the device. | The feedback is fully inside the viewport, or its first line is at the top when it is taller than the viewport |
| O-2 | A second answer whose feedback is already visible (1 test) | Typing does not scroll, and a repeat check does not move the page |
| O-3 | Pixel 6a portrait, Lenovo landscape and Lenovo portrait × 1×/2× × challenges A/B (12 tests). The field is focused first, then the keyboard opens. | The viewport ends above the keyboard. Check and the field are fully visible. Typing does not scroll. Focus is kept. |
| O-3 | The same three layouts with the keyboard already open, then the field focused (3 tests) | Check is fully visible |
| O-3 | Pixel 6a landscape (261 dp keyboard) at 1× and 2× (2 tests) | The field is never pushed above the viewport. Done runs Check, and the "Correct: 5 km" feedback starts in view. |
| O-4 | Pixel 6a portrait and landscape × 1×/2× (4 tests) | Gap from chips to floating label: at least 2.5 px at 1× (original design), at least 8 px at 2×. Spacer 8 or 20 px. Chips at least 48 dp tall. |

**Proof that the tests catch the defects:** run against the original panel (`fd49408`), **all 28 fail**:

- 6 on O-2 feedback visibility;
- 12 on "Check is above the keyboard";
- 2 on narrow-landscape feedback;
- 2 on the O-4 gap of −3.0 px at 2×;
- 3 on Check visibility with the keyboard already open;
- 1 on second-answer feedback visibility;
- 2 on the O-4 1× case, because the spacer key did not exist yet.

With the fix, all 28 pass.

### `test/streak_fresh_install_test.dart` (9 tests)

| Test | Covers |
|---|---|
| Fresh profile | `days == 0`, and no streak key written |
| One completed practice day | 1, and a second session the same day does not add to it |
| Consecutive days | Count rises to 7; milestone 7 fires |
| Missed day | The stored count is not rewritten on reopen; the next completion restarts at 1 |
| Restart and persistence | Survives re-init; continues counting |
| Existing learner history | A preloaded `12` and its last-completion date are read unchanged |
| Profile switching | Adding and switching learners leaves the device streak unchanged |
| Home, fresh | No "5 Day Streak" or "5 day streak"; shows "0 day streak". **Fails before the fix** (2 placeholder widgets found). |
| Home, after 3 days | Shows "3 day streak" |

`StreakService` gains a `@visibleForTesting` `clock` (defaults to `DateTime.now`), so the tests can simulate days. Production behaviour is unchanged.

## 5. Host verification (Flutter 3.47.7)

| Check | Result |
|---|---|
| `flutter analyze` | **No issues found** |
| Full `flutter test` | **5,196 pass, 2 skipped (pre-existing, need a GPU context), 1 failed by timeout.** The failure was `percentages_content_integrity_test.dart` ("no selector or locale can serve any of the 538 audited inexact KS4 rows"), which hit its 30 s limit while running alongside other heavy pack-loading tests. **Re-run alone: 13/13 pass in 27 s.** It does not touch the changed files. It is a pre-existing timing margin under load, recorded here and not hidden. Expected total: 5,160 (MI-PRODUCT-01) + 37 new = 5,197, which matches 5,196 + 1. |
| 696 layout scenarios (`mi_product01_overflow_matrix_test`) | **696 / 696 pass** |
| Layout regression (`mi_product01_layout_regression_test`) | 18 / 18 pass |
| Flight maths and 3D (`test/flight_path_3d/`: geometry, camera orientation, compass, start marker, fallback, GPU lifecycle, challenges and the new reveal tests) | **209 pass, 2 skipped** (pre-existing GPU-context skips) |
| Practice and navigation (`test/practice_*`, `test/*navigation*`) | 204 / 204 pass |
| Feature gating (`mi_product01_gating_test`, lesson availability policy and routes) | 68 / 68 pass |
| Home and streak (new streak tests, confetti no-replay, canonical learner state, home features) | 39 / 39 pass |
| `pub get` side effects | None. `android/gradle.properties` and `analysis_options.yaml` are unchanged. |

## 6. Remaining device acceptance requirements

The fixes are **host-verified only**. Before claiming device closure:

1. Build a new developer APK from this commit (`gradlew -PmiProduct01=true …`, per MI-PRODUCT-01). It will have a different SHA-256, and the owner must approve it before installation.
2. On the Pixel 6a, re-run MI-PRODUCT-02 P3–P9, specifically:
   - **O-2:** after Check, the feedback is in view without manual scrolling (portrait, landscape, 200%).
   - **O-3:** in portrait with the keyboard open, Check is visible above the keyboard without scrolling. In landscape with the keyboard, the field is visible and the keyboard's ✓ key runs Check.
   - **O-4:** at 200%, the label clears the chips.
   - **O-1:** after a fresh install, Home shows "0 day streak".
3. Confirm Gboard animation timing on device: `didChangeMetrics` fires during the keyboard animation, and the final reveal should land once the animation settles.
4. Tablet (Lenovo 2000×1200) and TalkBack acceptance are still not performed.

## 7. Preservation

- **Protected original checkout:**
  - inspected read-only only (`git status`, `git diff`, `git hash-object`, file reads);
  - still at `5f49c50`, 24 entries, fingerprint `6ffe17451c970287`;
  - one of its untracked tests was **copied** into product01 temporarily, run, then deleted (merge plan §3). Nothing was written to the protected checkout.
- **No changes to:**
  - Pixel, APK or learner data;
  - any other worktree;
  - Flutter Scene or memory limits.
- **Tutor:** the learner-facing verified tutor was not activated.

## 8. Recommendation

| Decision | Outcome |
|---|---|
| MI-PRODUCT-03 (four findings with host-tested corrections, auditable merge plan) | **PASS** |
| Developer-only integrated product | **CONDITIONAL GO.** Device re-check of O-1 to O-4 (§6) is pending. |
| Mainline merge | **Requires separate owner approval** (merge plan §6–§7, including the Flutter 3.47.7 switch) |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |
