# LC-2R.B: Educational acceptance review (automated, preparatory)

**Date:** 2026-12-01.

**Reviewed:** branch `feat/lc2rb-ratio-content` at `36e6520`, worktree `unified_math_tutor_lc2rb_ratio`.

**Scope:** the whole KS3 Ratio pathway:
- the lesson `lc1_ks3_ratio_foundations` (content v4);
- the 62-item assessment pack `lc2_ks3_ratio_assessment` (content v3);
- the 15-structure registry;
- the policy-3 evidence and composer behaviour;
- learner-facing wording.

**Method:** read-only.
- Every item was read in full: stem, options, answer, steps, labels and hints. Every answer was re-derived by hand.
- The deterministic audits were consulted: `lesson_assessment_content_test`, `lesson_lc2rb_content_audit_test`, `lesson_structure_registry_test`, `lesson_lc2rb_recovery_scenarios_test`.
- The LC-1, LC-1R, LC-2, LC-2R.A and LC-2R.B reports were read.
- No source, content, evidence rule or learner record was changed. Nothing was committed.

> **This is an automated preparatory review. It does not replace an authorised human educator and grants no educational approval.** Educational approval and public release remain **NO-GO**.

**Preflight:**
- HEAD `36e6520` on `feat/lc2rb-ratio-content`.
- Working tree: only the known generated files (plugin registrants with line-ending differences, and `untranslated_messages.txt`), which were preserved.
- Protected checkout: `5f49c50`, 24 pending changes, fingerprint `6ffe17451c970287`, all unchanged.

**Severity used below:**
- **R** (required before any learner pilot);
- **S** (should fix, before release);
- **M** (minor or optional);
- **E** (educator decision, no engineering default).

---

## 1. Findings by question ID

Every item was checked for:
- maths;
- language;
- KS3 fit;
- objective;
- structure;
- difficulty;
- distractors;
- misconception labels;
- explanation;
- input;
- ambiguity;
- similarity.

"OK" means no finding on any of these.

### Notation (16)

| ID | Structure | Answer | Verdict |
|---|---|---|---|
| notation_01 | order_from_counts (MC) | 9:4 | OK. Metadata: distractor 4:13 is labelled `reversed_part_whole` but is "other part to the whole" (see **C-7**). |
| notation_02 | order_from_counts (typed) | 7:3 | OK. Accepts equivalent forms (14:6), which is right for "write the ratio". |
| notation_03 (v2) | part_part_to_fraction (MC) | 2/11 | OK. R-7 correction verified. |
| notation_04 | form_part_whole (typed) | 12:27 | OK. Answer text "12:27 (or 4:9)" is clear. |
| notation_05 | form_part_whole (MC) | 2:5 | OK. Forms a part:whole ratio from a part:part *ratio*, not from counts (see **4.1**). |
| notation_06 (v2) | part_whole_to_part_part (typed) | 5:7 | OK. The method (subtract from the whole) is **not taught explicitly** (**C-3a**). |
| notation_07 | order_from_counts (MC) | 6:11 | OK. |
| notation_08 | order_from_counts (typed) | 8:5 | OK. The context tag says "visual description", but no visual exists. |
| notation_09 | form_part_whole (MC) | 4:11 | OK. "and nothing else" removes ambiguity well. |
| notation_10 | form_part_whole (typed) | 1:7 | OK. |
| notation_11 | part_part_to_fraction (MC) | 6/11 | OK. |
| notation_12 | part_part_to_fraction (MC) | 7/10 | OK. An abstract context, appropriately simple. |
| notation_13 | part_part_to_fraction (MC) | 5/13 | OK. |
| **notation_14** | part_whole_to_part_part (MC) | 3:7 | **R: ambiguous wording (C-1).** In British English, "Every other member does not swim" usually means *alternate* members. Reword to "The rest of the members do not swim" (as notation_15 does). The maths is correct. |
| notation_15 | part_whole_to_part_part (typed) | 7:4 | OK. |
| notation_16 | part_whole_to_part_part (MC) | 1:3 | OK. "The other cars are not electric" is redundant but harmless. |

### Simplifying (14)

