# LC-2R.C: Educational quality and assessment corrections

**Date:** 2026-12-01.

**Branch:** `feat/lc2rb-ratio-content`, on top of `36e6520` (LC-2R.B), worktree `unified_math_tutor_lc2rb_ratio`.

**Input:** [LC2RB_EDUCATIONAL_ACCEPTANCE_REVIEW.md](LC2RB_EDUCATIONAL_ACCEPTANCE_REVIEW.md), the automated preparatory audit. Its original findings are preserved unchanged; the addendum at its end records what this sprint did with each one.

> **Engineering authorisation only.** No educator, linguist or rights holder has approved anything here. **Educational acceptance and public release remain NO-GO.**

**Boundaries kept:**
- no new questions, topics or subjects;
- no book ingestion, Ollama, GPU or WSL pipeline changes;
- no Firebase or billing changes;
- no Pixel or ADB;
- the protected checkout is unchanged (`5f49c50`, 24 pending changes, fingerprint `6ffe17451c970287`, checked before and after);
- generated files (plugin registrants, `untranslated_messages.txt`) are left uncommitted, as before.

---

## 1. Confirmed defects

All six were confirmed against the code and content at `36e6520` before anything was changed.

| ID | Defect | Confirmed by |
|---|---|---|
| C-1 | notation_14 said "Every other member does not swim", which in British English can mean *alternate* members. | Reading the item text. |
| C-2 | The correct answer was option B in 17 of the 35 multiple-choice items (49%); options were never shuffled. | Counting `correctIndex` over the pack: A/B/C/D = 5/17/9/4. |
| C-3a | The lesson never taught part:whole → part:part (subtract the part from the whole), though four notation items assess it. | Reading the Learn text and worked examples. |
| C-3b | Items convert hours/minutes (×60), kg/g and litres/ml; the lesson showed only cm/m and listed no unit prerequisite. | `simplify_units` checks in the pack against the Learn text. |
| C-4 | A typed decimal or fraction on a whole-number item (e.g. "9.82" on share_05, the "added the parts" error) was treated as unreadable: not marked, not stored, and the learner got a free retry plus a "whole number" hint. | `checkIntegerAnswer` and the practice screen. |
| F-1 | Only the first recovery slot of an objective preferred a typed item; a second structure in recovery could get multiple choice, costing an extra session. | Recovery scenario 2: `share_01` (typed) + `share_11` (MC). |

A further defect was found while fixing C-4 and fixed with it:

- **Keyboard.** Every whole-number field used `TextInputType.number`. On Android this keypad cannot type letters or "£", so the R-8 hints ("You can add g after it") promised something the keypad could not do, and it offered no decimal point. Now:
  - fields that accept a unit or £ use the text keyboard;
  - other whole-number fields use a numeric keypad with a decimal point.

## 2. Exact corrections

### C-1: notation_14

- **Prompt:** "Every other member does not swim." became "The rest of the members do not swim." Nothing else changed.
- **Versions:** the item moves to `contentVersion` 2, with a `provenance.revision` note. The pack moves to `contentVersion` 4.
- **Exposure key:** unchanged. The numbers and options are the same, so under D-11 a learner who saw v1 has still seen it. A v1 answer stays in history and does not count at v2, the same rule applied to the LC-2R.B revisions.

### C-2: answer order

- **Pack declaration:** `optionOrder: {method: "seeded_shuffle_v1", salt: "lc2rc.option_order.v1.334"}`.
- **Display order:** derived per item from the salt, the item id and its exposure key, with `lessonSeededOptionOrder` in `lesson_assessment.dart`:
  - a polynomial hash modulo the prime 67,108,859;
  - a Park–Miller (MINSTD) generator;
  - a Fisher–Yates shuffle.

  All of this is exact integer arithmetic on every platform.
