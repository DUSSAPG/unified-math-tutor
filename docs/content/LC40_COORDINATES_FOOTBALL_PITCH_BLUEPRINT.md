# LC-4.0 Coordinates and translation blueprint (Pitch Coordinates)

**Status: PROPOSED — NOT EDUCATIONALLY APPROVED.**

This is a read-only planning document. It does not implement a lesson, write questions, change the Pitch Coordinates activity or change the evidence policy.

| | |
|---|---|
| Remote branch | `feature/math-intelligence-v2` at `cfa385c1d35a48d541bd4a2e5f1823760ca3151e` (checked with `git ls-remote` before work started) |
| Checkout | New detached worktree `unified_math_tutor_lc40_coordinates`, used only by this sprint |
| Protected checkout | `5f49c50`, 24 changes, fingerprint `6ffe17451c970287`: untouched |
| Sources read | Pitch Coordinates model, screen, painter and 8 test files; router; lesson model and evidence engine; curriculum manifest; lesson index; the two DfE programme-of-study PDFs |

**Main findings:**
1. **Everything the activity does is KS2 statutory content.** The relevant years are Year 4, Year 5 and Year 6. KS3 repeats it in two short statements. Column vectors are **not** in the KS3 programme of study.
2. **The activity stores nothing.** It records no attempts, uses a random seed each visit, lets the learner retry an item, and has a reveal button ("Show me"). Its answers **cannot be trusted as evidence**, so it must stay practice-only.
3. **The activity's shipped guard tests forbid** curriculum, mastery or progress wiring and the word "point". A lesson can link to the activity without breaking these guards. Any change to the activity itself needs an explicit decision.
4. **The remote branch has no signed answers, no coordinate-pair answer format and no plotting answer.** Signed answers exist only in the unpushed LC-3.1 work (`66bba04`/`9b7bce3`, branch `feat/lc31-ks3-algebra-foundation`). Coordinate pairs and plotting need new, additive answer formats.

---

## 1. Existing activity audit

### 1.1 What is implemented (verified in source at `cfa385c`)