| ID | Structure | Answer | Verdict |
|---|---|---|---|
| simplify_01 | hcf_divide (MC) | 2:3 | OK. Good not-highest-factor distractors (4:6, 6:9). |
| simplify_02 | hcf_divide (typed) | 3:5 | OK. |
| simplify_03 (v2) | hcf_divide (typed) | 4:5 | **M: realism.** 40 teaching assistants against 32 teachers is unusual. Educator to judge. |
| simplify_04 | units_then_simplify (MC) | 1:5 | OK. Length units, as taught. |
| simplify_05 | units_then_simplify (typed) | 3:8 | **R/E: time conversion (×60) is not taught (C-3b).** **M:** 45 minutes of adverts is long. Otherwise correct. |
| simplify_06 | identify_simplest (MC) | 5:8 | OK. |
| simplify_07 | hcf_divide (MC) | 5:12 | OK. |
| simplify_08 | hcf_divide (typed) | 7:9 | OK. |
| simplify_09 | units_then_simplify (typed) | 2:15 | **C-3b:** the mass conversion (kg to g) is not in the lesson or its prerequisites. Mathematically and as a recovery variant it is sound (verified as a fresh, typed, later-session opportunity). |
| simplify_10 | units_then_simplify (MC) | 3:20 | **M: wording.** "A glass holds 300 ml of juice": the question means capacity, so prefer "A glass holds 300 ml". **C-3b** applies (litres to ml). |
| simplify_11 | units_then_simplify (typed) | 1:6 | **C-3b** (×60). Otherwise OK. |
| simplify_12 | identify_simplest (MC) | 7:10 | OK. |
| simplify_13 | identify_simplest (MC) | 11:6 | OK. |
| simplify_14 | identify_simplest (MC) | 9:16 | OK. A good context version of a choice item. |

### Equivalent ratios (16)

| ID | Structure | Answer | Verdict |
|---|---|---|---|
| equivalent_01 | identify_equivalent (MC) | 9:12 | **M:** two distractors use the same misconception (adding 2 and adding 3), which reduces diagnostic range. |
| equivalent_02 | scale_up_missing (typed, g) | 20 | OK. R-8 unit hint verified. |
| equivalent_03 | scale_up_missing (typed, litres) | 12 | OK. The known value is the **second** part, which no lesson example shows (**C-3d**). |
| equivalent_04 (v2) | scale_down_missing (MC) | 4 | OK. R-1 correction verified (factor 5 ≠ answer 4). |
| equivalent_05 | simplify_then_scale (typed) | 15 | OK. |
| equivalent_06 | scale_up_missing (MC) | 9 | OK. A clear context. |
| equivalent_07 | identify_equivalent (MC) | 15:6 | OK. |
| equivalent_08 | identify_equivalent (MC) | 12:3 | OK. |
| equivalent_09 | identify_equivalent (MC) | 4:7 | OK. Recognising equivalence by *dividing* is taught. |
| equivalent_10 | scale_up_missing (MC) | 40 | OK. |
| equivalent_11 | scale_down_missing (typed, cm) | 12 | OK. A good real-world scale-down context. |
| equivalent_12 | scale_down_missing (typed) | 7 | OK. Known second part (**C-3d**). |
| equivalent_13 | scale_down_missing (MC) | 10 | OK. Stating an unsimplified 30:6 is slightly contrived but needed for the structure (**M**). |
| equivalent_14 | simplify_then_scale (MC) | 21 | OK. Rewritten in LC-2R.B (3:7 core). |
| equivalent_15 | simplify_then_scale (typed, ml) | 75 | OK. |
| equivalent_16 | simplify_then_scale (typed) | 20 | OK. Rewritten in LC-2R.B (4:3 core). Known second part (**C-3d**). |

### Sharing (16)

