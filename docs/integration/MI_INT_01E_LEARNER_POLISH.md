# MI-INT-01E — Learner-Facing Polish (O-1 to O-5)

| | |
|---|---|
| **Date** | 2026-12-09 |
| **Base** | `8e9caa5` (`integration/mi-int-01c-uat`, MI-INT-01D report) |
| **Branch / worktree** | `fix/mi-int-01e-learner-polish` in `unified_math_tutor_int01e` (isolated) |
| **SDK** | Flutter 3.41.2 |
| **Regression baseline** | UAT APK `1.0.0-uat.mi01c.efd73fc` (sha256 `f081cf25…`). Preserved and re-verified. Not rebuilt or installed |
| **Device** | Not accessed. No APK was built or installed |
| **Decisions** | Educational acceptance: **NO-GO**. Public release: **NO-GO** |

## 1. Preflight

- HEAD was `8e9caa5` on `integration/mi-int-01c-uat`, with `5f21fa2` as an ancestor. Worktree clean.
- I read the committed MI-INT-01D report. **None of O-1 to O-5 was already corrected:** the new regression tests fail on `8e9caa5` (§3).
- New isolated worktree, `fix/mi-int-01e-learner-polish` at `8e9caa5`. It has no `android/key.properties`.
- **Protected checkouts:**
  - `unified_math_tutor`: HEAD `5f49c50`, 24 entries, fingerprint `6ffe17451c970287`.
  - Cockpit Math: `5d3a134`, 159 entries.
  - Both are unchanged before and after.

## 2. Exact changes

Five library files changed. The Fractions of a Set screen also gained a private reveal helper. No ARB, asset, curriculum, approval, dependency or storage changes.

| Obs. | File | Change |
|---|---|---|
| O-1 | `lib/screens/labs/fractions_of_a_set/fractions_of_a_set_screen.dart` | See below |
| O-2 | `lib/widgets/labs/lab_related_links.dart` | See below |
| O-3 | `lib/screens/labs/fraction_builder_screen.dart` | `_next()` (Next) and `_reset()` (Try again) now replay the lab's instruction narration (`labsFractionBuilderNarrationIntro`). The guide line no longer shows the previous mission's "That's it!" or "Not quite" |
| O-4 | `lib/screens/topics/topic_learning_hub_screen.dart` | See below |
| O-5 | `lib/screens/settings/parent_teacher_tools_screen.dart` | See below |

**O-1: Fractions of a Set primary-action reveal**
- After a learner action, the screen scrolls the panel the least distance needed to show the step's primary action, once that action is usable:
  - Confirm (answer step);
  - "These groups are ready" (group step);
  - "Take these groups" (take step).
- It reuses the existing feedback-reveal contract: show the whole widget, never scroll past its top, and jump instead of animating under Remove animations or Reduce Motion.
- In portrait the trays share the panel, so the group and take reveals are skipped there. Choosing trays never scrolls the trays away.
- The existing Keys and button behaviour are unchanged. Each button is wrapped in a `KeyedSubtree`.

**O-2: Related chips**
- The shared widget used by every lab now shows readable labels:
  - Recall Card → its front prompt (the same text the Recall Cards list shows);
  - Discovery Card → its title;
  - practice topic → its topic-catalog title.
- All labels come from the existing catalogs in the current locale.
- While the catalogs load, or if one fails, a chip shows its ID in plain words ("Ratio bar model visual").
- Navigation, progress recording (`recordLinked*Use`) and `go('/topics')` are unchanged. Chips gained stable keys (`labRelatedRecall-<id>` and similar).

**O-4: Topic-hub lab card copy**
- The Explore lab card's subtitle is now the lab's own catalog subtitle (for example "Keep both sides equal to solve for x"). Previously it was the resolver's diagnostic `reason` ("algebraBalance is mapped to this topic and stage.").
- Availability logic and the resolver are untouched.

**O-5: Learning Analytics cut-out inset**
- The body is wrapped in `SafeArea`, as the other Settings screens already are, so it clears the camera cut-out and system bars in landscape.
- The locked card keeps `MainAxisSize.min` (the 830a27d fix), so it stays content-sized.
- PIN gating is unchanged.

**Tests added:** `test/mi_int_01e_learner_polish_test.dart`, 16 tests.

**Tests adjusted:** two existing tests, with their assertions unchanged:
- `test/recall_labs_family_studio_navigator_key_regression_test.dart`: the Related Practice chip no longer reads the raw ID `algebra`, so the test taps it by key. It still proves that the chip opens Topics through `go()` without a navigator-key crash.
- `test/rc2_math_intelligence_widget_test.dart`:
  - **Cause of the failure:** the Football Precision widget test earlier in this file now loads `recall_cards.json` inside fake async, because its Related chips read labels. `rootBundle` caches that never-completing future, and the later plain `test` timed out after 30 s waiting on it.
  - **Change:** the catalog-count test reads through a fresh `PlatformAssetBundle`. The counts asserted are identical.
  - **Scope:** this is a test-harness artefact. In the app the load completes normally.

**Unchanged:**
- maths, scoring and session logic (`fractions_of_a_set_session.dart`, the Fraction Builder checks, Football Precision scoring);
- parent PIN gating;
- learner evidence and progress keys;
- routes and navigation;
- theme tokens;
- curriculum and lesson approvals.

## 3. Resolution evidence (before → after)

