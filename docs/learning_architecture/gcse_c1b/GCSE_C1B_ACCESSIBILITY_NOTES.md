# GCSE-C1B accessibility notes: draft counting lesson

**Status:**
- Draft, pending educational review.
- Not shipped and disabled in every environment.
- Educational acceptance: **NO-GO**. Public release: **NO-GO**.

These notes cover the draft in `gcse_ks4_counting_foundations.draft.en-GB.json` and its diagram specs in
`gcse_c1b_diagram_specs.draft.v1.json`. They describe what the existing lesson screens already do with this text
and what the draft text does to suit them. They also list what still needs a device check or an engineering
change.

## 1. Mathematical semantics

| Written form | Where | Spoken form (screen reader) | Mechanism |
|---|---|---|---|
| Ordered pair `(3, 2)` | workings, answers | "3 then 2" | `workingSpoken` / `answerSpoken` |
| Planting code `AH` | workings, answers | "apple with holly" | `workingSpoken` / `answerSpoken` |
| Three-letter code `AHW` | Example 4 | "apple holly wood" | `workingSpoken` |
| Minus `11 − 4 = 7` | Example 3 | "11 minus 4 equals 7" | `workingSpoken` |
| Fraction `3/12` | Examples 6 and 7 | "3 out of 12" / "3 twelfths" | `workingSpoken` / `answerSpoken` |
| `P(event) = 3/12` | Examples 6 and 7 | "the probability of a total of 5 is 3 out of 12" | `workingSpoken` |

Rules the draft follows:

- **Words before symbols.** Probabilities are said in words ("3 out of 12") before they are written as a fraction. The
  spoken form always follows "the probability of … is n out of m".
- **"Then" for order and "with" for codes.** "Then" is used where order matters: ordered pairs and tree paths.
  "With" is used for the garden plantings, where the code order is only a listing convention.
- **No set notation.** There are no ∩, ∪ or complement symbols. "In both", "in either" and "in neither" are used
  instead (blueprint 4.2).
- **Explanations avoid symbols.** Step explanations have no spoken field, so they describe pairs in words ("compare
  3 then 2 with 2 then 3") rather than in bracket notation.
- **Learn paragraphs.** These also have no spoken field and are laid out as plain text, not through
  `keepMathTogether`. The draft keeps symbols out of them, except where it introduces the pair notation in Sample
  spaces. There the pairs use a no-break space, `(3, 2)`, so they cannot wrap, and the next sentence says how to
  read them aloud. This is gap **G-5** below.

`test/gcse_c1b_counting_content_test.dart` checks every rule in this section.

## 2. Text at 200%

The worked-example screen lays out maths through `keepMathTogether`. An operator stays joined to its operands, "="
stays joined to what comes before it, and an ordered pair is never split. The draft keeps every unbreakable run to at
most **14 characters**. For example, a long sum is split into two lines ("7 + 4 + 5 = 16" then "16 + 2 = 18"). Twelve
outcomes are counted in twos ("2, 4, 6, 8, 10, 12") rather than written as one long sum. At 2.0× text, a 14-character
bold run fits the narrowest worked-example card on a Pixel 6a in portrait.

`test/gcse_c1b_counting_screens_test.dart` renders the draft on the real Learn and Worked examples screens at 2.0×
text. It runs in portrait and landscape and in the light and dark themes. It scrolls through every section and
example, asserts that there is no layout exception, and checks that the Finish lesson button is at least 48 dp
tall.

## 3. Dark and light themes

The draft uses no colour. The screens draw all text in theme colours (`AppSemanticColors.primaryText`). The widget
test checks that this text reaches a contrast ratio of at least 4.5:1 against both the card and background colours,
in both themes.

The diagram specs forbid meaning carried by colour alone. A marked cell must also show a tick and say "marked". The
circles are named, not only coloured.

## 4. Screen-reader reading order and headings

- **Learn:** the summary and objectives come first. Then the five sections follow in prerequisite order (blueprint
  section 2). Each section has a heading with header semantics, then its paragraphs, then its key point. The widget
  test checks the header flag and the order.
- **Worked examples:** these are read in the order Example 1 to 7. Each example reads its title, problem, each step
  ("Step n", explanation, working) and then its answer. The step label, explanation and working are merged into one
  announcement per step.
- **Diagrams:** each spec gives a reading order. For a grid, the headings come first, then the cells row by row. For a
  tree, the levels come first, then the leaves in number order. For the two circles, the order is the blueprint's
  outside, each circle's part, then the overlap. See review item R-4.

## 5. Diagram descriptions

There is no diagram renderer (gap **G-1**). Every diagram in the draft is therefore carried as linear text in the
working lines, so the whole lesson can be followed without seeing a drawing.

`gcse_c1b_diagram_specs.draft.v1.json` gives each of the 8 diagrams:
- the blueprint's accessible description, verbatim;
- a full description of this particular diagram;
- a reading order;
- the steps that carry its linear text.

A future renderer must expose that description as its semantics label. It must also keep the linear text available
to screen readers, and reflow or scroll at 2.0× text.

## 6. Gaps and checks still needed

- **G-1:** there is no grid, tree or two-circle renderer; the draft uses linear text only.
- **G-5 (new):** Learn paragraphs, key points and step explanations have no spoken field and are laid out without
  `keepMathTogether`. The draft avoids symbols there instead. Engineering could add spoken fields or route
  paragraphs through `LessonMathText`, but that is a shared-screen change and is out of scope for content
  preparation.
- **Device checks not done:** TalkBack on a real device, Android font size at 200%, and the system dark theme on a
  real device. The widget tests do not replace an on-device check. Note that integration tests uninstall the app
  from the device; use `flutter run` and adb instead.
