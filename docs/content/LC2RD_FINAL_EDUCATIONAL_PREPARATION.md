# LC-2R.D: Final educational preparation (KS3 Ratio)

**Date:** 2026-12-01.

**Branch:** `feat/lc2rb-ratio-content`, on top of `fa1729b` (LC-2R.C), worktree `unified_math_tutor_lc2rb_ratio`.

**Inputs:**
- [LC2RB_EDUCATIONAL_ACCEPTANCE_REVIEW.md](LC2RB_EDUCATIONAL_ACCEPTANCE_REVIEW.md), the automated preparatory audit. Its findings are unchanged; a second addendum records this sprint.
- [LC2RC_EDUCATIONAL_CORRECTIONS.md](LC2RC_EDUCATIONAL_CORRECTIONS.md), the previous correction sprint.

> **Engineering and content preparation only.** No educator, linguist or rights holder has reviewed or approved anything here. Every item, the pack and the lesson stay `pending_educational_review`. **Educational acceptance and public release remain NO-GO.**

**What this sprint changed, in one line each:**
- **C-3c:** two new worked examples, for a total from one share and for a total from a difference.
- **C-5:** money options now show "£".
- **C-7:** misconception labels now name one error each, from a closed, tested vocabulary.
- **C-9:** a fourth simplifying structure is proposed, not built; the three-structure limits are documented and tested.
- **C-11:** three item prompts reworded; three sharing explanations gain a check step.

**What did not change:**
- the 62-question pool, its answers, options, correct indices, check data and exposure keys (pinned by a SHA-256 test);
- the 15 reasoning structures and the structure registry;
- the v3 evidence policy and thresholds T1–T4, D-3, spacing and freshness;
- the answer display order (A/B/C/D still 8/10/8/9);
- the input contract (version 2) and every learner record.

**Versions:** lesson `contentVersion` 5 → 6; pack 4 → 5; items simplify_05, simplify_10 and share_11 1 → 2.

**Boundaries kept:**
- no new subjects, topics or questions;
- no book ingestion, Ollama, GPU or WSL pipeline changes;
- no Firebase, billing or other production-service changes;
- no Pixel or ADB;
- no new or changed l10n strings, so no new Swiss drafts;
- the protected checkout is unchanged (`5f49c50`, 24 pending changes, fingerprint `6ffe17451c970287`, checked before and after);
- generated files (plugin registrants, `untranslated_messages.txt`) stay uncommitted, as before.

---

## 1. C-3c: worked examples

Both methods were assessed (share_03, 11, 12, 13 and share_04, 14, 15, 16) but taught only by one Learn paragraph each. Two worked examples now teach them step by step, in the same format as worked examples 1–5.

### Worked example 6: finding the total from one share

> A trail mix contains raisins and peanuts in the ratio 7:8 by mass. A bag of the mix contains 184 g of peanuts. What is the mass of the whole bag?

| Step | What the learner reads | Working |
|---|---|---|
| 1. Identify the parts | 7:8 compares raisins with peanuts, so it is part:part. Raisins are 7 parts, peanuts 8 parts. | raisins : peanuts = 7:8 |
| 2. One part, and why | Every part has the same mass, so divide the known mass by **its own** number of parts. Do not divide by 15: the 184 g is the peanuts only. | one part = 184 g ÷ 8 = 23 g |
| 3. The whole | The whole bag is all the parts together. | 7 + 8 = 15 parts, and 15 × 23 g = 345 g |
| 4. Check | Work out the raisins and add the shares; they must make the total and keep the ratio. | raisins = 7 × 23 = 161 g; 161 g + 184 g = 345 g; 161:184 = 7:8 |

**Answer:** 345 g.

- The **known share is the second part**. The Learn paragraph already shows a known first part (red paint, 4:5), so the two together cover both cases the items use (share_11 and share_13 give the second part).
- The "do not divide by 15" warning targets the error the items' distractors test (`known_share_used_as_one_part`).

### Worked example 7: finding the total from a difference

> A plank is cut into two pieces in the ratio 9:5. The longer piece is 76 cm longer than the shorter piece. How long was the plank before it was cut?

