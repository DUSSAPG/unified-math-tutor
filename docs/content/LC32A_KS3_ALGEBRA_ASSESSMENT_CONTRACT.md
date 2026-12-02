# LC-3.2A KS3 Algebra assessment contract

**Status: PROPOSED — NOT EDUCATIONALLY APPROVED.**

This is a planning document. It does not change the app, add a pack, or approve any content. It proposes how the KS3 Algebra lesson `lc3_ks3_linear_equations` (LC-3.1, commit `66bba04`) could be assessed under evidence policy 3. Every structure and pool decision below waits on a named educator decision (section 10).

| | |
|---|---|
| Baseline | `feat/lc31-ks3-algebra-foundation` at `66bba04` (worktree `unified_math_tutor_lc31_algebra`) |
| Lesson content hash | `c0fe3373ec6bab2b14b6cdc8c79f645540e9f6ccbdc563b1014fd154a1e49f6b` (unchanged by this document) |
| Evidence policy | `LessonEvidencePolicy3` (version 3), **not modified** |
| Inputs | LC-3.0 blueprint, LC-3.1 report, lesson JSON, v3 engine and composer source, Ratio pack `lc2_ks3_ratio_assessment` as precedent, the two official DfE programme-of-study PDFs |
| Not used | The existing KS3 practice bank (4,921 tagged rows), any source book, any model inference |

**The main finding:** with only the content the lesson teaches today, every assessed objective can reach policy 3's thresholds (3 structures, at least 1 typed) without an exception. That holds only if the educator makes two calls (D-12a, D-12b) in the direction proposed here. Two blueprint structures (`a − x = b` and two-variable formulae) are **not taught** by the LC-3.1 lesson, so this contract leaves them out of the pool rather than assessing untaught content.

---

## 1. Verified curriculum scope

### 1.1 Sources (read in full for this task)

| Source | Reference | Pages used |
|---|---|---|
| Mathematics programmes of study: key stage 3, National curriculum in England (September 2013) | DFE-00179-2013. Publication page: https://www.gov.uk/government/publications/national-curriculum-in-england-mathematics-programmes-of-study (published 11 September 2013, updated 28 September 2021). PDF: https://assets.publishing.service.gov.uk/media/5a7c1408e5274a1f5cc75a68/SECONDARY_national_curriculum_-_Mathematics.pdf | 3, 4, 5, 6 |
| Mathematics programmes of study: key stages 1 and 2 (September 2013) | DFE-00180-2013. PDF: https://assets.publishing.service.gov.uk/media/5a7da548ed915d2ac884cb07/PRIMARY_national_curriculum_-_Mathematics_220714.pdf | 43 (Year 6) |

The DfE publishes **no statement-level identifiers**. DFE-00179-2013 and DFE-00180-2013 are document references only. Every identifier below starting `eng_nc.` is **app-internal** (`curriculumObjectiveIdAuthority: app_internal`), as in the Ratio lesson.

### 1.2 Statutory wording relied on (verbatim)

**KS3 Subject content, Algebra (page 6).** "Pupils should be taught to:"

- A1: "use and interpret algebraic notation, including: ab in place of a × b; 3y in place of y + y + y and 3 × y; a² in place of a × a, a³ in place of a × a × a; a²b in place of a × a × b; a/b in place of a ÷ b; coefficients written as fractions rather than as decimals; brackets"
- A2: "substitute numerical values into formulae and expressions, including scientific formulae"
- A3: "understand and use the concepts and vocabulary of expressions, equations, inequalities, terms and factors"
- A7: "use algebraic methods to solve linear equations in one variable (including all forms that require rearrangement)"

**KS3 Subject content, Number (page 5):**

- N1: "order positive and negative integers, decimals and fractions; use the number line as a model for ordering of the real numbers; use the symbols =, ≠, <, >, ≤, ≥"
- N3: "use the four operations, including formal written methods, applied to integers, decimals, proper and improper fractions, and mixed numbers, all both positive and negative"
- N4: "use conventional notation for the priority of operations, including brackets, powers, roots and reciprocals"
- N5: "recognise and use relationships between operations including inverse operations"

**KS3 Working mathematically (page 4):**

- "use algebra to generalise the structure of arithmetic, including to formulate mathematical relationships"
- "substitute values in expressions, rearrange and simplify expressions, and solve equations"
- "move freely between different numerical, algebraic, graphical and diagrammatic representations [for example, equivalent fractions, fractions and decimals, and equations and graphs]"

**Page 3:** "Schools are not required by law to teach the example content in [square brackets] or the content indicated as being 'non-statutory'."

**Year 6 statutory requirements (KS1-2, page 43).** These are prerequisites only and are not assessed.
- Algebra: "use simple formulae"; "express missing number problems algebraically".
- Number: "use negative numbers in context, and calculate intervals across zero"; "use their knowledge of the order of operations to carry out calculations involving the four operations".

The A/N labels above are this document's own shorthand. They are not DfE numbering.

### 1.3 Mapping to app-internal IDs and coverage

