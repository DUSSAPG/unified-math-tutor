# LC-3.0 KS3 Algebra learning blueprint: equality, one-step and two-step equations

> **PROPOSED — NOT EDUCATIONALLY APPROVED.**
> This is a planning document. No lesson, question, structure or configuration has been written. Every objective, structure, example and label below is a proposal for an authorised educator to accept, change or reject. Algebra stays disabled in production.

| | |
|---|---|
| Baseline | `feature/math-intelligence-v2` at `cfa385c` (PR #13 merge; KS3 Ratio lesson integrated) |
| Inspected in | a clean, detached checkout of `cfa385c` |
| Proposed lesson | `lc3_ks3_linear_equations` (KS3, topic `algebra`) |
| Proposed assessment pack | `lc3_ks3_linear_equations_assessment` |
| Proposed structure registry | `ks3_algebra_structures.json` |
| Reuses | the LC-1 lesson architecture, evidence policy v3, the session composer, the LC-2R.E review-package method, and the LC-2 availability policy and lesson release gate |

**Summary.** The pathway fits the existing architecture with a small number of contract changes, chiefly **typed answers that may be zero or negative**, which the current typed-integer format rejects. Four of the five proposed objectives have at least three defensible reasoning structures. **"Inverse operations" does not**: this blueprint recommends teaching it without assessing it as a separate objective, rather than inventing structures or changing the threshold (decision D-3). The existing KS3 Algebra question bank and the Algebra Balance lab are useful for practice but cannot provide assessment evidence.

---

## 1. Curriculum alignment

### 1.1 Official curriculum language

The England National Curriculum programme of study for KS3 mathematics (Department for Education) includes these statements relevant to this pathway. **Quoted from memory of the published text: verify the exact wording against the current DfE document before educator review.**

| Strand | Statement |
|---|---|
| Algebra | "use and interpret algebraic notation", including "3y in place of y + y + y and 3 × y" and "brackets" |
| Algebra | "substitute numerical values into formulae and expressions, including scientific formulae" |
| Algebra | "understand and use the concepts and vocabulary of expressions, equations, inequalities, terms and factors" |
| Algebra | "use algebraic methods to solve linear equations in one variable (including all forms that require rearrangement)" |
| Number | "use the symbols =, ≠, <, >, ≤, ≥" |

The prerequisite KS2 (Year 6) algebra statements include "express missing number problems algebraically" and "use simple formulae".

The DfE publishes no identifiers for these statements, so this blueprint **does not invent DfE identifiers**.

### 1.2 App-internal curriculum identifiers (proposed)

As in the Ratio lesson, `curriculumObjectiveIdAuthority: app_internal`. These are identifiers for this app only:

| App-internal ID | Maps to (official language above) | Proposed coverage |
|---|---|---|
| `eng_nc.ks3.algebra.solve_linear_equations_one_variable` | "use algebraic methods to solve linear equations in one variable…" | `partial`: only forms solvable in one or two inverse steps, including one bracket form; no unknowns on both sides, no fractional or decimal solutions |
| `eng_nc.ks3.algebra.substitute_into_expressions` | "substitute numerical values into formulae and expressions…" | `partial`: linear expressions and simple formulae; no scientific formulae with units |
| `eng_nc.ks3.algebra.equation_vocabulary_and_equality` | "concepts and vocabulary of … equations" and the "=" symbol | `partial`: meaning of equality and of an equation's solution only |

### 1.3 Where it sits in the app today

`assets/config/curriculum_manifest.json` already has a KS3 Algebra cell:
- `topicId: algebra`, `stage: KS3`;
- subtopics `linear_equations_basic`, `algebra_simplify_substitute` and `sequences_linear`;
- Topic Drill and Quick Start `available`, from the `ks3` pack (4,921 tagged rows).

Adding the lesson to `assets/lessons/index.json` under (`algebra`, `KS3`) makes the Topic Hub show its lesson card through the availability policy, which happens in development and UAT only. No Hub code changes are needed.

---

## 2. Prerequisites

Proposed `prerequisites` entries (taught elsewhere; the lesson recaps them but does not assess them):

| Proposed ID | Existing topic | Why it is needed |
|---|---|---|
| `number.four_operations_integers` | `number_place_value` | Every inverse step is an add, subtract, multiply or divide. |
| `number.negative_numbers` | `number_place_value` | Solutions and constants can be negative (for example x + 9 = 4). |
| `number.order_of_operations` | `number_place_value` | Reading 3x + 5 as "multiply, then add" decides the undoing order. |
| `algebra.notation_basics` | `algebra` | 3x means 3 × x; x/4 means x ÷ 4. Recapped in the first section. |

**Out of scope for this lesson:** unknowns on both sides, fractional or decimal solutions, inequalities, forming equations from long word problems, and simultaneous equations.

---

## 3. Learning objectives (proposed)

| ID | Objective (learner-facing draft) | Assessed? |
|---|---|---|
| `ks3_algebra.equality` | I can explain that "=" means both sides have the same value, and keep an equation true. | Yes |
| `ks3_algebra.inverse_operations` | I can undo an operation, and undo two operations in the right order. | **Taught, not separately assessed** (D-3) |
| `ks3_algebra.one_step` | I can solve a one-step equation using the inverse operation. | Yes |
| `ks3_algebra.two_step` | I can solve a two-step equation by undoing the operations in reverse order. | Yes |
| `ks3_algebra.substitute_verify` | I can substitute a value into an expression, and check whether a value solves an equation. | Yes |

---

## 4. Lesson sequence

Five Learn sections in the existing format: heading, paragraphs, key point, optional studio link. All text is to be original, en-GB.

| # | Section id | Purpose | Key point (draft) |
|---|---|---|---|
| 0 | `notation` | Recap: 3x, x/4, x + 3; a letter stands for a number. Prerequisite recap, not assessed. | "3x means 3 lots of x." |
| 1 | `equality` | "=" is a balance between two sides, not "the answer comes next". Doing the same to both sides keeps it true. | "Whatever you do to one side, do to the other." |
| 2 | `inverse` | Each operation has an inverse. To undo two operations, undo the last one first. | "Undo in reverse order." |
| 3 | `one_step` | Solve x + a = b, x − a = b, a − x = b, ax = b and x/a = b with one inverse step; check by substituting. | "One inverse step, then check." |
| 4 | `two_step` | Solve ax + b = c, x/a + b = c and a(x + b) = c; explain why the order reverses. | "Undo the + or − first, then the × or ÷." (with a note on the bracket form) |
| 5 | `substitute_verify` | Substitute into expressions, including negative values; check a proposed solution; find the mistake in a wrong one. | "A solution makes both sides equal." |

**Algebra Balance** is linked from sections 1 and 4 as practice-only exploration (section 8).

---

## 5. Worked-example plan

Five original concepts. The numbers are **placeholders**: the final values are chosen in LC-3.1, and, as with the Ratio lesson, a test must reject any worked-example equation that also appears in the assessment pool (in either order of terms).

| # | Concept | Reasoning method demonstrated | Draft illustration | Explanation must show |
|---|---|---|---|---|
| WE1 | Relational equality | Compare both sides instead of calculating left to right | 17 + □ = 12 + 9 → □ = 4, not 29 or 21 | Why "17 + 12" is the trap; both sides equal 21 |
| WE2 | Undoing two operations | Build the expression forward, then undo in reverse order | "Think of a number, × 4, then − 3, gives 25": undo − 3, then ÷ 4 → 7 | The forward chain and the reverse chain side by side |
| WE3 | One-step with a negative solution | A single inverse step applied to both sides | x + 9 = 4 → x = −5; check −5 + 9 = 4 | That a negative answer is normal, and the check |
| WE4 | Two-step linear equation | Undo the constant, then the coefficient | 5x − 3 = 27 → 5x = 30 → x = 6; check | Why −3 is undone before ÷ 5 (order of operations) |
| WE5 | Verify and correct | Substitute to test a claimed solution, then locate the error | "Sam says 2x + 6 = 20 gives x = 13" → 2 × 13 + 6 = 32 ≠ 20 → the error was "divided before subtracting" → x = 7 | Substitution as a check, and naming the wrong step |

The bracket form a(x + b) = c is taught in section 4 but has no worked example, to keep five. An educator may prefer to swap it in for WE2, which overlaps section 2 (decision D-12).

---

## 6. Reasoning-structure inventory

A structure is a different **method**. Changing the numbers, context, representation, or order of terms (b + ax = c, or c = ax + b) does **not** make a new structure. This follows the existing registry rule ("representation never makes a new structure").

### `ks3_algebra.equality`

| Structure id | Method | MC | Typed | Notes |
|---|---|---|---|---|
| `equality.identify_true_statement` | Evaluate both sides of numeric statements and pick the true one | ✓ (choose 1 of 3–4) | ✗ | Distractors are statements true only under "= means the answer comes next" |
| `equality.missing_number_relational` | Make both sides equal: a + □ = b + c | ✓ | ✓ | Answers may be zero or negative (D-1) |
| `equality.preserving_operation` | Choose the change that keeps an equation true (the same operation to both sides) | ✓ | ✗ | Distractors change one side only, or change the sides differently |

3 structures, of which 1 can be typed. T1 (≥3) and T2 (≥1 typed) are met, but every typed recovery for this objective relies on a single structure. Educators should confirm this is acceptable.

### `ks3_algebra.inverse_operations`: does **not** meet the threshold

| Candidate | Assessment |
|---|---|
| Identify the inverse of one operation | Defensible (MC only). |
| Order of undoing two operations | Defensible (MC; typed as "the first step"). |
| Function machine run backwards | **Not a separate method:** a backward function machine *is* solving a one- or two-step equation, so it would double-count `one_step` and `two_step` evidence. |

Only two defensible structures, so T1 (≥3) cannot be met honestly. **No structure is invented to reach the threshold, and the threshold is not changed.** See D-3.

### `ks3_algebra.one_step`

| Structure id | Method | MC | Typed | Main misconception targets |
|---|---|---|---|---|
| `one_step.additive` | x ± a = b: add or subtract a on both sides | ✓ | ✓ | used the same operation instead of the inverse; sign error |
| `one_step.unknown_subtracted` | a − x = b: x = a − b (the unknown is taken away) | ✓ | ✓ | subtracted the wrong way (x = b − a); added (x = a + b) |
| `one_step.multiplicative` | ax = b: divide both sides by a | ✓ | ✓ | subtracted a (x = b − a); multiplied (x = ab) |
| `one_step.divisive` | x/a = b: multiply both sides by a | ✓ | ✓ | divided again (x = b/a, used only where it is a whole number) |

Whether "multiplicative" and "divisive" are separate methods is for the educator to decide, as scale-up versus scale-down was for Ratio (D-12). Without that split there are still 3: additive, unknown subtracted, and multiplicative or divisive.

### `ks3_algebra.two_step`

| Structure id | Method | MC | Typed | Main misconception targets |
|---|---|---|---|---|
| `two_step.coefficient_then_constant` | ax ± b = c: undo ± b, then ÷ a | ✓ | ✓ | undid in the wrong order ((c ÷ a) ∓ b); wrong inverse for b ((c ± b) ÷ a with the wrong sign); stopped after one step (c ∓ b) |
| `two_step.divided_then_constant` | x/a ± b = c: undo ± b, then × a | ✓ | ✓ | divided instead of multiplied; wrong order ((c × a) ∓ b) |
| `two_step.bracket` | a(x ± b) = c: ÷ a first (or expand), then undo ± b | ✓ | ✓ | divided only one term; expanded wrongly (ax ± b); undid b before dividing |
| *(candidate)* `two_step.negative_coefficient` | b − ax = c | ✓ | ✓ | **Educator to decide** whether this is a method or a harder variant of the first structure (D-12) |

### `ks3_algebra.substitute_verify`

| Structure id | Method | MC | Typed | Main misconception targets |
|---|---|---|---|---|
| `substitute.evaluate_linear` | Value of ax + b at x = n, including negative n | ✓ | ✓ | read 3x at x = 4 as 34; sign error with negative n; added before multiplying |
| `substitute.formula_two_variables` | Value of a simple formula, e.g. P = 2l + 2w | ✓ | ✓ | used one variable only; order of operations |
| `verify.test_candidates` | Which of several values solves the equation? (substitute each) | ✓ | ✗ | values produced by the typical solving errors |
| `verify.locate_error` | Which step of a worked solution is wrong? | ✓ | ✗ | each wrong step is a labelled misconception |

**Summary: 4 assessed objectives, 3–4 defensible structures each.** Inverse operations is flagged rather than padded.

---

## 7. Assessment-pool requirements

### 7.1 Size and balance (proposal)

| Objective | Structures | Variants per structure | Items |
|---|---|---|---|
| equality | 3 | 4 | 12 |
| one_step | 3–4 | 4 | 12–16 |
| two_step | 3 (+1 candidate) | 4–5 | 12–20 |
| substitute_verify | 4 | 3–4 | 12–16 |
| **Total** | | | **≈ 50–64** (comparable to Ratio's 62) |

Four variants per structure allow: 2 for the first sessions, plus fresh unseen variants for recovery and reassessment under v3 (a seen question never counts again). The LC-2R.B recovery-scenario tests should be re-run against the new pool to show no objective can run out of fresh questions before its threshold is reachable.

### 7.2 Per-item requirements (same as Ratio unless stated)

- Original wording; `provenance.authorship: original`, `sources: []`; stable ids `lc3_ks3_linear_equations_assessment.<objective>_<nn>`; item `contentVersion` starting at 1; `reviewStatus: pending_educational_review`.
- **Deterministic answer validation:** each item's `check` data names its kind and parameters, for example `{"kind": "solve_two_step", "form": "ax+b=c", "a": 5, "b": -3, "c": 27}`. A test recomputes the answer with exact rational arithmetic and rejects non-integer solutions (D-7).
- **Misconception distractors:** every wrong option names one label, and a test recomputes each labelled distractor from its formula (as the LC-2R.D label vocabulary test does). No "answer ± 1" filler. Proposed label vocabulary (closed list, to be fixed in LC-3.2): `equals_means_answer`, `changed_one_side_only`, `same_operation_not_inverse`, `undid_in_wrong_order`, `stopped_after_one_step`, `divided_one_term_only`, `subtracted_wrong_way`, `sign_error`, `multiplied_instead_of_divided`, `substituted_as_digits`, `negative_substitution_sign`, `added_before_multiplying`.
- **Typed items:** integer answers, possibly zero or negative (D-1). Equivalent forms (−5.0, −10/2) are marked correct, as under input contract 2.
- **Explanations:** every equation explanation ends with a substitution check, and every error-location item explains the wrong step.
- **Exposure keys** are built from `check` data, so the same equation reworded is still the same question.
- **Option order:** the existing seeded option shuffle and the answer-position balance test (C-2) apply.
- **Legacy bank:** no KS3 bank rows in the lesson's practice sessions (D-5).

---

## 8. Algebra Balance integration

### 8.1 What the lab is (as inspected)

| Question | Finding |
|---|---|
| Mathematical objectives reinforced | Equality as balance and doing the same to both sides (`equality`), and the two-step order "remove the constant, then divide" (`two_step`). |
| Equations supported | 8 fixed equations, all of the form ax + b = c with a ≥ 2, b ≠ 0 and positive whole-number solutions. **No one-step equations, no x/a, no brackets, no negative solutions.** |
| Interaction | Two fixed buttons, "Remove the constant" then "Divide to isolate x". Step 2 is disabled until step 1 is done, so a learner **cannot choose a wrong operation or a wrong order**. The lab demonstrates the method; it does not test a decision. |
| Event records | `InteractiveLabsProgressService` stores **counts only**: attempts and completions for the whole lab. No equation, answer, correctness, time or session is recorded. |
| Hints and reveals | Narration hints (inactivity, next step) play automatically at the guidance level. **They are not recorded.** There is no answer reveal. |
| Topic linkage | `labTopicIds: {algebra}`; the KS3 Algebra Hub already shows it. |

### 8.2 Recommendation

- **Practice-only.** It must not contribute to objective evidence: no `externalEvidence` mapping. It has no per-item records, no correctness, unrecorded help, and only the correct path is possible.
- Link it from Learn sections 1 and 4 as a `studioLinks` entry to `/math-studio/interactive-labs/algebra-balance`. The Hub already opens labs by pushing this root-level route, but Back behaviour from a lesson must be confirmed on a Pixel (the past cross-branch navigator-key crashes are the reason).
- **Do not modify the lab in LC-3.** If it ever becomes evidence, it needs its own contract first: per-equation ids, learner-chosen operations including wrong ones, recorded hints, and the exposure and assistance rules of v3.

---

## 9. Accessibility considerations

| Topic | Finding or requirement |
|---|---|
| **Typing a minus sign** | The lesson's typed field uses `TextInputType.numberWithOptions(decimal: true)` **without `signed: true`**. On many Android keyboards that layout has no minus key, so a learner could not type −5. Required for LC-3 (D-1). |
| Spoken maths | Equations must be read correctly by TalkBack: "3x" as "3 x", "−" as "minus" (use U+2212 with a semantic label, not a bare hyphen), "x/4" as "x divided by 4", "□" as "blank". Each equation needs an explicit semantics label, as Algebra Balance already provides (`labsAlgebraBalanceEquationLabel`). |
| Letter x versus times × | Never use "x" for multiplication in this lesson; use "×" or implied multiplication only. |
| Worked-example steps | One step per line, with the operation applied to both sides stated in words ("subtract 9 from both sides"), not only shown. |
| Existing contracts | Reuse the lesson accessibility tests: 2.0× text in landscape without overflow, 48 dp targets, headings announced, Reduce Motion, and the English-content notice for Swiss locales. |
| Error messages | "Type a whole number" is ambiguous for negative answers. Algebra needs copy such as "Type a number, for example −3", which is a new string (and a Swiss draft; section 10). |

---

## 10. Content and rights governance

| Requirement | Rule for LC-3 |
|---|---|
| Original content | All teaching text, worked examples, questions, distractors and explanations written for this app. No textbook, worksheet, exam-board or website questions or explanations, and no book processing. `provenance.authorship: original`, `sources: []`, with a note saying so. |
| Existing KS3 bank | **Not used** in the lesson or the assessment. Its algebra rows are labelled `existing_licensed_bank` by the manifest generator, but there is no rights record; the same unresolved question as C-6 applies. Topic Drill stays as it is. |
| Stable ids | Lesson, pack, objective, structure, worked-example and item ids are fixed once reviewed; never reused for different content. |
| Content versions | Lesson and pack `contentVersion` start at 1. A change to a prompt a learner answers bumps the item version (LC-2R.D rule). The explanation-only rule waits on the educator's Ratio decision. |
| Review package | An LC-3 equivalent of LC-2R.E: lesson export, question register, review form and manifest, with the same `contentHash` definition, so `scripts/lesson_release_gate.py` works unchanged. |
| Educator approval | Only a real review by an authorised educator, signed against the content hash, may produce a record in `assets/lessons/approvals.json`. Never fabricated; never inferred from `reviewStatus`. |
| Swiss localisation | Lesson and pack text are en-GB only (the existing English notice shows for de/fr/it-CH). Any new interface string, such as the signed-number hint, is added to all ARB files as a **PENDING LINGUISTIC REVIEW** draft. That requires updating `required_keys.json`, the untranslated inventory (to version 2) and both gate-test pins in the same change. |
| Production gating | `assets/config/lesson_availability.json`: add the Algebra lesson to `development` and `uat` only. `production.enabledLessons` stays `[]`. The release gate already blocks any enabled lesson without a valid approval. |

---

## 11. Required contract decisions

| # | Decision | Recommendation |
|---|---|---|
| **D-1** | **Signed typed answers.** The `integer` answer format requires a positive answer (the pack binder rejects ≤ 0), and the typed field has no minus key. Options: (a) a new answer format `signed_integer` with its own validation; (b) a per-pack flag allowing zero and negatives. Either way, add `signed: true` keyboards and a new signed-number hint string. | (a): a new format keeps Ratio's "positive whole number" contract untouched and is explicit in the data. Needs engineering approval as a contract change, plus the copy. |
| D-2 | **Representations.** The closed list (`bare_symbolic`, `text_context`, `ratio_table`, `bar_model`, `diagram`, `counters_visual`) has nothing for a balance or function machine. | Add `balance_model` and `function_machine` as representations (never structures). |
| **D-3** | **Inverse operations objective** has only 2 defensible structures, so the v3 threshold (3 structures) is unsuitable. Options: (a) teach it but do not assess it as an objective; (b) merge it into `two_step`; (c) a per-objective threshold, which is an evidence-policy change needing explicit approval. | (a). No invented structures; no threshold change. |
| D-4 | Equality has only one typed-suitable structure. | Accept, with educator confirmation. |
| D-5 | Legacy KS3 bank rows in lesson practice: single structure, mechanical ± 1 distractors, no explanations, unresolved rights. | None in the Algebra lesson. |
| D-6 | Algebra Balance as evidence. | Practice-only studio link; no evidence mapping. |
| D-7 | Fractional or decimal solutions (x = 7/2). | Out of scope for LC-3: whole-number solutions only, enforced by a test. |
| D-8 | Notation: minus sign, multiplication sign, spoken labels. | U+2212 with semantics labels; never "x" for times. |
| D-9 | Ratio-specific code in the practice screen (`RatioFoundationsProgressService` reads, the "Ratio Foundations excluded" note). | Confirm it is inert for a lesson with no `externalEvidence`; generalise only if a test shows otherwise. |
| D-10 | Availability: development and UAT only. | Yes; production stays `[]`. |
| D-11 | Unknowns on both sides. | Out of scope; a later lesson. |
| D-12 | Educator method calls: multiplicative vs divisive one-step; bracket form as two-step; negative coefficient; WE2 vs a bracket worked example. | Educator to decide before LC-3.2 content is written. |

---

## 12. Recommended LC-3.1 implementation scope

Follow the Ratio order (lesson first, assessment second), each step building and testing before the next:

**LC-3.1: lesson and contracts (no assessment questions yet)**
1. The D-1 signed-integer answer contract: model, marker, `signed: true` keyboard, the new hint string as a Swiss draft (with the inventory and pins updated), and tests. Ratio behaviour stays unchanged, proven by its existing tests.
2. The D-2 representations.
3. Lesson structure and en-GB text: objectives, prerequisites, the 6 sections, 5 worked examples with semantics labels, and the Algebra Balance studio link.
4. Index entry and availability configuration for development and UAT only, with a test that production stays `[]` and the release gate still passes with nothing enabled.
5. Tests mirroring LC-1: content correctness (every worked example recomputed), accessibility, journey navigation (including Back from the lab), Hub card scope (algebra@KS3 shown only where enabled), and Ratio regressions.

**LC-3.2: structure registry and assessment pack**, after the educator decisions D-3 and D-12: the registry, about 50–64 original items, the label vocabulary, and the recovery-scenario and balance tests.

**LC-3.3: review package and educator review**, as LC-2R.E. Production stays disabled until a valid approval exists.

**Not in LC-3:** Algebra Balance changes, KS3 bank changes, Topic Drill changes, equations with unknowns on both sides, fractional solutions, production enablement, Pixel work (until a build exists), and any book or model-assisted content.
