# LC-3.2 KS3 Algebra: contract finalisation and engineering preparation

**Engineering authorisation only. Educational approval: NO-GO. Public release: NO-GO.**

This sprint built the signed-answer refinements and the Algebra assessment data contracts. It wrote **no assessment questions**, did not use the Algebra bank or any source book, ran no model inference, and recorded no educator or linguistic approval.

| | |
|---|---|
| Branch | `feat/lc31-ks3-algebra-foundation` |
| Base | `66bba04` (LC-3.1) |
| Contract | `docs/content/LC32A_KS3_ALGEBRA_ASSESSMENT_CONTRACT.md`. Status unchanged: PROPOSED — NOT EDUCATIONALLY APPROVED. Fingerprint `8e513db0…dd744` (LF-normalised). |
| Decision register | `docs/content/LC32A_ENGINEERING_DECISIONS.md` |
| Educator sheet | `docs/content/review/LC32_ALGEBRA_EDUCATOR_DECISIONS.md` (all approval fields blank) |

## 1. Preflight

| Check | Result |
|---|---|
| Branch and HEAD | `feat/lc31-ks3-algebra-foundation` at `66bba04` |
| Uncommitted work at start | The LC-3.2A contract (new) and `untranslated_messages.txt` (generated, kept uncommitted) |
| LC-3.1 lesson | Hash `c0fe3373…` unchanged. No assessment and no practice set. |
| Evidence policy 3 | Unchanged: 3 structures, 1 typed, 2 sessions, 3 of the last 4 correct |
| Availability | Development and UAT include the Algebra lesson. Production is `[]`, with no approval record. |
| Protected checkout | `5f49c50`, 24 changes, fingerprint `6ffe17451c970287`, before and after |

## 2. Decisions

The full table is in the decision register. In summary:
- **APPROVED FOR ENGINEERING:** E-1, E-2, E-3 (contract only), E-4, E-5 (method only).
- **PROVISIONAL — EDUCATOR REVIEW REQUIRED:** D-3, D-4, D-8, D-12a, D-12b, D-14, D-15, D-16, D-18, D-19, D-20.
- **DEFERRED:** D-12d (bracket worked example), D-13 (inverse-operations curriculum ID), D-21 (pool size).
- **OUT OF SCOPE:** D-12c (negative coefficients), D-17 (policy 4 exception).

## 3. Signed-answer refinements (E-1, E-2)

All changes are additive. The `signed_integer` format is still the only format affected.

| Input | Question letter | Before (LC-3.1) | Now |
|---|---|---|---|
| `x = −5` | x | correct | correct |
| `X = −5` | x | unreadable, not recorded | **correct** |
| `−5` | x or none | correct | correct |
| `y = −5` | x | unreadable, generic error | unreadable; **"This question uses the letter x. Type the number on its own, or x = and the number…"**; not recorded |
| `x = −5` | none (a value question) | unreadable, generic error | unreadable; **"Type the number on its own, without a letter or an equals sign…"**; not recorded |
| `X = 5` when −5 is expected | x | (unreadable) | **marked incorrect**, detail `opposite_sign` |
| `x = 0`, `X = −0` | x | correct (lower case only) | correct |
| `--4`, `—5`, `5 = x`, `xy = 5` | any | unreadable | unreadable, generic error |

- **Guidance is never recorded.** It is a separate field on `LessonTypedMark` and is only set on unmarked input. The recorded-detail vocabulary is unchanged, and a test checks it.
- **Accessibility.**
  - The correction is the field's `errorText`, so TalkBack announces it with the field (checked through the semantics tree).
  - The correction fits at 2.0× text in landscape.
  - Editing the field clears it.
  - The signed keyboard and the 48 dp sign button are unchanged.
- **Keyboard note.** The numeric keypad has no letters, so a prefix can be typed only on a hardware keyboard or a text IME. Accepting it costs nothing and avoids rejecting a correct answer.
- **Ratio.** The `integer` and `ratio` markers are unchanged and never return guidance.
- **Localisation.** Two new keys, `lessonTypedWrongVariable` (placeholder `{letter}`) and `lessonTypedNoLetterNeeded`. The de/fr/it-CH drafts are marked PENDING LINGUISTIC REVIEW. `required_keys.json` and the gate pins now read de_CH 566, fr_CH 544, it_CH 468, total 1,578. The untranslated inventory (66/67/67) is unchanged: the new keys exist in the three Swiss locales.

## 4. Assessment data contracts (no questions)