- **What stays the data of record:** the authored option order and `correctIndex`. Each option object keeps its own misconception label. The screen shows `displayOptions` and marks by mapping the display position back to the authored option.
- **Identity:** the exposure key sorts option values, so question identity, exposure and records do not depend on order (tested).
- **Same order everywhere:** the order is the same on every device, launch and resumed session, and does not depend on any other item. A wording-only revision keeps it, because the key is unchanged.
- **Before Check:** nothing marks the correct option. The option tiles' semantics (button, mutually exclusive group, selected state) are unchanged, and the "Correct answer" value appears only after Check (widget-tested).
- **How the salt was chosen:** it is the first of `lc2rc.option_order.v1.1`, `.2`, `.3`, … that meets four balance criteria:
  1. across the pool, every position holds 7–11 of the 35 correct answers;
  2. within each objective, no position holds more than 40%;
  3. within each structure that has 3 or more multiple-choice items, the correct answers use at least 2 positions, and no position holds more than half;
  4. **early sessions:** the composer is deterministic, so every learner following one of the four tested patterns gets the same first two sessions. Their positions must not form a pattern either:
     - the 4 multiple-choice answers of session 1 sit in 4 different positions;
     - across sessions 1–2, no position holds more than 3.

  Salts .1 to .333 fail; .334 is the first that passes (2 of the first 500 pass).

  The test re-checks every salt before .334, so no item position was picked by hand. Criterion 4 was added during this sprint: a first candidate (.5) met criteria 1–3 but put 5 of the 8 early correct answers in A, so it was rejected.
- **Not reordered:** legacy bank questions (practice only, never counted) keep their source order.
- **No values changed** to move answer positions.

### C-3: teaching (lesson `contentVersion` 4 → 5)

| Fix | Where | Text (original, written for this app) |
|---|---|---|
| C-3a | Notation section, new paragraph | "To turn a part:whole ratio into a part:part ratio, subtract the part from the whole … red to all 3:8, then 8 − 3 = 5, so red to blue is 3:5. Check: 3 + 5 = 8, which is the whole again." |
| C-3a | New **worked example 4** | String players to all the players is 7:12 → 12 − 7 = 5 → string players to the others is 7:5. The check step is 7 + 5 = 12. |
| C-3e | Notation section, new paragraph | Part:part → part:whole by adding the parts: cats to dogs is 5:4, so cats to all the animals is 5:9. |
| C-3b | Simplify section, new paragraph | Unit facts: 1 m = 100 cm, 1 kg = 1000 g, 1 litre = 1000 ml, 1 hour = 60 minutes (and 1 minute = 60 seconds). Change the larger unit into the smaller one. Examples: 3 litres = 3000 ml, and 35 minutes : 1 hour = 35:60 = 7:12. |
| C-3b | New **worked example 5** | 250 g : 4 kg → 4 kg = 4 × 1000 = 4000 g → 250:4000 → highest common factor 250 → 1:16. |
| C-3b | New prerequisite `measures.metric_and_time_units` (topic `geometry_measures`) | "Change between common units: metres and centimetres, kilograms and grams, litres and millilitres, hours and minutes, and minutes and seconds." |
| C-3d | Equivalent section, new sentence | The known value can be in either part: 2:7 = ?:28 → 28 ÷ 7 = 4 → 2 × 4 = 8. |
| Key points | Notation and simplify | One sentence each on direction (add or subtract) and on units. |

**On minutes and seconds:** the brief listed "minutes and seconds". The items actually assess **hours and minutes**, so that is what the lesson teaches and shows. Minutes and seconds are named as the same ×60 fact, and no seconds conversion is assessed.

**Checks on the new examples:**
- No new example or Learn sentence uses an answer that any assessed item has (tested), so the teaching gives nothing away.
- Every method the assessment uses is now taught or listed as a prerequisite. The table in section 5 shows this.

**Not done in this sprint** (not in the brief, and recorded as open in the audit addendum):
- worked examples for total-from-one-share and total-from-a-difference (C-3c; both are taught in Learn paragraphs);
- £ on money options (C-5);
- misconception label clean-up (C-7);
- the minor wording items in C-11.

### F-1: composer

`lesson_session_composer.dart`: a structure in recovery (priority class 0) now prefers a typed item in **every** slot, not only the first. Everything else is unchanged:
- priority classes;
- tie-breaks;
- A8 (no shared structure or answer within a session);
- the 2-per-objective cap;
- the "1 multiple-choice + 1 typed" preference outside recovery.

