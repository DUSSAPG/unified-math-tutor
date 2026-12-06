# GCSE-C1C: accessible teaching components and recap foundation

**Status:**
- Engineering components only.
- GCSE Counting stays disabled in every environment and outside `assets/`.
- No educational approval, assessment content or production enablement.
- Educational acceptance: **NO-GO**. Public release: **NO-GO**.

GCSE-C1C builds on C1B (`9e5e217`), which is on C1A (`39e2898`), from the shared baseline `5f21fa2`. It adds reusable,
opt-in lesson components for the teaching-only GCSE Counting lesson:
- accessible diagrams;
- spoken and line-safe Learn text;
- a recap Finish screen;
- a worked-example slot contract.

Every new lesson field is optional. No existing lesson asset changes, so the Ratio, Algebra and Coordinates content
hashes are unchanged.

## 1. What existed before (inspection)

| Existing component | What it does | Reused? |
|---|---|---|
| `LessonMathText` / `keepMathTogether` | Keeps operators, `=` and ordered pairs together; announces the original text | Yes: now also used for Learn paragraphs, key points and grid cells |
| Spoken forms (`workingSpoken`, `problemSpoken`, `answerSpoken`) | Replace what a screen reader announces | Yes: generalised as the public `LessonSpoken` widget |
| `representation` on worked examples | Closed-list metadata only; nothing renders it | Kept as is (gap G-1 is now covered by `diagrams`) |
| Lab painters (pitch coordinates grid, fraction trays, number lines) | Lab-specific interactive drawings with their own state | Not reused: they are interactive lab widgets, not static, text-first lesson diagrams |
| Teaching-only Finish (`lessonFinishButton`) | Records `lesson_completed`, returns to Learn | Kept as the default; the recap is opt-in |

## 2. Component contracts

### 2.1 Diagrams (`lib/models/lesson/lesson_teaching.dart`, `lib/screens/lessons/lesson_diagrams.dart`)

Assets: in the structure, a worked example may have `diagrams: [{"kind", "afterStep"}]`. In the text, the example has
one `diagrams` entry per structure entry, in the same order, with the same `kind`. The binder fails loudly on:
- an unknown kind;
- an `afterStep` outside the steps;
- a count or kind mismatch between structure and text;
- malformed contents.

| Kind | Text fields | Limits | Reading order (`LessonDiagram.reading`) |
|---|---|---|---|
| `outcome_grid` | `title`, `description`, `rowHeading`, `columnHeading`, `rows`, `columns`, `cells` (rows × columns); optional `rowsSpoken`, `columnsSpoken`, `cellsSpoken`, `marked` ([row, col], 1-based) with `markedLabel` | at most 48 cells | title, description, column headings, then each row: heading, then cells left to right; marked cells end with the marked label |
| `tree` | `title`, `description`, `levels` [{`name`, `options`, optional `optionsSpoken`}], `leafLabel`, `pathJoiner` | at most 24 leaves; every node branches into every option of the next level | title, description, each level, then every leaf numbered in reading order as a spoken path ("apple then holly") |
| `two_circle` | `title`, `description`, `wholeLabel`, `firstLabel`, `secondLabel`, `firstOnly`, `secondOnly`, `both`, `neither` (whole numbers ≥ 0), `regionLabels` {`neither`, `firstOnly`, `secondOnly`, `both`} | none | title, description, whole, then outside, first only, second only, overlap (the blueprint order) |

Rendering rules:
- **Screen readers:** each diagram is one node whose label is its full reading, and the drawn parts are hidden from
  screen readers. The reading order therefore never depends on layout.
- **Text size:** text is never scaled down.
  - A grid is a `Table` in a horizontal scroll view (`lessonDiagramGridScroll`).
  - A tree is an indented outline with its root on the left, which reflows at any width.
  - The two-circle drawing shows only counts; its legend names both circles and every region.
- **Colour:** meaning is never carried by colour alone. Marked cells also show a tick and a heavier border, and circles
  are named by position in the legend.
- **Themes:** all colours come from `AppSemanticColors`, so light and dark themes both work.
- **Diagram keys:** `lessonDiagram-<exampleId>-<n>`.

### 2.2 Learn text

- Paragraphs and key points now go through `LessonMathText`. This keeps expressions and pairs on one line; it changes
  only spaces in the displayed text, and screen readers still hear the original text.
- New optional text fields:
  - `paragraphsSpoken` on a section: one entry per paragraph, text or `null`;
  - `keyPointSpoken` on a section;
  - `explanationSpoken` on a worked-example step.
- The binder checks lengths and that no entry is empty.

### 2.3 Recap Finish (`lib/screens/lessons/lesson_recap_screen.dart`, route `…/lesson/:lessonId/recap`)

- **Opting in:** the structure has `finish: {"kind": "recap"}` and the text has `recap: {heading, intro,
  continueLabel}`. The binder rejects a recap on a lesson with practice, recap text without `finish`, and `finish`
  without recap text.
- **Worked examples:** for such a lesson, Worked examples shows `lessonContinueToRecapButton` (labelled from
  `continueLabel`). It opens the recap and records nothing.