| Aspect | Verified behaviour | Where |
|---|---|---|
| Route | `/math-studio/applied-maths-studio/pitch-coordinates`. This is a child route of Applied Maths Studio under `/math-studio`, which sits above the tab shell. Exactly one route exists. | `lib/app/router.dart`; claims test |
| Back | `popOrGo(context, appliedMathsStudioPath)`. When the activity is pushed from another page, Back pops to that page. | `pitch_coordinates_screen.dart` |
| Starts | **Corner start:** grid 0–8 on both axes; the origin is the corner flag; first quadrant only. **Centre start:** grid −5 to 5; the origin is the centre spot; all four quadrants. The learner chooses the start. | `PitchGrid`, screen |
| Session | A fixed deck of 8 items per visit. Slots: 1 Read, 2 Place, 3 Read (a point on an axis in the corner start; the horizontal axis in the centre start), 4 Translate, 5 Translate (single-axis move with a negative component), 6 Inverse (move with two components), 7 Inverse (single-axis move), 8 Transfer (bare grid). | `pitchSlotKinds`, `_buildCandidates` |
| Item selection | Deterministic for a given (start, seed), using splitmix64. The seed comes from `math.Random()` and **is not stored**. | `pitchSessionItems`, `freshSeed` |
| Move size | Each component is in [−4, 4]. Moves are never (0, 0). | `pitchMaxMove` |
| Input: read | Two steppers, "First number" and "Second number". Tapping the grid never answers a read item. | `changeNumber` |
| Input: place, translate, transfer | Drag to snap onto the grid, or use the cursor step buttons (custom semantics actions). "Confirm this spot". | `select`, `step` |
| Input: inverse | Two pickers: Right/Left/No move and Up/Down/No move, each with a steps stepper. | `PitchMovePicker` |
| Feedback | Correct answers are checked first. If exactly one diagnostic rule matches the answer, that rule's feedback is shown; otherwise generic feedback. There are 16 rules, D-R1 to D-I4: order swapped; origin counted as 1 (horizontally, vertically or both); start not moved; only one axis moved; a move reversed; moves swapped; gave the move instead of the finish; gave the finish or the start instead of the move; move reversed. Predicted answers that fall off the grid are dropped. | `pitchPredictions`, `pitchEvaluate` |
| After a wrong answer | "Try again" (the same item, reset) or "Show me" (reveals the answer in the item's own input). | `tryAgain`, `showMe` |
| End | After the last item, "Explore again". There is no score and no results screen. | screen |
| Persistence | **None.** The model says "Nothing here is persisted". A guard test forbids persistence and any wiring to `interactive_labs_progress_service.dart`, `interactive_lab_id.dart`, `topic_capability_resolver.dart`, `curriculum_manifest.json` and `studio_content_registry.json`. | session model; `pitch_coordinates_claims_test.dart` |
| Curriculum mapping | **None, by design.** The claims guard forbids key stage, curriculum, mastery, assessment, score, level, game, completion and Topic Hub wording in all 5 governed locales and the sources. | claims test |
| Vocabulary | "spot" (never "point", which is guarded), "First number" and "Second number", "Horizontal number line" and "Vertical number line". The words axis, quadrant, translation and vector do not appear in learner copy. | `app_en.arb` (75 keys) |
| Signed display | Axis labels use U+2212. Moves are always given in words ("3 right and 2 down"). | painter, ARB |
| Tests | 8 files, **156 tests, all passing** in this checkout: session, widget, layout, navigation, accessibility, claims, UAT repairs, distinction guard. | `test/pitch_coordinates_*.dart` |

### 1.2 Claims not verified in this sprint

| Claim (from project history) | Status here |
|---|---|
| Pixel UAT passed, with TalkBack heard | Not re-run. No Pixel or ADB in this sprint. |
| A "contract V1.3 validated 74/74" exists | **The code implements contract CC-COORD-POS-001 v1.2**, as its header says. V1.3 has not been built. |
| The activity "teaches" coordinates | It practises reading, placing and moving. It has a short intro sentence and feedback, but no taught explanation, worked example or vocabulary. |

### 1.3 Consequences

- **The activity is an application, not a lesson.** It has no axes vocabulary and no quadrant naming. Translation and the inverse move appear as words ("3 right, 2 down"), never as notation.
- **Its diagnostic rules are a ready-made misconception taxonomy** (section 7.5), and the lesson should reuse them.
- **Its answers cannot be evidence** (section 8.2).

---

## 2. Verified curriculum alignment

The sources are the DfE mathematics programmes of study (National curriculum in England, September 2013), from the publication page https://www.gov.uk/government/publications/national-curriculum-in-england-mathematics-programmes-of-study. The statements below were read from the PDFs:
- **KS1-2:** DFE-00180-2013, https://assets.publishing.service.gov.uk/media/5a7da548ed915d2ac884cb07/PRIMARY_national_curriculum_-_Mathematics_220714.pdf
- **KS3:** DFE-00179-2013, https://assets.publishing.service.gov.uk/media/5a7c1408e5274a1f5cc75a68/SECONDARY_national_curriculum_-_Mathematics.pdf

The DfE publishes **no statement-level identifiers**. Every `eng_nc.*` ID in this document is app-internal.

### 2.1 Statutory statements (verbatim)

| Ref (this doc's shorthand) | Year / stage, heading, page | Statement |
|---|---|---|
| P4a | Year 4, Geometry – position and direction, p. 29 | "describe positions on a 2-D grid as coordinates in the first quadrant" |
| P4b | Year 4, same | "describe movements between positions as translations of a given unit to the left/right and up/down" |
| P4c | Year 4, same | "plot specified points and draw sides to complete a given polygon" |
| P5 | Year 5, Geometry – position and direction, p. 37–38 | "identify, describe and represent the position of a shape following a reflection or translation, using the appropriate language, and know that the shape has not changed" |
| P6a | Year 6, Geometry – position and direction, p. 45 | "describe positions on the full coordinate grid (all four quadrants)" |
| P6b | Year 6, same | "draw and translate simple shapes on the coordinate plane, and reflect them in the axes" |
| N4 | Year 4, Number and place value | "count backwards through zero to include negative numbers" |
| N5 | Year 5, Number and place value | "interpret negative numbers in context, count forwards and backwards with positive and negative whole numbers, including through zero" |
| N6 | Year 6, Number and place value | "use negative numbers in context, and calculate intervals across zero" |
| K3-A | KS3, Algebra, p. 6 | "work with coordinates in all four quadrants" |
| K3-G | KS3, Geometry and measures, p. 8 | "identify properties of, and describe the results of, translations, rotations and reflections applied to given figures" |
| K3-N | KS3, Number, p. 5 | "order positive and negative integers, decimals and fractions; use the number line as a model for ordering of the real numbers…" |

### 2.2 Non-statutory notes and guidance (verbatim, not requirements)

- **Year 4:** "Pupils draw a pair of axes in one quadrant, with equal scales and integer labels. They read, write and use pairs of coordinates, for example (2, 5), including using coordinate-plotting ICT tools."
- **Year 5:** "Pupils recognise and use reflection and translation in a variety of diagrams, including continuing to use a 2-D grid and coordinates in the first quadrant. Reflection should be in lines that are parallel to the axes."
- **Year 6:** "Pupils draw and label a pair of axes in all four quadrants with equal scaling. This extends their knowledge of one quadrant to all four quadrants, including the use of negative numbers." Also: "…predicting missing coordinates using the properties of shapes. These might be expressed algebraically for example, translating vertex (a, b) to (a – 2, b + 3)…"

### 2.3 What the curriculum does not say (checked)

- **Column vectors.** "Vector" does not appear in the KS3 programme of study, and neither does "describe translations as 2D vectors". Vector notation belongs to KS4. The KS4 document was **not** read in this sprint, so no KS4 wording is quoted here. Vector notation is treated as out of scope.
- **"Inverse movement".** This is not a separate statement. Finding the move between two given positions is exactly P4b: "describe movements between positions as translations". Undoing a move is reasoning about translations (P5, K3-G), not new content.
- **"Quadrant" numbering** (first, second…). Only "first quadrant" and "all four quadrants" are named. Numbering quadrants I–IV is a convention, not a requirement (D-6).

### 2.4 Activity coverage against the statements

| Statement | Corner start | Centre start | Gap |
|---|---|---|---|
| P4a | Read, Place (slots 1–3) | (beyond P4a) | No axes vocabulary |
| P4b | Translate (4, 5), Inverse (6, 7), Transfer (8) | Same, with negatives | Words only |
| P4c | Place (slot 2) | Place | No polygon completion |
| P5, P6b, K3-G | No shapes | No shapes | **No shape translation. "The shape has not changed" is not touched.** |
| P6a, K3-A | No | Read, Place in all four quadrants | No quadrant language |

---

## 3. KS2/KS3 scope

| Content | Statutory home | Proposed treatment |
|---|---|---|
| First-quadrant coordinates, axes, ordered pairs | Year 4 (P4a, P4c) | **Prerequisite recap**, not assessed |
| Negative numbers on a number line | Years 4–6 (N4–N6), KS3 (K3-N) | **Prerequisite** |
| All four quadrants; reading and plotting with signs | Year 6 (P6a), KS3 (K3-A) | **Assessed** |
| Translating a point by a described move | Year 4 (P4b), Year 6 (P6b) | **Assessed** |
| Describing the move between two positions | Year 4 (P4b) | **Assessed** |
| Translating a simple shape; the shape is unchanged | Year 5 (P5), Year 6 (P6b), KS3 (K3-G) | **Assessed** (D-4) |
| Reflection in the axes, rotation, enlargement | Year 6, KS3 | **Out of scope** (a later lesson) |
| Column vectors | KS4 (not verified here) | **Out of scope** |
| Graphs, gradients, equations of lines | KS3 (K3-A neighbours) | **Out of scope** |

**Placement.** The assessed content is Year 6 statutory content, and KS3 restates it ("work with coordinates in all four quadrants"). The app's `geometry_measures` cells at KS2 and KS3 are both `no_content` today.
- **Recommended:** one lesson at **`geometry_measures` @ KS3**, framed as "secure the four-quadrant grid and translations". KS3 learners are the existing lesson audience, the evidence engine is KS3-tested, and the KS3 cell has no content.
- **Alternative:** place it at KS2 for Year 6 learners.

This is decision **D-1**. An educator may judge the content too elementary to assess as KS3 evidence.

---

## 4. Proposed learning objectives

Lesson id (proposed, stable): **`lc4_ks3_coordinates_translation`**.

| Objective id | Learner-facing draft | Role | App-internal curriculum ID (proposed) | Coverage |
|---|---|---|---|---|
| `ks3_coord.grid_basics` | I can name the axes and origin, and explain that the first number of a coordinate pair is horizontal. | **Supporting** (recap of P4a) | `eng_nc.ks2.y4.coordinates_first_quadrant` | partial |
| `ks3_coord.four_quadrants` | I can read and plot points with positive, negative and zero coordinates in all four quadrants. | Assessed | `eng_nc.ks3.algebra.coordinates_four_quadrants` | partial: integer coordinates only |
| `ks3_coord.translate` | I can translate a point or a simple shape by a given move, and know the shape does not change. | Assessed | `eng_nc.ks3.geometry.translations_of_figures` | partial: translation only, no vectors |
| `ks3_coord.describe_move` | I can describe the move between two positions, and the move that undoes it. | Assessed | `eng_nc.ks2.y4.describe_movements_as_translations` | partial: integer moves in words or signed form |

`curriculumObjectiveIdAuthority: app_internal`, as for Ratio and Algebra. Whether objectives may map to a KS2 statement inside a KS3 lesson is part of decision **D-1**.

**Prerequisites (recapped, not assessed):**

| Proposed ID | Topic | Why |
|---|---|---|
| `number.negative_numbers` | `number_place_value` | Signed coordinates; counting across zero |
| `number.number_line` | `number_place_value` | Each axis is a number line |
| `geometry.polygons_basic` | `geometry_measures` | Translating a triangle or rectangle |

---

## 5. Teaching sequence

The sections use the existing lesson format (heading, paragraphs, key point, optional studio link). All text is original en-GB. Football is the context in sections 4 and 6 only. The mathematics is taught on a plain grid first.

| # | Section id | Purpose | Key point (draft) |
|---|---|---|---|
| 0 | `axes_origin` | Two number lines crossing at 0: the horizontal axis (x-axis), the vertical axis (y-axis) and the origin (0, 0). Recap of the first quadrant. | "The origin is (0, 0), where the axes cross." |
| 1 | `ordered_pairs` | (across, up): the order matters; (2, 5) ≠ (5, 2). Count steps from 0, never from 1. | "Along the corridor, then up the stairs." |
| 2 | `signed_quadrants` | Extend both axes below zero. Left of the origin x < 0; below it y < 0. The four quadrants and their sign patterns. Points on an axis have a zero coordinate. | "Signs tell you the quadrant: (−, +) is up and to the left." |
| 3 | `read_plot` | Reading: drop to each axis. Plotting: go across, then up or down. Check by reading back what you plotted. | "Plot, then read it back." |
| 4 | `translate` | A translation moves every point the same distance in the same direction. Right adds to x, left subtracts; up adds to y, down subtracts. A translated shape keeps its size, shape and orientation. **Studio link: Pitch Coordinates, practice only.** | "Add the across move to x, the up move to y." |
| 5 | `describe_undo` | The move from A to B is (B's x − A's x across, B's y − A's y up). The move back undoes it: both parts change sign. | "Finish minus start; the way back has opposite signs." |
| 6 | `applications` | Pitch positions, a map grid, a screen pixel grid: where coordinates are used. **Studio link: Pitch Coordinates (centre start), practice only.** | "Choose the origin first; then every position is a pair." |

**Notation proposal (D-5).**
- Positions are written as (x, y) with U+2212, for example (−3, 2).
- Moves are written **in words** ("3 left and 2 up"), matching the activity, and as a **signed move pair** in angle form, "move (−3, +2)", with an explicit "+" so that a move is never confused with a position.
- Column vectors are not used (KS4).

---

## 6. Worked-example plan

There are five original examples. The numbers are placeholders, to be finalised in LC-4.1. A test must reject any worked-example position or move that reappears in the assessment pool, and none may copy a textbook exercise.

| # | Objective | Representation | Reasoning (step by step) | Independent check | Common misconception | Practice follow-up |
|---|---|---|---|---|---|---|
| WE1 | four_quadrants (read) | Plain grid, −5 to 5; point R in the second quadrant at (−4, 3) | 1. From R, go straight down to the x-axis: −4. 2. Go across to the y-axis: 3. 3. Write across first: (−4, 3). | Plot (−4, 3) from the origin (4 left, 3 up) and land on R. | Order swapped, (3, −4); sign dropped, (4, 3) | Read 3 points, one per remaining quadrant |
| WE2 | four_quadrants (plot) | Plain grid; plot (2, −5) and (0, −3) | 1. Across first: 2 right. 2. Then 5 down. 3. (0, −3): no move across, so the point is on the y-axis. | Read the plotted point back. The sign pattern (+, −) means the fourth quadrant. | Origin counted as 1 when plotting: one step short on each axis, giving (1, −4) | Plot an axis point and a point in the third quadrant |
| WE3 | translate (point) | Pitch: player at (−2, 1); move 4 right and 3 down | 1. Across: −2 + 4 = 2. 2. Up and down: 1 − 3 = −2. 3. Finish (2, −2). | Count the steps on the grid, then count back from the finish to the start. | Only one axis moved, (2, 1); moves swapped, (−5, 5) | Pitch Coordinates (practice only); typed finishes |
| WE4 | translate (shape) | Triangle A(1, 1), B(4, 1), C(1, 3); translate 5 left and 2 down | 1. Apply the same move to each vertex: A′(−4, −1), B′(−1, −1), C′(−4, 1). 2. Compare the sides: AB = A′B′ = 3 and AC = A′C′ = 2. | The side lengths and the right angle are unchanged; each vertex moved (−5, −2). | Different moves for different vertices; the shape is "flipped" | Translate a rectangle; identify the image of one vertex |
| WE5 | describe_move | Two players: from S(3, −1) to F(−2, 2); then the move back | 1. Across: −2 − 3 = −5, so 5 left. 2. Up: 2 − (−1) = 3, so 3 up. 3. The move back is 5 right and 3 down. | Apply 5 left and 3 up to S and get F. Apply the move back to F and get S. | Gave the finish as the move; reversed the move (start minus finish) | Pitch inverse items (practice only); typed moves |

Each example has spoken forms for problem, steps and answer (as in LC-3.1). Coordinates are read as "negative 4, 3" (section 9).

---

## 7. Assessment contracts

### 7.1 Does evidence policy 3 fit? (no change proposed)

Policy 3 requires, per objective, 3 distinct structures, at least 1 demonstrated by a typed answer, 2 sessions, and 3 of the last 4 counted answers correct, with recovery on fresh items in a later session. This fits coordinate learning if each assessed objective has 3 honest methods (7.2) and constructed answers are possible (7.3).

Coordinate answers are short and highly guessable in multiple choice (4 options on a small grid), so **constructed answers matter more here than for Ratio**. Decision **D-8** asks whether a plotted answer should count as constructed for T2. Recommendation: yes. A plotted point is not chosen from options, and its exposure is just as controlled.

### 7.2 Reasoning structures

A structure is a method. Changing the numbers, quadrant, context (pitch, map or plain grid), or response format never makes a new structure.

**`ks3_coord.four_quadrants`: 3 structures**

| Structure id | Method | MC | Constructed |
|---|---|---|---|
| `four_quadrants.read` | Project to each axis, then write (x, y) | ✓ (choose the pair) | ✓ typed pair |
| `four_quadrants.plot` | Move across, then up or down, from the origin | ✓ (choose the labelled point A–D) | ✓ plot (needs a new format, 7.3) |
| `four_quadrants.sign_reasoning` | Use the signs to decide the quadrant or axis without counting (for example "which point could be (−7, 12)?" on an unlabelled sketch) | ✓ | ✗ |

*Candidate:* `missing_vertex`, which predicts a missing coordinate of a rectangle from its properties (Year 6 notes). Not proposed unless taught (D-4).

**`ks3_coord.translate`: 3 structures**

| Structure id | Method | MC | Constructed |
|---|---|---|---|
| `translate.point` | Add the across move to x and the up move to y | ✓ | ✓ typed pair or plot |
| `translate.find_start` | Undo the move: subtract it from the finish | ✓ | ✓ typed pair |
| `translate.shape` | Apply one move to every vertex; the image is congruent | ✓ (choose the image) | ✓ typed image of a named vertex |

*Open question (D-4):* whether `translate.shape` is a distinct method or `translate.point` repeated. It adds the invariance idea (P5, K3-G), which the recommendation treats as distinct.

**`ks3_coord.describe_move`: 3 structures**

| Structure id | Method | MC | Constructed |
|---|---|---|---|
| `describe_move.between_points` | Finish minus start, each axis | ✓ | ✓ typed move |
| `describe_move.inverse` | Given a move, state the move that undoes it (change both signs) | ✓ | ✓ typed move |
| `describe_move.shape_image` | Match corresponding vertices of a shape and its image, then describe the move | ✓ | ✓ typed move |

**Honesty note.** `translate.find_start` and `describe_move.inverse` are close relatives: both undo a move. They are kept in different objectives because one answers with a **position** and the other with a **move**. The educator decides (D-4). If they are merged, one objective falls to 2 structures. Nothing is invented to fill the gap: the fallback is to merge the two objectives into one objective with 4–5 structures.

**`ks3_coord.grid_basics`** is supporting, with no structures and no items (as Algebra's inverse operations).

### 7.3 Answer-format extensions required (additive; not built in this sprint)

| Need | At `cfa385c` | Required extension |
|---|---|---|
| Signed whole numbers | **None.** `integer` is positive-only. `signed_integer` exists only in unpushed LC-3.1 (`66bba04`). | Base LC-4.1 on the LC-3.1 branch after it is merged, or replicate it there (D-9) |
| Typed coordinate pair | None (`ratio` parses `a:b`, positive only) | New **`coordinate_pair`** format, detailed below this table |
| Typed move | None | New **`move_pair`** format, detailed below this table |
| Plotting | None. The lesson practice screen has only MC and text fields. | New **`plot_point`** format, detailed below this table |
| Representation for grids | Registry v1/v2 has `diagram` | Add `coordinate_grid` and `pitch_grid` in **representations v3** (presentation only, never a structure) |

**`coordinate_pair` format:**
- It reads `(x, y)`, `x, y` and `x,y` (brackets optional), with all LC-3.1 minus variants and spaces.
- Order matters.
- Unreadable input is not recorded: one number, three numbers, a colon, or letters (other than an optional `A = ` label prefix, with the same rule as LC-3.2 E-1/E-2).
- Valid wrong answers are recorded, with details `order_swapped` and `sign_error`.
- It gets its own entry, with an explicit sign toggle per number.

**`move_pair` format:**
- Entered with two direction-and-steps pickers, reusing the behaviour of the activity's `PitchMovePicker` (Right/Left/No move with steps).
- This avoids the ambiguity of typed signs. The value is stored as a signed pair.

**`plot_point` format:**
- A grid input that snaps to integer points.
- Keyboard and switch access through step actions (as the activity does), and a 48 dp target.
- It is marked exactly.
- It needs a new practice-screen widget and its own accessibility tests.

### 7.4 Pool plan (no questions written)

| Objective | Structures | Variants per structure | Items |
|---|---|---|---|
| four_quadrants | 3 | 4 (sign_reasoning MC-only: 5) | 13 |
| translate | 3 | 4 | 12 |
| describe_move | 3 | 4 | 12 |
| **Total** | 9 | | **≈ 37** |

**Coverage rules:**
- Every quadrant appears in each objective.
- At least one axis point and one origin-adjacent point per objective.
- At least one zero component in a move per objective.

**Grid limits:**
- Coordinates −8 to 8; moves −6 to 6.
- **Overlap with the activity's deck.** A test against `pitchSlotCandidates` reports any pool item whose parameters the activity can also produce. D-10 decides whether such overlap is allowed. The recommendation is to allow it, because the activity is unscored practice.

**Composer and recovery:**
- A8: no two items in a session share a correct answer. The pool needs at least 8 distinct answers per objective.
- The LC-3.2A recovery simulation is required before the pool is accepted.

### 7.5 Misconception distractors (reuse the activity's rules)

Each wrong option carries one label, recomputed from its formula by a test. There is no "± 1" filler.

| Label | Formula | From activity rule |
|---|---|---|
| `order_swapped` | (y, x) | D-R1 |
| `origin_counted` | One step further from 0 on an axis (read) or nearer (plot) | D-R2x/y/xy |
| `sign_dropped` | (|x|, y) or (x, |y|) | new |
| `start_not_moved` | the start | D-T1 |
| `one_axis_only` | (x + a, y) or (x, y + b) | D-T2/T3 |
| `direction_reversed` | (x − a, y − b), or one axis reversed | D-T4/T5/T6 |
| `moves_swapped` | (x + b, y + a) | D-T7 / D-I4 |
| `gave_move` | (a, b) instead of the finish | D-T8 |
| `gave_finish` / `gave_start` | the finish or start instead of the move | D-I1/D-I2 |
| `move_reversed` | (−a, −b) | D-I3 |
| `vertex_moved_differently` | one vertex with a different move | new (shape items) |

**Exposure keys** come from `check` data, for example `{kind: translate_point, start: [-2,1], move: [4,-3]}`. Context and layout stay outside the key, following LC-3.2's E-4 rule (letter- and layout-free identity). **Option order** uses `seeded_shuffle_v1` with a new salt.

---

## 8. Studio integration

### 8.1 Flow

```
Topic Hub (geometry_measures @ KS3, dev/UAT only)
  → Lesson (sections 0–6)
  → Worked examples (WE1–WE5)
  → Practice (lesson pack: the only source of evidence)
  → Results (objective evidence states)
Optional at any point: Pitch Coordinates via the lesson's studio links
  (sections 4 and 6), opened with context.push; Back returns to the lesson
  (popOrGo pops). Labelled "Practice only: does not count towards any
  objective".
```

- `/math-studio` is above the tab shell, so `context.push` from the lesson is the same pattern as the LC-3.1 Algebra Balance link. It does not have the shell-branch duplicate-key risk of pushing a shell branch route.
- A Pixel check is still required: Back must return to the lesson and must not land on the Applied Maths Studio hub.
- **No deep link to a start mode.** The activity has no route parameter for the start. Adding one would change Studio source, so it is deferred (D-11).

### 8.2 Can activity evidence be trusted? No.

| Requirement for evidence | Pitch Coordinates today |
|---|---|
| Attempts recorded | None (nothing persisted) |
| Item identity and exposure key | Items have a code (`4T(3,4,-2,2)`), but the seed is random and unstored, so exposure cannot be known |
| Unassisted answers | "Try again" resets the same item, and "Show me" reveals it. Neither is recorded. |
| Correctness under a versioned contract | Evaluated in memory only |
| Content version and review status | None |

The activity therefore **stays practice-only**. No mastery or evidence is inferred from it: not from opening it, not from finishing it, not from "Explore again". This matches the claims guard, which forbids completion records.

Making it evidence-capable later would need, at minimum:
- recorded attempts with item codes;
- a stored seed;
- first-try flags;
- "Show me" and "Try again" recorded as assistance;
- a content version;
- an `externalEvidence` mapping like Ratio Foundations;
- a revision of the claims guard.

That is a separate decision (D-12). It is not recommended for LC-4.1.

---

## 9. Accessibility requirements

1. **Spoken coordinates.**
   - "(−4, 3)" is read as "negative 4, 3". A semantics label of the form "the point negative 4, 3" is proposed, never "minus 4 comma 3".
   - Moves are read as "4 left and 3 up", in words, matching the activity.
   - Every grid figure has a text equivalent that lists its points.
2. **Grids are never the only carrier.** Every plotted or displayed point is also listed in text or semantics. The axis labels use U+2212 and are announced.
3. **The plot input** has step actions (left, right, up, down) and an announcement of the current position after each step. Edge notices follow the activity ("No more steps left"). Targets are at least 48 dp, and there is a confirm button.
4. **Coordinate-pair entry** uses two signed fields with separate labels ("x-coordinate", "y-coordinate") and a sign button each. A single free-text field is the fallback for hardware keyboards.
5. **Colour** never distinguishes start, finish or image on its own. Use labels (S, F, A′) and shapes.
6. **Layout.** At 2.0× text, in portrait and landscape on a Pixel 6a viewport, nothing overflows. Grids scale, and labels shrink as the painter's `_labelPainter` does.
7. **Swiss locales** show the existing "this lesson is in English" notice. New interface strings are drafts PENDING LINGUISTIC REVIEW.
8. **Pixel and TalkBack acceptance** is required before any release decision. Use `flutter run` with adb, never `flutter test -d`.

---

## 10. Content governance

| Rule | Detail |
|---|---|
| Provenance | Original text and numbers; `authorship: original`, `sources: []`. No textbook or book ingestion, and no model generation. |
| Stable IDs | Lesson `lc4_ks3_coordinates_translation`; pack `lc4_ks3_coordinates_assessment`; objectives `ks3_coord.*`; structures `ks3_coord.<objective>.<method>`; registry `assets/lessons/ks3_coordinates_structures.json` |
| Versions | Lesson, pack and item `contentVersion` start at 1. Canonical-JSON content hashes are pinned by tests. A change to numbers or options gives a new exposure key. |
| Review | Everything is `pending_educational_review`. An LC-2R.E-style educator package (register, form, manifest, verifier) is required before any production decision. No educator identity or approval is created by engineering. |
| Availability | Development and UAT only. Production stays `[]`. The lesson-approval release gate stays blocking. |
| Activity boundary | No Pitch Coordinates source, string, guard or route changes in LC-4.1. The lesson links to the activity; it never wraps or rescores it. |
| Localisation | Lesson content is en-GB only. Swiss interface drafts are pending linguistic review. "Spot" (activity) and "point" (lesson) vocabulary needs reconciling (D-7). |
| Unverified claims | Pixel UAT of the activity is not re-verified. Contract v1.3 is not implemented (section 1.2). |

---

## 11. Required decisions

| # | Decision | Recommendation |
|---|---|---|
| **D-1** | Stage placement. A KS3 lesson (`geometry_measures` @ KS3) whose assessed content is Year 6 statutory, or a KS2 lesson. Also whether KS3 objectives may map to KS2 statements. | KS3, framed as securing four quadrants and translations. Educator to confirm. |
| D-2 | Topic: `geometry_measures` or `algebra` (K3-A sits in Algebra). | `geometry_measures`. Translation is geometry, and the cell is empty. |
| D-3 | `grid_basics` as supporting, not assessed. | Yes. |
| **D-4** | Structure taxonomy: (a) whether `translate.shape` is distinct from `translate.point`; (b) whether `translate.find_start` and `describe_move.inverse` are distinct; (c) whether to include `missing_vertex`. | (a) distinct; (b) distinct, in different objectives; (c) not in LC-4.1. Educator to decide. |
| **D-5** | Move notation: words plus a signed move pair "(−3, +2)", or words only. Column vectors excluded (KS4). | Words plus a signed pair with an explicit "+". |
| D-6 | Quadrant numbering (I–IV) as vocabulary. | Not assessed. Describe quadrants by their signs. |
| D-7 | Vocabulary reconciliation: the lesson uses "point", the activity's guarded copy uses "spot". | Keep the activity unchanged. The lesson says "the activity calls a point a spot". Revisit when the activity is next revised. |
| **D-8** | Whether a plotted answer counts as constructed (typed) for T2. | Yes. Engineering and educator to confirm. |
| **D-9** | Base branch: LC-4.1 needs `signed_integer` and the LC-3.2 identity rules (unpushed). | Merge the LC-3.1/3.2 branch first, then base LC-4.1 on it. |
| D-10 | Whether pool items may share parameters with the activity's deck. | Allow. The activity is unscored and unrecorded. |
| D-11 | Deep link to a specific activity start mode. | Defer. It needs Studio source changes. |
| D-12 | Whether to make the activity evidence-capable later. | No for LC-4.1. Practice-only. |
| D-13 | Pool size of about 37, and the coordinate and move ranges. | Accept as a minimum, subject to the recovery simulation. |

---

## 12. LC-4.1 implementation recommendation

Start only after decisions D-1, D-4, D-5, D-8 and D-9.

1. **Base.** A branch from the merged LC-3.1/3.2 work (D-9), in a new worktree.
2. **Teaching-only lesson first.** Do this exactly as LC-3.1 did:
   - lesson `lc4_ks3_coordinates_translation` with sections 0–6 and WE1–WE5;
   - spoken forms;
   - two practice-only studio links to `/math-studio/applied-maths-studio/pitch-coordinates`;
   - a supporting `grid_basics` objective;
   - no pack;
   - dev/UAT only.
3. **Grid rendering for lessons.** A read-only coordinate-grid figure for sections and worked examples (`coordinate_grid` representation, v3 registry). It must be separate from the activity's painter, and the activity's distinction guard keeps them apart. It needs text equivalents.
4. **No answer-format work in LC-4.1.** `coordinate_pair`, `move_pair` and `plot_point` belong to LC-4.2, the assessment-foundation step equivalent to LC-3.2, after educator decisions.
5. **Guards.** Tests that:
   - no Pitch Coordinates file changed;
   - the claims guard still passes;
   - viewing the lesson, opening the activity and finishing it never create evidence;
   - production denies the lesson.
6. **Report and educator package.** Prepare the decision sheet (as LC-3.2) and keep all approval fields blank.

Nothing in this sprint was implemented, committed or approved.
