# LC-3.1 KS3 Algebra learning foundation

> **EDUCATIONAL ACCEPTANCE: NO-GO.** All lesson content is `pending_educational_review`. No educator has reviewed it and no approval exists or has been fabricated.
> **PUBLIC RELEASE: NO-GO.** Production enables no lesson (`production.enabledLessons: []`). The Algebra lesson is visible in development and UAT builds only.

| | |
|---|---|
| Sprint | LC-3.1: engineering authorisation only |
| Baseline | `origin/feature/math-intelligence-v2` @ `cfa385c` (PR #13 merge) |
| Branch | `feat/lc31-ks3-algebra-foundation` (local only: not pushed, no PR) |
| Blueprint | `docs/content/LC30_KS3_ALGEBRA_BLUEPRINT.md`, copied byte-for-byte from the LC-3.0 checkout. Its status is unchanged: **PROPOSED — NOT EDUCATIONALLY APPROVED** |
| Protected checkout | `unified_math_tutor` @ `5f49c50`, 24 pending changes, fingerprint `6ffe17451c970287`: not modified |

## 1. What LC-3.1 delivers

1. **A signed whole-number answer type** (`signed_integer`, decision D-1). It accepts positive numbers, negative numbers and zero. It is additive: Ratio's positive-only `integer` type and its marking are unchanged.
2. **Two new representations** (`balance_model`, `function_machine`, decision D-2) in a versioned representation registry.
3. **One original KS3 Algebra lesson** (`lc3_ks3_linear_equations`): six Learn sections and five worked examples. Inverse operations is taught as a supporting idea (D-3).
4. **A practice-only link to Algebra Balance**, from two sections (D-6).
5. **Learner access** through the existing lesson routes, Topic Hub and availability policy: development and UAT only (D-10).

**Not in LC-3.1:**
- no Algebra assessment questions, structure registry or assessment pack;
- no use of the 1,780-question KS3 Algebra bank;
- no change to Algebra Balance or its stored results;
- no production enablement and no approvals.

## 2. Identifiers

| Kind | Identifier |
|---|---|
| Lesson | `lc3_ks3_linear_equations` (content version 1, schema 1) |
| Topic and stage | `algebra`, `KS3` |
| Structure asset | `assets/lessons/lc3_ks3_linear_equations.json` |
| Text asset (en-GB) | `assets/lessons/lc3_ks3_linear_equations.en-GB.json` |
| Assessment pack | none (index entry has no `assessment`) |
| Content hash | `c0fe3373ec6bab2b14b6cdc8c79f645540e9f6ccbdc563b1014fd154a1e49f6b` (the LC-2R.E canonical definition; Dart and Python agree, pinned by a test) |

### Objectives

| Objective | Role | Curriculum objective (app-internal) |
|---|---|---|
| `ks3_algebra.equality` | assessed (in LC-3.2) | `eng_nc.ks3.algebra.equation_vocabulary_and_equality` |
| `ks3_algebra.inverse_operations` | **supporting**: taught, never assessed on its own | `eng_nc.ks3.algebra.solve_linear_equations_one_variable` |
| `ks3_algebra.one_step` | assessed (in LC-3.2) | `eng_nc.ks3.algebra.solve_linear_equations_one_variable` |
| `ks3_algebra.two_step` | assessed (in LC-3.2) | `eng_nc.ks3.algebra.solve_linear_equations_one_variable` |
| `ks3_algebra.substitute_verify` | assessed (in LC-3.2) | `eng_nc.ks3.algebra.substitute_into_expressions` |

"Assessed" is the objective's role. In LC-3.1 **no objective has any questions**, so the app shows every objective as not assessed.

Sections: `notation` (prerequisite recap), `equality`, `inverse`, `one_step`, `two_step`, `substitute_verify`.

## 3. Curriculum alignment and limitations

`curriculumObjectiveIdAuthority: app_internal`. These are this app's identifiers, **not DfE identifiers**; the DfE publishes none. Coverage is **`partial`** for all three curriculum objectives:

| Curriculum objective | What the lesson teaches | Not taught |
|---|---|---|
| equation vocabulary and equality | "=" as "is the same as"; balanced operations keep an equation true | Inequalities, ≠ beyond one check line, terms and factors vocabulary |
| solve linear equations in one variable | x + a = b, x − a = b, ax = b, x ÷ a = b; ax + b = c, x ÷ a + b = c; a(x + b) = c (section text only) | Unknowns on both sides (D-11), negative coefficients such as a − x = b (open, D-12), fractional or decimal solutions (D-7), forming equations from word problems |
| substitute into expressions | Linear expressions, including negative values with brackets; checking a solution | Scientific formulae, units, powers |

**Caveat carried from LC-3.0:** the programme-of-study wording in the blueprint was quoted from memory. It must be checked against the published DfE document before educator review.

## 4. The five worked examples

All original, en-GB, verified by `test/lesson_lc31_algebra_content_test.dart`, which recomputes each one from its `check` data:

| Id | Concept | Problem | Solution | Representation |
|---|---|---|---|---|
| `we1_relational_equality` | Relational equality | 17 + □ = 12 + 9 (traps 29 and 21 explained) | □ = 4 (positive) | `balance_model` |
| `we2_undo_two_operations` | Undoing two operations | × 4, then − 3, gives 25 | 7 (positive) | `function_machine` |
| `we3_one_step_negative` | One step, negative solution | x + 9 = 4 | x = −5 (**negative**) | `bare_symbolic` |
| `we4_two_step` | Two-step equation | 5x − 3 = 27 | x = 6 (positive) | `bare_symbolic` |
| `we5_verify_and_correct` | Verify a claim and correct it | Sam: 4x + 8 = 8 gives x = −6 (divided only some terms by 4) | x = 0 (**zero**) | `bare_symbolic` |

The tests also check that:
- equality is taught as doing the same thing to both sides;
- no text uses "move it across", "change the sign", "swap sides" or similar shortcuts;
- every minus sign is U+2212, never a hyphen;
- the letter x is never used as a times sign;
- every working line containing maths has a spoken form, written in words.

## 5. Signed-answer contract (D-1)

| Rule | Behaviour |
|---|---|
| Format | `signed_integer`, a new value of the closed `format` list. `integer` still requires a positive answer (the binder still rejects 0 and negatives). |
| Binder | `answer.value` must be an `int` of at most 9 digits; zero and negatives allowed. No currency and no unit words. An optional `check.variable` (one lower-case letter) lets a learner type `x = −5`. |
| Minus signs | A leading hyphen-minus (U+002D) or mathematical minus (U+2212) is accepted. So are the dashes some keyboards and autocorrect substitute: U+2012, U+2013, U+FE63 and U+FF0D. The em dash is not a minus sign. Only a sign position is affected. |
| Correct | The value equals the answer exactly. `−5`, `-5`, `– 5` are plain; `−10/2` and `-5.0` are correct with detail `equivalent_form`. `-0` is 0. |
| Incorrect (an attempt) | Any other readable number is marked, recorded and can later count. Detail `opposite_sign` (right size, wrong sign; new, additive), `non_integer`, or none. |
| Not marked, not recorded | Empty input (`empty`). Unreadable input (`invalid`): letters, two signs, a trailing or lone minus, units, currency, a comma decimal, division by zero, or 10+ digits. The learner sees an explanation and may retry. |
| Input contract | Still version 2 (records carry `inputContractVersion: 2`). The stored detail vocabulary only gains `opposite_sign`. Historic records are read unchanged. |
| Ratio | Unchanged: `markIntegerAnswer`, `markRatioAnswer`, the keyboard and the copy for `integer` and `ratio` items. The Ratio content hash is still `e9c87a2b…`, and the LC-2R.E verifier still passes 1,762 checks. |

## 6. Input and accessibility behaviour

- **Keyboard:** `TextInputType.numberWithOptions(decimal: true, signed: true)` for signed items. Ratio's `integer` items keep `numberWithOptions(decimal: true)`.
- **Sign button:** an accessible entry path that does not depend on the keyboard. It sits under every signed field and is at least 48 dp. "Make negative" inserts U+2212, which screen readers announce as "minus"; once the answer is negative the button reads "Make positive" and removes the sign. The label always says what the next press does.
- **Copy:** new UK-English strings. The helper is "Type a whole number. It can be negative, for example −3, or 0." The error names the minus sign.
- **Spoken maths:** worked examples may give `problemSpoken`, `workingSpoken` and `answerSpoken` text. The screen announces it instead of the symbols ("Solve 5 x minus 3 equals 27."). Values are spoken as "negative 5" and operations as "minus".
- **Supporting objective:** listed with the line "Supporting idea: taught here, not assessed on its own."
- **No questions yet:** the Learn screen says "This lesson has no questions yet, so none of its objectives are assessed…" and has no Practise button. Worked examples end with "Finish lesson" (back to the lesson), not "Finish lesson and practise". The Hub card reads "Explanations and worked examples (no questions yet)".
- **Large text:** the lesson, the worked examples and the signed field are tested at 2.0× text, portrait and landscape: no overflow, and targets of 48 dp or more.
- **Swiss locales:** the existing "This lesson is currently only available in English" notice shows for de-CH.

### Localisation

Eight new interface keys:
- `lessonTypedSignedIntegerHint`
- `lessonTypedInvalidSignedInteger`
- `lessonTypedMakeNegative`
- `lessonTypedMakePositive`
- `lessonObjectiveSupporting`
- `lessonNoQuestionsYet`
- `lessonHubCardReasonNoQuestions`
- `lessonFinishLesson`

How they were added:
- en template (`app_en.arb`), plus de-CH, fr-CH and it-CH drafts, each marked **PENDING LINGUISTIC REVIEW** ("LC-3.1 draft translation"). **No Swiss translation is approved.**
- `docs/l10n_approvals/required_keys.json` lists the new keys. Pending counts are de-CH 564, fr-CH 542 and it-CH 466 (1,572, +8 per locale), and both gate-test pins were updated.
- The untranslated inventory is unchanged at 66/67/67: every new key has a Swiss draft, so nothing new is missing.

## 7. Representation registry (D-2)

`lessonItemRepresentationsVersion = 2`:
- **Version 1:** the six Ratio values.
- **Version 2:** version 1 plus `balance_model` and `function_machine`. Additive only.

A structure registry declares `representationsVersion` (absent means 1) and is validated against exactly that list. The Ratio registry is unchanged, still validates as version 1, and every Ratio item still uses a version-1 value. Worked examples may now carry a `representation`, validated against the current list.

## 8. Model changes (all additive)

| Change | Effect on existing content |
|---|---|
| `Lesson.practice` is optional (`LessonPracticeSet?`); `Lesson.hasQuestions` | Ratio always has it; every call site is null-safe. A lesson without practice may not carry practice text. |
| `LessonObjective.role` (`assessed` default, `supporting`) | Ratio objectives have no role, so they are `assessed`. The pack binder rejects any item on a supporting objective. |
| `WorkedExample.representation`, `problemSpoken`, `answerSpoken`; `WorkedExampleStep.workingSpoken` | Optional; Ratio has none and renders as before. |
| Studio links may carry `"evidence": "practice_only"` | Data marker only. Nothing reads lab results as lesson evidence. |

## 9. Algebra Balance relationship (D-6)

- Two practice-only studio links (`algebra_balance_equality`, `algebra_balance_two_step`). Both go to the existing `/math-studio/interactive-labs/algebra-balance` route, the same one the Hub uses (`TopicCapabilityResolver.labRoutes`).
- The link text begins "Practice only:" and says it does not count towards progress.
- **No evidence mapping:** the lesson has no pack and no `externalEvidence`. A test records the lesson as viewed and completed plus a recorded Algebra Balance completion; every objective is still "not assessed".
- **The lab is unchanged:** same equations, buttons, narration and `InteractiveLabsProgressService` records.
- Back from the lab to the lesson is tested on a stand-in route. **It still needs Pixel confirmation**, as the blueprint required.

## 10. Learner access

- `assets/config/lesson_availability.json`:
  - development: `["lc1_ks3_ratio_foundations", "lc3_ks3_linear_equations"]`, pending review allowed;
  - uat: the same;
  - production: `[]`, `allowPendingReview: false`.
- `assets/lessons/approvals.json`: `records: []` (unchanged).
- Production: the KS3 Algebra Hub shows no lesson card. The lesson, worked-examples and practice routes, when reached directly, show "not available" and record nothing (tested).
- The practice route for this lesson also fails closed in development: it states that there are no questions yet and never starts or records a session.
- `scripts/lesson_release_gate.py --env prod`: "lessons enabled for production: 0", "RESULT: PASS". For a future approval, the content identity requires scopes `lesson` and `worked_examples`.

## 11. Test results

| Suite | Result |
|---|---|
| `flutter analyze` | No issues |
| New `test/lesson_lc31_signed_input_test.dart` | 27 passed |
| New `test/lesson_lc31_signed_input_widget_test.dart` | 9 passed |
| New `test/lesson_lc31_algebra_content_test.dart` | 26 passed |
| New `test/lesson_lc31_algebra_journey_test.dart` | 15 passed |
| Full selected Flutter suite (all `test/**`, excluding the documented hanging `practice_screen_continue_learning_resume_test.dart`) | **3,759 passed, 0 failed** (289 files in 4 batches: 877 + 939 + 1,084 + 859). The first run of batch 2 found 5 failures: 3 deliberate scope pins that named only the Ratio lesson (updated to name both lessons) and 2 test string literals altered by a mechanical `practice!` edit (restored); that batch was rerun green |
| `scripts/test_l10n_approval_gate.py` | 22 passed |
| `scripts/test_release_build_gate.py` | 42 passed (untranslated inventory still matches; pending pin 1,572) |
| `scripts/lesson_release_gate.py --env prod` | PASS (0 enabled, 0 approved) |
| `docs/content/review/verify_lc2re_pack.py` | PASS (1,762 checks; Ratio hash unchanged) |

No Pixel, ADB or device run (out of scope).

## 12. Remaining decisions for the educator (D-12 and related)

| # | Decision | LC-3.1 position |
|---|---|---|
| D-12a | Are ax = b and x ÷ a = b different methods (structures) or one? | Both taught in `one_step`; no structure registry yet. |
| D-12b | Does a(x + b) = c count as a two-step equation for assessment? | Taught in section `two_step` text only; no worked example. |
| D-12c | Negative coefficients and b − ax = c / a − x = b: include, and where? | Not taught in LC-3.1 (removed from the blueprint's section 3 list until decided). |
| D-12d | WE2 (function machine) or a bracket worked example? | WE2 kept, as the blueprint proposed. |
| D-4 | Equality has one typed-suitable structure. | Still open; affects LC-3.2 only. |
| D-8 | Spoken forms: "negative 5" for values, "minus" for subtraction, "box" for □. | Implemented as a proposal; confirm. |
| — | Programme-of-study wording (section 3 caveat). | Verify against the published DfE text. |
| — | Swiss wording of the 8 new keys. | Drafts pending linguistic review. |

## 13. LC-3.2 dependencies

1. The educator's decisions on D-3 (confirm supporting-only), D-4 and D-12a to D-12c, which fix the structure taxonomy.
2. `assets/lessons/ks3_algebra_structures.json`, declaring `representationsVersion: 2`.
3. An original assessment pack `lc3_ks3_linear_equations_assessment` (about 50–64 items) using `signed_integer` for typed answers, with a test that no item repeats a worked-example equation.
4. The misconception-label vocabulary for algebra (for example the sign slip, now detectable as `opposite_sign`, and divide-before-subtract).
5. A check that the Ratio-specific practice-screen code (D-9) is inert for a pack without `externalEvidence`.
6. Pixel and TalkBack acceptance of:
   - the signed field (minus key availability, the sign button, the spoken "minus");
   - the spoken worked examples;
   - Back from Algebra Balance.
7. An LC-3.3 review package (LC-2R.E equivalent). Once the pack exists, the content hash above changes.

## 14. Status

- **Engineering:** implemented and verified locally (section 11). One local commit; not pushed, no PR.
- **EDUCATIONAL ACCEPTANCE: NO-GO.** Pending human educator review; no approval record.
- **PUBLIC RELEASE: NO-GO.** Production enables no lesson. The production build also remains blocked by the pending Swiss translations (1,572 pending, 0 approved) and the missing-translation inventory (66/67/67).