### Phase 6: learner wording (UK English; Swiss drafts pending)

| Key | Before | After |
|---|---|---|
| `lessonEvidenceThresholdMet` | Threshold met for now | **Shown so far** |
| `lessonEvidenceReassessment` | Check again | **Needs another try** |
| `lessonEvidenceDetailReassessment` | A newer answer, or an updated question, means this needs fresh evidence. | A newer answer, or a changed question, means you need to show this again with new questions. |
| `lessonEvidenceThresholdRuleV3` | One sentence of about 55 words | A short list: "To reach "Shown so far", you need:" followed by 4 bullets and one line on when a question counts |
| `lessonEvidenceAvailableNextSession` | … ready in your next practice session. | New questions for this will be ready next time you practise. |
| `lessonEvidenceNoneRemaining` | There are no new questions for this right now. Practice still helps, but … | There are no new questions for this yet. You can still practise, but this status won't change until new questions are added. |
| `lessonEvidenceNoticeWhy` | Why: answers from other activities and repeated kinds of question no longer count on their own. | Why: each kind of question now needs its own correct answer, and answers from other activities no longer count here. |
| `lessonTypedInvalidInteger` | Enter a whole number, for example 12. | We can't read that as a number. Type a number, for example 12. |
| `lessonTypedInvalidRatio` | Enter a ratio of two whole numbers above zero, for example 3:4. | We can't read that as a ratio. Type two numbers with a colon between them, for example 3:4. |
| `lessonTypedUnitNotAccepted` (new) | — | Type the number without a unit, for example 12. |

**Constraints kept:**
- No string claims mastery, completion, certification or permanence. "So far" and "another try" are deliberately provisional (contract section 9).
- `lessonEvidenceAvailableNow` ("New questions for this are ready.") and the notice title and body were reviewed and left unchanged.

**Swiss drafts:**
- The seven redrafted keys and the new key have new de-CH, fr-CH and it-CH drafts, each marked **PENDING LINGUISTIC REVIEW**.
- `docs/l10n_approvals/required_keys.json` lists the new key. Pending counts are now de-CH 556, fr-CH 534, it-CH 458 (+1 each), and the gate-test pin was updated to match.
- No translation is marked approved, and the release gate is not bypassed.
- The typed-input keys were English-only before, as all LC-2 typed keys are; that is unchanged.

## 3. Assessment-contract amendments

Recorded as **amendment A-1** in section 15 of [LC2R_OBJECTIVE_EVIDENCE_CONTRACT.md](LC2R_OBJECTIVE_EVIDENCE_CONTRACT.md). The original sections are unchanged.

1. **F-1:** typed is preferred in every recovery slot, with the approved multiple-choice path used only as the fallback.
2. **C-2:** the `optionOrder` pack declaration and seeded per-item display order.
3. **C-4: typed input contract 2** (`lessonInputContractVersion = 2`).

**Input contract 2 in detail:**