| ID | Structure | Answer | Verdict |
|---|---|---|---|
| share_01 | part_part_share (typed, £) | 35 | OK. |
| share_02 (v2) | part_part_share (MC) | 45 | OK. R-2 correction verified (36 = sharing equally). |
| share_03 | total_from_one_share (typed, litres) | 35 | OK. Taught by paragraph only, with no worked example (**C-3c**). |
| share_04 | total_from_difference (MC) | 66 | OK. Taught by paragraph only (**C-3c**). Strong distractors (198, 42, 24). |
| share_05 | part_whole_share (typed) | 12 | OK. The key misconception (adding the parts) gives a non-integer by design. See **C-4**: that wrong answer is treated as unreadable, not as incorrect. |
| share_06 | part_whole_share (MC) | 72 | OK. The "added the parts" distractor cannot be offered (240 ÷ 13 is not whole), so this item cannot diagnose the lesson's main warning. |
| share_07 | part_part_share (MC, £) | 48 | **S: options show bare numbers** ("48") while feedback says "£48" (**C-5**). |
| share_08 | part_part_share (typed, cm) | 54 | OK. "Longer piece" adds a small, fair identification step. |
| share_09 | part_whole_share (MC) | 50 | OK. Same limitation as share_06. |
| share_10 | part_whole_share (typed, m) | 36 | OK. A good check step (27 m is 3 parts). |
| share_11 | total_from_one_share (MC) | 40 | **M:** "she" for an unnamed cook; "the cook makes" would be neutral. The known share is the second part (fine; the lesson shows the first part). |
| share_12 | total_from_one_share (typed) | 44 | OK. |
| share_13 | total_from_one_share (MC, £) | 63 | **C-5** (bare-number options on a money item). |
| share_14 | total_from_difference (typed) | 49 | OK. |
| share_15 | total_from_difference (MC) | 78 | OK. |
| share_16 | total_from_difference (typed, £) | 77 | OK. |

**Similarity across the pool:**
- No two items share a check, an answer within a structure, or a lowest-terms core.
- Contexts recur (car park, counters, paint, drinks), but always with different reasoning or numbers.
- No near-duplicate stems were found.

## 2. Mathematical correctness summary

- **62 of 62 items are mathematically correct.** I re-derived every answer, distractor, conversion and explanation step by hand. That agrees with the deterministic audits: an independent solver, prompt-number consistency, and checking of every `a op b = c` and `a:b = c:d` statement and every highest-common-factor claim.
- No division by zero, no non-positive values, and no non-whole intermediate values appear in any intended method.
- Every wrong option is genuinely wrong for the question asked. The only allowed overlap is "equivalent but not simplest" on simplify items, which is labelled.
- Every explanation reaches the marked answer. Where useful, it ends with a check (shares add back to the total, or the completed ratio simplifies back).
- **Lesson:** all section and worked-example arithmetic is correct (LC-1R and R-6 checks).

## 3. Pedagogical alignment (lesson ↔ assessment)

| Method assessed | Taught? | Finding |
|---|---|---|
| Part:part order from counts | Yes (red:blue 3:5, order matters) | OK. |
| Part:part vs part:whole notation | Yes (3:5 vs 3:8, ratio ≠ fraction) | OK. A clear LC-1R correction. |
| Part:whole **from a part:part ratio** (notation_05, notation_10) | Implicitly (from counts only) | **S (C-3e):** add one sentence: "If adults:children is 2:3, adults:all is 2:(2+3) = 2:5." |
| Part:whole → part:part (notation_06, 14–16) | **No.** Only the forward direction is shown | **R (C-3a):** add "Red to all is 3:8, so blue is 8 − 3 = 5 parts: red to blue is 3:5." |
| Fraction of the whole from a part:part ratio | Yes (3/8) | OK. |
| Simplify with an HCF | Yes (10:15, WE1) | OK. |
| Simplify with **different units** | Length only (50 cm : 2 m) | **R (C-3b):** items use time (h→min, ×60), mass (kg→g), volume (l→ml) and length. The conversion facts are neither taught nor listed as prerequisites. Add a prerequisite and one line covering the four facts used, or restrict units to those taught. Educator decision. |
| Identify simplest form | Yes (definition) | OK. |
| Equivalent, scale up / down | Yes (2:3 = 8:?, 24:40 = 3:?) | OK. |
| Equivalent, non-whole scale factor | Yes (10:4 = 15:? via 5:2) | OK. The R-6 addition is aligned. |
| Missing value when the **second** part is known (equivalent_03, 12, 16) | **No example** | **S (C-3d):** one example with `?:28` would close it. The method is identical, but KS3 learners often lose the order. |
| Share a total, part:part | Yes (WE3 and practice bank) | OK. |
| Share a total, part:whole | Yes (3:8 of 40) | OK. |
| Total from one share | Paragraph only (4:5, 12 l) | **S (C-3c):** no step-by-step worked example. |
| Total from a difference | Paragraph only (3:7, +20) | **S (C-3c):** no worked example. This is the hardest method in the pool (difficulty 3). |