- **The recap screen:**
  - shows a heading (with header semantics), the introduction, and each section's heading and key point, in section
    order;
  - has no score, no Practise button and no "objective met" state;
  - its `lessonFinishButton` records `lesson_completed` (the same record as the plain Finish button) and returns to
    Learn.
- **Lessons without a recap:** the route shows `lessonRecapUnavailable` with a Back to lesson button, and records no
  completion.
- **Strings:** all new text comes from the lesson asset or existing ARB keys. No ARB key is added, so no translation
  backlog is created.

### 2.4 Worked-example slot contract (`WorkedExampleSlotContract`, `Lesson.selectWorkedExamples`)

`docs/learning_architecture/gcse_c1c/gcse_c1c_example_slot_contract.proposed.v1.json` keeps the five C1A slot IDs and
objectives. Each slot now holds one or more examples. The contract lists two valid profiles:

| Profile | Examples |
|---|---|
| `c1a_five_slots` | we1, we2, we3, we4, we5 |
| `c1b_seven_examples` | we1, we2, **we2b**, we3, we4, we5, **we5b** |

`selectedProfile` is `null`. `Lesson.selectWorkedExamples` applies either profile, but only after checking that the
contract describes exactly the lesson's examples:
- each example is in one slot;
- the order matches the lesson;
- each slot's objectives match its examples' objectives.

A profile must keep at least one example in every slot. **Choosing a profile is educator item R-3.** Nothing in the
app selects one.

## 3. Prepared, not applied: the C1C overlay

`gcse_c1c/gcse_c1c_teaching_overlay.draft.json` holds the new fields for the C1B draft:
- 7 diagrams across 6 examples;
- spoken forms for the 3 Learn paragraphs that contain symbols;
- the recap text.

The C1B files are not modified; their hashes are pinned in the overlay. Tests merge the overlay into the draft in
memory (`test/support/gcse_c1c_overlay.dart`). Every diagram restates data already in the C1B worked examples, and
the tests check it against the C1B `check` data. Each description starts with the blueprint's accessible
description.

The curriculum mapping stays proposed. The placeholder ID `c1b_draft.not_a_curriculum_mapping` is preserved, and the
lesson is `notEnabled` in development, UAT and production under the committed configuration.

## 4. Verification

Results are in the commit report.

**`test/gcse_c1c_teaching_components_test.dart`** checks that:
- shipped lessons bind with none of the new fields, and their hashes are unchanged;
- the C1B draft binds as before;
- GCSE Counting stays disabled and unmapped;
- the overlay matches the C1B checks;
- reading orders are correct for all three kinds;
- blueprint descriptions are present;
- spoken Learn text is complete;
- 13 malformed-field cases fail loudly;
- slot-contract parsing, both profiles, and 6 rejection cases behave as specified.

**`test/gcse_c1c_teaching_screens_test.dart`** checks that:
- diagrams render, and each one's semantics label equals its reading;
- marked cells have ticks;
- spoken paragraphs are announced;
- the recap flow shows the key points in order, opening it records nothing, and finishing records only view and
  completion;
- a lesson without a recap gets the notice;
- a lesson without the overlay still finishes directly;
- at 2.0× text, in portrait and landscape, in light and dark themes, there are no layout exceptions, diagrams stay
  within the screen width, and the Finish button is at least 48 dp tall.

## 5. Device testing still required

Widget tests do not replace these checks on a Pixel 6a (use `flutter run` and adb; integration tests uninstall the
app):

1. TalkBack:
   - each diagram is read as one node, in the documented order;
   - swiping moves past each diagram in one step;
   - spoken paragraphs replace the bracket and fraction text;
   - recap heading navigation works.
2. Android font size at its largest, plus Display size at its largest:
   - grids scroll sideways;
   - tree rows wrap;
   - two-circle counts stay inside their regions.
3. System dark theme: contrast of the circle outlines, the marked-cell borders and the tick icon.
4. Landscape on a phone: the 3-level tree (12 leaves) and the 4-column grid.
5. Switch Access or a keyboard: the recap and Continue buttons can be reached; diagrams are not focus traps.

## 6. Remaining educator decisions

- E-1, E-6 and E-8 are still blank (C1B review pack).
- R-1 to R-10 from C1B. C1C adds engineering options for these, but makes no decision:
  - **R-3:** choose `c1a_five_slots` or `c1b_seven_examples`, or amend the contract;
  - **R-4:** the two-circle reading order follows the blueprint (outside first), while the example teaches the overlap
    first;
  - **R-8:** spoken "with" or "then" for codes.
- New for C1C:
  - **R-11:** wording of the diagram titles and descriptions, the recap introduction and the spoken Learn paragraphs;
  - **R-12:** whether Example 1 should also get a diagram (it is linear text only by design: the blueprint 4.1
    "ordered list" is already its working);
  - **R-13:** whether the recap should be the lesson's Finish at all (blueprint section 3 open question; gap G-3).
- Still open from C1B:
  - B-2: owner policy decision on AI-drafted text;
  - G-2: curriculum mapping and ID authority;
  - production approval for an exact content hash.