| Input class | Example (answer 20 g) | Result |
|---|---|---|
| Empty | "" | Check stays disabled; nothing recorded |
| Unreadable | "twenty", "20,5", "20.", "1/0", "g20" | Explained ("We can't read that …" or the item's own hint); not marked, not recorded |
| Readable, unit not accepted | "20 cm", "£20", "20kg" | Explained with the item's unit hint, or "Type the number without a unit"; not marked, not recorded (the R-8 rule) |
| Readable, wrong | "21", "20.5", "1/2", "-20", "0" | **Marked incorrect**, recorded, counts as a wrong answer; `detail` is `non_integer`, `negative`, `zero` or absent |
| Readable, correct | "20", "20 g", "+20", "20.0", "40/2" | Marked correct; equivalent forms carry `detail: equivalent_form` |

- **Numbers that count as readable:**
  - whole numbers, including thousands commas such as "3,000";
  - decimals with a point;
  - fractions;
  - mixed numbers;
  - an optional sign.

  A comma is never a decimal separator, so "3,5" is unreadable rather than 3.5.
- **Ratios:** two readable numbers either side of one colon. A zero part (`zero_part`), a negative part (`negative_part`) or a non-whole part is marked incorrect. A non-whole ratio that is equivalent to the answer (2.5:1 for 5:2) is recorded as `non_whole_parts`. The lesson writes ratios with positive whole-number parts.
- **Exactness:** equivalence uses `BigInt` cross-multiplication, so it is exact for any digit count.
- **Records:** marked typed answers carry `inputContractVersion: 2`.
- **Scope:** fractions and decimals are not rejected in general. This is the marking rule for whole-number and whole-number-ratio items only. Future question types can declare their own answer contract.
- **For the educator (E):** an equivalent form such as "40/2" or "20.0" is marked correct. Whether that is acceptable is an educator decision.
- **Evidence rules:** unchanged. Thresholds T1–T4, D-3, spacing, freshness, assistance and the excluded bank are all as before. The v3 policy is not modified.

## 4. Answer positions before and after

**Correct-answer position across the 35 active multiple-choice items:**

| | A | B | C | D |
|---|---|---|---|---|
| Before (authored, `36e6520`) | 5 | **17 (49%)** | 9 | 4 |
| After (displayed, LC-2R.C) | 8 (23%) | 10 (29%) | 8 (23%) | 9 (26%) |

**Per objective (A/B/C/D):**

| Objective | Before | After |
|---|---|---|
| Notation (10 MC) | 3/4/2/1 | 2/4/2/2 |
| Simplify (8 MC) | 0/3/2/3 | 2/2/2/2 |
| Equivalent (9 MC) | 1/5/3/0 | 2/2/3/2 |
| Share (8 MC) | 1/5/2/0 | 2/2/1/3 |

**Early sessions** (the same for every learner of a pattern):

| | Before | After |
|---|---|---|
| Session 1 (4 MC) | **0/4/0/0**: every correct answer was B | 1/1/1/1 |
| Sessions 1–2, always-right learner (8 MC) | 1/6/1/0 | 2/2/3/1 |
| Sessions 1–2, wrong-in-session-1 learner (5 MC) | 0/5/0/0 | 1/1/2/1 |

**Salt candidates against the criteria:**

| Salt | Pool A/B/C/D | Criteria 1–3 | Criterion 4 (early) | Session 1 |
|---|---|---|---|---|
| .1 | 12/4/9/10 | No | Yes | 1/1/1/1 |
| .2 | 8/12/7/8 | No | No | 1/2/0/1 |
| .3 | 5/9/11/10 | No | Yes | 1/1/1/1 |
| .4 | 10/16/5/4 | No | No | 1/2/0/1 |
| .5 | 10/8/8/9 | Yes | No | 2/1/0/1 |
| … (.6 to .333) | | | at least one fails | |
| **.334** | **8/10/8/9** | **Yes** | **Yes** | **1/1/1/1** |

**Across composed sessions** (the real composer and ledger, played until nothing fresh is left; display position of every multiple-choice question shown):

| Learner pattern | Sessions | All MC shown (A/B/C/D) | Sessions 1–2 | Recovery picks: typed / MC |
|---|---|---|---|---|
| Always right | 8 | 8/10/8/9 | 2/2/3/1 | 0 / 0 |
| Wrong in session 1, then right | 9 | 8/10/8/9 | 1/1/2/1 | 7 / 2 |
| Multiple choice wrong, typed right | 8 | 8/10/8/9 | 2/2/3/1 | 12 / 12 |
| Alternating by session | 8 | 8/10/8/9 | 1/1/2/1 | 15 / 19 |

Over a whole journey every item is eventually shown, so the totals equal the pool. A recovery pick is multiple choice only when the structure had no fresh typed variant: either a choice-only structure, or one whose typed variants were already used. This is asserted pick by pick.

`test/lesson_lc2rc_corrections_test.dart` asserts, for all four learner patterns, that every position gets between 15% and 35% of correct answers.

## 5. Mathematical verification

- **62/62 items revalidated** by the existing deterministic audits, all passing on the corrected pack:
  - every answer re-solved independently;
  - every distractor is wrong and labelled;
  - explanation arithmetic and prompt numbers are consistent;
  - highest-common-factor and equivalence claims hold;
  - distinct lowest-terms variants within each structure;
  - no shared exposure keys;
  - registry structure mapping (A1/A2);
  - difficulty from reasoning-step count;
  - every typed item accepts its own answer and rejects a near miss.
- **notation_14:** the maths is unchanged (3:10 → 3:7).
- **New teaching content**, re-derived by tests from first principles:
  - WE4: 12 − 7 = 5 and 7 + 5 = 12;
  - WE5: 4 × 1000 = 4000, highest common factor 250, result 1:16 already in simplest form;
  - every `a op b = c` statement in the Learn sections is true (the existing check also covers the new sentences);
  - the new examples share no answer with any assessed item.

**Taught-method alignment:**

| Method assessed | Taught where |
|---|---|
| Order from counts; part:part vs part:whole; fraction of the whole | Notation section (LC-1R) |
| Part:part → part:whole from a ratio | Notation section (C-3e) |
| Part:whole → part:part | Notation section + WE4 (C-3a) |
| Simplify by highest common factor; identify simplest form | Simplify section + WE1 |
| Units then simplify (m/cm, kg/g, l/ml, h/min) | Simplify section unit facts + WE5 + prerequisite (C-3b); a test checks every unit any item converts |
| Scale up / down / non-whole factor; known value in either part | Equivalent section + WE2 (C-3d) |
| Share part:part, part:whole, from one share, from a difference | Share section + WE3 (worked examples for the last two are still open: C-3c) |

## 6. Recovery-composer results

- **Scenario 2** (both sharing answers wrong in session 1), at `36e6520`:
  - session 2 offered `share_01` (typed) and `share_11` (multiple choice);
  - only part:part sharing recovered.
- **After F-1**, session 2 offers `share_01` and `share_12`, both typed. Both failed structures recover in session 2, and the threshold is met in session 3, as before.
- **New test:** two structures in recovery at once, for each of the four objectives (fail both of an objective's items in session 1). In session 2 both failed structures come back first, each typed whenever the structure has a typed variant. Nothing repeats from session 1, so there is no artificial session advancement.
- **Fallback:** with every typed variant of total-from-one-share retired, recovery uses a fresh multiple-choice variant (the approved D-3 path).
- **Whole-journey property checks**, across four learner patterns:
  - every recovering structure gets a typed item whenever a fresh typed variant was available (A8 respected);
  - no question is offered twice;
  - no objective goes without items while it still has fresh ones (no starvation);
  - at most 2 items per objective.

  Recovery picks per pattern are in the last column of the composed-sessions table in section 4.
- **The ten LC-2R.B recovery scenarios** all pass. Only scenario 2's expectation changed, to the corrected behaviour (and it now asserts both items are typed).
- **Unchanged:** thresholds, spacing, freshness, assisted-answer exclusion and historical records.

## 7. Tests and regressions

**New:**
- `test/lesson_lc2rc_corrections_test.dart`, covering:
  - C-1 wording, contentVersion and unchanged key;
  - C-2: before/after distribution, early-session positions, salt selection (every salt before .334 re-checked), permutation and labels, entry marking, determinism, authored fallback, bind errors;
  - composed-session distributions for 4 learner patterns, with F-1, no-repeat and no-starvation properties;
  - the F-1 two-structures and fallback cases;
  - record compatibility.

**Extended:**
- `lesson_assessment_content_test` (contract 2, integer and ratio):
  - decimals, fractions, mixed numbers, negatives, zero;
  - thousands commas, equivalent forms, units, currency, malformed input;
  - large-number exactness.
- `lesson_content_correctness_test`:
  - WE4 and WE5 from first principles;
  - C-3a/b/d/e Learn text;
  - every assessed unit conversion is taught;
  - no answer leakage.
- `lesson_practice_flow_widget_test`: a decimal typed answer is marked and stored with `detail` and `inputContractVersion`; the text keyboard on unit fields; display order on screen; nothing revealed before Check.
- `lesson_progress_service_test`: the additive `inputContractVersion` field.

**Updated to the corrected behaviour:**
- version pins: pack 4 and lesson 5;
- worked-example count 5;
- "Shown so far" and the unreadable-ratio message;
- scenario 2;
- the revision-tag pattern;
- the Swiss pending-count pin in `scripts/test_l10n_approval_gate.py` (+1 per locale).

No test was weakened or deleted.

**Results:**

| Check | Result |
|---|---|
| `flutter analyze` | No issues |
| Lesson and Swiss l10n suites (`test/lesson_*.dart`, AS-1 Swiss tests, Math Studio l10n completeness) | 326 passed, 0 failed |
| Full selected suite: 282 files in 4 batches, all `test/**/*_test.dart` except the documented hanging `practice_screen_continue_learning_resume_test.dart` | **3,603 passed, 0 failed** (865 + 822 + 1,058 + 858). LC-2R.B had 3,577 across 281 files. |
| `scripts/test_l10n_approval_gate.py` | 22 passed (pending counts 556/534/458) |
| `scripts/test_release_build_gate.py` | The completeness pin still fails at 66/67/67 (pre-existing since `b3f8e5b` and unchanged; the new key has Swiss drafts, so no new missing translations) |

## 8. Historical-data compatibility

- **No stored record is rewritten.**
- **Older records:** records without `inputContractVersion` (LC-1 to LC-2R.B) are read exactly as before. A test shows that adding the new fields changes nothing in the ledger. Under contract 1, unreadable or decimal input was never stored, so no history needs reinterpreting.
- **notation_14 v1 answers** keep counting as history and exposure. As for every revised item, they do not count at v2, and the item is not re-offered (same key).
- **Lesson version:** the move from 4 to 5 affects nothing in evidence. Policy-version inference only distinguishes versions below 3.
- **Option order:** never stored (records hold the correct/incorrect result, not a position), so it needs no migration. Open sessions resume with the same order, because it is deterministic.
- **Policy-3 notice and acknowledgements** are unchanged.

## 9. Required human educator review

Still required, and not replaced by this sprint:
- the whole LC-2R.B checklist (audit section 10);
- the new teaching text and WE4/WE5;
- the unit scope, including whether to teach a seconds example;
- input contract 2, especially whether equivalent forms ("40/2", "20.0") should be marked correct and whether a decimal on a whole-number item should be called out in feedback;
- the seeded order as a fairness measure;
- amendment A-1;
- the new results wording (D-12).

The record must name the reviewer, role, date and scope. None exists.

## 10. Pixel / TalkBack acceptance requirements

No device was used. Before any learner pilot, a physical-device UAT must cover:
- ratio and fraction options and typed fields read aloud. Does "9:4" read as a time, and "2/11" as a date (C-12)?
- the reordered options: TalkBack order, selection, and "Correct answer" / "Your answer" after Check;
- the keyboards: a text keyboard on unit and £ fields, and a numeric keypad with a decimal point otherwise (Gboard and Samsung);
- the error text for unreadable input and unit mismatch, announced in the field;
- the bulleted threshold rule at 1.3× and 2.0× text, read in order;
- "Shown so far" and "Needs another try" on Results.

No TalkBack acceptance is claimed.

## 11. Outstanding C-6 rights issue

C-6 is unchanged and unresolved:
- The legacy KS3 bank (the lesson's practice set) has unknown authorship and licence.
- It stays `practice_only` (`provenance_unresolved_c6`) and never counts under policy 3.
- This sprint makes no licence claim, imports nothing and adds no source.
- All 62 assessment items remain original with `sources: []`.

## 12. Status

- **Educational acceptance: NO-GO.** Needs an authorised human educator (section 9).
- **Public release: NO-GO.** Blocked by:
  - educator approval;
  - C-6;
  - Swiss linguistic review (556/534/458 keys pending);
  - the pre-existing release-gate completeness pin (66/67/67, unchanged by this sprint);
  - physical TalkBack UAT.
- **Engineering:** suitable for a supervised educator review build, on an integration branch only; never `main`.