| Lesson objective | App-internal curriculum ID (in the lesson JSON) | Statutory wording | Coverage in this contract |
|---|---|---|---|
| `ks3_algebra.equality` | `eng_nc.ks3.algebra.equation_vocabulary_and_equality` | A3 ("equations"); the "=" symbol is in N1 (Number), not Algebra | **Partial.** Only the meaning of "=" as equal value and keeping an equation true. No ≠, inequalities, terms or factors. |
| `ks3_algebra.one_step` | `eng_nc.ks3.algebra.solve_linear_equations_one_variable` | A7 | **Partial.** x ± a = b, ax = b, x ÷ a = b. Whole-number solutions only. |
| `ks3_algebra.two_step` | same as above | A7 | **Partial.** ax ± b = c, x ÷ a ± b = c, a(x ± b) = c. A7 says "all forms that require rearrangement", and most of those are out of scope (see below). |
| `ks3_algebra.substitute_verify` | `eng_nc.ks3.algebra.substitute_into_expressions` | A2, plus the WM statement "substitute values in expressions … and solve equations" | **Partial.** Substitution into a linear expression in one letter, including negative values, and checking a solution. **No formulae** with two or more letters, and no scientific formulae. |
| `ks3_algebra.inverse_operations` (supporting) | `eng_nc.ks3.algebra.solve_linear_equations_one_variable` | **N5**, which is a statutory statement in its own right, in Number | Taught, not assessed (D-3). |

**Verified finding 1, inverse operations.** Inverse operations has its own statutory KS3 statement (N5, Number). It is not just a sub-skill of A7. This does not change the D-3 recommendation (supporting, not assessed). It does give the educator an alternative mapping: give the supporting objective its own app-internal ID, `eng_nc.ks3.number.inverse_operation_relationships`. That would be a lesson-data change, so it is left as decision D-13.

**Verified finding 2, division notation.** A1 makes "a/b in place of a ÷ b" statutory. The lesson currently writes division only as `x ÷ 5` and says so explicitly. The pool must match the lesson, so items use ÷ only. Fraction notation for division therefore stays **untaught and unassessed**, and coverage of A1 is recorded as not claimed (D-14).

**Verified finding 3, coverage is partial.** A7's "(including all forms that require rearrangement)" confirms that this lesson covers only part of it.

### 1.4 Explicitly out of scope for the LC-3.2 pool

| Out of scope | Why |
|---|---|
| Unknowns on both sides (3x + 2 = x + 10) | Not taught (D-11) |
| `a − x = b`, `b − ax = c`, any negative coefficient of x | **Not taught in LC-3.1** (D-12c was left open, and the lesson text has none) |
| Fractional or decimal solutions | D-7: whole-number solutions only |
| Fraction notation for division (x/4) | Not taught (finding 2, D-14) |
| Formulae in two or more letters (P = 2l + 2w) | **Not taught in LC-3.1** (the substitute section uses one letter only) |
| Powers, a², simplification, expanding, factorising | A1/A4: a different lesson |
| Forming equations from long word problems | Not taught |
| Inequalities, ≠ | Not taught |

---

## 2. Objective definitions (assessment view)

An objective is **assessed** only on what its lesson section and worked examples teach.

| Objective | Learner can… (assessed) | Taught by | Not assessed here |
|---|---|---|---|
| `ks3_algebra.equality` | Decide whether a numeric statement is true by comparing the values of both sides. Find a missing number that makes both sides equal (relational, not "answer next"). Choose the change that keeps an equation true. | section `equality`, WE1 | Inequalities, ≠ |
| `ks3_algebra.one_step` | Solve x + a = b, x − a = b, ax = b and x ÷ a = b with one inverse operation applied to both sides. Solutions may be negative or zero. | section `one_step`, WE3 | a − x = b; negative coefficients |
| `ks3_algebra.two_step` | Solve ax ± b = c, x ÷ a ± b = c and a(x ± b) = c by undoing the operations in reverse order. | section `two_step`, WE2 (function machine), WE4 | b − ax = c; unknowns on both sides |
| `ks3_algebra.substitute_verify` | Evaluate a linear expression in one letter at a given value, including a negative value. Decide which candidate solves an equation by substituting. Find the wrong step in a worked solution. | section `substitute_verify`, WE5 | Multi-letter formulae, scientific formulae |
| `ks3_algebra.inverse_operations` | Supporting: taught, used inside one- and two-step items, never an objective of its own. | section `inverse` | Everything as an objective |

---

## 3. Reasoning-structure registry proposal

### 3.1 Rules (same as Ratio's registry)

- **A structure is a method.** These never make a new structure:
  - different numbers, context, letter or representation (`bare_symbolic`, `text_context`, `balance_model`, `function_machine`);
  - term order (b + ax = c) or swapped sides (c = ax + b);
  - difficulty;
  - response format (MC or typed).
- **Equation form is not automatically a method.** Two forms are separate structures only when the *inverse step* or its *order* differs. That is a matter for the educator to judge (D-12a, D-12b).
- **No structure is invented to reach the threshold.** Where an objective would fall short, the shortfall is reported (section 4).
- **Registry file:** proposed `assets/lessons/ks3_algebra_structures.json`, with `registryVersion: 1` and `representationsVersion: 2`, `reviewStatus: pending_educational_review`. Its shape is the same as `ks3_ratio_structures.json`: `structureId`, `objectiveId`, `method`, `requiredSteps`, `notTheSameAs`.

### 3.2 Proposed structures

**`ks3_algebra.equality`: 3 structures, 1 of them typed-capable**