| Step | What the learner reads | Working |
|---|---|---|
| 1. Identify the parts | 9:5 compares the longer piece with the shorter: part:part. | longer : shorter = 9:5 |
| 2. Why it works | Every part is the same length, so the longer piece is longer *only because it has more parts*. The difference is a number of parts too. | 9 − 5 = 4 parts |
| 3. One part | Those 4 parts make the 76 cm difference. Do not use 76 cm as one part, or as the whole plank. | one part = 76 cm ÷ 4 = 19 cm |
| 4. The whole | The whole plank is all the parts. | 9 + 5 = 14 parts, and 14 × 19 cm = 266 cm |
| 5. Check | Work out each piece; the difference and the total must both come back. | longer = 9 × 19 = 171 cm; shorter = 5 × 19 = 95 cm; 171 − 95 = 76 and 171 + 95 = 266 |

**Answer:** 266 cm.

- Step 3's warning targets `difference_used_as_one_part` (the 198 and 390 distractors) and stopping at a share.
- This is the only worked example with five steps; the check needs both the difference and the total.

### Why these numbers

- Both examples are original, written for this app; no textbook example was used or adapted.
- **No assessed question's numbers are reused** (tested):
  - neither ratio appears, in either order, in any item's check data;
  - no known value, part size, share or total appears in any item's check data;
  - neither answer (345, 266) is the answer to any assessed item.
- WE6 was first drafted with 8:3. The new test rejected it because 3:8 is used by equivalent_10 and share_16, so it was changed to 7:8 before anything was committed.
- Units are written on every quantity in the working (g, cm), and in the answer.

### Coverage now

Every assessed sharing method has a worked example (tested):

| Method | Taught by |
|---|---|
| Share a total, part:part | WE3 |
| Share a total, part:whole | Learn paragraph (3:8 of 40) |
| Total from one share | Learn paragraph (first part known) + **WE6** (second part known) |
| Total from a difference | Learn paragraph + **WE7** |

## 2. C-5: money formatting

**Rule:** an item whose check data names a currency shows that symbol before every option: "£48", not "48". Every other option shows its value as authored.

| Item | Before (display order) | After |
|---|---|---|
| share_07 | 36, 42, 12, 48 | £36, £42, £12, £48 |
| share_13 | the four amounts | the same amounts with "£" |

These are the only two money multiple-choice items. The two money typed items (share_01, share_16) already accept "£" in the answer and show "£" in their feedback; they are unchanged.

**What stays the same:**
- the option values, the correct index and the marking (`markDisplayedChoice` still compares values);
- the exposure keys, so no learner's "seen" status changes;
- the display order, which is seeded from the exposure key;
- the feedback text, which already said "£48" and now matches the option exactly (tested);
- learner records, which store the result and never the option text;
- the option tile's semantics: it is still one button in a mutually exclusive group with a selected state. Its label is the tile text, now "£48".

**Guard:** binding fails if a currency is declared on any item whose options are not plain amounts, so "£" can never appear on a ratio or a fraction (tested).

**Implementation:** `LessonAssessmentItem.optionLabel` and `displayOptionLabels` in `lesson_assessment.dart`; the practice entry uses them in `lesson_practice_resolver.dart`. It is display only.

**Not done:** units (g, cm, litres) are not added to the options of unit items. The brief asked only for £. Unit items state the unit in the prompt, and the feedback shows it.

## 3. C-7: misconception-label findings

Labels are review metadata. They explain which error each wrong option is designed to reveal. They are never shown to learners, never stored in records, and never part of an exposure key (tested). Renaming them changes no learner's evidence, so no item version was bumped for this.

### Findings

Every label on every option (35 multiple-choice items) and every `targetMisconceptions` entry (27 typed items) was checked against the calculation that produces it.