**Prerequisites listed:** times tables and division, and common factors / HCF. Missing: **metric and time unit conversions** (C-3b), and reading a fraction as part of a whole (implicitly assumed; acceptable at KS3).

**Age suitability:**
- All content sits within the KS3 "Ratio, proportion and rates of change" strand.
- Numbers stay at or below 3,000 and all working is whole-number.
- Contexts are age-neutral and non-sensitive. Money amounts are realistic.
- Reading load is moderate. The longest stems (simplify_05, equivalent_11, notation_14) are still short.

## 4. Reasoning-structure assessment

| Objective | Structures | Assessment |
|---|---|---|
| Notation | order_from_counts; part_part_to_fraction; form_part_whole; part_whole_to_part_part | **Defensible, with one overlap to review (E).** `form_part_whole` (from a ratio: notation_05, notation_10) and `part_part_to_fraction` both rely on the same step, adding the parts to get the whole; only the output notation differs (2:5 vs 2/5). The ratio-vs-fraction distinction is a real KS3 misconception, so separate structures are arguable, but an educator should confirm. `form_part_whole` also mixes two entry points: from counts (04, 09) and from a ratio (05, 10). Consider splitting or relabelling. |
| Simplify | hcf_divide; units_then_simplify; identify_simplest | **Weakest objective (E).** Only 3 structures, so T1 (at least 3) leaves **no slack**: all three must be demonstrated. `identify_simplest` is recognition of the same idea (is the HCF 1?) rather than separate reasoning, and it is choice-only with 4 variants. A learner who fails three of the four can never complete simplifying (reported honestly as `noneRemaining`). A fourth structure, or a typed form of identification, would be the remedy. |
| Equivalent | identify_equivalent; scale_up_missing; scale_down_missing; simplify_then_scale | **Defensible.** Scale up and scale down share a method but target different errors (`multiplied_instead_of_divided`, `subtracted_same_number`). simplify_then_scale is genuinely harder. |
| Share | part_part_share; part_whole_share; total_from_one_share; total_from_difference | **Strong.** Four genuinely different methods for "what one part means". |

**Typed and multiple-choice balance:**
- 27 typed, 35 MC.
- Every objective has at least 6 typed items across at least 2 typed structures.
- Three structures are choice-only (fraction, identify simplest, identify equivalent). T2 (at least 1 typed) and D-3 keep guessing from carrying an objective.

## 5. Practice diversity

- Each structure has 4–5 variants with **distinct lowest-terms ratios** (tested).
- Contexts: 2–4 per structure. Notation and sharing are richest. `identify_equivalent`, `identify_simplest` and `simplify_then_scale` have only 2 contexts each, mostly bare symbolic.
- Difficulty runs 1–3 by reasoning-step count. Difficulty 3 is concentrated in simplify_then_scale, the from-one-share and from-difference structures, and two units items, which is appropriate.
- **MC answer-position bias (R, C-2).** The correct option is in position B for **17 of 35** MC items (49%); A 5, C 9, D 4. Options are not shuffled. A learner who notices "it's usually B" gains an advantage, which also weakens the D-3 anti-guessing rule. The bias sits in the mixed structures; the choice-only structures are balanced. The exposure key sorts option values, so rebalancing positions does not change exposure identity, but contract D-11 must say whether an order-only change needs a version bump.

## 6. Recovery-policy evaluation

- **Anti-memorisation:**
  - a question counts only on first sight (exposure keys, one per check and option set);
  - seen items are never re-offered;
  - variants differ in their mathematics, not just story nouns;
  - spacing blocks recovery within the failing session, including after a resume.

  All of these are verified by the ten scenarios. Memorising an answer earns nothing; only the method transfers.
- **simplify_09:** a genuine opportunity. It is fresh, typed, in a later composed session and unassisted. One correct answer recovers units-then-simplify, and a single MC variant cannot.
- **Hints:** no hint or reveal path exists in the app; the engine excludes any assisted answer.
- **Threshold description:**
  - "Threshold met for now" plus "This is a check on your answers so far, not a final grade" is appropriately provisional.
  - "Threshold" is adult jargon for KS3 (see section 7).
  - The rule sentence is accurate but about 55 words long.
