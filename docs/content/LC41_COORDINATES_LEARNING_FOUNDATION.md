# LC-4.1 Coordinates Learning Foundation

**Status: NO-GO for production.** This is a teaching-only lesson, PENDING EDUCATIONAL REVIEW. It is enabled in development and UAT only. It has no questions and assesses no objective.

- Base: `cfa385c` (remote `feature/math-intelligence-v2`). Branch: `feat/lc41-coordinates-foundation`. Local only.
- Planning source: `docs/content/LC40_COORDINATES_FOOTBALL_PITCH_BLUEPRINT.md`. That blueprint stays **PROPOSED — NOT EDUCATIONALLY APPROVED**. This sprint does not approve it.

---

## 1. Implemented lesson

**Lesson `lc4_ks3_coordinates_translation`**, "Coordinates and translations".
- Topic and stage: `geometry_measures` @ KS3.
- `contentVersion` 1, `reviewStatus` `pending_educational_review`, authorship original, no sources.
- Assets:
  - `assets/lessons/lc4_ks3_coordinates_translation.json` holds structure, curriculum record, worked-example check data and the studio link.
  - `assets/lessons/lc4_ks3_coordinates_translation.en-GB.json` holds all learner-facing text.
  - The structure/text split and the content-version contract are the same as the Ratio lesson: a mismatched `contentVersion` fails to bind.
- Index: `assets/lessons/index.json` has a new entry with **no `assessment` pack**.

**Objectives.** "Not assessed" means no questions exist yet.

| Objective | Role | Status |
|---|---|---|
| `ks3_coord.grid_basics` | **supporting**: taught, never assessed on its own | Not assessed |
| `ks3_coord.four_quadrants` | assessed (in future) | Not assessed |
| `ks3_coord.translate` | assessed (in future) | Not assessed |
| `ks3_coord.describe_move` | assessed (in future) | Not assessed |

**Sections, in order:**
1. `axes_origin`: axes and origin.
2. `ordered_pairs`: ordered pairs.
3. `signed_coordinates`: positive and negative coordinates.
4. `four_quadrants`: the four quadrants.
5. `read_plot`: reading and plotting.
6. `translate_point`: translating points.
7. `translate_shape`: translating shapes.
8. `describe_reverse`: describing and reversing movements. This section holds the Pitch Coordinates link.

Grid basics appears only in sections 1–2.

**Prerequisites:**
- `number.negative_numbers` (`number_place_value`);
- `number.number_line` (`number_place_value`);
- `geometry.polygons_basic` (`geometry_measures`).

### Generic engineering added (no Algebra-branch import)

The base `cfa385c` cannot express a lesson without questions. The following was written by hand on this branch. Nothing was checked out from the unpushed LC-3.1/3.2 branch (`66bba04`/`9b7bce3`).

The API names match that branch, to ease a later merge. **Equivalent code exists there, so the two must be reconciled when LC-3.1 merges.**

- **`Lesson.practice` is nullable.**
  - `Lesson.hasQuestions` is true only if the lesson has practice or an assessment pack.
  - Practice text without practice fails to bind.
  - Evidence v1/v3, the session composer, objective evidence and the practice resolver all accept a null practice.
- **`LessonObjectiveRole`** (`assessed` | `supporting`).
  - The field is optional and defaults to `assessed`; an unknown value fails to bind.
  - Bank practice targeting a supporting objective fails to bind.
  - An assessment item or external-evidence entry targeting a supporting objective fails to bind.
- **Optional spoken forms** for maths a screen reader would misread: `problemSpoken`, `answerSpoken` and `workingSpoken` on worked examples. An empty spoken form fails to bind.
- **Screens:**
  - **Learn:** shows "Supporting idea…" under a supporting objective. With no questions, the Practise button is not rendered; a no-questions note is shown instead.
  - **Worked examples:** shows "Finish lesson" instead of "Finish lesson and practise". It records completion (never evidence) and returns to Learn.
  - **Practice route:** with no questions it starts no session, records nothing and shows the no-questions message.
  - **Hub card subtitle:** "Explanations and worked examples (no questions yet)".
- **Ratio lesson:** behaviour is unchanged. All of its objectives remain `assessed`.