| Structure id | Method | Forms / surface | MC | Typed | `notTheSameAs` |
|---|---|---|---|---|---|
| `ks3_algebra.equality.true_statement` | Work out both sides of numeric statements and pick the true one | a + b = c + d, a × b = c − d, statements written with the result on the left | ✓ | ✗ | `missing_number_relational` |
| `ks3_algebra.equality.missing_number_relational` | Find the value of □ that makes both sides equal (a + □ = b + c, a − □ = b + c, □ + a = b × c) | `bare_symbolic`, `balance_model` | ✓ | ✓ (`signed_integer`, no variable prefix) | `one_step.additive` (□ is a number, not an unknown solved by inverse steps; see the note below) |
| `ks3_algebra.equality.preserving_change` | Choose the change that keeps an equation true (the same operation on both sides) | "x + 4 = 10. Which change keeps it true?" | ✓ | ✗ | (none) |

*Overlap note.* `missing_number_relational` and `one_step.additive` have the same arithmetic under the hood. They are kept apart because the lesson teaches them as different ideas: WE1 asks for relational comparison of two expressions, while `one_step` asks for an inverse step with a letter. Items must keep that difference. Every relational item has an expression on **both** sides (never □ + a = b), so the learner has to evaluate a side before the missing number is defined. The educator confirms this (D-4).

**`ks3_algebra.one_step`: 3 structures, all typed-capable (conditional on D-12a = split)**

| Structure id | Method | Forms | MC | Typed |
|---|---|---|---|---|
| `ks3_algebra.one_step.additive` | Undo + a or − a by doing the opposite to both sides | x + a = b, x − a = b (also b = x + a) | ✓ | ✓ |
| `ks3_algebra.one_step.multiplicative` | Undo × a by dividing both sides by a | ax = b | ✓ | ✓ |
| `ks3_algebra.one_step.divisive` | Undo ÷ a by multiplying both sides by a | x ÷ a = b | ✓ | ✓ |

If the educator **merges** multiplicative and divisive (D-12a = merge), `one_step` has **2** structures. It would then fail T1 under the lesson as taught (section 4.3).

**`ks3_algebra.two_step`: 3 structures, all typed-capable (conditional on D-12b = include)**

| Structure id | Method | Forms | MC | Typed |
|---|---|---|---|---|
| `ks3_algebra.two_step.coefficient_then_constant` | Undo ± b, then ÷ a | ax + b = c, ax − b = c | ✓ | ✓ |
| `ks3_algebra.two_step.divided_then_constant` | Undo ± b, then × a | x ÷ a + b = c, x ÷ a − b = c | ✓ | ✓ |
| `ks3_algebra.two_step.bracket` | Undo × a first (the bracket is worked out first, so it is undone last), then undo ± b | a(x + b) = c, a(x − b) = c | ✓ | ✓ |

The `function_machine` representation ("think of a number, × 4, then − 3…") is a **surface** of `coefficient_then_constant` or `divided_then_constant`, never its own structure. This follows the blueprint's own ruling that a backward function machine *is* solving the equation.

If the educator excludes the bracket form (D-12b = exclude), `two_step` has **2** structures and fails T1 (section 4.3). `b − ax = c` stays out until D-12c is decided **and** the lesson teaches it.

**`ks3_algebra.substitute_verify`: 3 structures, 1 of them typed-capable**

| Structure id | Method | Forms | MC | Typed |
|---|---|---|---|---|
| `ks3_algebra.substitute_verify.evaluate_linear` | Replace the letter with a value, then apply the order of operations | ax + b, ax − b, b − ax, a(x + b), x ÷ a + b at x = n, n may be negative | ✓ | ✓ (`signed_integer`, no variable prefix) |
| `ks3_algebra.substitute_verify.test_candidates` | Substitute each candidate into both sides and keep the one that makes them equal | Options are candidate values, so the format is MC only | ✓ | ✗ |
| `ks3_algebra.substitute_verify.locate_error` | Check a worked solution step by step and name the first invalid step | A 3- or 4-step worked solution; the options are the steps | ✓ | ✗ |

*Note on evaluate_linear.* `b − ax` **as an expression to evaluate** is a substitution, not an equation to solve. It is taught (the lesson substitutes into 3x + 2 at x = −2), so it is allowed here even though `b − ax = c` as an equation to solve is out of scope. The educator confirms this (D-15).

*Shortcut risk on test_candidates.* A learner can solve the equation instead of substituting and still choose correctly. The answer is valid either way. The structure measures "can identify the solution", not the method, and the educator should accept that (D-16).

### 3.3 Supporting objective

`ks3_algebra.inverse_operations` gets **no structures** and **no items**. The pack binder already rejects items on a supporting objective (LC-3.1). D-3 is unchanged.

### 3.4 Reasoning-step vocabulary (for `requiredSteps` and the difficulty rule)

The proposed closed list is:

`evaluate_side`, `compare_sides`, `apply_same_change`, `identify_last_operation`, `apply_inverse_both_sides`, `undo_second_operation`, `substitute_value`, `apply_order_of_operations`, `check_solution`, `locate_invalid_step`.

Difficulty uses `reasoning_step_count_v1`, as in Ratio: 1–2 steps → 1, 3 → 2, 4 or more → 3. Negative numbers do not add a step. A separate `signed` tag records them (section 6.3).

---

## 4. Evidence-policy compatibility (policy 3, unchanged)

### 4.1 Thresholds as implemented

The values come from `lib/services/evidence/lesson_evidence_v3.dart`:

| Threshold | Rule |
|---|---|
| T1 | At least 3 distinct structures demonstrated |
| T2 | At least 1 demonstrated structure includes a typed answer |
| T3 | At least 2 session instances among the demonstrating answers |
| T4 | Of the last 4 counted answers, at least 3 correct |

**Demonstration:** the last answer on the structure is correct, and either:
- every earlier answer on it was correct; or
- the last answer was typed; or
- the last two answers were both correct.

**Composer:** 2 items per objective per session, from different structures. Recovery structures come first, then structures with no counted answer, then the oldest demonstrated. A recovery pick prefers a fresh typed item. No two items in a session share a structure **or a correct answer** (A8).

**Counting:** only fresh, unassisted answers under the current content version count. After a wrong answer on a structure, later answers on that structure in the same session do not count.

### 4.2 Per objective (assuming D-12a = split and D-12b = include)

| Objective | Structures | Typed-capable | T1 | T2 | Minimum sessions to secure | Recovery: typed / MC-only structures |
|---|---|---|---|---|---|---|
| equality | 3 | 1 | met, exactly | met, through **one** structure only | 2 | 1 / **2** |
| one_step | 3 | 3 | met, exactly | met | 2 | 3 / 0 |
| two_step | 3 | 3 | met, exactly | met | 2 | 3 / 0 |
| substitute_verify | 3 | 1 | met, exactly | met, through **one** structure only | 2 | 1 / **2** |

Every assessed objective sits **exactly** at T1. The policy has no slack: if one structure is exhausted, the objective drops to `noneRemaining`.

### 4.3 Objectives with insufficient diversity

| Condition | Effect | Options (none chosen here) |
|---|---|---|
| D-12a = merge | `one_step` falls to 2 structures, so T1 can never be met | (a) Extend the lesson to teach `a − x = b`. This is a lesson content change, so it needs a new hash and review. (b) A versioned exception (4.5). (c) Teach `one_step` without assessing it, as for inverse operations. |
| D-12b = exclude | `two_step` falls to 2 structures, so T1 can never be met | (a) Teach `b − ax = c` (D-12c), which is a lesson change. (b) An exception. (c) Teach without assessing. |
| Educator rejects `locate_error` or `test_candidates` as a separate method | `substitute_verify` falls to 2 | (a) Restore the two-variable formula structure **and** teach it in the lesson. (b) An exception. |
| Educator rejects the relational/additive distinction (D-4) | `equality` falls to 2 | (a) Teach without assessing. (b) An exception. |
| `inverse_operations` | 0 assessed structures, by design | Stays supporting (D-3). |

### 4.4 Recovery feasibility and the variants needed

- **Typed-capable structure.** A wrong answer is recovered by one fresh typed correct answer in a later session. Path: 1 first exposure, 1 recovery, then reassessment picks.
- **MC-only structure.** Recovery needs **two consecutive correct MC answers**. The composer picks at most one item per structure per session, so that takes two later sessions. One failure uses 3 items (wrong, correct, correct). A second failure uses 2 more.
- **Ratio precedent.** 4 items per structure (2 MC + 2 typed). MC-only structures had 4 MC. Ratio has one MC-only structure in three of its objectives. Algebra has **two** MC-only structures in two of its objectives (equality, substitute_verify), so the exhaustion risk is higher.

**Proposal:** **4** variants for typed-capable structures (2 MC + 2 typed, or 2 MC + 3 typed where a structure has two surface forms). **5** variants for MC-only structures. That allows a learner to fail twice and still recover once, or fail once with a spare for later reassessment.

**Gate for LC-3.2B:** a deterministic recovery simulation over the real pool, extending the LC-2R.B scenario tests. It must show that no objective reaches `noneRemaining` under these scenarios:
- each structure failed once;
- each MC-only structure failed twice;
- every session interrupted and resumed.

If the simulation fails, raise the variant count. Do not change the policy.

### 4.5 Exception proposal (fallback only: **not recommended**, v3 untouched)

If the educator's taxonomy leaves an objective with 2 structures, the honest default is to **teach it without assessing it**. The only alternative that keeps learner data valid:
- Add a new **policy 4**, a separate versioned class beside `LessonEvidencePolicy3`, never an edit to it.
- Policy 4 allows a per-objective `minStructures: 2` override. The registry declares the override, and the override names its approval record.
- Policy 4 raises `minSessions` to 3 for any objective that uses the override, to make up for the fewer structures.
- The policy version is recorded per answer, as v3 already does, so existing Ratio evidence is never re-scored.

This needs explicit educational **and** engineering approval. It is not part of LC-3.2B unless D-17 asks for it.

### 4.6 Memorisation risk

| Risk | Mitigation (pool rule) |
|---|---|
| Re-seeing the same equation reworded | The exposure key is built from canonical `check` data, so a rewording keeps the key and the item is not fresh (D-11 rule, already implemented). |
| The same equation with terms reordered or sides swapped | **New rule:** term order and side order go in an item-level `layout` field, **outside** `check`. The exposure key therefore stays the same, and a reordered equation is not counted as a new question (section 6.4). |
| Remembering the answer, not the method | Within one structure, every variant has a **different correct answer**. Across the pool, no correct value appears more than 3 times. |
| Same answer in the same session | A8 already blocks this. The pool must have enough answer diversity that the composer is never left with no candidate: at least 8 distinct answers per objective. |
| MC position memory | The existing seeded option shuffle, plus the answer-position balance test (C-2), with a new Algebra salt. |
| Worked examples and section text | Section 7.3: no pool equation may equal any lesson equation. |