| # | Defect type | Old label(s) | What was wrong | New label |
|---|---|---|---|---|
| 1 | One label, two mistakes | `reversed_part_whole` | On notation_01 and 07 (asked **part:part**), it named "the other part compared with the whole": wrong part *and* wrong form. On notation_09 (asked **part:whole**) it named only "wrong part". | `other_part_to_whole_for_part_part` (01, 07); `other_part_to_whole` (09) |
| 2 | Two labels, one mistake | `rest_to_whole` | notation_14 and 16 (asked part:part) have exactly the notation_01/07 mistake, under a different name. | `other_part_to_whole_for_part_part` |
| 3 | Two labels, one mistake | `other_part_whole` | notation_05 (and typed notation_10) have exactly the notation_09 mistake, under a different name. | `other_part_to_whole` |
| 4 | Label contradicts the calculation | `ratio_read_as_fraction`, `reversed_ratio_read_as_fraction` | The calculation is "asked part over the other part". When the **second** part is asked (notation_11, 13), the option called "ratio read as fraction" (6/5) is *not* the ratio read as a fraction, and the literal reading (5/6) was called "reversed". | `part_over_other_part`, `other_part_over_part` |
| 5 | Describes the answer, not the error | `not_simplest` (12 options) | It says what the option is ("not simplest"), not what the learner failed to do. | `missed_common_factor`, with the existing `params.factor` naming the factor that was missed (tested to equal the HCF) |
| 6 | One label, two mistakes | `gave_other_share` | On share_02 and 07 (asked for a **share**) it means "worked out the other part's share". On share_11 and 13 (asked for the **total**) it means "stopped at the share that was not given". | `answered_other_part` (02, 07, typed 01, 08); `stopped_at_other_share` (11, 13, typed 03, 12) |
| 7 | Two labels, one mistake | `gave_the_rest` | share_06 and 09 (part:whole) give the other part's share: the same mistake as #6's first meaning. | `answered_other_part` |
| 8 | Describes the answer | `gave_larger_share`, `gave_smaller_share`, `one_part_only` | They name the number given, not the error, which is stopping before the total. | `stopped_at_larger_share`, `stopped_at_smaller_share`, `stopped_at_one_part` |

**Scale:** 11 labels were replaced by 10, on 42 options and on 11 targets of 9 typed items. No option value, correct answer or item version changed.

### Reviewed and kept

| Label(s) | Why it was kept |
|---|---|
| `part_whole_instead_of_part_part` / `part_whole_kept_for_part_part` (and the part:part pair) | They name different behaviours: *forming* the wrong kind of ratio from counts, and *not converting* a ratio that was given. An educator may prefer to merge each pair; listed in section 8. |
| `added_same_number` twice on equivalent_01 (+2, +3) | The same error with different parameters. It is correctly labelled; the lack of variety is a C-11 content point (section 5). |
| `other_part_fraction`, `other_part_unchanged`, `common_factor_not_highest`, `no_unit_conversion`, `shared_equally`, `divided_by_part`, `difference_used_as_one_part`, `known_share_used_as_one_part`, the equivalent-ratio labels | Each names one error, on one kind of question, and matches its calculation. |

### Regression tests (`test/lesson_lc2rd_preparation_test.dart`, `lesson_assessment_content_test.dart`)

- **Closed vocabulary:** every label must be one of 31 defined labels, each allowed only on the check kinds listed for it. A new label, or an old one reused on a new kind of question, fails until it is deliberately added.
- **No unused vocabulary:** every defined label is used.
- **Retired labels:** none of the 11 old names appears anywhere in the pack.
- **One option per error:** no two options in an item claim the same label with the same parameters.
- **Recomputation:** every distractor is recomputed from its label and the item's check data, independently of the pack (existing test, now with the new definitions).
- **Spot checks** for the cases above: notation_11's 6/5, the "other part to the whole" family, and share answers versus early stops.
- **Metadata only:** labels never appear in exposure keys or learner records.

## 4. C-9: simplifying-structure decision

### The question

The simplifying objective has three structures (`hcf_divide`, `units_then_simplify`, `identify_simplest`). T1 needs three demonstrated structures, so all three are required and there is no slack. Is there a genuinely different **fourth method** of simplifying a ratio that belongs in this lesson?

### Candidates considered (method, not surface)

| Candidate | Different method? | Verdict |
|---|---|---|
| Different numbers, contexts, units or response type for the existing three | No | Rejected by the brief's rule. A typed form of `identify_simplest` is the same reasoning with a different response type. |
| "Is this simplified correctly?" error analysis | No. It is recognition of the same HCF idea as `identify_simplest`. | Rejected. |
| Forming the ratio from a context first (e.g. from a total), then simplifying | No. It is notation plus `hcf_divide`, two existing methods in sequence. | Rejected. |
| Writing a ratio in the form 1:n | Partly: divide both parts by the first part. | Not this lesson. It is a separate KS3/KS4 skill, and it produces non-whole parts, which this lesson's contract (whole-number ratio answers) does not mark. |
| **Clear non-whole parts, then simplify** (e.g. 0.6:1.5 → ×10 → 6:15 → 2:5; ½ : ¾ → ×4 → 2:3) | **Yes.** First multiply both parts by the same number to make them whole, then divide by the HCF. This is the only candidate where the learner does something no existing structure asks for, and the step goes in the opposite direction to the others. | **Defensible. Proposed (not built).** |
| Simplifying a three-part ratio (e.g. 12:18:30 → 2:3:5) | Yes, in one respect: the common factor must divide *all three* parts. A pair sharing a factor is not enough (6:10:15 cannot be simplified at all). | Defensible, but needs a three-part answer format that the app does not have. Recorded as a second option. |

