# MI-PARENT-08 — Parent guide educational mapping and content corrections

Developer-only Parent Intelligence. **Educational acceptance: NO-GO. Public release: NO-GO.** All guide content and mappings remain *proposed, pending educator review*. Nothing here approves a guide, imports curriculum content or activates pending material.

## Baseline

| Item | Value |
|---|---|
| Worktree | `unified_math_tutor_parent08` (isolated) |
| Branch | `integration/mi-parent-08-mapping` (local only) |
| Base | `f14e490` (MI-PARENT-07 reports; source `098e992`), verified clean |
| Findings in scope | ED-07-1..ED-07-4 from `docs/integration/MI_PARENT_07_JOURNEY_INTEGRATION.md` |

## Authoritative source

The source is the *National Curriculum in England: mathematics programmes of study* (DfE, page "Updated 28 September 2021"). It was read directly from gov.uk, and the quotations below are short and verbatim.

The current app evidence came from three places:
- `assets/lessons/index.json`, which lists three lessons: `lc1_ks3_ratio_foundations`, `lc3_ks3_linear_equations` and `lc4_ks3_coordinates_translation`;
- each lesson's `objectives`;
- the KS2 and KS3 stage packs, classified by `topicId` and `subtopicId` (checked read-only).

| Stage pack / topic | Current items by subtopic |
|---|---|
| KS2 fractions | 3,221 `fractions_of_amount` (all "Find N/N of N") |
| KS2 percentages | 15 `percentages` (meaning, equivalence, percent of an amount) |
| KS3 ratio_proportion | 1,748 `ratio_proportion`, a single template: share beads in a ratio |
| KS3 algebra | 1,780 `linear_equations_basic`; 1,844 `sequences_linear`; 1,297 `algebra_simplify_substitute` |
| KS2/KS3 geometry_measures | 0 practice items. The only evidence is the completed coordinates and translation lesson |

## Findings and resolutions

### ED-07-1 — Algebra activity materials (resolved: content corrected)

**Before.** The materials listed "Three identical drawn bags and four drawn counters", but the steps needed 19 more counters for the right-hand side of 3x + 4 = 19.

**After.** The materials are:
- paper and pencil;
- three identical drawn bags, each hiding the same unknown number;
- **23 counters or paper marks: 4 for the left side and 19 for the right side**.

The steps place 3 bags + 4 counters | 19 counters, remove 4 from each side (leaving 3 bags | 15), share the 15 equally and check 3 × (one bag) + 4 = 19.

**Checks.**
- A regression ties every count in the materials and steps to the worked-example parameters: a = 3, b = 4, c = 19, 4 + 19 = 23, 19 − 4 = 15, 15 ÷ 3 = 5 and 3 × 5 + 4 = 19.
- The existing exact equation and substitution check of the worked example is unchanged and passes.

### ED-07-2 — Algebra wording (resolved: content corrected)

| Before | After |
|---|---|
| "3x means three times x, not the two-digit number 3x." | "3x means 3 × x. If x = 5, then 3x = 15; it is not the two-digit number 35." |
| "Undo the outside addition on both sides, then undo multiplication on both sides." | "To solve 3x + 4 = 19, first subtract 4 from both sides to undo the addition, then divide both sides by 3 to undo the multiplication. Check the result in the original equation." |

**Basis.** KS3 Algebra: "3y in place of y + y + y and 3 × y" and "use algebraic methods to solve linear equations in 1 variable". The KS3 proposed audience is retained.

### ED-07-3 — Geometry guide vs coordinates evidence (resolved: relabelled and restricted)

The guide's content (rectangle area by counting unit squares, perimeter, same perimeter with different area) corresponds to KS2 Measurement:
- Year 4: "find the area of rectilinear shapes by counting squares"; "measure and calculate the perimeter of a rectilinear figure".
- Year 5: "calculate and compare the area of rectangles (including squares) … square centimetres (cm²)".
- Year 6: "recognise that shapes with the same areas can have different perimeters and vice versa".

The only current geometry evidence is the completed `lc4_ks3_coordinates_translation` lesson. That corresponds to position and direction or transformations, which are different objectives. Before this milestone it selected the rectangle guide as *personalised support* (baseline probe: `completed MI.PARENT05.GEOMETRY_MEASURES.V1`).