- **Fairness after failure:** the composer puts a fresh variant of the failed structure first, preferring typed. With the 62-item pool every objective stays reachable after a single failure per structure.
- **F-1 (typed preference only in the first recovery slot): recommend correcting, via a contract amendment, before a learner pilot (S).**
  - The change is small and does not touch T1–T4.
  - It removes an avoidable extra session when two structures fail together (scenario 2, `share_11`).
  - It reduces reliance on two consecutive MC answers, which the position bias (C-2) currently weakens.
  - It should not be changed without that contract review.
- **C-4, decimal and fraction typed answers (E, contract):**
  - `9.8` on an integer item, or `2.5:1` on a ratio item, is treated as *unreadable*: it is not marked and not stored, and the learner is asked for a whole number.
  - For part:whole items, the main misconception (adding the parts) produces exactly such a decimal (share_05: 54 ÷ 11 × 2). The learner therefore gets a free retry and an implicit hint, and the misconception is never recorded.
  - Recommendation: an educator and contract decision on whether a well-formed non-integer number is marked *incorrect* rather than invalid. This touches answer marking, not the v3 threshold.

## 7. Accessibility and wording issues

The evidence below comes from code and widget tests only. **No physical TalkBack acceptance is claimed.**

| Item | Finding | Severity |
|---|---|---|
| Typed hints (R-8) | Per-item hints name the unit and say the unit is optional. Wrong units are explained, never marked. Widget-tested at 1.3× text, with field height ≥ 48 dp. | OK |
| Invalid-input message | "Enter a whole number, for example 12." combined with C-4 acts as a method hint. | E (C-4) |
| MC options on unit and money items | Bare numbers ("48", "40") while feedback shows "£48". Stems state the unit, so the meaning is clear, but the display is inconsistent. | S (C-5) |
| Ratio and fraction options read aloud | No spoken form is supplied. Screen readers may announce "9:4" as a time ("nine oh four") and "2/11" as a date. | S: **device TalkBack check required** |
| Results states | "Not assessed yet", "Started: not enough evidence yet", "Developing", "Threshold met for now", "Check again". | E: "Check again" reads like an instruction to re-check an answer, not a status. "Threshold met" is jargon. Needs educator and linguistic review (D-12). |
| Threshold rule text | About 55 words in one sentence. | S: split into a short list for KS3 readability. |
| Availability lines | "New questions for this are ready." / "…in your next practice session." / "There are no new questions for this right now. Practice still helps, but it won't change this status until new questions are added." Honest and clear. | OK (D-12 review) |
| One-time recalculation notice | Says what changed and why, that all answers are kept, and the change log. Shown once and acknowledged. | OK. "Why: answers from other activities and repeated kinds of question no longer count on their own" is dense; E. |
| Navigation | "Question n of N", Check disabled until an answer is given, feedback only after Check (tested), Next / See results / Practise again, Back to the lesson, mid-session resume. | OK (widget-tested) |
| Locales | Assessment items are English in every locale. de-CH shows the "lesson is in English" notice. LC-2R.A keys are still PENDING Swiss review. | Linguistic review |
| Legacy policy-2 strings | Used only as a fallback without a policy-3 ledger; not shown for this lesson. | OK |

## 8. Content-provenance findings

- **All 62 items:**
  - `authorship: original`;
  - `sources: []`;
  - `reviewStatus: pending_educational_review`;
  - sprint `LC-2` or `LC-2R.B`;
  - revisions documented on the 5 revised items (contentVersion 2).
- **Pack, registry and lesson:** all `pending_educational_review`. The registry records only *engineering* approval of the mapping (LC-2R.A, D-1), which it states.
- **No source-book passages or imports:** the pack note says no book, extract, question bank or third-party resource was used. No source or licence identifiers appear in any asset.
- **No new licence claims:** the only "licence" mentions are statements that C-6 is unresolved.
- **The legacy bank is excluded from v3:**
  - the lesson's practice set is `evidenceRole: practice_only`, `evidenceRoleReason: provenance_unresolved_c6`;
  - the ledger counts bank answers only as history (`bankAnswers`);
  - scenario 7 and the widget tests confirm bank answers never count.
- **C-6 remains explicitly unresolved.** The lesson provenance still says its practice questions are "referenced, unchanged, from the existing KS3 practice pack", whose authorship and licence are unknown.

## 9. Required corrections

None of these was made; this review is read-only.