### Decision

- **A defensible fourth structure exists:** `ks3_ratio.simplify.clear_non_integer_parts`, "make the parts whole, then simplify". It is **proposed for educator review, not built.**
- **Three structures are kept for now.** No content was manufactured to reach four, and the threshold is unchanged (tested: T1 = 3, T2 = 1, T3 = 2 sessions, T4 window 4).

**Why it was not built in this sprint:**
1. The lesson currently says "In this lesson every ratio has whole-number parts". Adding the structure means new teaching text and a worked example, then educator approval of that scope.
2. The structure must go through the D-1 registry review like the other 15.
3. It needs at least 4 original variants, at least one typed, with distinct lowest-terms answers.
4. Whether decimal and fraction ratios belong at this point in the target schools' KS3 scheme is an educator decision.

**What it would need when approved:**
- Learn text plus a worked example;
- 4–5 items (decimal and fraction parts; at least 1 typed);
- a registry entry and the D-1 note;
- the C-2 balance check re-run, because adding items changes the pool's answer positions.

The answers would still be whole-number ratios, so input contract 2 marks them unchanged.

### Limits of the provisional threshold meanwhile

These limits are documented for the educator and pinned by a test:

- **No slack in T1 for simplifying.** All three structures must be demonstrated. On the other three objectives a learner can miss one structure entirely.
- **`identify_simplest` is choice-only, with 4 variants.**
  - After any wrong answer, D-3 needs two correct answers in a row; there is no typed recovery.
  - Over every right/wrong sequence on its four variants, **5 of 16 use up the structure without demonstrating it**. As few as **2 wrong answers** can do this, for example wrong, right, wrong, right.
  - The learner then sees "There are no new questions for this yet…" (`noneRemaining`). The objective cannot reach "Shown so far" until items are added.
  - This is honest, but strict for one objective. A fourth structure, or more `identify_simplest` variants, is the remedy. The threshold is not.
- The other two structures have typed variants (`hcf_divide` 3 of 5, `units_then_simplify` 3 of 5), so one correct typed answer recovers them (D-3, F-1).

## 5. C-11: wording corrections

### Prompts changed (item `contentVersion` 1 → 2, with a `provenance.revision` note)

| Item | Before | After | Why |
|---|---|---|---|
| simplify_05 | "A film lasts 2 hours. The adverts before it last 45 minutes. … advert time to film time" | "A train journey takes 2 hours. Charlie reads a book for 45 minutes of the journey. … reading time to journey time" | 45 minutes of adverts was unrealistic (audit M). Same quantities (45 min : 2 h) in the same order; input label updated to match. |
| simplify_10 | "A glass holds 300 ml **of juice** and a jug holds 2 litres. … the glass's **volume** to the jug's **volume**" | "A glass holds 300 ml and a jug holds 2 litres. … the **capacity** of the glass to the **capacity** of the jug" | It mixed what the glass contains with what it can hold; it now compares capacities on both sides. The first explanation step says "capacities". |
| share_11 | "…A cook uses 25 g of oats. How many grams of topping does **she** make…" | "…does **the cook** make…" | An unnamed role was given a gender. |

**Version rule applied:** a change to the prompt the learner answers bumps the item version (the C-1 precedent).
- An answer to the old wording stays in history and stops counting, as for C-1 (tested on share_11).
- The numbers and options are unchanged, so under D-11 the exposure key is unchanged (tested against the fa1729b keys), and a learner who saw the old wording has still seen the question.

### Explanations changed (no version bump)

share_05 had no check step. share_06 and share_09 ended with a sentence about the distractor rather than a check. All three now end with a check that adds the shares back to the total. For example:

> share_06: "Check: the pupils who do not walk are the other 10 − 3 = 7 parts, so 7 × 24 = 168 pupils, and 72 + 168 = 240."