---

## 5. Signed-answer coverage

### 5.1 Contract (LC-3.1, unchanged; verified in `markSignedIntegerAnswer`)

| Input | Outcome | Recorded? |
|---|---|---|
| `-5`, `−5` (U+2212), `‒5`, `–5`, `﹣5`, `－5` | read as −5 | yes |
| `x = −5` when `check.variable` is `x` | the prefix is stripped, then read | yes |
| `0`, `-0` | zero | yes |
| `−5.0`, `−10/2` | correct, detail `equivalent_form` | yes |
| A valid wrong number, e.g. `5` when −5 is expected | incorrect, detail `opposite_sign` | yes |
| `2.5` | incorrect, `non_integer` | yes |
| `--4`, `—5` (em dash), `5−`, empty, letters | unreadable: explained, **not recorded** | no |

**Gaps found for LC-3.2B to decide (engineering, not educational):**

| # | Input | Today | Proposal |
|---|---|---|---|
| S-1 | `X = −5` (capital X) when the variable is `x` | The prefix is not stripped, so the input is unreadable and not recorded | Strip the prefix case-insensitively **only** for a single-letter variable. The cost is that a learner who confuses `X` with `x` is still accepted. |
| S-2 | `y = −5` when the variable is `x` | Unreadable | Keep it unreadable, but explain it: "Use the letter in the question." |
| S-3 | `x=-5` on an **expression** item (evaluate_linear has no variable) | Unreadable | Keep it unreadable. The hint copy for value items should say "Type the value". |

### 5.2 Which items use which format

| Structure | Typed format | Variable prefix |
|---|---|---|
| `equality.missing_number_relational` | `signed_integer` | none (□ is not a letter) |
| `one_step.*`, `two_step.*` | `signed_integer` | `check.variable` = the item's letter |
| `substitute_verify.evaluate_linear` | `signed_integer` | none |

`integer` (positive-only) is **not** used anywhere in the Algebra pack, so Ratio's contract is untouched. The existing Ratio regression in `lesson_lc31_signed_input_widget_test.dart` stays as it is.

### 5.3 Coverage targets per objective

| Objective | Negative correct answers | Zero correct answers | Negative values inside the question |
|---|---|---|---|
| equality | at least 1 per typed-capable structure | at least 1 in the objective | allowed in relational items |
| one_step | at least 1 per structure | at least 1 in the objective | constants may be negative (x + 9 = 4) |
| two_step | at least 1 per structure | at least 1 in the objective | c may be negative; a is always ≥ 2 |
| substitute_verify | at least 1 in evaluate_linear | at least 1 in the objective | at least 2 evaluate_linear items substitute a negative n |

Positive answers stay the majority, about 60%. Negative and zero solutions are presented as normal, matching the lesson.

### 5.4 Notation (D-8, proposed in LC-3.1 and still to be confirmed)

| Element | Display | Spoken (semantics label) |
|---|---|---|
| Negative value | U+2212: `−5` | "negative 5" |
| Subtraction | ` − ` with spaces | "minus" |
| Multiplication of number by letter | `3x` | "3 x" |
| Explicit multiplication | `×` (never the letter x) | "times" |
| Division | `÷` only (finding 2) | "divided by" |
| Missing number | `□` | "box" |
| Brackets | `4(x + 2)` | "4 times, open bracket, x plus 2, close bracket" |
| Negative substitution | `3 × (−2)` (always bracketed) | "3 times negative 2" |

**Data rule:** `check` holds JSON integers. MC option values that are numbers are stored **with U+2212** (as displayed). A pack test rejects a hyphen-minus in any option or prompt text. This needs no rendering change.

### 5.5 Keyboard and TalkBack

- Signed items use the signed keyboard and the 48 dp **Make negative / Make positive** button (LC-3.1). Neither has been checked on a Pixel yet.
- Spoken prompts:
  - **Proposal:** an authored `promptSpoken` field on each item, as worked examples have.
  - A test checks that the spoken form contains every number in `check`, with the right signs.
  - MC options that are numbers get a generated spoken label ("negative 5").
  - Options that are statements get an authored `spoken`.
  - **This is an engineering addition** in LC-3.2B: an additive field and a semantics wrapper in the practice screen.

---

## 6. Question-pool plan (no questions are written here)

### 6.1 Size and balance

The counts assume D-12a = split and D-12b = include.

| Objective | Structure | MC | Typed | Items |
|---|---|---|---|---|
| equality | true_statement | 5 | 0 | 5 |
| | missing_number_relational | 2 | 2 | 4 |
| | preserving_change | 5 | 0 | 5 |
| one_step | additive | 2 | 2 | 4 |
| | multiplicative | 2 | 2 | 4 |
| | divisive | 2 | 2 | 4 |
| two_step | coefficient_then_constant | 2 | 3 | 5 (both ax + b and ax − b typed) |
| | divided_then_constant | 2 | 2 | 4 |
| | bracket | 2 | 2 | 4 |
| substitute_verify | evaluate_linear | 2 | 2 | 4 |
| | test_candidates | 5 | 0 | 5 |
| | locate_error | 5 | 0 | 5 |
| **Total** | **12 structures** | **36** | **17** | **53** |

