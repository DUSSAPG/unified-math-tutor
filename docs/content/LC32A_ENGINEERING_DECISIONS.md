# LC-3.2 Algebra assessment: decision register

This register records how the decisions in the LC-3.2A assessment contract are handled, under the owner's engineering-only authorisation for LC-3.2 preparation.

**Educational approval: NO-GO. Public release: NO-GO.** This register contains **no educator approval**. A decision listed as approved for engineering means only that engineering may build on it now. It does not mean an educator has agreed to it.

| | |
|---|---|
| Contract | `docs/content/LC32A_KS3_ALGEBRA_ASSESSMENT_CONTRACT.md`. Its status, **PROPOSED — NOT EDUCATIONALLY APPROVED**, is unchanged. |
| Contract fingerprint | SHA-256 of the LF-normalised file: `8e513db04e002fd658b3f29c944ee8be032805a48738da8fc26b7da9491dd744` |
| Baseline | `feat/lc31-ks3-algebra-foundation` at `66bba04` |
| Educator sheet | `docs/content/review/LC32_ALGEBRA_EDUCATOR_DECISIONS.md` (all approval fields blank) |
| Report | `docs/content/LC32_PREPARATION_REPORT.md` |

## Status categories

| Status | Meaning |
|---|---|
| **APPROVED FOR ENGINEERING** | Engineering-only decision, built in this sprint. It is not an educational decision. |
| **PROVISIONAL — EDUCATOR REVIEW REQUIRED** | Engineering prepares data contracts using the contract's recommendation. No question may be written on it until an educator decides, and a different decision means changing the provisional contracts. |
| **DEFERRED** | Not decided and not built. It is picked up in a named later sprint. |
| **OUT OF SCOPE** | Excluded from LC-3.2. Reopening it needs a new brief. |

## Educational decisions

| # | Decision | Contract recommendation | Status | What engineering did |
|---|---|---|---|---|
| D-3 | Inverse operations stays supporting: taught, not assessed. | Confirm. | **PROVISIONAL — EDUCATOR REVIEW REQUIRED** | Kept as is. The registry gives it no structures. The binder still rejects items on supporting objectives (LC-3.1). |
| D-4 | Equality has 3 structures with 1 typed-capable. The relational missing number is a separate method from one-step additive (both sides are expressions). | Accept. | **PROVISIONAL — EDUCATOR REVIEW REQUIRED** | Three equality structures in the provisional registry. |
| D-8 | Notation and spoken forms: U+2212 minus; "negative" for values; "minus" for subtraction; "times" for ×; ÷ only; □ read as "box". | Confirm. | **PROVISIONAL — EDUCATOR REVIEW REQUIRED** | `algebraEquationText` and `algebraEquationSpoken` implement it, and tests pin it. |
| D-12a | ax = b and x ÷ a = b are separate methods. | Split. | **PROVISIONAL — EDUCATOR REVIEW REQUIRED** | `one_step.multiplicative` and `one_step.divisive` are separate in the registry. |
| D-12b | a(x ± b) = c is a two-step structure. | Include. | **PROVISIONAL — EDUCATOR REVIEW REQUIRED** | `two_step.bracket` is in the registry. A guard test blocks any bracket item until a bracket worked example exists (D-12d). |
| D-12c | Negative coefficients, a − x = b and b − ax = c. | Exclude from LC-3.2. | **OUT OF SCOPE** (provisional; the educator may reopen it with a lesson change) | No such forms exist in `AlgebraForm`. |
| D-12d | Bracket worked example. | Needed before bracket questions are assessed. | **DEFERRED** to the approved assessment-content sprint | Documented in the report (section 5). No lesson content is changed: the lesson hash `c0fe3373…` is unchanged. |
| D-13 | Separate app-internal ID for inverse operations (N5). | Optional. | **DEFERRED** | No lesson data change. |
| D-14 | Division shown as ÷ only. a/b notation stays untaught and unassessed. | Accept for LC-3.2. | **PROVISIONAL — EDUCATOR REVIEW REQUIRED** | Forms render with ÷ only. |
| D-15 | `b − ax` as an expression to evaluate is in scope. | Accept. | **PROVISIONAL — EDUCATOR REVIEW REQUIRED** | `evalConstMinus` form. |
| D-16 | test_candidates and locate_error are separate methods; solving instead of substituting is an acceptable shortcut. | Accept. | **PROVISIONAL — EDUCATOR REVIEW REQUIRED** | Both structures are in the registry, MC-only. |
| D-17 | A policy 4 exception for objectives left with 2 structures. | No. | **OUT OF SCOPE** | Policy 3 is unchanged, and a test pins its thresholds (3, 1, 2, 4, 3). |
| D-18 | Number ranges and signed/zero coverage targets. | Confirm or adjust. | **PROVISIONAL — EDUCATOR REVIEW REQUIRED** | Only structural rules are enforced: multipliers at least 2, sign carried by the form, whole solutions. The numeric ranges themselves are not coded. |
| D-19 | Letters x, n, y, t; never o, l, i or s. | Allow x, n, y, t. | **PROVISIONAL — EDUCATOR REVIEW REQUIRED** | `algebraVariableLetters`. `algebraCheck` rejects other letters. |
| D-20 | Representations per objective. | Accept. | **PROVISIONAL — EDUCATOR REVIEW REQUIRED** | The registry lists `bare_symbolic`, `text_context`, `balance_model` and `function_machine`. The per-objective restriction is a content-sprint test. |
| D-21 | Pool size 53. | Minimum, subject to the recovery simulation. | **DEFERRED** to the content sprint | No questions written. |

## Engineering decisions

| # | Decision | Status | Implementation |
|---|---|---|---|
| E-1 | Variable prefix accepted in either case. An unprefixed value is always accepted. | **APPROVED FOR ENGINEERING** | `markSignedIntegerAnswer`: `x = −5` and `X = −5` are read as −5. |
| E-2 | Specific correction for a wrong letter, or a letter on a value question. The input is still not marked or recorded. | **APPROVED FOR ENGINEERING** | `LessonInputGuidance` (`wrongVariable`, `noVariableExpected`). There are 2 new l10n keys, with de/fr/it-CH drafts PENDING LINGUISTIC REVIEW. |
| E-3 | Spoken prompts and spoken option labels. | **APPROVED FOR ENGINEERING** (contract only) | The spoken equation generator is built. The item field `promptSpoken` and option semantics are wired in the content sprint, when items exist. |
| E-4 | `variable` and `layout` stay outside the exposure key. | **APPROVED FOR ENGINEERING** | `lessonPresentationCheckKeys`, item-level `layout`, and `lessonMathContentId`. Ratio's 62 keys are unchanged, and a test checks them. |
| E-5 | New seeded option-order salt for Algebra. | **APPROVED FOR ENGINEERING** (method only) | `lc32.algebra.option_order.v1.<n>`, with deterministic search for the first balanced salt. The actual salt is chosen once items exist. |

## Not changed

- Evidence policy 3, its thresholds and the composer.
- The LC-3.1 lesson content and hash.
- Algebra Balance.
- Ratio content and its exposure keys.
- Availability: production `[]`, no approval record.
- Swiss linguistic status.