**Resolution.**
1. The proposed refresher audience is corrected from KS3 to **KS2**. The guide's mathematics is unchanged: 6 × 4 gives area 24 and perimeter 20; 7 × 3 gives area 21 and perimeter 20. It is still flagged as needing broader mathematical review.
2. The guide is **browse-only**. It has no mapping, so no recorded evidence selects it, and it never gets a record-derived "Optional refresher" link. `lc4_ks3_coordinates_translation` is listed explicitly as excluded.
3. Coordinates evidence now shows *Recorded topic: Geometry and measures · Key Stage 3 (KS3)* with the `unsupported` explanation. No guide is substituted. Parents can still open the geometry guide manually from Maths Help, where it is labelled as browsing.

### ED-07-4 — Ratio stage (resolved: KS3 retained, mapping narrowed to evidence)

- **KS3 statements:** "use ratio notation, including reduction to simplest form" and "divide a given quantity into 2 parts in a given part:part or part:whole ratio". These match the guide exactly: a 2:3 share of 30, simplest form and equivalent ratios.
- **Year 6 overlap:** "solve problems involving unequal sharing and grouping using knowledge of fractions and multiples". It is recorded as an overlap, not a reason to relabel. The a:b notation is non-statutory in Year 6.
- **Lesson:** `lc1_ks3_ratio_foundations` has the objectives `ks3_ratio.notation`, `.simplify`, `.equivalent` and `.share`, all of which the guide supports.
- **Practice:** all 1,748 current KS3 ratio items are one ratio-sharing template with no percentages.

**Retained mapping.** KS3 only; lesson `lc1_ks3_ratio_foundations`; practice subtopic `ratio_proportion`. KS2 and KS4 ratio evidence never transfers. The KS3 heading also contains percentage change and scale factors; a future pack subtopic for those would fail the guard test until it is classified.

## Mapping contract (`mi-parent-guide-mapping/v1`, review pending)

Matching topic and key stage is now **necessary but not sufficient**. On top of that:
- An unfinished session needs **every** saved question's current `subtopicId` to be in the mapping's practice subtopics.
- A completed session needs its **lesson ID** in the mapping. Anything else is `unsupported`, with the recorded topic shown and no substitution.

| Guide | Stage | Practice subtopics (mapped) | Excluded after review | Lessons (mapped) | Basis |
|---|---|---|---|---|---|
| Fractions | KS2 | `fractions_of_amount` | — | — | Y3 fractions of a discrete set; Y4 fractions to calculate quantities |
| Percentages | KS2 | `percentages` | — | — | Y5 per cent as parts per 100 and equivalents; Y6 calculation of percentages |
| Ratio and proportion | KS3 | `ratio_proportion` | — | `lc1_ks3_ratio_foundations` | KS3 ratio notation and simplest form; dividing a quantity in a ratio |
| Introductory algebra | KS3 | `linear_equations_basic` | `sequences_linear`, `algebra_simplify_substitute` | `lc3_ks3_linear_equations` | KS3 notation 3y = 3 × y; solving linear equations in 1 variable |
| Geometry and measurement | KS2 | **browse-only** | — | excluded: `lc4_ks3_coordinates_translation` | Y4–Y6 Measurement area and perimeter |

**Additional unsupported association found and removed.** KS3 algebra practice on linear sequences, or on simplifying and substitution (including x² expressions), previously selected the linear-equations guide (baseline probe: `active MI.PARENT05.ALGEBRA.V1` for sequences). These now get no guide, and a session mixing linear equations with sequences also gets no guide.

**Guards.** Tests fail when the current lesson index gains a lesson on a guide topic that is neither mapped nor excluded. They also fail when a stage pack gains an unclassified subtopic under a mapped topic, or when a mapped lesson or subtopic disappears. New content therefore cannot silently create a personalised association.

## Out-of-scope observations (not changed)

- Several KS2 percentage stems contain the replacement character `�` where `£` is intended, for example "50% of �36". This is an existing stage-pack encoding defect and should be reported to the content pipeline. Pack content was not modified.
- Matching is still at subtopic or lesson level, not objective level. No guide claims to cover a lesson's objectives.

## Items for qualified educator review

1. Confirm the corrected algebra materials, steps and wording (ED-07-1, ED-07-2).
2. Confirm the KS2 proposed audience for the rectangle refresher, and whether a coordinates and translation parent guide should be authored later. No new guide was created here.
3. Confirm KS3 for the ratio guide given the Year 6 unequal-sharing overlap.
4. Confirm the exclusions of `sequences_linear` and `algebra_simplify_substitute` from the algebra guide.
5. Review all five guides' teaching quality. Worked-example checks do not approve teaching.

## Restrictions honoured

No educator approval was recorded or automated. No curriculum content was imported, and the 40 assessment candidates were untouched. There was no device access, APK, protected-checkout change, PR #16 change, push, merge, deployment or production family activation.
