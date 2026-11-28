# Practice accessibility closure (F-3, L-1, and four approved refinements)

| | |
|---|---|
| Base | `f24e9b4` (PR #11 merge, `origin/feature/math-intelligence-v2`) |
| Branch | `fix/practice-accessibility-closure`, isolated worktree `unified_math_tutor_practice_a11y_closure` |
| Evidence checkpoint | `ed26d34`: the Pixel 6a acceptance report and its 43 evidence files, documentation only, SHA-256 verified, not amended |
| Source changes | One local commit, `fix(a11y): complete practice selection and landscape accessibility`, on top of `ed26d34`. Not pushed |
| Device work | None. No Pixel, ADB or APK installation was used |
| **Host result** | F-3 and L-1 are fixed, plus the four approved refinements (F-5a, F-5b, N-1, N-2). All checks pass (§7) |
| **Recommendation** | **Host scope: GO.** Public release stays **NO-GO** until the Pixel 6a verification in §10 passes |

## 1. Scope and boundaries

- **In scope:**
  - **F-3:** practice selections are not exposed as selected.
  - **L-1:** landscape practice is unusable at Android 2.0× font size.
  - **The four refinements approved after the first review:**
    - Exit semantics (F-5a);
    - a readable topic heading (F-5b);
    - portrait scroll reset (N-1);
    - accessible correctness feedback (N-2).
- **Not touched:**
  - curriculum, the maths engine and content;
  - question selection, answer marking, progress, fuel and missions;
  - Continue Learning;
  - TutorBot, Firebase, RevenueCat and OpenAI;
  - ARB files and Swiss drafts (no new or changed strings, no markers removed);
  - other screens and shared widgets.
- **No second practice engine and no session redesign.** The existing session view is rearranged and its existing controls gain semantics.
- **Protected worktrees:** none were modified (§7.5).

## 2. Baseline (Pixel 6a acceptance, 2026-11-28, `ed26d34`)

| ID | Severity | Observed on the device |
|---|---|---|
| F-3 | High | Stage chips (KS2–KS5), mode cards, question-count chips (10/20/30) and answer options all reported `selected=false` while visibly selected |
| L-1 (F-1) | High | Landscape at 2.0×: an answer band of about 30 px. The question and options were never visible together, and question 2 showed no option |
| F-5 | Low | Raw skill ID in the practice header (`linear_equations_basic`); "Exit" exposed as a plain View |
| F-4 | Low | Accessibility settings: tapping a card's label does not toggle its switch |
| F-2 | Medium (decision) | Bottom-navigation labels are hidden from 1.6× |

Two further items came out of the first host review and were approved for this change:
- **N-1:** portrait keeps the scroll offset between questions.
- **N-2:** after Check, correctness is shown by colour and icons only.

## 3. Causes

### F-3

- The stage, exam and count chips and the answer options were built with `GestureDetector`, and the mode cards with a bare `InkWell`.
- None of them declared a selected state or a button role.
- `GestureDetector` also gives no keyboard focus or Enter/Space activation.

### L-1

- The session was one stacked column. Its fixed parts sat above and below one scroll view that held both the question and the options:
  - Exit row;
  - topic-pill row;
  - gaps;
  - a 54 px button.
- In the real shell frame, the body is about 280 px tall:
  - landscape at 412 px;
  - minus the status bar and the 56 px app bar;
  - minus the gesture bar and 16 px padding.
- At 2.0× the fixed parts used almost all of that height. Scrolling to the options pushed the question out of view.
- The scroll view also kept its offset from one question to the next, so question 2 opened scrolled past its question and its first option. N-1 is the same mechanism in portrait.

### Refinements

- **F-5a.** Exit was a `GestureDetector` around an icon and text, with no role and no focus.
- **F-5b.** `TopicCatalogService.byRawLabel` returns the raw label as the title when the catalog has no alias for it. The pill showed that title.
  - The lookup was also created inside `build()`. Every rebuild, including the Timed Challenge countdown each second, restarted it, and the raw label flashed meanwhile.
- **N-2.** The result after Check was only colour, the ✓/✗ icons and the mascot card text in portrait. No option node said whether the learner's choice was right.

## 4. Changes

### Changed files

| File | Change |
|---|---|
| `lib/screens/practice/practice_screen.dart` | All source changes (below). The Flutter 3.41 formatter would also reflow about 370 unrelated lines of the base file; those format-only blocks were restored to the base text, so the diff contains only the changes described here |
| `test/practice_selection_semantics_test.dart` | New (7 tests) |
| `test/practice_session_landscape_text_scale_test.dart` | New (15 tests) |
| `test/practice_accessibility_finalisation_test.dart` | New (10 tests) |
| `docs/qa/PRACTICE_ACCESSIBILITY_CLOSURE.md` | This report |
| `docs/RC1_FEATURE_FREEZE.md` | §8 changelog entry |

### Original F-3 and L-1 fixes

1. **New private `_SelectableControl`.** It follows the Reading Size picker pattern and wraps:
   - `MergeSemantics`;
   - `Semantics(button, inMutuallyExclusiveGroup, selected, enabled, label?, value?, liveRegion)`;
   - a transparent `Material` with an `InkWell`.

   It is used by the stage, exam and count chips, the mode cards and the answer options.
   - Their decorations became `Ink`, so the keyboard focus highlight is visible.
   - Callbacks are unchanged. Unavailable stages are still dimmed and also report "disabled".
2. **Count-chip names.** Each count chip is named "*n* QUESTIONS", reusing the existing `practiceQuestionsLabel`.
3. **Answer options.**
   - `selected` is only the learner's current choice.
   - The `practiceOption$i` keys are kept.
   - After Check, the options are locked (disabled), as before.
4. **`_SessionView.build`.** The pieces of the session are each built once and placed by one of two layouts:
   - **Portrait, tablet and desktop:** the original stacked layout.
   - **Compact landscape phone:** the two-pane layout in §6.

   The shared top bar lets the question counter wrap instead of overflowing.
5. **`_CompactCorrectBadge`.** It wraps instead of ellipsizing.

### Approved refinements

6. **F-5a, Exit.** Exit is one merged node: `MergeSemantics > Semantics(button) > InkWell`.
   - The visible "Exit" text names it; there is no separate label node and the icon has no semantics.
   - It is keyboard-focusable and activated by Enter and Space.
   - `onBack` is unchanged: the same confirmation dialog, and Cancel keeps the session.
7. **F-5b, topic heading.** A new private `_TopicPill` (stateful) resolves the catalog's localised display title once per topic and locale.
   - If the catalog has no display entry, it shows the existing localised **`practiceMixedReview`** string. It never shows the raw ID and never reformats IDs into titles.
   - Nothing is shown during the brief lookup, so no wrong title flashes. Rebuilds do not restart the lookup.
   - The empty-topic path keeps its previous behaviour: the catalog's `mixed_review` entry.
   - `QuestionItem.topic` and everything sent to progress, Continue Learning and `PracticeContextService` are unchanged, so stable IDs are preserved.
8. **N-1, portrait scroll reset.** The portrait scroll view is keyed per question index.
   - Each new question starts at the top.
   - Selecting an answer or pressing Check (which reveals the explanation) does not change the index, so it does not reset the position.
   - The layout and styling are unchanged.
9. **N-2, correctness feedback.** Feedback is exposed only after Check, and only on the learner's chosen option.
   - That option's node gains a semantics **value**: `mascotSuccess` ("Great calculation! Fuel added.") if correct, `mascotEncouragement` ("Good try. The next one is yours!") if not. These are the localised texts the mascot card already shows for these two outcomes.
   - At that moment the node becomes a **live region**, so the change is announced once.
   - A value is used rather than a hint, so it is spoken even when TalkBack usage hints are off.
   - Before Check, no option carries any value or live region.
   - The compact-landscape badge stays visible but is excluded from semantics, so its identical text is not read twice.
   - Visual feedback is unchanged.

## 5. Semantics before and after

| Control | Before (device tree) | After (host semantics tree) |
|---|---|---|
| Stage chip | Text "KS3"; no role, `selected=false` | "KS3", Button, single-choice group, **selected** when chosen, enabled or disabled, tap and focus |
| Exam chip | Text; no role, not selected | Same pattern ("GCSE Foundation", selected when chosen) |
| Mode card | Clickable; `selected=false` | One node: title plus subtitle, Button, single-choice group, **selected** when chosen. Plain setup opens with none selected |
| Count chip | Text "10"; not selected | "10 QUESTIONS", Button, single-choice group, **selected** when chosen; no bare-digit node |
| Answer option, before Check | Clickable view; `selected=false` | "A" plus the option text, Button, **selected** = the learner's choice. No value and no live region; a correct and a wrong choice are indistinguishable |
| Answer option, after Check | Same, no result | Locked (disabled, no tap). The chosen option has value "Great calculation! Fuel added." or "Good try. The next one is yours!" and is a live region (exactly one on screen) |
| Exit | View, not focusable | "Exit", Button, tap and focus; one node |
| Topic heading | Raw ID when uncatalogued (`linear_equations_basic`) | Catalog title, or localised "Mixed Review" ("Gemischte Wiederholung" in de-CH) |
| Keyboard | No focus or activation | Focusable; Enter and Space activate (chips, options, Exit) |

## 6. Layout strategy (compact landscape)

- **Header.** One line: Exit, the optional timer, and "Question *n*". The counter may wrap; portrait uses the same row.
- **Left pane.** A scroll view (`practiceQuestionPane`) holding:
  - the topic pill;
  - the correct-answer badge;
  - the question;
  - the graph;
  - the explanation.
- **Right pane.** A scroll view (`practiceOptionsPane`) holding the options. Check / Next is pinned below it, at least 54 px tall and growing with the text.
- **Not nested.** The panes sit side by side. Reading order and keyboard order are both header → question pane → options → button.
- **Per-question reset.** Both panes are keyed per question; portrait now does the same (N-1).
- **Text size.** No font is reduced; system and Reading Size scaling are respected. The mascot card stays hidden in compact landscape (D2.1).

## 7. Host verification

### 7.1 L-1 before and after, on the same harness

**Harness:**
- Size: 915×412.
- Shell frame: 24 px status bar, 56 px app bar, 20 px gesture bar, 16 px padding.
- Text: the real `readingSizeAppBuilder`.
- Data: real KS2–KS5 pack questions.
- The probe was a temporary test.
- "Before" is `f24e9b4`.

| Scale | Answer band, px (KS2/KS3/KS4/KS5) | Question still visible after scrolling to the last option | Question 2: question visible / first option tappable |
|---|---|---|---|
| 1.0× before | 60 / 60 / 12 / 36 | No | No / No |
| 1.6× before | 22 / 22 / 0 / 0 | No | No / No |
| **2.0× before** | **0 / 0 / 0 / 0** | No | No / No |
| 1.0× after | 181 (all) | Yes | Yes / Yes |
| 1.6× after | 168 (all) | Yes | Yes / Yes |
| **2.0× after** | **159 (all)** | Yes | Yes / Yes |

The flutter_test font is wider than Roboto, so the host figures are pessimistic.

### 7.2 New tests (32)

| File | Tests | What it checks | Fails on |
|---|---|---|---|
| `practice_selection_semantics_test.dart` | 7 | Stage chips (touch and accessibility tap), count-chip names and no duplicate node, keyboard Enter and Space, mode cards, exam chips, and answer options: choice, TalkBack tap path, no correctness before Check, locked after Check, a fresh set on the next question | `f24e9b4`: 7/7 |
| `practice_session_landscape_text_scale_test.dart` | 15 | KS2–KS5 × 1.0, 1.6 and 2.0 in the shell frame: no text cut short; the question stays put while every option is reached; answer band of at least 120 px; Check and Next on screen; question 2 correct. Also the 2.0× badge, and portrait at 2.0× | `f24e9b4`: 14/15 (the badge case passes) |
| `practice_accessibility_finalisation_test.dart` | 10 | **Exit:** one button node, focusable, no duplicate; touch, accessibility tap, Enter and Space open the confirmation; Cancel keeps the session. **Topic:** raw ID never shown and the en "Mixed Review" fallback; a known topic shows its catalog title; de-CH uses the catalog title or the de-CH Mixed Review string and no English. **Portrait reset:** across successive KS4 questions at 2.0×, each new question starts at offset 0, while selecting and checking keep the offset. **Feedback,** portrait and landscape: correct gives the `mascotSuccess` value and incorrect gives `mascotEncouragement`, with no value before Check, exactly one live region, other options empty, the landscape badge not read twice, feedback cleared on the next question, and visual icons unchanged | The F-3/L-1-only version: 10/10. The known-topic case fails there only on the new pill key; the other nine are behavioural |

### 7.3 Existing tests

The following pass unchanged:
- `practice_session_landscape_test` (D2.1 contracts);
- `practice_session_system_text_scaling_test` (Gate B, 1.6×);
- `compact_landscape_nav_test`;
- the practice navigation, unavailable-state, topic-availability, locale-disclosure and no-question-total tests;
- `practice_screen_continue_learning_test`, `reward_celebration_integrity_test` and `route_navigator_key_regression_test`;
- `rc2_math_intelligence_widget_test`, `entrance_exam_navigation_test`, and the eight `topic_hub_practice_*` files;
- the Accessibility Gates A–C tests and all marking and progress tests in the full suite.

### 7.4 Suite and analysis

| Check | Result |
|---|---|
| `flutter analyze` | No issues |
| Full selected suite | **3,323 passed, 0 failed**: 263 files in 7 batches of 40. That is 3,291 before this work plus the 32 new tests. It includes the Accessibility Gates A–C tests and the practice, progress and marking tests |
| Exclusion | `practice_screen_continue_learning_resume_test.dart` (known hang, unchanged) |
| Distinction guards | Not modified. The Fractions of a Set guard is untouched |

### 7.5 Worktree safety

| Worktree | State |
|---|---|
| Protected checkout | `5f49c50` on `feature/math-intelligence-v2`, 24 changes, fingerprint `6ffe17451c970287`: unchanged |
| a11y_release_closure_a, gate_a, gate_c, integration_v1, math_intelligence_reconciled_v1, as1_swiss_l10n, swiss_l10n_phase2, production_release_gate, swiss_l10n_phase3 | Each at its recorded commit (`14ac830`, `c97b696`, `582c1f7`, `922ce3d`, `9f2f5c4`, `f67cecb`, `07ce063`, `bd471fa`, `0ee59e5`), clean |
| a11y_release_gate_b | `9ec5da4`, its two known untracked items |
| final_a11y_acceptance | Detached `f24e9b4`, its untracked original report and evidence |

The generated `linux/`, `macos/` and `windows/` plugin files that Flutter rewrites were restored after each run and are not in the commit.

## 8. Decisions and remaining findings

| ID | Finding | Decision | Status |
|---|---|---|---|
| F-5a | Exit was a plain View, not focusable | Approved: one button node with keyboard support | **Done** (§4, item 6) |
| F-5b | Raw skill ID in the topic heading | Approved: catalog title, otherwise the existing localised `practiceMixedReview`; no ID humanising | **Done** (§4, item 7) |
| N-1 | Portrait kept the scroll offset between questions | Approved: reset per question | **Done** (§4, item 8) |
| N-2 | Correctness only by colour and icons | Approved: expose it after Check using existing localised text | **Done for the learner's choice** (§4, item 9). Naming the correct option needs a new key (§9) |
| F-4 | Accessibility settings: tapping a card's label does not toggle the switch | Different component; not in this brief | Open |
| F-2 | Bottom-navigation labels hidden from 1.6× | Product decision | Open |

## 9. Outstanding localisation dependencies

No string was added or changed. The reused keys exist in en and in de-CH, fr-CH and it-CH:
- `practiceMixedReview`
- `mascotSuccess`
- `mascotEncouragement`
- `practiceExit`
- `practiceQuestionsLabel`

Their Swiss values keep whatever review status they already had; no approval was recorded and no marker was removed.

The following keys **do not exist**. Per the brief, the subtask stopped short of them; they would need English source copy plus Swiss translations through the review pipeline:

| Proposed key | Purpose | Why it is needed |
|---|---|---|
| `practiceAnswerCorrect` (for example "Correct") | An explicit result word on the learner's option | `mascotEncouragement` implies "incorrect" without saying it. An explicit pair is clearer for screen-reader users |
| `practiceAnswerIncorrect` (for example "Incorrect") | As above | As above |
| `practiceCorrectAnswerIs` (for example "Correct answer") | Marks the revealed correct option after a wrong answer | Today the correct option is identified to TalkBack users only through the explanation text; visually it has the ✓ icon and green |

Existing keys in other features (`ratioFoundationsCorrect`, `numberSenseComparisonCorrectLabel` and similar) were deliberately not borrowed, to avoid coupling practice copy to those features.

Other localisation notes:
- The topic catalog's own de-CH titles use ASCII transliterations ("Brueche", "Allgemeines Ueben"). That is existing catalog content, left untouched.
- `practiceMixedReview` exists only in the en, de-CH, fr-CH, it-CH and ko-KR ARBs. Other locales fall back to the English template through gen-l10n, as before.

## 10. Limitations

- **Host only.** Host semantics trees are not proof of TalkBack speech. The exact words, the order of "Selected", and whether the live-region change is announced once on Android all need the device.
- **Pessimistic font.** The flutter_test font is wider than Roboto, so host layout figures are pessimistic.
- **Narrower panes.** At 2.0× the two-pane layout wraps long questions and options to more lines, inside their own scroll pane.
- **Explanation below the fold.** The explanation appears in the question pane after Check and is not scrolled into view automatically.
- **Mascot card duplicate.** In portrait, the shared mascot card also shows the success or encouragement text. A TalkBack user swiping through the screen meets it as well as the option's value. Only the option is a live region, so the result is announced once.
- **"Fuel added" at the cap.** `mascotSuccess` says "Fuel added". When fuel is already at 100 nothing is added. This is the existing copy that the badge and mascot card already show in the same situation, reused unchanged.
- **Navigating exam chips.** Exam chips that open another area (/upgrade, /entrance-exam) report selected only for the current choice.

## 11. Device verification still required (Pixel 6a, TalkBack)

1. **Setup.** Check that the stage chips, mode cards, count chips and available exam chips are announced with their name, "Button", and "Selected" once chosen, and that the announcement updates immediately.
2. **Session, portrait.**
   - Check that options are announced as "A, <text>" and "Selected".
   - Check that nothing indicates correctness before Check.
   - After Check, check that the result ("Great calculation! Fuel added." or "Good try. The next one is yours!") is announced **once**.
   - Check that question 2 starts at the top.
3. **Exit.** Check that it is announced as "Exit, Button", that double-tap opens the confirmation, and that Cancel keeps the session.
4. **Topic heading.** Check that no snake_case ID appears anywhere, in en-GB and de-CH.
5. **Landscape at 2.0× font size.**
   - Check that the question and at least one full option are visible together.
   - Check that the question stays put while the options scroll, and that Check and Next stay on screen.
   - Check that question 2 opens at its question and first option.
6. **Keyboard (optional).** Check that Tab reaches the chips, options and Exit, and that Enter and Space activate them.
7. **Regression.** Check portrait at 1.0× and 2.0×, the landscape correct-answer badge, the Timed Challenge timer (no heading flicker), and Finish.

Use the shared-device and data-preservation rules from the previous acceptance:
- verify the foreground app before each tap batch;
- never run `flutter test` on the device.

## 12. GO / NO-GO

| Item | Decision |
|---|---|
| F-3 (host) | **GO** |
| L-1 (host) | **GO**: answer band 0 → 159 px at 2.0× |
| F-5a, F-5b, N-1 (host) | **GO** |
| N-2 (host) | **GO** for the learner's choice. Naming the correct option is blocked on the new keys in §9 |
| Scope limits | Met: one source file; no engine, marking, navigation, content, l10n or service change |
| Public release | **NO-GO** until §11 passes on the Pixel 6a. F-4, F-2 and the §9 keys remain open |