| ID | Correction | Severity | Touches |
|---|---|---|---|
| C-1 | notation_14: replace "Every other member does not swim" with "The rest of the members do not swim". | R | Item text (wording-only; D-11 decides the version) |
| C-2 | Rebalance the MC correct-answer positions (currently 49% B), or present options in a deterministic per-item shuffled order. | R | Pack option order and the D-11 decision |
| C-3a | Lesson: teach part:whole → part:part (subtract from the whole). | R | Lesson text |
| C-3b | Units: list the conversion facts as prerequisites and teach them in one line (time ×60, kg/g, l/ml, m/cm), or restrict items to the units taught. | R/E | Lesson, or items |
| C-3c | Worked examples for "total from one share" and "total from a difference". | S | Lesson |
| C-3d | A lesson example where the known value is the second part. | S | Lesson |
| C-3e | A sentence on forming part:whole from a part:part ratio. | S | Lesson |
| C-4 | Decide whether well-formed decimal or fraction inputs are marked incorrect rather than invalid. | E (contract) | Answer marking only |
| C-5 | Show £ (and optionally units) on money MC options. | S | Options or rendering |
| C-6 | Bank provenance and licence (existing). | Release | Bank |
| C-7 | Merge the misconception labels `reversed_part_whole` and `other_part_whole`, which name the same error in two kinds. | S (metadata) | Labels only |
| C-8 | F-1: prefer typed in every recovery slot, after a contract amendment. | S | Composer, after review |
| C-9 | Simplify: add a fourth structure, or a typed identification form, so T1 has slack. | E | Content |
| C-10 | Results wording: "Check again", "Threshold met", the length of the rule sentence. | E/S | ARB, with linguistic review |
| C-11 | Minor wording: simplify_10 ("holds 300 ml"); share_11 neutral pronoun; simplify_03 and simplify_05 realism; equivalent_01 distractor variety. | M | Item text |
| C-12 | Physical TalkBack check of ratio and fraction announcements and the R-8 hints. | S | Device UAT |

## 10. Human educator review checklist

A qualified mathematics educator, authorised for this project, should confirm or reject each of the following and record the decision with name, role and date in an approval record. This automated review cannot fill that record.

- [ ] Each of the 62 items: correctness, KS3 suitability, clarity, and the misconception each wrong option targets. Use sections 1–2 as a starting point, not as a verdict.
- [ ] C-1 rewording of notation_14.
- [ ] The lesson additions C-3a–C-3e, especially the scope of units (C-3b).
- [ ] D-1, the structure registry. In particular:
  - the notation overlap (section 4);
  - whether simplify with 3 structures is acceptable (C-9);
  - whether choice-only structures may count.
- [ ] D-2, the thresholds (T1 ≥ 3 structures, T2 ≥ 1 typed, T3 ≥ 2 sessions, T4 3 of the last 4) as a fair *provisional* check for KS3.
- [ ] D-3, recovery by one typed answer or two consecutive correct MC answers, together with C-2 and F-1 (C-8).
- [ ] C-4, how decimal inputs are marked.
- [ ] D-12, learner wording: Results states, availability lines, notice, unit hints (C-10).
- [ ] Whether a part:whole *ratio* (e.g. 5:12) is the notation the target schools use, or a fraction is preferred.
- [ ] C-6, the decision on the legacy bank.
- [ ] Sign-off record (name, role, date, scope), plus Swiss linguistic sign-off for the locales.

## 11. Educational GO/NO-GO recommendation

**Educational: NO-GO** (unchanged).

The content is mathematically sound (62/62) and the evidence engine resists memorisation and guessing as designed. It is not ready for educator sign-off until:
- the three R corrections are made: C-1, C-2, C-3a and C-3b (or the C-3b scope decision);
- a human educator completes section 10.

After those corrections, the pathway is a reasonable candidate for a **supervised educator pilot**, not a public release.

**Public release: NO-GO.** It is blocked by:
- educator approval;
- C-6;
- Swiss linguistic review;
- the release-gate completeness pin (pre-existing, 66/67/67);
- device TalkBack UAT.

## 12. Recommendation for controlled Git integration