Every sharing explanation now contains a check (tested), as the Learn text teaches.

Explanations are shown only after the answer is marked, so they cannot change what was answered. Under the contract (§3.1), only the item version decides whether an answer counts, so these edits do not bump it. **Educator to confirm** that rule (section 8).

### Reviewed and left for the educator

| Item | Audit point | Why it was not changed |
|---|---|---|
| simplify_03 | 40 teaching assistants and 32 teachers "unusual" | Plausible: many English primary schools employ as many teaching assistants as teachers, or more. A context change would cost a version bump for little gain. Educator to judge. |
| equivalent_01 | Two distractors use "add the same number" (+2, +3) | Changing a distractor value changes the exposure key and the C-2 display order. Out of scope ("do not change values"); listed for the educator. |
| notation_16 | "The other cars are not electric" is redundant | Harmless; it mirrors the wording of notation_14 and 15. |
| equivalent_13 | "by weight" for a mass in kg | Everyday British usage; "by mass" is the stricter term. Educator to choose. |

### Swept and found consistent

- **Terminology:** "highest common factor", part:part / part:whole, "simplest form" and "equivalent" are used the same way in the Learn text, the worked examples and all 62 explanations.
- **Units:** every typed unit item names its unit in the prompt, the input label, the hint and the answer text. The unit facts the items need are all in the Learn text (LC-2R.C, tested).
- **Instructions:** every typed hint still says "whole number". Under input contract 2 a readable decimal is marked rather than retried, so the hint is an instruction, not a free second chance.
- **Teaching ↔ assessment:** every method used by an item is now taught by a Learn paragraph or a worked example (LC-2R.C section 5, plus WE6 and WE7 above).

**Pronouns:** a reviewed-list test allows gendered pronouns only where the prompt names the person. Today that is share_03 ("Ella … she").

**Content-review status:** unchanged. Everything remains `pending_educational_review`.

**Swiss localisation:** no ARB key was added or changed, so there are no new Swiss drafts. The lesson and pack text are English-only (`textLocales: en-GB`), as before.

## 6. Mathematical validation

| Check | How | Result |
|---|---|---|
| All 62 answers, distractors and explanation statements | Recomputed from check data by an independent solver; every `a op b = c` and `a:b = c:d` statement evaluated | Pass |
| Pool identity | SHA-256 over every item's id, exposure key, check data, option values or typed answer, and correct index, computed at `fa1729b` before any edit: `dda681f0…99754fa` | Unchanged |
| Correct answer values | Part of the fingerprint | Unchanged |
| Objective and structure mappings | Registry and per-item tests | Unchanged (15 structures; simplify still 3) |
| Exposure keys | Fingerprint, plus the golden keys of the three reworded items | Unchanged |
| Display positions | Counted over the 35 MC items | 8/10/8/9, unchanged |
| Misconception labels | Recomputed per label; closed vocabulary | Pass |
| WE6 / WE7 arithmetic | Recomputed from their check data; every working line checked; no reuse of pool numbers | Pass |
| All 7 worked examples | Existing WE1–WE5 tests plus the two new ones | Pass |
| Recovery scenarios | All 10 LC-2R.B scenarios | Pass |
| Historical records | An older-version answer stays in history and does not count; labels never appear in records | Pass |

## 7. Test results

| Check | Result |
|---|---|
| `flutter analyze` | No issues |
| Lesson suites (`test/lesson_*.dart`, includes the 10 recovery scenarios) | **296 passed, 0 failed** |
| Full selected suite (283 files; the documented hanging `practice_screen_continue_learning_resume_test.dart` excluded) | **3,626 passed, 0 failed** (4 batches: 865 + 822 + 1,080 + 859; 3,603 at LC-2R.C) |
| Swiss approval-gate tests (`scripts/test_l10n_approval_gate.py`) | 22 passed (pending counts unchanged: 556/534/458) |
| Release-gate tests (`scripts/test_release_build_gate.py`) | 25 of 26 pass; the completeness pin still fails at 66/67/67 missing keys, as before this sprint and unchanged by it |

**Distinction guards:** none was weakened.
- The C-1/C-2/C-4/F-1 tests are unchanged, except that two option assertions (one in the C-2 test, one in the practice-flow widget test) now compare the displayed labels, which include "£" on money items.
- The assessed-answer, no-repeat, A8 and spacing tests are unchanged.