Ratio has 62 items. The recovery simulation in 4.4 may raise these counts.

### 6.2 Misconception distractors (closed label vocabulary, fixed in LC-3.2B)

Every wrong option carries exactly one label, and a test **recomputes** it from its formula. There are no "answer ± 1" fillers. If a formula collides with the correct answer or another option, change the numbers rather than add filler. MC has 4 options, or 3 where a fourth would be filler.

| Structure | Distractor labels (formula) |
|---|---|
| true_statement | `equals_means_answer` (a statement whose left side equals the "running total"); `evaluated_one_side_only`; `order_of_operations_slip` |
| missing_number_relational | `equals_means_answer` (a + b); `used_one_side_only` (c, the total of the left side); `sign_error` (−answer) |
| preserving_change | `changed_one_side_only`; `different_changes_each_side`; `multiplied_by_zero` (a change that is the same on both sides but destroys the information; the lesson excludes 0) |
| one_step.additive | `same_operation_not_inverse` (b + a for x + a = b); `sign_error` |
| one_step.multiplicative | `subtracted_instead_of_divided` (b − a); `multiplied_instead_of_divided` (ab) |
| one_step.divisive | `divided_instead_of_multiplied` (b ÷ a, used only when it is whole); `added_instead_of_multiplied` (a + b) |
| coefficient_then_constant | `undid_in_wrong_order` ((c ÷ a) ∓ b, used only when it is whole); `stopped_after_one_step` (c ∓ b); `wrong_inverse_for_constant` ((c ± b) ÷ a) |
| divided_then_constant | `undid_in_wrong_order` ((c × a) ∓ b); `divided_instead_of_multiplied`; `stopped_after_one_step` |
| bracket | `divided_one_term_only` (from ax + b = c); `undid_in_wrong_order` ((c − b) ÷ a); `stopped_after_one_step` (c ÷ a) |
| evaluate_linear | `substituted_as_digits` (3x at 4 read as 34); `negative_substitution_sign`; `added_before_multiplying` |
| test_candidates | Candidates are the values the typical solving errors above produce, each labelled with that error |
| locate_error | Each wrong step option is labelled with the error **in that step**; the correct option is the first invalid step |

### 6.3 Per-item data (same as Ratio unless stated)

- `id`: `lc3_ks3_algebra_assessment.<objective>_<nn>`. Item `contentVersion` starts at 1. `reviewStatus: pending_educational_review`. `provenance: {authorship: original, sources: []}`.
- `structureId`, `representation` (v2 list), `format`, `reasoning` (steps from 3.4) and `difficulty` (derived, never hand-set).
- **`check` (canonical, the source of the exposure key).**
  - Examples: `{"kind": "solve_two_step", "form": "a(x+b)=c", "a": 4, "b": -2, "c": 12, "variable": "x"}` and `{"kind": "evaluate_linear", "form": "ax+b", "a": 3, "b": 2, "at": -2}`.
  - **The canonical form always has the unknown on the left, with terms in the order shown.**
- **`layout` (new, outside `check`).** It holds `{"sidesSwapped": bool, "constantFirst": bool}`, controls only how the item is shown, and is never part of the key.
- `tags`: `signed_answer`, `zero_answer`, `negative_in_question`, used for coverage tests and not for evidence.
- `answer` for MC: options with labels and `correctIndex`. For typed: `{format: signed_integer, value}`.
- **Explanations:**
  - These are original en-GB text.
  - Every equation explanation shows each step on both sides and **ends with a substitution check**.
  - Every evaluate explanation shows the bracketed substitution.
  - Every locate_error explanation names the wrong step, says why it is wrong, and gives the corrected step.
  - Each item has one wrong-answer explanation per misconception label, as in LC-2R.D.

### 6.4 Exposure-key rules

1. The key is `lessonExposureKey(check, optionValues)`, generated by tooling and never typed by hand.
2. Two items in the pool **must not** share a key (the existing binder rule).
3. Term order and side order live in `layout` (6.3), so `x + 4 = 9` and `9 = 4 + x` share a key. **A test enforces this:** canonicalising any item's displayed equation must give its `check`.
4. A different letter (x vs n) is a new display but **the same key**, because `variable` is excluded from the key. LC-3.2B needs a small additive rule for this: either `variable` goes into `layout` or the key function skips it. This is engineering decision E-4.
5. Changing the numbers or the options gives a new key, which makes it a fresh question. That is how revisions work.

### 6.5 Difficulty spread

For each objective: at least 1 item at difficulty 1, and at least 1 at difficulty 2 or above, in two_step and substitute_verify. The first session's picks should not all be the hardest variants. The composer orders by structure and then by item id, so `<nn>` ordering puts the easier variant first. A test checks this.

### 6.6 Numeric ranges (proposed, for the educator to confirm, D-18)

| Quantity | Range |
|---|---|
| Coefficient a | 2–12 (never 0 or 1) |
| Divisor a | 2–10 |
| Constants b, c | −50 to 100 |
| Solutions | −20 to 30, whole numbers |
| Substitution values n | −10 to 12 |
| Intermediate values | magnitude ≤ 200 |

**No overlap with Ratio answers** is required; A8 applies within a lesson session only.

---

## 7. Mathematical verification requirements

LC-3.2B must provide all of these as automated tests. Two independent implementations are required: Dart tests in the suite **and** a standalone Python verifier, as in LC-2R.E. Both must agree, item by item.