**Not changed:**
- evidence policy v3 (only null-safety guards were added);
- the Pitch Coordinates source;
- router;
- curriculum manifest;
- Studio registries.

## 2. Verified curriculum scope

**Classification: KS3 consolidation.**
- Signed coordinates in four quadrants and translations of shapes are first taught, as statutory content, in Years 4–6.
- The lesson does not claim to introduce them. A test blocks "introduc…" wording in the text.
- **No vector notation is used, and none is claimed as required.** The KS3 programme of study does not mention vectors. KS4 was not read.

**References.** These are recorded in `curriculumReferences`. IDs are **app-internal**; the statements are quoted verbatim from the official DfE PDFs, read on 2026-12-02.

| App-internal ID | Role | Source, page | Statement |
|---|---|---|---|
| `eng_nc.ks2.y4.coordinates_first_quadrant` | foundation, supporting (`grid_basics`) | KS1–2 PoS p. 29 | describe positions on a 2-D grid as coordinates in the first quadrant |
| `eng_nc.ks2.y4.describe_movements_as_translations` | foundation | KS1–2 p. 29 | describe movements between positions as translations of a given unit to the left/right and up/down |
| `eng_nc.ks2.y4.plot_points_complete_polygon` | foundation | KS1–2 p. 29 | plot specified points and draw sides to complete a given polygon |
| `eng_nc.ks2.y5.reflection_translation_position` | foundation | KS1–2 p. 37–38 | identify, describe and represent the position of a shape following a reflection or translation, using the appropriate language, and know that the shape has not changed |
| `eng_nc.ks2.y6.full_coordinate_grid` | foundation | KS1–2 p. 45 | describe positions on the full coordinate grid (all four quadrants) |
| `eng_nc.ks2.y6.translate_shapes_coordinate_plane` | foundation | KS1–2 p. 45 | draw and translate simple shapes on the coordinate plane, and reflect them in the axes |
| `eng_nc.ks3.algebra.coordinates_four_quadrants` | consolidated (`four_quadrants`) | KS3 PoS p. 6, Algebra | work with coordinates in all four quadrants |
| `eng_nc.ks3.geometry.translations_of_figures` | consolidated (`translate`, `describe_move`) | KS3 PoS p. 8, Geometry and measures | identify properties of, and describe the results of, translations, rotations and reflections applied to given figures |

**Sources:**
- KS1–2: https://assets.publishing.service.gov.uk/media/5a7da548ed915d2ac884cb07/PRIMARY_national_curriculum_-_Mathematics_220714.pdf
- KS3: https://assets.publishing.service.gov.uk/media/5a7c1408e5274a1f5cc75a68/SECONDARY_national_curriculum_-_Mathematics.pdf

**Coverage is `partial` for every mapped objective:**
- The KS3 geometry statement also covers rotations and reflections, which are not taught here.
- The KS3 algebra statement is taught for position and movement only, not graphs.

The negative-number prerequisites match Years 4–6 statements:
- Y4: count backwards through zero;
- Y5: interpret negative numbers in context;
- Y6: use negative numbers in context and calculate intervals across zero.

The curriculum manifest cell `geometry_measures` @ KS3 is unchanged. It is not claimed as covered.

## 3. Worked examples

All five are original. Each check below is re-derived in `test/lesson_lc41_coordinates_content_test.dart` from direction/step data, not from the asset's stated answers. Every signed or primed working has a spoken form.

| # | Skill | Problem | Independent check |
|---|---|---|---|
| WE1 | Reading a signed pair | R is 6 left, 3 up | (−6, 0) + (0, 3) = **(−6, 3)**. Misconceptions: swapped (3, −6); sign dropped (6, 3). |
| WE2 | Identifying a quadrant | Q(7, −2); is (0, −8) in a quadrant? | x > 0, y < 0, so **bottom right** (often called the fourth). x = 0, so (0, −8) is **on the y-axis**. |
| WE3 | Plotting | P(−3, −7) | 3 left, 7 down reaches (−3, −7), bottom left. Misconception: swapped (−7, −3). |
| WE4 | Translating a point | A(−6, 2) moved 5 right, 3 down | −6 + 5 = −1; 2 − 3 = −1, so **A′(−1, −1)**. Misconceptions: one axis only (−1, 2); moves swapped (−3, −3). |
| WE5 | Translating a shape, then reversing | A(1,1), B(4,1), C(1,3) moved 6 left, 2 down | **A′(−5,−1), B′(−2,−1), C′(−5,1)**. Side lengths are unchanged. Reverse: **6 right, 2 up**, which returns each vertex to its start. |