**Tests updated to the intended contract:** pack version 5, lesson version 6, 7 worked examples ("Step 4" ×7, "Step 5" ×1), the renamed labels, `LC-2R.D C-` revision notes, and the £ display labels.

**New test file:** `test/lesson_lc2rd_preparation_test.dart` (C-5, C-7, C-9, C-11, identity fingerprint, record compatibility).

**Widget-level note:** no money item is in session 1, so the £ tile is checked at the practice-entry level. The tile renders that text verbatim. The device check in section 9 covers how it is read aloud.

## 8. Remaining educational-review requirements

A qualified mathematics educator, authorised for this project, must confirm or reject each of the following and record name, role, date and scope. Nothing here has been approved.

- [ ] **WE6 and WE7:** clarity, KS3 suitability, the "why it works" wording and the warnings.
- [ ] **C-5:** "£" on money options, and whether units should also appear on unit-item options.
- [ ] **C-7:** the label vocabulary, in particular:
  - whether to merge the *formed* and *kept* pairs (section 3);
  - whether `missed_common_factor` should go further and say *why* the factor was missed (for example "only checked for 2"), which would be a diagnostic claim.
- [ ] **C-9:**
  - approve, change or reject the proposed fourth structure (decimal and fraction parts), and its KS3 placement;
  - or accept three structures with the documented `identify_simplest` limit, or add `identify_simplest` variants instead.
- [ ] **C-11:**
  - the three reworded prompts;
  - the items left unchanged (simplify_03, equivalent_01, notation_16, equivalent_13);
  - the rule that explanation-only edits do not bump the item version.
- [ ] **Carried over from LC-2R.C and the audit, still open:**
  - all 62 items;
  - the C-3 Learn text;
  - input contract 2, including whether "40/2" or "20.0" may be marked correct;
  - the results wording (C-10);
  - the D-1 registry;
  - the D-2 thresholds;
  - D-3 recovery;
  - whether part:whole *ratio* notation suits the target schools.
- [ ] A sign-off record, separate from this document, which cannot fill it.

## 9. Pixel/TalkBack acceptance requirements

Not run: this sprint did no device or ADB work. On a physical device, with TalkBack and "Display speech output" captions:

- **C-5:** money options are read as an amount ("£48" as "48 pounds" or "pound 48"), never as a bare number. Check the selected state and the "Correct answer" line after Check.
- **WE6 and WE7:** both examples are reachable and read in order. Step 5 of WE7 is announced. The working lines are read meaningfully: "184 g ÷ 8 = 23 g", "9 − 5 = 4 parts", and "161:184 = 7:8", which must not be read as a time.
- **The reworded prompts** read naturally: simplify_05, simplify_10, share_11.
- **Carried over (C-12, still open):**
  - how "9:4" and "2/11" are announced, which must not be read as a time or a date;
  - the R-8 unit hints;
  - the text keyboard on unit fields;
  - the shuffled options;
  - the bulleted threshold rule;
  - the input-contract-2 messages.
- At 1.3× and maximum text size: no clipping of the worked-example working lines or the £ option tiles.

## 10. Source-rights and localisation blockers

- **C-6, legacy bank rights: open, release blocker.**
  - The lesson's 10 practice questions come from the existing KS3 bank, whose authorship and licence are unknown.
  - They stay `practice_only` (`provenance_unresolved_c6`) and never count as evidence.
  - Nothing in this sprint touched them.
- **New content provenance:**
  - WE6, WE7, the reworded prompts and the new explanation steps are original, written for this app;
  - no book, extract, question bank or third-party resource was used;
  - `authorship: original` and `sources: []` are unchanged on every item.
- **Swiss localisation: open.**
  - de-CH 556, fr-CH 534 and it-CH 458 keys are still PENDING LINGUISTIC REVIEW, unchanged by this sprint;
  - none is approved, and the gate is not bypassed;
  - lesson and pack content are English-only in every locale (the Swiss locales show the "lesson is in English" notice).
- **Release-gate completeness pin: open.** It still fails at 66/67/67 missing keys, as before this sprint.
- **Educational acceptance:** NO-GO until section 8 is signed off.
- **Public release:** NO-GO.
- **Integration:** the branch is suitable for an engineering integration branch only, never `main`.