### 7.1 Correctness

1. Recompute every solution from `check` with **exact rational arithmetic**. It must be a whole number (D-7), and the integer must equal the stored answer.
2. Recompute every evaluate_linear value with the order of operations, and every relational missing number from both sides.
3. **Uniqueness:** each linear equation has exactly one solution. Assert a ≠ 0, and divisor ≠ 0 and ≠ 1.
4. **true_statement:** exactly one option is a true statement. Every other option is false, and its label's formula produces it.
5. **preserving_change:** exactly one option keeps the solution set unchanged. Check this by solving before and after.
6. **test_candidates:** exactly one candidate satisfies the equation (substitute each). The others are the labelled error values.
7. **locate_error:** the worked solution is machine-checked step by step. Every step before the marked one is a valid equivalence, and the marked step is the **first** invalid one. Each step after it follows validly from the wrong step, so there is exactly one error.
8. Distractors: each one equals its label's formula, differs from the correct answer, and differs from the other options.
9. Ranges (6.6), and the signed and zero coverage (5.3).

### 7.2 Display and spoken forms

10. A canonical parse of the displayed equation, after applying `layout`, gives `check`.
11. No hyphen-minus appears in prompts or options. Negative substitutions are bracketed. The letter x is never used as a times sign.
12. The spoken form contains each number with the right sign words ("negative" for values, "minus" for subtraction).

### 7.3 Independence from lesson content

13. No pool equation, expression-and-value pair, or relational statement is equal to one in the lesson, **in any term or side order**. Lesson equations to exclude:
    - 17 + □ = 12 + 9;
    - × 4 then − 3 gives 25;
    - x + 9 = 4;
    - 5x − 3 = 27;
    - 4x + 8 = 8 (and the claim −6);
    - x − 6 = 10;
    - 3x = 21;
    - x ÷ 5 = 2;
    - x + 8 = 8;
    - 2x + 5 = 17;
    - x ÷ 3 + 4 = 6;
    - 4(x + 2) = 20;
    - × 2 then + 6;
    - 3x + 2 at x = 4 and x = −2;
    - 12 + 9 = 21.

    These are extracted from the lesson JSON by the test, not hand-listed.
14. No item text matches any row of the legacy KS3 bank. This is a negative-overlap test over normalised equations, so the bank is read only to exclude from it, never to source items.

### 7.4 Pool-level

15. Each objective has at least 3 structures, with at least 1 typed-capable.
16. Each structure has at least the variant count in 6.1.
17. Distinct correct answers within each structure; no value repeats more than 3 times across the pool.
18. The recovery simulation from 4.4.
19. Option-position balance with the new seeded salt (C-2 method).
20. The content hash is pinned, and the LC-3.1 lesson hash is unchanged.

---

## 8. Accessibility requirements

Carried from LC-3.1 and Ratio, with the Algebra additions:

1. Each MC option has a semantics label with its spoken maths, and its selected state is announced (the F-3 pattern).
2. Each typed field has a spoken prompt. The sign button is at least 48 dp and its label says what the next press does.
3. In **locate_error**, the worked steps are a semantic list ("Step 2 of 4: …"). Each option names its step and reads its content. Focus order is prompt, then steps, then options.
4. **balance_model** surfaces, if used in items, are text or semantics first. The picture is never the only carrier of a number, and colour never carries meaning on its own.
5. At 2.0× text in portrait and landscape on a Pixel 6a viewport, nothing overflows. Long equations wrap at operators, never inside a number or between a minus and its digits (use non-breaking joins).
6. Feedback names the misconception in words. It does not rely on colour or icon alone.
7. The de-CH, fr-CH and it-CH locales show the existing "this lesson is in English" notice. Any new UI strings, such as the S-2 hint and option spoken labels, are added as **pending linguistic review** drafts.
8. **Pixel/TalkBack acceptance is required before any release decision.** It is not part of LC-3.2B on the host. Items to check:
   - the signed keyboard minus;
   - the sign toggle;
   - spoken equations;
   - the locate_error step list.

---

## 9. Content governance

| Rule | Detail |
|---|---|
| Authorship | Every item is original, written for this pack. `sources: []`. |
| Not used | The legacy KS3 bank (unverified, single structure, ± 1 distractors, rights unresolved: D-5). No source books. No model generation, including Ollama. |
| Review status | Pack, registry and every item are `pending_educational_review`. Nothing is marked approved by engineering. |
| Availability | Development and UAT only. Production stays `[]`, and the lesson-approval release step blocks it. |
| Evidence | Algebra Balance stays practice-only (D-6). Viewing, finishing the lesson and lab completions never count. |
| Review package | An LC-2R.E-style package: an item register, an educator form, a manifest pinned to the content hash, and a verifier. A human educator completes it. **No educator identity, signature or approval is created by engineering.** |
| Localisation | Item text en-GB only, as for Ratio. No Swiss linguistic approval is implied. |
| Change control | Any change to numbers or options creates a new exposure key and bumps the item `contentVersion`. A wording change keeps the key. |

---

## 10. Educator decisions required

**Blocking for LC-3.2B (they fix the structure taxonomy):**

