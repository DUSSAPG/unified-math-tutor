# LC-1 — Educational Acceptance Review (Appendix)

Companion to `LC1_KS3_RATIO_LEARNING_FOUNDATION.md`. This records a read-only review of the LC-1
lesson, carried out on 2026-11-29 against the uncommitted LC-1 worktree (base `82bb687`).

**This was an automated review (Claude Code). It is not a human educator review and must not be
read as educational approval.** The lesson's `reviewStatus` remains
`pending_educational_review`. Lesson content was not changed as a result of this review.

## Verdicts

| Gate | Verdict |
|---|---|
| Educational acceptance | **NO-GO** |
| Local engineering commit | GO |
| Public release | NO-GO (unchanged) |

Reasons for the educational NO-GO:

1. **No human educator review** has been recorded.
2. **3 of 4 objectives have no assessment evidence:** `ks3_ratio.notation`,
   `ks3_ratio.simplify` and `ks3_ratio.equivalent`.
3. **Sharing practice is narrow,** and part:whole division is not covered.

## Mathematical correctness

No arithmetic errors were found. The reviewer independently recomputed:

- the 3 worked examples;
- the 10 practice explanations (41 steps);
- the 10 referenced source questions, including every option and the stored answer index;
- every numerical example in the section text.

Wording findings:

| ID | Finding |
|---|---|
| M-1 | Notation section: "A ratio compares part with part" reads as a general rule. It holds only for the example given, because 3:8 (red to the whole bag) is also a ratio. |
| M-2 | The text never states explicitly that 3:5 is not 3/5, which is a common misconception. |
| M-3 | "Multiply or divide both parts by the same number" omits "non-zero". The definition of simplest form applies only to whole-number parts, and that scope is not stated. |
| M-4 | The source question stems assume the bag holds only red and blue beads but never say so. This is minor, and it lives in the bank, which LC-1 does not change. |
| M-5 | Worked example 1 uses 18 g of yeast for one bread recipe, which is unusually large. The maths is correct; this is a realism point only. |

## Objective coverage

| Objective | Taught | Worked example | Practice | Independently demonstrable |
|---|---|---|---|---|
| `ks3_ratio.notation` | yes | step 1 of WE1 only | indirect only. Each question offers the blue count as a wrong option, which catches order mix-ups, but this is not recorded as evidence. | no |
| `ks3_ratio.simplify` | yes | WE1 | none | no |
| `ks3_ratio.equivalent` | yes | WE2 | none in the lesson. Ratio Foundations practises it, but records evidence separately. | no |
| `ks3_ratio.share` | part:part only | WE3 | 10 items | partly |

The England KS3 programme of study also asks learners to divide a quantity in a part:whole ratio
and to express a division of a quantity as a ratio. The lesson does not cover either yet.

## Practice diversity

- **One template, one context.** Every question is red and blue beads, and every question asks for
  the first part ("how many are red").
- **Question types not covered:** the second share, both shares, the total from one share, a
  difference between shares, part:whole and three-part ratios.
- **Difficulty is a weak signal.** The labels mostly reflect the size of the total, not how hard
  the question really is.
- **Limited pool.** All 10 items are 4-option multiple choice, so the questions repeat after two
  sessions.

## Mastery rule

The current rule is per objective: at least 5 distinct questions correct and at least 4 of the
last 5 answers correct. It applies only to `ks3_ratio.share`, and the Results screen labels it with
that objective's text. **It cannot mean mastery of the whole lesson,** because three objectives are
unassessed.

Even for `share` the evidence is weak:

- **Guessing.** Pure guessing meets the 4-of-5 window about 1.6% of the time, and about 4.5% if
  the learner can rule out one option.
- **Remembered answers.** Once questions repeat, remembered answers can satisfy the recent window.
- **Narrow meaning.** "Demonstrated" really means only "found the first share of a two-part
  ratio, given the total".

Latent defect: the `notAssessed` state is rendered with the "No practice answers yet" text. It is
unreachable today, because the Results screen always passes `objectiveHasPractice: true`.

**Recommended objective-level evidence model** (not implemented):

- separate evidence for each objective, drawn from varied item types and at least 2 contexts;
- at least one constructed-response item, not only multiple choice;
- only first attempts at unseen items count towards the recent window;
- a retest after a delay;
- Ratio Foundations evidence mapped to `ks3_ratio.equivalent`;
- lesson status shown as a list of per-objective states, never as a single "lesson mastered"
  flag.

## Rights and provenance

- **Lesson text, worked examples and explanations.** These are recorded as `authorship:
  original` with `sources: []`. No banned or unregistered source is referenced. The record cannot
  be verified independently, but nothing contradicts it.
- **Bank questions: provenance unresolved.** The 10 referenced IDs exist unchanged in
  `assets/packs/en-GB/KS3_bank_ok_10000.jsonl`. The file's history goes back only to `948cefa`
  (2026-07-01). There is no authorship, generation or licence record for it, and no generator
  could be found in the app repository or in the exam_factory pipeline.
- **Unsupported "licensed bank" claim.** This predates LC-1. `assets/config/curriculum_manifest.json`
  labels 20 of its 77 cells as `existing_licensed_bank` (17) or
  `mixed_original_and_existing_licensed_bank` (3), and the KS3 Ratio & Proportion cell is one of
  them. `tool/generate_curriculum_manifest.dart` writes that label whenever a pack has content, so
  the label is not evidence of a licence.
- **Terms of Use.** `docs/legal/TERMS_OF_USE.md` describes content as belonging to "Quantumlab or
  its licensors", which nothing in the repository supports for this bank.
- **Consequence.** Public distribution of the bank questions is blocked until their provenance and
  licence are documented. LC-1's own documents make no licence claim.

## Required corrections (open)

| ID | Correction | Gate |
|---|---|---|
| C-1 | Reword the notation section: use "This ratio…", state that 3:5 is not 3/5, and add 3:8 as a part:whole ratio. | educational acceptance |
| C-2 | Add part:whole sharing, or narrow the `share` objective and its curriculum mapping. | educational acceptance |
| C-3 | Say "non-zero", and state that the lesson's ratios use whole-number parts. | educational acceptance |
| C-4 | Give `notAssessed` its own text, and list the unassessed objectives on Results. | educational acceptance |
| C-5 | Document `eng_nc.*` as app-internal identifiers, not official DfE codes. They are defined nowhere else. | educational acceptance |
| C-6 | Stop the manifest generator writing `existing_licensed_bank` without evidence, and record the bank's provenance and licence. | public release |

Optional: realistic quantities in WE1. Ratio Foundations writes a plain "x" where the lesson uses
"×".

## Outstanding

- **Human educator review of LC-1 is still required** before the review status can change.
- The suggested LC-2 scope is to:
  - apply C-1 to C-5;
  - add an original, dedicated practice pack for simplify, equivalent and the wider sharing
    variants, with several contexts and some constructed-response items. The existing bank is not
    rewritten.
  - adopt the objective-level evidence model;
  - then hold a human review of LC-1 and LC-2 together.