The same new test file was run against the `8e9caa5` library code (fixes stashed) and against the fixed code:

| Run | Result |
|---|---|
| Before (`8e9caa5` lib) | **2 passed, 14 failed**. The 2 passes are the "unchanged" guards (portrait trays, portrait analytics card) |
| After | **16 passed, 0 failed** |

| Obs. | Before (8e9caa5) | After | Tests |
|---|---|---|---|
| **O-1** | At 2.0× landscape, Pixel 6a insets (status 24, gesture 24, cut-out 38 dp): with the stepper at the panel's bottom edge, tapping + leaves Confirm below the fold. At 915×412 its bottom is at 473 against a panel ending at 388; at 780×360, 421 against 336 | Confirm, then "These groups are ready" after the last deal, then "Take these groups" after choosing a tray, each fully inside the panel. Take was below the fold beforehand (513 vs 388) | 915×412 light and dark, 780×360. Portrait guard: choosing a tray does not move the trays |
| **O-2** | Fraction Builder chips read `ratio-bar-model-visual`, `num-fraction-to-decimal`, `cooking-fraction-conversion`, `fractions`. Football Precision likewise | E.g. "What is the quickest way to convert a fraction to a decimal?", "Mixing the Liquids", "Shot Conversion Rate", "Pass Completion", plus topic-catalog titles. No raw ID visible; no overflow at 2.0× on a 412-wide screen | 2 labs × 1.0×/2.0×. All 17 lab-linked IDs resolve in the catalogs |
| **O-3** | After Next, the narration stays `labsFractionBuilderNarrationCompletionBuilder` ("That's it! …") on Mission 2 | Narration is the instruction (`…NarrationIntro`) on Mission 2 and after Try again | 2 tests |
| **O-4** | Algebra KS3 Explore card: "algebraBalance is mapped to this topic and stage." | "Keep both sides equal to solve for x"; no `algebraBalance` text | 1.0× and 2.0× |
| **O-5** | With a 38 dp left cut-out in landscape, the card sits at x = 16, under the cut-out | Card at x = 54 (38 + 16), still content-sized (height ≤ content + 17 px insets), at 1.0× and 2.0× in light and dark. The unlocked PIN field also clears the inset. Portrait without insets is unchanged (x = 16) | 3 locked, 1 unlocked, 1 portrait guard |

## 4. Verification (Flutter 3.41.2)

| Check | Result |
|---|---|
| `flutter analyze` | No issues found |
| Full suite | **3,996 passed, 0 failed** (3,975 + 5 from efd73fc + 16 new) |
| First full run, before the two test adjustments in §2 | 3,994 passed, 2 failed. Both causes are in §2 |
| New focused tests | 16 / 16 (§3) |
| Fractions + sports-maths regression (fraction, Fractions of a Set, Pitch Coordinates, Football Precision/Studio, Create the Angle, Binomial, Panda, Early Maths: 58 files) | 754 passed, 0 failed |
| Parent PIN, analytics and lesson availability (10 files) | 146 passed, 0 failed |
| Learner-evidence compatibility and progress persistence (13 files: lesson evidence v3/policy/compat, lab/recall/panda progress services, early-maths progress preserved) | 136 passed, 0 failed |
| Production lesson gate (`scripts/lesson_release_gate.py --env prod`) | **PASS**: 0 lessons enabled for production, 0 approvals |
| Generated files | `pub get` regenerated `untranslated_messages.txt` and the desktop plugin registrants; reverted, not committed |

## 5. Remaining accessibility limitations

1. **Human TalkBack: NOT TESTED.**
   - This applies to MI-INT-01D and to these changes.
   - **O-1:** the auto-scroll is visual. With TalkBack, focus does not move to the revealed button. Whether swiping order reaches Confirm, "These groups are ready" and Take naturally still needs a human check.
   - **O-3:** the replayed instruction is also spoken when narration audio is on.
2. **Parent PIN flows: NOT TESTED** on a device. They stay that way until a safe PIN reset or removal mechanism exists.
3. **O-1, deliberate trade-offs:**
   - In portrait the group and take steps do not auto-scroll (the trays share the panel), so at 2.0× portrait those buttons may still need a scroll. The answer step does reveal Confirm in portrait.
   - Confirm is revealed after the learner's first answer adjustment, not on arrival, so the question stays visible on arrival.
   - Feedback cards taller than the panel still show their top, with Next reached by scrolling (unchanged contract).
4. **O-2 scope:**
   - The Recall Card screen's own Related links (`recall_card_body.dart`) still show raw IDs. They were not part of O-2, and existing tests pin that text.
   - Football Precision and Maze Driver titles and subtitles remain hard-coded English (pre-existing; the hub mirrors the catalog).
5. **O-4 scope:** only interactive-lab cards changed. Other hub card subtitles come from the resolver's English `reason` strings (readable, not localised; pre-existing).
6. **Device confirmation pending:**
   - None of these changes has been seen on the Pixel 6a. The evidence is widget tests with device-measured geometry.
   - A new UAT APK and device session would be needed to accept them on hardware.

## 6. Delivery

- Committed locally on `fix/mi-int-01e-learner-polish`; the commit SHA is reported with the hand-off.
- Not pushed, merged or deployed.
- No APK built or installed; the Pixel was not accessed.
- The protected checkouts and the MI-INT-01C UAT APK are unchanged.