1. **Do not merge to `main`.** Nothing in this pathway is approved.
2. **`36e6520` is suitable for a controlled engineering integration** into the working integration line, as a non-fast-forward merge on top of `d391223` in a fresh worktree, with the full suite re-run there. All content stays `pending_educational_review`, and the existing release gate keeps it out of any production build. Reasons:
   - verification is green (lesson suites 239/0, full suite 3,577/0, analyze clean);
   - the changes are self-contained (lesson assets, the pack, R-8 unit handling, tests, docs);
   - the evidence policy is unchanged.
3. **Correction order:** make the R corrections (C-1, C-2, C-3a/b) as **one separate, reviewable commit** on `feat/lc2rb-ratio-content` *before* integration if possible, so the integrated pathway already meets the pilot bar. The contract items (C-4, C-8 F-1) go through a contract amendment first, in their own commits.
4. Keep the generated-file differences (registrants, `untranslated_messages.txt`) out of every integration commit.
5. No push, PR or merge was made by this review.

---

## Addendum: corrections made after this review (LC-2R.C)

Sections 1–12 above are the audit as written at `36e6520`. They have not been edited. This addendum only records what happened to the findings afterwards. Details and evidence are in [LC2RC_EDUCATIONAL_CORRECTIONS.md](LC2RC_EDUCATIONAL_CORRECTIONS.md).

| Finding | Status after LC-2R.C |
|---|---|
| C-1, notation_14 wording | **Corrected.** Wording only; item contentVersion 2; same exposure key. |
| C-2, answer-position bias | **Corrected.** Seeded per-item display order; correct positions A/B/C/D went from 5/17/9/4 to 8/10/8/9; the 4 correct answers in session 1 went from all B to one in each position. |
| C-3a, part:whole → part:part not taught | **Corrected.** Learn text plus worked example 4, with a check step. |
| C-3b, unit conversions not taught | **Corrected.** Unit facts in the Learn text, worked example 5 (kg/g) and a new prerequisite. |
| C-3c, worked examples for one share and for a difference | **Open** (taught in paragraphs only; S). |
| C-3d, known value in the second part | **Corrected** (one Learn sentence). |
| C-3e, part:part → part:whole from a ratio | **Corrected** (one Learn sentence). |
| C-4, decimals treated as unreadable | **Corrected** by input contract 2 (contract amendment A-1). Educator to confirm. |
| C-5, £ missing on money options | **Open** (S). |
| C-6, bank rights | **Open** (release blocker). |
| C-7, misconception labels | **Open** (S, metadata). |
| C-8 / F-1, typed preference only in the first recovery slot | **Corrected** (amendment A-1). |
| C-9, simplify has only 3 structures | **Open** (E). |
| C-10, Results wording | **Reworded**; English and Swiss drafts are pending linguistic and educator review. |
| C-11, minor wording | **Open** (M). |
| C-12, physical TalkBack check | **Open** (device UAT). |

Educational acceptance and public release remain **NO-GO**.

## Addendum 2: corrections made in LC-2R.D

The table above records LC-2R.C and is left as written. This second table records only what LC-2R.D did with the findings that were still open. Details and evidence are in [LC2RD_FINAL_EDUCATIONAL_PREPARATION.md](LC2RD_FINAL_EDUCATIONAL_PREPARATION.md).

| Finding | Status after LC-2R.D |
|---|---|
| C-3c, worked examples for one share and for a difference | **Corrected.** Worked examples 6 (total from one share, 7:8) and 7 (total from a difference, 9:5), each with a check step and a "why it works" step. Lesson contentVersion 6. |
| C-5, £ missing on money options | **Corrected.** Money options show "£" for display only; values, marking and exposure keys are unchanged. |
| C-6, bank rights | **Open** (release blocker; unchanged). |
| C-7, misconception labels | **Corrected.** 11 labels replaced by 10, on 42 options and 11 targets of 9 typed items; a closed label vocabulary is now tested. |
| C-9, simplify has only 3 structures | **Decided, not built.** A fourth structure is proposed for educator review; three structures are kept, and the limits are documented and tested. |
| C-10, Results wording | Unchanged since LC-2R.C; still pending linguistic and educator review. |
| C-11, minor wording | **Corrected** for simplify_05, simplify_10 and share_11 (item contentVersion 2, same exposure keys). simplify_03 and equivalent_01 were reviewed and left for the educator. |
| C-12, physical TalkBack check | **Open** (device UAT). |

Educational acceptance and public release remain **NO-GO**.