| # | Decision | Recommendation | If decided otherwise |
|---|---|---|---|
| **D-3** | Inverse operations stays supporting (taught, not assessed). | Confirm. N5 is its own statutory statement, so see also D-13. | An assessed objective would need 3 structures, and only 2 exist. Not feasible. |
| **D-4** | Equality has 3 structures with 1 typed-capable; relational missing number is distinct from one-step additive (with the both-sides-expression rule). | Accept. | Equality falls to 2 (4.3). |
| **D-12a** | ax = b and x ÷ a = b are different methods. | **Split.** The inverse operation differs, and so do the misconceptions. | `one_step` falls to 2 structures, so either the lesson must teach a − x = b, or the objective is taught but not assessed. |
| **D-12b** | a(x ± b) = c is a two-step structure for assessment. | **Include.** It is taught in the section text, and its undoing order differs. | `two_step` falls to 2. A bracket worked example would also be advisable (D-12d). |
| **D-12c** | Negative coefficients, a − x = b and b − ax = c. | **Exclude from LC-3.2.** They are not taught. Add them to a later lesson revision. | Requires a lesson change (new hash, re-review) before any item. |
| **D-15** | `b − ax` as an expression to *evaluate* is in scope. | Accept: it is substitution, which is taught. | Remove the form from evaluate_linear. |
| **D-16** | test_candidates and locate_error are separate methods from solving, and the solve-instead shortcut is acceptable. | Accept. | substitute_verify falls to 2 (4.3). |

**Content parameters (needed before items are written):**

| # | Decision | Recommendation |
|---|---|---|
| D-8 | Notation and spoken forms (5.4). | Confirm the table. |
| D-12d | WE2 (function machine) vs a bracket worked example. | Keep WE2 for now. If D-12b = include, consider adding a 6th worked example for the bracket form in a lesson revision. |
| D-14 | Division shown as ÷ only. a/b notation (statutory in A1) stays untaught and unassessed. | Accept for LC-3.2. Plan a/b for the notation lesson. |
| D-18 | Numeric ranges (6.6) and the signed/zero coverage targets (5.3). | Confirm or adjust. |
| D-19 | Letters other than x (n, y, a, t; never o, l, i or s). | Allow x, n, y, t. Learners should not think only x is a variable. |
| D-20 | Representations in items: `bare_symbolic` and `text_context` ("I think of a number…") for all objectives; `balance_model` for equality only; `function_machine` for two_step only. | Accept. |
| D-21 | Pool size 53 (6.1). | Accept as a minimum, subject to the recovery simulation. |

**Mapping and policy (optional):**

| # | Decision | Recommendation |
|---|---|---|
| D-13 | Map the supporting inverse-operations objective to a new app-internal ID, `eng_nc.ks3.number.inverse_operation_relationships` (N5). | Optional. It is a lesson data change, so it needs a new hash. |
| D-17 | Whether a policy 4 exception (4.5) may be considered for any objective left with 2 structures. | **No.** Teach without assessing instead. |

**Engineering decisions (not educational, listed so they are visible):**
- **E-1:** case-insensitive variable prefix (S-1).
- **E-2:** wrong-letter hint (S-2).
- **E-3:** `promptSpoken` and spoken option labels (5.5).
- **E-4:** `variable` and `layout` stay outside the exposure key (6.4).
- **E-5:** a new seeded option-order salt for Algebra.

---

## 11. LC-3.2B implementation recommendations

Do not start until D-3, D-4, D-12a, D-12b, D-12c, D-15 and D-16 are decided.

1. **Registry:** add `assets/lessons/ks3_algebra_structures.json` with the 12 structures as decided (`representationsVersion: 2`). A binder test checks that every structure belongs to an assessed objective.
2. **Model additions (all additive; policy 3, Ratio and the `integer` format untouched):**
   - item `layout` and `tags`;
   - `promptSpoken`, plus spoken labels for options;
   - exposure-key handling for `variable` (E-4);
   - signed-input decisions E-1 and E-2.
3. **Authoring tool:** a deterministic generator script in `tool/` that turns a reviewed parameter table into items: checks, distractors from label formulas, exposure keys, difficulty and the content hash. Its input is a human-authored parameter table and explanation text. **No random generation at runtime, and no model generation.**
4. **Pack:** `assets/lessons/lc3_ks3_algebra_assessment.json` and `.en-GB.json`, `pending_educational_review`, evidence policy 3. Link it from the lesson, which needs a new lesson content hash.
5. **Verification:** every rule in section 7, as Dart tests plus a standalone Python verifier, including the recovery simulation (4.4) and the no-overlap tests against the lesson and the legacy bank (7.3).
6. **Screens:**
   - Practice is reachable only when `hasQuestions`, so the button appears automatically once the pack exists.
   - Reuse the F-3 and L-1 semantics.
   - Add the locate_error step list.
   - Remove the "no questions yet" wording for this lesson when the pack is bound (the existing logic already does this).
7. **Access:** still development and UAT only. Production stays `[]`, and the lesson-approval release gate stays blocking.
8. **Review package:** an LC-2R.E-style register, form, manifest and verifier for the educator.
9. **Pixel acceptance:** a separate task after LC-3.2B (section 8, item 8). Use `flutter run` and adb, never `flutter test -d`, which wipes app data.
10. **Commit:** one local commit, with no push or PR unless authorised.

---

## Status

**PROPOSED — NOT EDUCATIONALLY APPROVED.** No application code, assets, tests, questions, approvals or evidence-policy versions were changed or created by LC-3.2A.