**No overlap with Pitch values.** A test enumerates `pitchSlotCandidates` for both starts. No worked-example position or (start, move) pair can be produced by the activity:
- every lesson position has a coordinate outside the activity's grids (corner 0–8, centre −5…5);
- every lesson translation has a component larger than `pitchMaxMove` (4).

D-10 is therefore not engaged.

## 4. Pitch integration

- **One link**, `pitch_coordinates`, from section `describe_reverse`, to the existing route `/math-studio/interactive-labs/applied-maths-studio/pitch-coordinates` (`pitchCoordinatesPath`). It is opened with `push`; `/math-studio` sits above the tab shell.
  - *GCSE-F1F correction:* LC-4.1 shipped `/math-studio/applied-maths-studio/pitch-coordinates`, which matches no route ("Page Not Found" on device, F1E D-1). Only the route string changed; the content hash moved from `6404b998…5e0e016` to `b3433403…1982195e`. See `docs/learning_architecture/GCSE_F1F_COORDINATES_ROUTE_REPAIR.md`.
- **Link text:** "Practice only: … It is not marked, nothing is saved, and it does not count as evidence for this lesson."
- **Wording.** The lesson says "the activity calls a point a spot" (D-7). The activity's "spot" terminology is untouched.
- **Activity unchanged.** The source and the claims and distinction guards are unmodified. The activity keeps its 8-task deck, route, contract v1.2 and navigation/accessibility.
  - The activity's guard files (Topic Capability Resolver, curriculum manifest, Studio registry, lab IDs, lab progress, Android manifest) still do not reference it.
  - The link lives only in lesson assets.
- **No writes.** The journey test opens the real activity from the lesson and returns with Back (`popOrGo`). The test asserts SharedPreferences is unchanged by the visit. There are no mastery or progress writes, and no evidence claim.

## 5. Production availability

`assets/config/lesson_availability.json`:

| Environment | Enabled lessons | Pending review allowed |
|---|---|---|
| development | `lc1_ks3_ratio_foundations`, `lc4_ks3_coordinates_translation` | yes |
| uat | `lc1_ks3_ratio_foundations`, `lc4_ks3_coordinates_translation` | yes |
| production | `[]` | no |

- `assets/lessons/approvals.json` still has no records.
- In production:
  - the KS3 Geometry & Measures Hub shows no lesson card;
  - cold deep links to the lesson, worked-examples and practice routes show "not available" and write nothing.

  Both are tested.
- `scripts/lesson_release_gate.py --env prod` passes: 0 lessons enabled for production, 0 approved.

**Journey (dev/UAT):** Topic Hub → Learn → (Pitch Coordinates, practice only) → Worked examples → Finish lesson → Learn.
- There is no enabled practice or assessment call to action.
- A direct link to `/practice` shows "This lesson has no questions yet…" and starts no session.

**Localisation.** Four new keys: `lessonObjectiveSupporting`, `lessonNoQuestionsYet`, `lessonHubCardReasonNoQuestions` and `lessonFinishLesson`.
- English is in `app_en.arb`.
- de-CH, fr-CH and it-CH drafts are marked **PENDING LINGUISTIC REVIEW**, with no Swiss approval.
- Required keys rise to de_CH 560, fr_CH 538 and it_CH 462 (1,560 pending). `required_keys.json`, its README and both Python gate tests were updated.
- The lesson content itself is en-GB only. Other locales show the existing English-content notice.

## 6. Test results

Results are filled from this sprint's runs.