| Contract | Where | What it fixes |
|---|---|---|
| Stable structure IDs | `assets/lessons/ks3_algebra_structures.json` (registry v1, representations v2, **PROVISIONAL — EDUCATOR REVIEW REQUIRED**), mirrored in `AlgebraStructures` | 12 structures: exactly 3 per assessed objective, at least 1 typed-capable each, none for inverse operations. Each structure names the educator decisions it depends on. No pack references the registry. |
| Reasoning steps | `algebraReasoningSteps` | Closed vocabulary of 11 steps. The contract's list gains `find_missing_value`. |
| Equation forms with exact solving | `AlgebraForm` (18 forms) | Only taught forms. Exact rational solving, so non-whole solutions are rejected (D-7). Multipliers must be at least 2, and constants written with their sign are at least 1. An independent `satisfiedBy` substitution check runs over more than 1,000 grid cases. |
| Representation and coverage tags | Item `representation` (v2), item `tags` | `signed_answer`, `zero_answer`, `negative_in_question`. These are for coverage tests and never count as evidence. |
| Variable and layout metadata | `check.variable` (D-19 letters via `algebraCheck`); item-level `layout` (`sidesSwapped`, `constantFirst`) | The binder validates both. Layout lives outside `check`. |
| Mathematical content ID | `lessonMathContentId(check)`, `item.mathContentId` | The kind plus the identity entries, with no options, wording, layout or letter. It lets pool rules keep an MC and a typed copy of the same maths apart. |
| Layout-independent exposure | `lessonPresentationCheckKeys = {'variable'}` | `x + 4 = 9`, `n + 4 = 9`, `9 = x + 4` and `4 + x = 9` share one exposure key. Every rendered layout and letter parses back to the same form and numbers (`parseAlgebraEquation`). **All 62 Ratio keys are unchanged**, and a test checks them. |
| Notation and spoken text | `algebraEquationText`, `algebraEquationSpoken` | U+2212 only, ÷ only, "negative" for values, "minus" for subtraction, "times, open bracket". |
| Misconception taxonomy | `AlgebraMisconception` (22 labels) | 16 labels with formulas that recompute from the parameters, and 6 choice-only labels. No ± 1 filler. **Finding:** for a(x + b) = c, "undid in the wrong order" and "divided one term only" give the same number, so the bracket uses one label only. |
| Option order | `algebraFirstBalancedSalt`, `lc32.algebra.option_order.v1.<n>` | The existing `seeded_shuffle_v1` method. The first balanced salt is found deterministically. The actual salt is chosen once items exist. |

The evidence engine, the composer and the policy 3 thresholds are not changed. A test pins the thresholds.

## 5. Bracket teaching prerequisite (Phase 6, D-12d)

LC-3.1 teaches a(x + b) = c **in section text only**: "In 4(x + 2) = 20 … divide both sides by 4 … then subtract 2". It has no worked example of it. Assessing the bracket structure without one would mean assessing content that is only lightly taught.

**What is needed before any bracket question:**
- A sixth worked example, **WE6 "Undo a bracket"**, covering a(x − b) = c with a negative or zero solution, as a contrast to the section's a(x + b) = c with x = 3.
- It shows the forward order (subtract b, then multiply by a), the reverse order (divide by a first, then add b), and a substitution check.
- It needs original numbers that do not appear in the pool, and a spoken form.
- Because this is new lesson content, it needs a new lesson content hash and educational review.

**Decision:** this is **deferred to the approved assessment-content sprint**. No lesson content was changed here.

**Guard:** a test fails if any lesson asset references `ks3_algebra.two_step.bracket` while the lesson has no bracket worked example. Bracket questions therefore cannot be added silently.

## 6. Verification

| Check | Result |
|---|---|
| `flutter analyze lib test` | No issues |
| New tests | `lesson_lc32_signed_prefix_test.dart` (13), `lesson_lc32_signed_prefix_widget_test.dart` (4), `lesson_lc32_algebra_contract_test.dart` (25). All pass. |
| Full selected suite | **3,801 passed, 0 failed**, 292 files, in 4 batches (877 + 961 + 1,080 + 883). `practice_screen_continue_learning_resume_test.dart` is excluded as documented (known hang). |
| LC-3.1 tests | Signed input (unit and widget), Algebra content (hash pin) and Algebra journey: all pass unchanged |
| Ratio non-regression | Integer and ratio markers; 62 exposure keys; Ratio pack binding; LC-2R suites: all pass |
| Production lesson gating | `lesson_release_gate.py --env prod`: PASS, 0 enabled, 0 approved. The Algebra lesson is denied in production (test). |
| l10n approval gate | 22 tests OK (pending 566/544/468) |
| Release build gate | 42 tests OK (pending 1,578) |
| Protected checkout | Unchanged (`5f49c50`, 24, `6ffe17451c970287`) |

## 7. Outstanding educator approvals

All of these are blocking for question production. They are on the educator sheet:

1. D-12a: whether multiplication and division equations are separate methods.
2. D-12b and D-12d: brackets as a two-step method, and the bracket worked example.
3. D-12c: negative coefficients (recommended: exclude).
4. D-4: equality assessment diversity.
5. D-15 and D-16: test-candidates and wrong-step reasoning; b − ax as an expression.
6. D-3 and D-13: inverse operations as supporting content.
7. D-8, D-14, D-19 and D-20: notation, letters and representations.
8. D-18 and D-21: number ranges, signed-answer diversity and pool size.

Still required separately:
- Swiss linguistic review of the 2 new keys (and the existing 1,572).
- Pixel and TalkBack acceptance of the signed keyboard, the sign button and the spoken corrections. That needs `flutter run` with adb, never `flutter test -d`.

## 8. Status

**Engineering preparation complete. Educational approval NO-GO. Public release NO-GO.** The next step is the approved assessment-content sprint (LC-3.2B), once the educator sheet is completed.
