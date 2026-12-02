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

## Required corrections

| ID | Correction | Gate | Status |
|---|---|---|---|
| C-1 | Reword the notation section: use "This ratio…", state that 3:5 is not 3/5, and add 3:8 as a part:whole ratio. | educational acceptance | implemented in LC-1R, awaiting human review |
| C-2 | Add part:whole sharing, or narrow the `share` objective and its curriculum mapping. | educational acceptance | implemented in LC-1R (narrowed), awaiting human review |
| C-3 | Say "non-zero", and state that the lesson's ratios use whole-number parts. | educational acceptance | implemented in LC-1R, awaiting human review |
| C-4 | Give `notAssessed` its own text, and list the unassessed objectives on Results. | educational acceptance | implemented in LC-1R |
| C-5 | Document `eng_nc.*` as app-internal identifiers, not official DfE codes. They are defined nowhere else. | educational acceptance | implemented in LC-1R |
| C-6 | Stop the manifest generator writing `existing_licensed_bank` without evidence, and record the bank's provenance and licence. | public release | **open** (out of LC-1R scope) |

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

---

## LC-1R — Educational corrections (2026-11-29)

LC-1R implements C-1 to C-5 on top of `0234c4b`. The sections above are the original review,
kept unchanged as a record. **No educational approval is claimed.** `reviewStatus` remains
`pending_educational_review`, and **the human educator review is still outstanding.** Educational
acceptance stays **NO-GO** until that review happens. Public release remains **NO-GO**.

The lesson's `contentVersion` moved from 1 to 2 in both the structure and the en-GB text.

### Corrections implemented

| ID | What changed |
|---|---|
| C-1 | **Notation section:** the general claim that ratios compare part with part is gone. The section now says "Here, 3:5 compares one part of the bag (red) with another part (blue). This is a part:part ratio." It states "The ratio 3:5 is not the fraction 3/5" and shows why: 3 + 5 = 8, so red is 3/8 of the bag. It introduces red to all the counters, 3:8, as a part:whole ratio that matches 3/8. The key point names both kinds. |
| C-2 | **Narrowed, the smallest accurate correction.** The assessed objective `ks3_ratio.share` now reads "Share a total amount in a given part:part ratio, such as 5:3 between two people", and the summary says "part:part ratio". The sharing section says the lesson's ratios are part:part, and gives one original part:whole illustration that is taught but **not assessed**: red to all is 3:8 with 40 counters, so one part is 40 ÷ 8 = 5 and 3 × 5 = 15 are red. The structure declares `curriculumCoverage` as `partial` for both curriculum objectives, and `bind` rejects missing, mismatched or unknown coverage values. No new assessed objective was added. Full KS3 ratio coverage is not claimed. |
| C-3 | **Simplifying and equivalent ratios:** both now say the number must not be zero. The equivalent section explains that multiplying by 0 gives 0:0, which compares nothing, and its key point says "non-zero". The simplify section states that every ratio in the lesson has whole-number parts, and limits the simplest-form definition to ratios of whole numbers. The arithmetic of the worked examples is unchanged. |
| C-4 | **Results lists all four objectives with their real state,** using the states defined under "Objective evidence states" below. Notation, simplify and equivalent show **Not assessed**. Sharing shows its derived state plus the lesson's narrow scope text: "This evidence comes from one kind of question only: finding the first part when a total is shared in a two-part ratio." The threshold is stated on screen. The latent defect, where "not assessed" was rendered as "No practice answers yet", is fixed: each state has its own text. The words "mastered" and "securely" no longer appear, and the LC-1 strings "Developing" and "Shown securely in practice" were removed. |
| C-5 | `eng_nc.*` identifiers are declared app-internal in data (`curriculumObjectiveIdAuthority: app_internal`, which `bind` enforces), in the model's documentation and in the LC-1 report. They are **not** Department for Education identifiers. All existing IDs and mappings are preserved. |

### Objective evidence states

| State | Meaning |
|---|---|
| `notAssessed` | the lesson has no practice for this objective |
| `noEvidence` | there is practice, but nothing has been answered yet |
| `practiceAttempted` | fewer than 5 answers, which is too few to judge |
| `belowThreshold` | at least 5 answers, but the threshold is not met |
| `thresholdMet` | at least 5 distinct questions correct and at least 4 of the last 5 answers correct |

### Learner progress compatibility

Stored progress is untouched: the same `lesson_evidence_v1_<scope>` key, the same record schema
and the same event types. States are still derived on read and never stored.

Answers recorded under content version 1 still count, because they reference the same stable
practice `contentRef`s. A test seeds content-v1 records, checks they still produce the same
completion and evidence state, and checks they are kept byte-for-byte when new evidence is
appended. The threshold rule itself is unchanged.

### Remaining educational shortcomings

Still open, and for the human reviewer and LC-2:

1. **3 of 4 objectives still have no assessment evidence.** Notation, simplify and equivalent are
   now honestly shown as not assessed, but they remain unassessed.
2. **Sharing practice is still narrow:** one bead template, always asking for the first part,
   multiple choice, and a 10-item pool that repeats after two sessions.
3. **Part:whole sharing** is illustrated once but has no practice or evidence.
4. **The evidence threshold** (5 distinct correct and 4 of the last 5) is unchanged and still open
   to guessing and memorised repeats. Whether it suits KS3 is a question for the reviewer.
5. **Ratios with fractions or decimals** are out of scope, and the lesson now says so.
6. **Ratio Foundations evidence** is still recorded separately and does not feed
   `ks3_ratio.equivalent`.
7. **Optional:** the realism of WE1 (18 g of yeast) has not changed.

### Bank provenance limitations (unchanged)

C-6 is not addressed by LC-1R. The KS3 bank still has no authorship, generation or licence
record. The curriculum manifest's `existing_licensed_bank` label is generated automatically and is
not evidence. Public distribution of bank questions stays blocked until provenance and licence are
documented.

### LC-2 dependencies

LC-2 depends on:

- **Human educator review** of LC-1 as corrected by LC-1R, with the outcome recorded, before or
  alongside LC-2.
- **A decision on C-6,** the bank's provenance and licence, before any further bank items are
  referenced.
- **An original, dedicated practice pack** for `ks3_ratio.simplify` and `ks3_ratio.equivalent`,
  and for part:whole and wider sharing variants. The bank is not repurposed or rewritten. Each
  objective can only move from `notAssessed` once its items exist.
- **An objective-level evidence model:** varied item types, at least one constructed-response
  item, first attempts at unseen items only, and a mapping from Ratio Foundations to the
  `equivalent` objective. The derived states and stored records are already in place to build on.

### LC-1R verification

- `flutter analyze`: no issues found.
- Lesson tests: **77 / 77** across the 7 LC-1 test files (59 from LC-1 plus 18 from LC-1R). They
  cover mathematical wording, part:part and part:whole interpretation, non-zero factors, positive
  integer factors and parts, objective-level Results states, visibility of unassessed objectives,
  preservation of content-v1 learner progress, the new `bind` failure cases and the unchanged
  worked-example arithmetic.
- Full suite, in 4 batches: **272 files, 3,415 / 0 passed** (864 + 681 + 1,082 + 788). That is
  the previous 3,397 plus the 18 new tests.
- Documented exclusion kept: `test/practice_screen_continue_learning_resume_test.dart`. No test
  was weakened or skipped. The old `developing` and `demonstrated` assertions were rewritten
  against the new states, with the same guards (completion is never evidence; one question
  repeated five times is not five distinct questions).
- No device testing: no Pixel, no ADB and no TalkBack.