| Check | Result |
|---|---|
| `flutter analyze` (whole project) | No issues |
| New `test/lesson_lc41_coordinates_content_test.dart` (loader, curriculum record, 5 worked-example arithmetic checks, Pitch-deck disjointness, spoken forms, link, availability, generic model rules) | 31/31 |
| New `test/lesson_lc41_coordinates_journey_test.dart` (real-router Hub → Learn → Pitch → Worked examples → Finish; direct practice; production denial ×3 plus Hub; de-CH notice; spoken semantics; 2.0× text portrait/landscape) | 10/10 |
| Existing Pitch Coordinates tests (8 files) | 156/156 |
| All lesson tests (Ratio and LC-1/LC-2 regressions included) | 385/385 (`test/lesson_*.dart`, including the 41 new tests) |
| Full selected suite (excludes the documented hanging `practice_screen_continue_learning_resume_test.dart`) | 3,723 passed, 0 failed (287 files, 4 batches) |
| `scripts/test_l10n_approval_gate.py` | 22/22 OK |
| `scripts/test_release_build_gate.py` | 42/42 OK |
| `scripts/lesson_release_gate.py --env prod` | PASS |

**Existing tests changed.** Pins were updated for the second lesson:
- availability: dev/UAT enabled set;
- Hub-card scope: two cells;
- index list.

Tests reading `lesson.practice` gained a `!` for the now-nullable field. **No distinction guard or claims guard was weakened or edited.**

## 7. Outstanding assessment contracts (before LC-4.2)

- **No questions exist.** The 37-item pool proposed in the blueprint is not written.
- **No answer formats.** `coordinate_pair`, `move_pair` and `plot_point` are not implemented; a test asserts they are absent. `signed_integer` exists only on the unmerged LC-3.1 branch.
- **Evidence policy v3 is unchanged.** No objective can reach any evidence state other than not assessed.
- **D-4: structure taxonomy. Needs educator and contract review.**
  - (a) Is translating a shape distinct from translating a point?
  - (b) Are finding the start and the inverse movement distinct?
  - (c) Should missing-vertex items be included?
- **D-8: whether a plotted answer counts as constructed (typed) for T2. Needs educator and contract review.**
- **D-9:** the base branch. LC-4.2 needs `signed_integer` and the LC-3.2 identity rules, so the LC-3.1/3.2 branch must merge first. When it does, this branch's generic teaching-only code must be reconciled with its equivalent (section 1).

## 8. Educator decisions

No educator decision has been made or recorded. Nothing here is approved. Required before any production enablement:
- **D-1:** KS3 placement of content that is statutory in Years 4–6, and whether KS3 objectives may map to KS2 statements (as `grid_basics` does).
- **D-3:** `grid_basics` as supporting (implemented as proposed).
- **D-4 and D-8:** as in section 7.
- **D-5:** move notation; words only are used now.
- **D-6:** quadrant numbering. Used only as "often called the fourth quadrant"; quadrants are named by signs.
- **Approval of the lesson text and the five worked examples.**
- **Swiss linguistic review** of the four draft keys.

## 9. Pixel / TalkBack requirements (not run)

No Pixel or ADB work was done. Before UAT sign-off, on a Pixel 6a with TalkBack:
1. **Hub.** In KS3 Geometry & Measures, the lesson card is announced with the "no questions yet" hint.
2. **Learn.**
   - The supporting-idea line is heard after the grid-basics objective.
   - The no-questions note is reachable.
   - There is no Practise button.
3. **Worked examples.**
   - Signed maths is spoken from the spoken forms: "negative 6, 3", "A dash is negative 1, negative 1".
   - It is never read as "minus" glyphs or "prime".
4. **Finish lesson** returns to Learn, which shows Completed.
5. **The Pitch Coordinates link** opens the activity. Back returns to the lesson, and the activity's own TalkBack behaviour is unchanged.
6. **2.0× and 1.3× system text**, portrait and landscape: no clipping, all controls reachable. Reduce Motion: no animation dependence.
7. **de-CH:** the English-content notice and the Swiss draft strings appear.

## 10. NO-GO status

**NO-GO** for production, and not educationally approved. Reasons:
- pending educational review;
- no questions or answer formats;
- D-1, D-3, D-4, D-5, D-6 and D-8 open;
- Swiss drafts pending;
- Pixel/TalkBack not run;
- LC-3.1 reconciliation pending.

Production stays disabled by configuration and by the release gate. The LC-4.0 blueprint remains PROPOSED.
