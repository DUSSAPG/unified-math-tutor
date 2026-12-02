# KS3 Ratio: educator review pack (LC-2R.E)

> **Status: NOT APPROVED.** Every item in this pack is `pending_educational_review`. No educator has reviewed or approved any of it. Educational acceptance and public release are **NO-GO** until an authorised educator completes and signs the review form.

**Who this is for:** a qualified mathematics educator asked to review the KS3 Ratio lesson and its 62 assessment questions before any learner pilot.

**What you are reviewing:** the content exactly as the app holds it. The lesson text, worked examples and questions below were exported from the app's own files and were not edited for this pack.

**The package has four files, all in this folder:**

| File | What it is |
|---|---|
| `LC2RE_EDUCATOR_REVIEW_PACK.md` (this file) | The lesson, how assessment works, known limits, and how approval must be recorded. Appendix A lists every question in full. |
| `LC2RE_QUESTION_REGISTER.csv` | One row per question (62 assessment items, plus the 10 legacy practice questions marked separately), with blank columns for your outcome and comments. Opens in Excel or Google Sheets. |
| `LC2RE_REVIEW_FORM.md` | The review form: 12 areas, each Approve / Revise / Reject, plus the sign-off record. |
| `LC2RE_MANIFEST.json` | Content versions and SHA-256 hashes, so a review can be tied to exactly the content reviewed. |

<!-- GEN:identity -->
**Package identity** (copy the content hash into any review record):

| | |
|---|---|
| Prepared | 2026-12-02, from commit `e94c6f1` on `feat/lc2rb-ratio-content` |
| Lesson | `lc1_ks3_ratio_foundations`, contentVersion **6** |
| Assessment pack | `lc2_ks3_ratio_assessment`, contentVersion **5** (62 questions) |
| Structure registry | `ks3_ratio_structures.json`, registryVersion **1** (15 structures) |
| Evidence policy | `lesson_objective_evidence` version **3**; typed-input contract version **2** |
| Content hash | `e9c87a2bdbd9d10a484c03b33c89b87ee1e4ae8960bc5ee2eac5a4cd63fd16e8` |
| Review status | every item `pending_educational_review`; **no approval recorded** |
<!-- /GEN -->

---

## 1. How to review

1. Read section 2 (the lesson) and section 6 (how evidence is judged).
2. Work through the questions in `LC2RE_QUESTION_REGISTER.csv` or Appendix A. Use the `reviewer_outcome` column (Approve / Revise / Reject) and `reviewer_comment` for each question.
3. Complete the 12 areas in `LC2RE_REVIEW_FORM.md`.
4. Complete the sign-off record in the form. It must quote the content hash shown above, so the approval applies only to this exact content.

You do not need the app to review. If you want to see a question as a learner sees it, the register's `options_as_shown` column gives the options in the order the app displays them (A–D).

**Approving part of the package is allowed.** Say exactly what is in scope (for example "notation and simplifying questions only"). Anything outside the stated scope stays unapproved.

---

## 2. The lesson as implemented

This section is generated from `assets/lessons/lc1_ks3_ratio_foundations.json` and its en-GB text file. Wording, numbers and symbols are exactly as the app shows them.

<!-- GEN:lesson -->
### Ratio: notation, simplifying and sharing

- **Level:** KS3 (England National Curriculum, key stage 3)
- **Topic:** `ratio_proportion`
- **Lesson ID:** `lc1_ks3_ratio_foundations`, contentVersion 6
- **Review status:** `pending_educational_review`
- **Provenance:** authorship `original`; Explanations, worked examples and practice explanations were written for this app. No book, extract or third-party resource was used. The practice questions themselves are referenced, unchanged, from the existing KS3 practice pack.

**Summary:** Learn what a ratio means, how to write it in its simplest form, how to find equivalent ratios, and how to share an amount in a part:part or part:whole ratio.

#### Learning objectives

| Objective ID | Objective (as shown) | Curriculum objective (app-internal ID) |
|---|---|---|
| `ks3_ratio.notation` | Use ratio notation a:b to compare two quantities, keeping the parts in the right order. | `eng_nc.ks3.ratio.notation_and_simplest_form` |
| `ks3_ratio.simplify` | Write a ratio in its simplest form by dividing both parts by a common factor. | `eng_nc.ks3.ratio.notation_and_simplest_form` |
| `ks3_ratio.equivalent` | Recognise equivalent ratios and use a scale factor to find a missing value. | `eng_nc.ks3.ratio.notation_and_simplest_form` |
| `ks3_ratio.share` | Share a total amount in a given ratio, either part:part (such as 5:3 between two people) or part:whole, and find the total from one share or from the difference between two shares. | `eng_nc.ks3.ratio.divide_in_a_ratio` |

#### Prerequisites

- `number.times_tables_and_division` (topic `number_place_value`): Recall multiplication facts and use division to share equally.
- `number.common_factors` (topic `number_place_value`): Find a common factor, and the highest common factor, of two whole numbers.
- `measures.metric_and_time_units` (topic `geometry_measures`): Change between common units: metres and centimetres, kilograms and grams, litres and millilitres, hours and minutes, and minutes and seconds.

#### Teaching sections

##### Section 1: What a ratio tells you

*Objectives:* `ks3_ratio.notation`

A ratio compares quantities. A bag with 3 red counters and 5 blue counters has red to blue in the ratio 3:5. You read 3:5 as "3 to 5".

The order matters. Red to blue is 3:5, but blue to red is 5:3. Always write the parts in the order the words give them.

Here, 3:5 compares one part of the bag (red) with another part (blue). This is a part:part ratio.

The ratio 3:5 is not the fraction 3/5. The bag has 3 + 5 = 8 counters altogether, so red is 3 out of 8, which is 3/8 of the bag, not 3/5.

You can also compare a part with the whole. Red to all the counters is 3:8. This is a part:whole ratio, and it matches the fraction 3/8.

To turn a part:part ratio into a part:whole ratio, add the parts to find the whole. If cats to dogs at a shelter is 5:4, there are 5 + 4 = 9 animals in every group of that size, so cats to all the animals is 5:9.

You can also go the other way. To turn a part:whole ratio into a part:part ratio, subtract the part from the whole to find the other part. If red to all the counters is 3:8, then 8 − 3 = 5, so red to blue is 3:5. Check: 3 + 5 = 8, which is the whole again.

> **Key point:** a:b compares the first quantity with the second, in that order. Red to blue 3:5 is part:part; red to all 3:8 is part:whole. Part:part to part:whole: add the parts. Part:whole to part:part: subtract the part from the whole.

##### Section 2: Simplifying a ratio

*Objectives:* `ks3_ratio.simplify`

You can divide both parts of a ratio by the same number, as long as it is not zero, without changing the comparison. For example, 10:15 becomes 2:3 when you divide both parts by 5.

In this lesson every ratio has whole-number parts, so you divide by a common factor that leaves whole numbers.

A ratio of whole numbers is in its simplest form when the only whole number that divides both parts is 1. Dividing by the highest common factor gets there in one step.

Both parts must use the same unit first. To compare 50 cm with 2 m, change 2 m to 200 cm. Then 50:200 simplifies to 1:4.

The unit facts you need in this lesson are: 1 m = 100 cm, 1 kg = 1000 g, 1 litre = 1000 ml and 1 hour = 60 minutes (and 1 minute = 60 seconds). Change the larger unit into the smaller one, then simplify. For example, 3 litres is 3 × 1000 = 3000 ml, and 35 minutes : 1 hour is 35:60, which simplifies to 7:12 when you divide both parts by 5.

> **Key point:** Divide both parts by the same common factor. Stop when they share no common factor except 1. If the units are different, change them to the same unit first.

##### Section 3: Equivalent ratios

*Objectives:* `ks3_ratio.equivalent`

Ratios are equivalent when you can get one from the other by multiplying, or dividing, both parts by the same non-zero number. 2:3, 4:6 and 10:15 are all equivalent.

The number cannot be zero. Multiplying both parts of 2:3 by 0 gives 0:0, which no longer compares anything.

To find a missing value, work out the scale factor from the part you know, then use the same factor on the other part. If 2:3 = 8:?, the first part was multiplied by 4, so the missing part is 3 × 4 = 12.

The value you know can be in either part. If 2:7 = ?:28, use the second part: 28 ÷ 7 = 4, so the missing part is 2 × 4 = 8.

The scale factor can also make a part smaller. If 24:40 = 3:?, the first part was divided by 24 ÷ 3 = 8, so the missing part is 40 ÷ 8 = 5.

Sometimes the scale factor is not a whole number. In 10:4 = 15:?, 10 does not go into 15 exactly. Simplify first: the highest common factor of 10 and 4 is 2, so 10:4 = 5:2. Now 15 ÷ 5 = 3, so the missing part is 2 × 3 = 6. (The scale factor from 10 to 15 is one and a half; simplifying first keeps the working in whole numbers.)

> **Key point:** Whatever you do to one part, do the same to the other, using the same non-zero number. If the scale factor is not a whole number, simplify the ratio first.

##### Section 4: Sharing in a ratio

*Objectives:* `ks3_ratio.share`

Every sharing question has the same idea: find the size of one part, then multiply. What you divide by to find one part depends on what you know.

Part:part ratio and the total. When the ratio compares one share with another, add the parts to find how many equal parts there are altogether. Divide the total by that number to find one part, then multiply by each part of the ratio. Check that the shares add back up to the total.

Part:whole ratio and the total. A part:whole ratio already gives the total number of parts, so do not add the parts. If red to all counters is 3:8 and there are 40 counters, one part is 40 ÷ 8 = 5, so 3 × 5 = 15 counters are red.

One share and the ratio, total unknown. Divide the share you know by its own number of parts. If red and white paint are mixed 4:5 and there are 12 litres of red, one part is 12 ÷ 4 = 3 litres. The whole mix is 4 + 5 = 9 parts, so the total is 9 × 3 = 27 litres.

The difference between two shares, total unknown. The difference is a number of parts too. If Ann and Ben share sweets 3:7 and Ben has 20 more, the difference is 7 − 3 = 4 parts, so one part is 20 ÷ 4 = 5 sweets. There are 3 + 7 = 10 parts, so the total is 10 × 5 = 50 sweets.

> **Key point:** Find one part first. Add the parts only when the ratio is part:part and you need the number of parts in the whole; a part:whole ratio already gives it.

#### Worked examples

Each worked example carries machine-checkable data (its *mathematical check*). The app's tests recompute every answer and every working line from that data.

##### Worked example 1: simplest form

*ID:* `we1_simplify` · *objectives:* `ks3_ratio.notation`, `ks3_ratio.simplify`

**Problem:** A bread recipe uses 18 g of yeast and 24 g of sugar. Write the ratio of yeast to sugar in its simplest form.

1. Write the ratio in the order the question asks: yeast first, then sugar. Both are in grams.

    Working: 18:24

2. Find the highest common factor of 18 and 24. Both are in the 6 times table, and no larger number divides both.

    Working: HCF = 6

3. Divide both parts by 6.

    Working: 18 ÷ 6 = 3 and 24 ÷ 6 = 4

4. Check: 3 and 4 have no common factor except 1, so the ratio is in its simplest form.

    Working: 18:24 = 3:4

**Answer:** Yeast to sugar is 3:4.

*Mathematical check:* `{"commonFactor":6,"kind":"simplify","ratio":[18,24],"result":[3,4]}`

##### Worked example 2: finding a missing value

*ID:* `we2_equivalent` · *objectives:* `ks3_ratio.equivalent`

**Problem:** Blue and white paint are mixed in the ratio 2:7. Priya uses 10 litres of blue paint. How much white paint does she need?

1. Line up the ratio with what you know. Blue is the first part.

    Working: 2:7 = 10:?

2. Find the scale factor that takes the blue part from 2 to 10.

    Working: 10 ÷ 2 = 5

3. Multiply the white part by the same scale factor.

    Working: 7 × 5 = 35

4. Check: 10:35 divided by 5 gives 2:7 again, so the ratios are equivalent.

    Working: 10:35 = 2:7

**Answer:** Priya needs 35 litres of white paint.

*Mathematical check:* `{"kind":"missing_value","knownPartIndex":0,"knownValue":10,"ratio":[2,7],"result":[10,35],"scaleFactor":5}`

##### Worked example 3: sharing an amount

*ID:* `we3_share` · *objectives:* `ks3_ratio.share`

**Problem:** Jo and Sam share £96 in the ratio 5:3. How much does each person get?

1. Add the parts to find how many equal parts there are.

    Working: 5 + 3 = 8 parts

2. Divide the total by the number of parts to find one part.

    Working: £96 ÷ 8 = £12

3. Multiply one part by each number in the ratio.

    Working: Jo: 5 × £12 = £60; Sam: 3 × £12 = £36

4. Check that the shares add up to the total.

    Working: £60 + £36 = £96

**Answer:** Jo gets £60 and Sam gets £36.

*Mathematical check:* `{"kind":"share","onePart":12,"ratio":[5,3],"result":[60,36],"total":96}`

##### Worked example 4: from part:whole to part:part

*ID:* `we4_part_whole_to_part_part` · *objectives:* `ks3_ratio.notation`

**Problem:** In a school orchestra, the ratio of string players to all the players is 7:12. The rest of the players play other instruments. Write the ratio of string players to the other players.

1. Read the ratio carefully. 7:12 compares the string players with all the players, so it is a part:whole ratio. The 12 stands for the whole orchestra.

    Working: strings : all = 7:12

2. Subtract the part from the whole to find the other part.

    Working: 12 − 7 = 5

3. Write the two parts in the order the question asks: string players first, then the others.

    Working: strings : others = 7:5

4. Check: the two parts add back up to the whole.

    Working: 7 + 5 = 12

**Answer:** String players to other players is 7:5.

*Mathematical check:* `{"kind":"part_whole_to_part_part","partWhole":[7,12],"result":[7,5]}`

##### Worked example 5: simplifying with different units

*ID:* `we5_units` · *objectives:* `ks3_ratio.simplify`

**Problem:** A puppy weighs 4 kg. Each day it eats 250 g of food. Write the ratio of the food to the puppy's weight in its simplest form.

1. Both quantities must use the same unit. Change the kilograms to grams: 1 kg = 1000 g.

    Working: 4 kg = 4 × 1000 = 4000 g

2. Write the ratio in the order the question asks: food first, then weight.

    Working: 250:4000

3. The highest common factor of 250 and 4000 is 250. Divide both parts by 250.

    Working: 250 ÷ 250 = 1 and 4000 ÷ 250 = 16

4. Check: 1 and 16 have no common factor except 1, so the ratio is in its simplest form.

    Working: 250 g : 4 kg = 1:16

**Answer:** Food to the puppy's weight is 1:16.

*Mathematical check:* `{"commonFactor":250,"factor":1000,"kind":"simplify_units","quantities":[{"unit":"g","value":250},{"unit":"kg","value":4}],"ratio":[250,4000],"result":[1,16],"toUnit":"g"}`

##### Worked example 6: finding the total from one share

*ID:* `we6_total_from_one_share` · *objectives:* `ks3_ratio.share`

**Problem:** A trail mix contains raisins and peanuts in the ratio 7:8 by mass. A bag of the mix contains 184 g of peanuts. What is the mass of the whole bag?

1. Identify the parts. 7:8 compares raisins with peanuts, so it is a part:part ratio. Raisins are 7 parts and peanuts are 8 parts.

    Working: raisins : peanuts = 7:8

2. Every part of the ratio has the same mass, so divide the mass you know by its own number of parts. Do not divide by 15: the 184 g is the peanuts only, not the whole bag.

    Working: one part = 184 g ÷ 8 = 23 g

3. The whole bag is all the parts together. Add the parts, then multiply by the mass of one part.

    Working: 7 + 8 = 15 parts, and 15 × 23 g = 345 g

4. Check: work out the raisins, then add the two shares. They should make the total and still be in the ratio 7:8.

    Working: raisins = 7 × 23 = 161 g; 161 g + 184 g = 345 g; 161:184 = 7:8

**Answer:** The whole bag has a mass of 345 g.

*Mathematical check:* `{"kind":"share_from_one_share","knownIndex":1,"knownValue":184,"onePart":23,"ratio":[7,8],"result":[161,184],"total":345,"unit":"g"}`

##### Worked example 7: finding the total from a difference

*ID:* `we7_total_from_difference` · *objectives:* `ks3_ratio.share`

**Problem:** A plank is cut into two pieces in the ratio 9:5. The longer piece is 76 cm longer than the shorter piece. How long was the plank before it was cut?

1. Identify the parts. 9:5 compares the longer piece with the shorter piece, so it is a part:part ratio. The longer piece is 9 parts and the shorter piece is 5 parts.

    Working: longer : shorter = 9:5

2. Every part is the same length, so the longer piece is longer only because it has more parts. The difference between the pieces is a number of parts too.

    Working: 9 − 5 = 4 parts

3. Those 4 parts make the 76 cm difference, so divide to find one part. Do not use 76 cm as one part, or as the whole plank.

    Working: one part = 76 cm ÷ 4 = 19 cm

4. The whole plank is all the parts together.

    Working: 9 + 5 = 14 parts, and 14 × 19 cm = 266 cm

5. Check: work out each piece. The difference should be 76 cm and the two pieces should add up to the total.

    Working: longer = 9 × 19 = 171 cm; shorter = 5 × 19 = 95 cm; 171 − 95 = 76 and 171 + 95 = 266

**Answer:** The plank was 266 cm long before it was cut.

*Mathematical check:* `{"difference":76,"kind":"share_from_difference","onePart":19,"ratio":[9,5],"result":[171,95],"total":266,"unit":"cm"}`

#### After the lesson: practice questions

The lesson offers 10 practice questions in 2 sets. They come from the older KS3 question bank (`ks3`), are `practice_only` (`provenance_unresolved_c6`), and never count as evidence. They are listed in Appendix B.

> This evidence comes from one kind of question only: finding the first part when a total is shared in a two-part ratio.
<!-- /GEN -->

---

## 3. Curriculum mapping and its limits

<!-- GEN:curriculum -->
| Lesson objective | Curriculum objective (app-internal) | Declared coverage |
|---|---|---|
| `ks3_ratio.notation` | `eng_nc.ks3.ratio.notation_and_simplest_form` | partial |
| `ks3_ratio.simplify` | `eng_nc.ks3.ratio.notation_and_simplest_form` | partial |
| `ks3_ratio.equivalent` | `eng_nc.ks3.ratio.notation_and_simplest_form` | partial |
| `ks3_ratio.share` | `eng_nc.ks3.ratio.divide_in_a_ratio` | partial |

- Mapping: `england_national_curriculum`; identifier authority: `app_internal`.
<!-- /GEN -->

**Limits you should know about:**
- **The identifiers are the app's own.** `eng_nc.ks3.ratio.*` are internal labels for parts of the England National Curriculum KS3 "Ratio, proportion and rates of change" strand. They are not Department for Education identifiers, and the files say so (`curriculumObjectiveIdAuthority: app_internal`).
- **Coverage is declared partial for both objectives, on purpose.** Not covered by this lesson:
  - ratios with fraction or decimal parts (the lesson says every ratio has whole-number parts; see the proposal in section 7);
  - three-part ratios (a:b:c);
  - the form 1:n;
  - ratio linked to scale drawings, maps, rates, direct and inverse proportion, and percentage change.
- **KS3 level:** the lesson is written for KS3 (ages 11–14). It has not been placed in a specific year group or scheme of work; that is a question for you (form area 3).

## 4. Relationship to Ratio Foundations

Ratio Foundations is a separate interactive Studio activity on scaling equivalent ratios. The lesson's "Equivalent ratios" section links to it with this text:

<!-- GEN:studio -->
> Practise scaling equivalent ratios step by step in Ratio Foundations.

(Route `/topics/hub/ratio-foundations`, linked from the `ks3_ratio.equivalent` objective.)
<!-- /GEN -->

**Its answers do not count as lesson evidence.** The assessment pack records the mapping with `status: excluded`. Learners see: "Ratio Foundations activity is shown in Ratio Foundations and does not count here yet."

It is excluded because, when last checked, Ratio Foundations:
- could show a hint (which contains the calculation) before answering, without recording that it did;
- had no record of whether an answer was revealed;
- did not yet have a guaranteed stable identity for each generated question;
- had rungs that repeat the same method.

Re-entry needs all four conditions met and a separate approval. Nothing in this pack changes that.

---

## 5. The assessment pool

<!-- GEN:pool -->
| Objective | Questions | Multiple choice | Typed | Structures |
|---|---|---|---|---|
| Ratio notation | 16 | 10 | 6 | 4 |
| Simplifying ratios | 14 | 8 | 6 | 3 |
| Equivalent ratios | 16 | 9 | 7 | 4 |
| Sharing in a ratio | 16 | 8 | 8 | 4 |
| **Total** | **62** | **35** | **27** | **15** |

**The 15 reasoning structures** (registry review status: `pending_educational_review`):

| Structure | Method (from the registry) | Questions | MC / typed | Difficulty |
|---|---|---|---|---|
| `order_from_counts` (Ratio notation) | Write a part:part ratio from two counts in the order the question asks. | notation_01, notation_02, notation_07, notation_08 | 2 / 2 | 1 |
| `form_part_whole` (Ratio notation) | Find the whole by adding the parts, then write a part:whole ratio. | notation_04, notation_05, notation_09, notation_10 | 2 / 2 | 2 |
| `part_part_to_fraction` (Ratio notation) | Turn a part:part ratio into the fraction one part is of the whole. | notation_03, notation_11, notation_12, notation_13 | 4 / 0 | 2 |
| `part_whole_to_part_part` (Ratio notation) | Find the other part from a part:whole ratio and write part:part. | notation_06, notation_14, notation_15, notation_16 | 2 / 2 | 2 |
| `hcf_divide` (Simplifying ratios) | Divide both parts by their highest common factor. | simplify_01, simplify_02, simplify_03, simplify_07, simplify_08 | 2 / 3 | 1–2 |
| `units_then_simplify` (Simplifying ratios) | Convert both quantities to the same unit, then simplify. | simplify_04, simplify_05, simplify_09, simplify_10, simplify_11 | 2 / 3 | 2–3 |
| `identify_simplest` (Simplifying ratios) | Decide which ratio has no common factor other than 1. | simplify_06, simplify_12, simplify_13, simplify_14 | 4 / 0 | 1 |
| `identify_equivalent` (Equivalent ratios) | Recognise an equivalent ratio by checking both parts use the same scale factor. | equivalent_01, equivalent_07, equivalent_08, equivalent_09 | 4 / 0 | 1 |
| `scale_up_missing` (Equivalent ratios) | Find a missing value by multiplying the other part by the scale factor. | equivalent_02, equivalent_03, equivalent_06, equivalent_10 | 2 / 2 | 2 |
| `scale_down_missing` (Equivalent ratios) | Find a missing value by dividing the other part by the scale factor. | equivalent_04, equivalent_11, equivalent_12, equivalent_13 | 2 / 2 | 2 |
| `simplify_then_scale` (Equivalent ratios) | Simplify first when there is no whole-number scale factor, then scale. | equivalent_05, equivalent_14, equivalent_15, equivalent_16 | 1 / 3 | 3 |
| `part_part_share` (Sharing in a ratio) | Share a total in a part:part ratio: add the parts, find one part, multiply. | share_01, share_02, share_07, share_08 | 2 / 2 | 2 |
| `part_whole_share` (Sharing in a ratio) | Find a part of a whole from a part:whole ratio without adding the parts. | share_05, share_06, share_09, share_10 | 2 / 2 | 2 |
| `total_from_one_share` (Sharing in a ratio) | Find the total from one known share. | share_03, share_11, share_12, share_13 | 2 / 2 | 3 |
| `total_from_difference` (Sharing in a ratio) | Find the total from the difference between two shares. | share_04, share_14, share_15, share_16 | 2 / 2 | 3 |

**Difficulty rule:** reasoning_step_count_v1: 1-2 steps -> 1, 3 -> 2, 4 or more -> 3 (number of reasoning steps).
<!-- /GEN -->

**Reasoning structures** are the different *methods* an objective can be assessed by. Two questions with different numbers or contexts but the same method share a structure. The mapping of questions to structures is itself provisional and needs your review (form area 6).

**Formats:**
- *Multiple choice* has four options, one correct. Each wrong option is labelled with the mistake it is designed to reveal (Appendix C).
- *Typed* questions take either a whole number or a ratio. The typed-answer rules are in section 6.5.

**Option order:** options are shown in a fixed shuffled order, the same for every learner and device, chosen so the correct answer is spread across A–D (8/10/8/9 of the 35 multiple-choice questions). The register shows both the authored order (with labels) and the displayed order.

**Money:** the two multiple-choice money questions show "£" on every option (share_07, share_13). Ratios and fractions never carry a currency symbol.

---

## 6. How evidence is judged (assessment policy v3)

> **These are provisional engineering thresholds, not validated educational mastery standards.** They were designed to stop guessing and repetition from looking like understanding. They have not been validated against learner outcomes or approved by an educator. The app never says "mastered", "complete", "certified" or "passed". The best status is **"Shown so far"**, with the line "This is a check on your answers so far, not a final grade."

The policy is applied separately to each of the four objectives. Nothing is ever stored as a status: it is worked out again from the learner's answers every time Results is shown.

### 6.1 Which answers count

An answer counts towards an objective only if all of these are true:

1. **It is a first sight of that question.** Each question has an *exposure key* made from its numbers and options. If the learner has ever been shown a question with the same key (even if they left without answering), later answers to it never count. A wording-only change keeps the key; new numbers or options give a new key.
2. **The question is current.** If a question's wording is revised, its version number goes up, and answers to the older version stay in history but stop counting.
3. **No help was given.** Any hint, worked step or answer shown before answering makes the answer not count. (The lesson practice screen offers no help before Check.)
4. **It is from the assessment pool.** The 10 legacy practice questions and Ratio Foundations never count.
5. **Spacing:** after a wrong answer on a structure, another answer on the same structure in the **same session** does not count. The retry has to come in a later session, after the learner has seen the explanation and moved on.

Answers that do not count are still saved and shown in history; they are practice.

### 6.2 When a structure is "demonstrated"

The latest counting answer on the structure is correct, and, if there was an earlier wrong answer on that structure, the recovery rule is met:
- **either** the correct answer was **typed**;
- **or** it is the second of **two correct answers in a row** on that structure.

This stops a lucky multiple-choice guess from undoing a mistake.

### 6.3 The threshold ("Shown so far")

All four must hold:

| | Condition | Value |
|---|---|---|
| T1 | Different structures demonstrated | at least 3 |
| T2 | Of those, demonstrated with a typed answer | at least 1 |
| T3 | Different practice sessions behind those demonstrations | at least 2 |
| T4 | Correct answers among the objective's last 4 counting answers | at least 3 |

T3 means the threshold can never be reached in one sitting. T4 keeps a recent run of mistakes visible.

### 6.4 States the learner sees

<!-- GEN:states -->
| State (as shown) | Detail line | When |
|---|---|---|
| Not assessed yet | None of your answers count towards this yet. | No counting answers yet |
| Started: not enough evidence yet | Your counted answers cover {attempted} of the {required} kinds of question needed. | Counting answers cover fewer than 3 structures |
| Developing | Some kinds of question still need a correct first try. | 3 or more structures tried, threshold not met (and never met under these rules) |
| Shown so far | You answered {structures} different kinds of question correctly on your first try, across {sessions} sessions. This is a check on your answers so far, not a final grade. | T1–T4 all hold now |
| Needs another try | A newer answer, or a changed question, means you need to show this again with new questions. | The threshold was met earlier under these rules, and a later answer or a revised question means it is not met now |

The rule as learners see it:

> To reach "Shown so far", you need:
> • at least {structures} different kinds of question right
> • at least {typed} answer typed in, not chosen from a list
> • answers from at least {sessions} practice sessions
> • at least {recentCorrect} of your last {window} counted answers right
> A question counts only the first time you see it, and only if you answer it without help.

(`{…}` are filled in by the app.)
<!-- /GEN -->

**Availability line** (shown under every state except "Shown so far"):

<!-- GEN:availability -->
| Availability | Text |
|---|---|
| Questions ready now | New questions for this are ready. |
| Blocked until a later session (spacing) | New questions for this will be ready next time you practise. |
| No question left could change the status | There are no new questions for this yet. You can still practise, but this status won't change until new questions are added. |
<!-- /GEN -->

"No new questions" is decided by a simulation: if even answering every remaining fresh question correctly could not reach the threshold, the app says so, and does not tell the learner that more practice will change the status.

### 6.5 Typed answers (input contract 2)

| What the learner types (answer 20 g) | What happens |
|---|---|
| Nothing | Check stays disabled |
| Something unreadable ("twenty", "20,5") | Explained; not marked, not recorded |
| A unit the question does not accept ("20 cm") | Explained with the question's unit hint; not marked, not recorded |
| A readable wrong number ("21", "20.5", "1/2", "-20", "0") | **Marked wrong and recorded.** No free retry |
| The right value ("20", "20 g", "20.0", "40/2") | Marked correct |

- **Ratio questions** take two numbers with a colon. Some accept any equivalent ratio (for "write the ratio"). Some require the simplest form (for "simplify"): an equivalent but unsimplified ratio is marked wrong, with the message "That ratio is equivalent, but it is not in its simplest form."
- **Your decision is needed** (form area 9): whether forms such as "40/2" or "20.0" should be accepted as correct.

### 6.6 Sessions

Each assessment session is built by the app: up to 2 questions per objective (8 in all). It puts first a fresh question on a structure that needs recovery (typed where possible), then structures never tried, then the structure demonstrated longest ago. It offers questions the learner has not seen before whenever any remain (a seen question could never count again anyway), and never puts two questions with the same structure or answer in one session.

### 6.7 Worked examples of the rules

These use the **Simplifying** objective (structures: HCF divide, units then simplify, identify the simplest form). Each was checked by running the app's own evidence engine on exactly these answers, so the outcomes below are what the app would show.

<!-- GEN:examples -->
Structures: H = HCF divide, U = units then simplify, I = identify the simplest form.

**A. Steady success**

| Session | Question | Result | What Results shows afterwards |
|---|---|---|---|
| 1 | simplify_02 (H, typed) | ✓ |  |
| 1 | simplify_04 (U, multiple choice) | ✓ | Started: not enough evidence yet — 2 of the 3 structures so far |
| 2 | simplify_06 (I, multiple choice) | ✓ | **Shown so far** — 3 structures, 1 typed, 2 sessions, 3 of 3 recent answers right |

The learner never needed a second chance.

**B. A mistake, then recovery with a typed answer**

| Session | Question | Result | What Results shows afterwards |
|---|---|---|---|
| 1 | simplify_01 (H, multiple choice) | ✓ |  |
| 1 | simplify_04 (U, multiple choice) | ✗ | Started: not enough evidence yet; New questions for this are ready. |
| 2 | simplify_06 (I, multiple choice) | ✓ |  |
| 2 | simplify_05 (U, typed) | ✓ | **Shown so far** — U recovered by a typed answer; last 4 answers ✓✗✓✓ |

One wrong answer does not block the learner; a correct typed answer on a new question in a later session recovers the structure.

**C. Spacing: no instant retry**

| Session | Question | Result | What Results shows afterwards |
|---|---|---|---|
| 1 | simplify_04 (U, multiple choice) | ✗ |  |
| 1 | simplify_05 (U, typed) | ✓ | This answer is saved but **does not count**: same structure, same session. U is still not demonstrated. |

The app's session builder would not put both of these in one session; the example only shows the rule.

**D. Recovery by two multiple-choice answers in a row**

| Session | Question | Result | What Results shows afterwards |
|---|---|---|---|
| 1 | simplify_06 (I, multiple choice) | ✗ |  |
| 2 | simplify_12 (I, multiple choice) | ✓ | Not yet demonstrated: one multiple-choice answer after a mistake could be a guess |
| 3 | simplify_13 (I, multiple choice) | ✓ | I demonstrated: two correct in a row |

Identify the simplest form has no typed questions, so this is its only recovery route.

**E. The same question again does not count**

| Session | Question | Result | What Results shows afterwards |
|---|---|---|---|
| 1 | simplify_01 (H, multiple choice) | ✗ |  |
| 2 | simplify_01 again | ✓ | Saved, but **does not count**: the learner has already seen this question |

Memorising an answer earns nothing; only a new question can show the method.

**F. Running out of questions**

| Session | Question | Result | What Results shows afterwards |
|---|---|---|---|
| 1 | simplify_06 (I) | ✗ |  |
| 2 | simplify_12 (I) | ✓ |  |
| 3 | simplify_13 (I) | ✗ |  |
| 4 | simplify_14 (I) | ✓ | I not demonstrated and no I questions are left. There are no new questions for this yet. You can still practise, but this status won't change until new questions are added. |

This is the simplifying limit described in section 7. The app says plainly that practice will not change the status.

**G. A question is revised after it was answered**

| Session | Question | Result | What Results shows afterwards |
|---|---|---|---|
| 1 | simplify_02 (H, typed) | ✓ |  |
| 1 | simplify_05 (U, typed), answered at version 1 | ✓ |  |
| 2 | simplify_06 (I, multiple choice) | ✓ | Under today's content: **Needs another try**. simplify_05 was reworded (version 2), so the version-1 answer no longer counts and U is not shown. |
| 3 | simplify_09 (U, typed) | ✓ | **Shown so far** again |

The earlier answer is kept in history. This is exactly what LC-2R.D's rewording of simplify_05 does for a learner who answered it before.
<!-- /GEN -->

### 6.8 When the rules themselves change

If the policy version changes, every learner's statuses are worked out again under the new rules. If any status changes, Results shows a one-time notice:

<!-- GEN:notice -->
> **We've updated how this lesson checks your progress.**
> All your answers are kept. Some statuses have been worked out again under the new rules:
> • Equivalent ratios: was Shown so far, now Started: not enough evidence yet. *(example)*
> Why: each kind of question now needs its own correct answer, and answers from other activities no longer count here.
>
> *What changed?* expands to:
> - Each objective now needs different kinds of question, not just different questions.
> - A question counts only the first time you see it, and only without help.
> - After a wrong answer, a new question in a later session can count.
> - Ratio Foundations activity and the earlier bead questions no longer count here.

The notice is shown once per lesson and dismissed with "Got it".
<!-- /GEN -->

A policy change never shows "Needs another try"; that state is only for a newer answer or a revised question under the *same* rules. All answers are kept.

---

## 7. Known limitations and open decisions

| Topic | Where things stand | Your decision |
|---|---|---|
| **Simplifying has only 3 structures** | T1 needs 3, so all three must be shown. "Identify the simplest form" is multiple choice only, with 4 questions: 2 wrong answers in the wrong order can use them all up, and simplifying then cannot reach "Shown so far" until questions are added (example F). | Accept, or ask for more questions or a fourth structure |
| **Proposed 4th structure: decimal and fraction ratios** | "Make the parts whole, then simplify", e.g. 0.6:1.5 → ×10 → 6:15 → 2:5, or ½ : ¾ → ×4 → 2:3. It is a genuinely different first step, in the opposite direction to the others. **Not built.** It would need new Learn text and a worked example, 4–5 original questions (at least one typed), a structure-registry entry, and a re-run of the answer-position balance. | Form area 12 |
| **Labels that could be merged** | "Formed the wrong kind of ratio from counts" and "kept the given ratio instead of converting it" are labelled separately (Appendix C). | Form area 8 |
| **Explanation edits and versions** | A change to a question's prompt bumps its version (old answers stop counting). A change only to the explanation, which is shown after marking, does not. | Form area 10 |
| **Items left unchanged on purpose** | simplify_03 (32 teachers, 40 teaching assistants), equivalent_01 (two "add the same number" distractors), notation_16 (slightly redundant sentence), equivalent_13 ("by weight"). | Per question in the register |
| **Screen readers** | Not yet checked on a device: how "9:4", "2/11", "£48" and the worked-example working lines are read aloud. | Form area 11 notes; device check is a separate gate |
| **Legacy practice questions (C-6)** | Authorship and licence unknown. They are practice only and never count. | Not for this review; a rights decision is needed first |
| **Swiss German, French and Italian** | All learner-facing status strings have Swiss drafts marked PENDING LINGUISTIC REVIEW. Lesson and question text are English in every language. | Not for this review; needs a linguist |

---

## 8. Approval governance

**A review record is valid only if it contains all of the following.** Records missing any item are not approvals.

| # | Required | Notes |
|---|---|---|
| 1 | Reviewer's full name | A real, identifiable person |
| 2 | Professional role and relevant qualification or experience | For example "Head of Mathematics, secondary school" |
| 3 | Review date | |
| 4 | Exact content versions | Lesson `contentVersion`, pack `contentVersion`, and the list of question versions (all in the manifest) |
| 5 | Content hash | The `contentHash` from `LC2RE_MANIFEST.json`, copied in full |
| 6 | Outcome | Approve / Approve with corrections / Reject, overall and for each of the 12 areas |
| 7 | Required corrections | Each with the question ID or lesson section it applies to |
| 8 | Scope of approval | Exactly what is approved, and for what use (for example "a supervised pilot with Year 8") |
| 9 | Signature or equivalent recorded acknowledgement | A signature, or an email from the reviewer's own address confirming the record, kept with it |

**Rules:**
- **No approval may be fabricated.** No one other than the reviewer may fill in items 1, 2, 3, 6 or 9. Engineering staff and AI tools must not complete or simulate them.
- **An approval covers one content hash.** If any lesson text, question, answer or label changes afterwards, the hash changes and the changed content needs review again. The manifest's per-question hashes show which questions changed.
- **"Approve with corrections"** is not an approval until the corrections are made and the reviewer confirms them against the new hash.
- **Where the record lives:** a completed form is committed to `docs/content/review/` beside this pack, under a new file name. This pack is never edited to record an approval.
- **What an educator review cannot approve:** Swiss translations (a linguist's decision), the legacy bank's rights (C-6), screen-reader behaviour on a device, and public release. Those are separate gates.
- After a valid approval, engineering may change `reviewStatus` from `pending_educational_review` only for the content in scope, in a separate commit that cites the record.

---

## 9. Checking this package

The manifest lists the versions and SHA-256 hashes of the lesson, every question, the structure registry and the three other review files. To confirm that the files in front of you match the app's content and each other, run from the repository root:

```
py -3 docs/content/review/verify_lc2re_pack.py
```

It checks that all 62 questions are present with the app's IDs, versions, answers, wording and explanations; that the worked examples match the lesson; that every hash matches; and that no source-book or licensing text has crept in. It prints `PASS` or lists each failure.

**Hashing method:** JSON content is hashed in a canonical form (keys sorted, no spaces, UTF-8), so line endings and file formatting do not affect it. Text files are hashed as UTF-8 with Windows line endings converted to Unix ones.

---

## Appendix A: every assessment question

Options are listed in the authored order, with the mistake each wrong option is designed to reveal; ✓ marks the correct one. "Shown as" gives the order the learner sees.

<!-- GEN:items -->
### Ratio notation

#### notation_01

- **ID:** `lc2_ks3_ratio_assessment.notation_01` · version 1 · `pending_educational_review`
- **Structure:** `order_from_counts` · difficulty 1 · multiple choice · context `stationery`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** A pencil case holds 4 pencils and 9 pens. What is the ratio of pens to pencils?

Options (authored order):

- 4:9 — `reversed_order`
- ✓ 9:4
- 9:13 — `part_whole_instead_of_part_part`
- 4:13 — `other_part_to_whole_for_part_part`

Shown as: A) 4:9, B) 9:4, C) 4:13, D) 9:13 (correct: B)

**Correct answer:** 9:4

**Explanation (shown after Check):**

1. The question asks for pens first, then pencils.
2. There are 9 pens and 4 pencils, so pens to pencils is 9:4.
3. 4:9 would be pencils to pens: the order matters.

#### notation_02

- **ID:** `lc2_ks3_ratio_assessment.notation_02` · version 1 · `pending_educational_review`
- **Structure:** `order_from_counts` · difficulty 1 · typed · context `sport`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** A netball team won 7 matches and lost 3. Write the ratio of wins to losses.

Answer format: typed ratio a:b; any equivalent ratio accepted; field label: "Ratio of wins to losses"

Mistakes it can reveal: `reversed_order`

**Correct answer:** 7:3

**Explanation (shown after Check):**

1. Wins come first in the question, then losses.
2. The team won 7 and lost 3, so wins to losses is 7:3.
3. 7 and 3 have no common factor except 1, so 7:3 is already in its simplest form.

#### notation_03

- **ID:** `lc2_ks3_ratio_assessment.notation_03` · version 2 · `pending_educational_review`
- **Structure:** `part_part_to_fraction` · difficulty 2 · multiple choice · context `drinks`
- **Provenance:** original, written for this app (sprint LC-2); sources: none
- **Revision:** LC-2R.B R-7: v1 reused the lesson's worked numbers (3:5 and 3/8); new numbers, new exposure key.

**Question:** Orange juice and water are mixed in the ratio 2:9. What fraction of the drink is orange juice?

Options (authored order):

- ✓ 2/11
- 2/9 — `part_over_other_part`
- 9/11 — `other_part_fraction`
- 9/2 — `other_part_over_part`

Shown as: A) 2/9, B) 2/11, C) 9/2, D) 9/11 (correct: B)

**Correct answer:** 2/11

**Explanation (shown after Check):**

1. 2:9 compares juice with water. It is a part:part ratio.
2. The whole drink has 2 + 9 = 11 equal parts.
3. Juice is 2 of those 11 parts, so juice is 2/11 of the drink.
4. 2/9 compares juice with water only, not with the whole drink.

#### notation_04

- **ID:** `lc2_ks3_ratio_assessment.notation_04` · version 1 · `pending_educational_review`
- **Structure:** `form_part_whole` · difficulty 2 · typed · context `class`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** A class has 12 girls and 15 boys. Write the ratio of girls to the whole class.

Answer format: typed ratio a:b; any equivalent ratio accepted; field label: "Ratio of girls to the whole class"

Mistakes it can reveal: `part_part_instead_of_part_whole`, `reversed_order`

**Correct answer:** 12:27 (or 4:9)

**Explanation (shown after Check):**

1. This compares a part (the girls) with the whole class, so it is a part:whole ratio.
2. The whole class is 12 + 15 = 27 pupils.
3. Girls to the whole class is 12:27.
4. You may also simplify it: dividing both parts by 3 gives 4:9.

#### notation_05

- **ID:** `lc2_ks3_ratio_assessment.notation_05` · version 1 · `pending_educational_review`
- **Structure:** `form_part_whole` · difficulty 2 · multiple choice · context `club`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** In a chess club, the ratio of adults to children is 2:3. What is the ratio of adults to all the members?

Options (authored order):

- 2:3 — `part_part_kept_for_part_whole`
- 3:5 — `other_part_to_whole`
- ✓ 2:5
- 5:2 — `reversed_order`

Shown as: A) 2:5, B) 3:5, C) 5:2, D) 2:3 (correct: A)

**Correct answer:** 2:5

**Explanation (shown after Check):**

1. 2:3 compares adults with children: it is part:part.
2. For every 2 adults there are 3 children, so every group of 2 + 3 = 5 members has 2 adults.
3. Adults to all the members is 2:5.

#### notation_06

- **ID:** `lc2_ks3_ratio_assessment.notation_06` · version 2 · `pending_educational_review`
- **Structure:** `part_whole_to_part_part` · difficulty 2 · typed · context `counters`
- **Provenance:** original, written for this app (sprint LC-2); sources: none
- **Revision:** LC-2R.B R-7: v1 reused the lesson's worked numbers (3:8 and 3:5); new numbers, new exposure key.

**Question:** Every counter in a bag is either red or blue. The ratio of red counters to all the counters is 5:12. Write the ratio of red counters to blue counters.

Answer format: typed ratio a:b; any equivalent ratio accepted; field label: "Ratio of red to blue"

Mistakes it can reveal: `part_whole_kept_for_part_part`, `reversed_order`

**Correct answer:** 5:7

**Explanation (shown after Check):**

1. 5:12 compares red with all the counters: it is part:whole.
2. Out of every 12 counters, 5 are red, so 12 − 5 = 7 are blue.
3. Red to blue is 5:7.

#### notation_07

- **ID:** `lc2_ks3_ratio_assessment.notation_07` · version 1 · `pending_educational_review`
- **Structure:** `order_from_counts` · difficulty 1 · multiple choice · context `transport`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** A car park has 11 cars and 6 vans. What is the ratio of vans to cars?

Options (authored order):

- 11:6 — `reversed_order`
- 6:17 — `part_whole_instead_of_part_part`
- ✓ 6:11
- 11:17 — `other_part_to_whole_for_part_part`

Shown as: A) 6:17, B) 11:17, C) 6:11, D) 11:6 (correct: C)

**Correct answer:** 6:11

**Explanation (shown after Check):**

1. The question asks for vans first, then cars.
2. There are 6 vans and 11 cars, so vans to cars is 6:11.
3. 11:6 would be cars to vans, and 6:17 compares the vans with all the vehicles.

#### notation_08

- **ID:** `lc2_ks3_ratio_assessment.notation_08` · version 1 · `pending_educational_review`
- **Structure:** `order_from_counts` · difficulty 1 · typed · context `tiles_visual_description`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** A row of floor tiles has 5 grey tiles and 8 white tiles. Write the ratio of white tiles to grey tiles.

Answer format: typed ratio a:b; any equivalent ratio accepted; field label: "Ratio of white tiles to grey tiles"

Mistakes it can reveal: `reversed_order`, `part_whole_instead_of_part_part`

**Correct answer:** 8:5

**Explanation (shown after Check):**

1. White tiles come first in the question, then grey tiles.
2. There are 8 white tiles and 5 grey tiles, so white to grey is 8:5.
3. Writing 5:8 would give grey to white: the order matters.

#### notation_09

- **ID:** `lc2_ks3_ratio_assessment.notation_09` · version 1 · `pending_educational_review`
- **Structure:** `form_part_whole` · difficulty 2 · multiple choice · context `fruit`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** A fruit bowl holds 7 apples and 4 oranges, and nothing else. What is the ratio of oranges to all the fruit in the bowl?

Options (authored order):

- 4:7 — `part_part_instead_of_part_whole`
- ✓ 4:11
- 7:11 — `other_part_to_whole`
- 11:4 — `reversed_order`

Shown as: A) 11:4, B) 7:11, C) 4:11, D) 4:7 (correct: C)

**Correct answer:** 4:11

**Explanation (shown after Check):**

1. This compares a part (the oranges) with the whole bowl, so it is a part:whole ratio.
2. The whole bowl holds 4 + 7 = 11 pieces of fruit.
3. Oranges to all the fruit is 4:11.
4. 4:7 compares oranges with apples only: that is part:part.

#### notation_10

- **ID:** `lc2_ks3_ratio_assessment.notation_10` · version 1 · `pending_educational_review`
- **Structure:** `form_part_whole` · difficulty 2 · typed · context `drinks`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** Squash is made by mixing concentrate and water in the ratio 1:6. Write the ratio of concentrate to the whole drink.

Answer format: typed ratio a:b; any equivalent ratio accepted; field label: "Ratio of concentrate to the whole drink"

Mistakes it can reveal: `part_part_kept_for_part_whole`, `other_part_to_whole`

**Correct answer:** 1:7

**Explanation (shown after Check):**

1. 1:6 compares concentrate with water: it is part:part.
2. Every 1 + 6 = 7 equal parts of drink contain 1 part of concentrate.
3. Concentrate to the whole drink is 1:7.

#### notation_11

- **ID:** `lc2_ks3_ratio_assessment.notation_11` · version 1 · `pending_educational_review`
- **Structure:** `part_part_to_fraction` · difficulty 2 · multiple choice · context `garden`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** A flower bed has only roses and tulips. The ratio of roses to tulips is 5:6. What fraction of the flowers are tulips?

Options (authored order):

- 6/5 — `part_over_other_part`
- 5/11 — `other_part_fraction`
- 5/6 — `other_part_over_part`
- ✓ 6/11

Shown as: A) 5/11, B) 6/5, C) 5/6, D) 6/11 (correct: D)

**Correct answer:** 6/11

**Explanation (shown after Check):**

1. 5:6 compares roses with tulips. It is a part:part ratio.
2. The whole flower bed has 5 + 6 = 11 equal parts.
3. Tulips are 6 of those 11 parts, so tulips are 6/11 of the flowers.
4. 6/5 compares tulips with roses, not with all the flowers.

#### notation_12

- **ID:** `lc2_ks3_ratio_assessment.notation_12` · version 1 · `pending_educational_review`
- **Structure:** `part_part_to_fraction` · difficulty 2 · multiple choice · context `none`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** An amount is split into two parts in the ratio 7:3. What fraction of the whole amount is the first part?

Options (authored order):

- ✓ 7/10
- 7/3 — `part_over_other_part`
- 3/7 — `other_part_over_part`
- 3/10 — `other_part_fraction`

Shown as: A) 7/10, B) 3/10, C) 3/7, D) 7/3 (correct: A)

**Correct answer:** 7/10

**Explanation (shown after Check):**

1. 7:3 compares the first part with the second part.
2. The whole amount has 7 + 3 = 10 equal parts.
3. The first part is 7 of those 10 parts, so it is 7/10 of the whole.
4. 7/3 compares the two parts with each other, not with the whole.

#### notation_13

- **ID:** `lc2_ks3_ratio_assessment.notation_13` · version 1 · `pending_educational_review`
- **Structure:** `part_part_to_fraction` · difficulty 2 · multiple choice · context `music`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** Every singer in a choir is a soprano or an alto. The ratio of sopranos to altos is 8:5. What fraction of the choir are altos?

Options (authored order):

- 5/8 — `part_over_other_part`
- ✓ 5/13
- 8/5 — `other_part_over_part`
- 8/13 — `other_part_fraction`

Shown as: A) 8/5, B) 8/13, C) 5/8, D) 5/13 (correct: D)

**Correct answer:** 5/13

**Explanation (shown after Check):**

1. 8:5 compares sopranos with altos. It is a part:part ratio.
2. The whole choir has 8 + 5 = 13 equal parts.
3. Altos are 5 of those 13 parts, so altos are 5/13 of the choir.
4. 5/8 compares altos with sopranos only, not with the whole choir.

#### notation_14

- **ID:** `lc2_ks3_ratio_assessment.notation_14` · version 2 · `pending_educational_review`
- **Structure:** `part_whole_to_part_part` · difficulty 2 · multiple choice · context `sport`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none
- **Revision:** LC-2R.C C-1: wording only ("Every other member does not swim" could mean alternate members); same numbers and options, so the exposure key is unchanged (D-11).

**Question:** In a sports club, the ratio of members who swim to all the members is 3:10. The rest of the members do not swim. What is the ratio of members who swim to members who do not?

Options (authored order):

- 3:10 — `part_whole_kept_for_part_part`
- ✓ 3:7
- 7:10 — `other_part_to_whole_for_part_part`
- 7:3 — `reversed_order`

Shown as: A) 7:3, B) 3:7, C) 7:10, D) 3:10 (correct: B)

**Correct answer:** 3:7

**Explanation (shown after Check):**

1. 3:10 compares swimmers with all the members: it is part:whole.
2. Out of every 10 members, 3 swim, so 10 − 3 = 7 do not.
3. Swimmers to non-swimmers is 3:7.

#### notation_15

- **ID:** `lc2_ks3_ratio_assessment.notation_15` · version 1 · `pending_educational_review`
- **Structure:** `part_whole_to_part_part` · difficulty 2 · typed · context `books`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** On a shelf, the ratio of hardback books to all the books is 7:11. The rest are paperbacks. Write the ratio of hardbacks to paperbacks.

Answer format: typed ratio a:b; any equivalent ratio accepted; field label: "Ratio of hardbacks to paperbacks"

Mistakes it can reveal: `part_whole_kept_for_part_part`, `reversed_order`

**Correct answer:** 7:4

**Explanation (shown after Check):**

1. 7:11 compares hardbacks with all the books: it is part:whole.
2. Out of every 11 books, 7 are hardbacks, so 11 − 7 = 4 are paperbacks.
3. Hardbacks to paperbacks is 7:4.

#### notation_16

- **ID:** `lc2_ks3_ratio_assessment.notation_16` · version 1 · `pending_educational_review`
- **Structure:** `part_whole_to_part_part` · difficulty 2 · multiple choice · context `transport`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** In a car park, the ratio of electric cars to all the cars is 1:4. The other cars are not electric. What is the ratio of electric cars to cars that are not electric?

Options (authored order):

- ✓ 1:3
- 3:1 — `reversed_order`
- 1:4 — `part_whole_kept_for_part_part`
- 3:4 — `other_part_to_whole_for_part_part`

Shown as: A) 1:4, B) 1:3, C) 3:1, D) 3:4 (correct: B)

**Correct answer:** 1:3

**Explanation (shown after Check):**

1. 1:4 compares electric cars with all the cars: it is part:whole.
2. Out of every 4 cars, 1 is electric, so 4 − 1 = 3 are not.
3. Electric to not electric is 1:3.

### Simplifying ratios

#### simplify_01

- **ID:** `lc2_ks3_ratio_assessment.simplify_01` · version 1 · `pending_educational_review`
- **Structure:** `hcf_divide` · difficulty 1 · multiple choice · context `none`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** Write 12:18 in its simplest form.

Options (authored order):

- 4:6 — `common_factor_not_highest` {"factor":3}
- ✓ 2:3
- 3:2 — `reversed_order`
- 6:9 — `common_factor_not_highest` {"factor":2}

Shown as: A) 6:9, B) 4:6, C) 2:3, D) 3:2 (correct: C)

**Correct answer:** 2:3

**Explanation (shown after Check):**

1. The highest common factor of 12 and 18 is 6.
2. Divide both parts by 6: 12 ÷ 6 = 2 and 18 ÷ 6 = 3.
3. 2 and 3 have no common factor except 1, so the simplest form is 2:3.
4. 4:6 and 6:9 are equivalent, but they can still be simplified.

#### simplify_02

- **ID:** `lc2_ks3_ratio_assessment.simplify_02` · version 1 · `pending_educational_review`
- **Structure:** `hcf_divide` · difficulty 1 · typed · context `none`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** Write 15:25 in its simplest form.

Answer format: typed ratio a:b; simplest form required; field label: "Simplest form"

Mistakes it can reveal: `common_factor_not_highest`

**Correct answer:** 3:5

**Explanation (shown after Check):**

1. The highest common factor of 15 and 25 is 5.
2. Divide both parts by 5: 15 ÷ 5 = 3 and 25 ÷ 5 = 5.
3. 3 and 5 have no common factor except 1, so the simplest form is 3:5.

#### simplify_03

- **ID:** `lc2_ks3_ratio_assessment.simplify_03` · version 2 · `pending_educational_review`
- **Structure:** `hcf_divide` · difficulty 2 · typed · context `school_staff`
- **Provenance:** original, written for this app (sprint LC-2); sources: none
- **Revision:** LC-2R.B R-7/A5: v1 had the same answer (2:3) as simplify_01; new numbers and answer.

**Question:** A school has 32 teachers and 40 teaching assistants. Write the ratio of teachers to teaching assistants in its simplest form.

Answer format: typed ratio a:b; simplest form required; field label: "Teachers to teaching assistants, simplest form"

Mistakes it can reveal: `common_factor_not_highest`, `reversed_order`

**Correct answer:** 4:5

**Explanation (shown after Check):**

1. Teachers come first: 32:40.
2. The highest common factor of 32 and 40 is 8.
3. Divide both parts by 8: 32 ÷ 8 = 4 and 40 ÷ 8 = 5.
4. The simplest form is 4:5. Dividing by 2 or 4 instead leaves a ratio that can still be simplified.

#### simplify_04

- **ID:** `lc2_ks3_ratio_assessment.simplify_04` · version 1 · `pending_educational_review`
- **Structure:** `units_then_simplify` · difficulty 2 · multiple choice · context `length`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** Write the ratio 40 cm : 2 m in its simplest form.

Options (authored order):

- 20:1 — `no_unit_conversion`
- 2:10 — `common_factor_not_highest` {"factor":20}
- 5:1 — `reversed_order`
- ✓ 1:5

Shown as: A) 1:5, B) 20:1, C) 5:1, D) 2:10 (correct: A)

**Correct answer:** 1:5

**Explanation (shown after Check):**

1. Both parts need the same unit. 2 m is 2 × 100 = 200 cm.
2. The ratio is 40:200.
3. The highest common factor of 40 and 200 is 40. Divide both parts by 40: 40 ÷ 40 = 1 and 200 ÷ 40 = 5.
4. The simplest form is 1:5. Without changing the units you would get 40:2 = 20:1, which compares different units.

#### simplify_05

- **ID:** `lc2_ks3_ratio_assessment.simplify_05` · version 2 · `pending_educational_review`
- **Structure:** `units_then_simplify` · difficulty 3 · typed · context `time`
- **Provenance:** original, written for this app (sprint LC-2); sources: none
- **Revision:** LC-2R.D C-11: wording only (45 minutes of adverts before a film was unrealistic); new context with the same quantities (45 min : 2 h) and answer, so the exposure key is unchanged (D-11).

**Question:** A train journey takes 2 hours. Charlie reads a book for 45 minutes of the journey. Write the ratio of reading time to journey time in its simplest form.

Answer format: typed ratio a:b; simplest form required; field label: "Reading time to journey time, simplest form"

Mistakes it can reveal: `no_unit_conversion`, `common_factor_not_highest`

**Correct answer:** 3:8

**Explanation (shown after Check):**

1. Both times need the same unit. 2 hours is 2 × 60 = 120 minutes.
2. Reading time comes first: 45:120.
3. The highest common factor of 45 and 120 is 15.
4. Divide both parts by 15: 45 ÷ 15 = 3 and 120 ÷ 15 = 8, so the simplest form is 3:8.

#### simplify_06

- **ID:** `lc2_ks3_ratio_assessment.simplify_06` · version 1 · `pending_educational_review`
- **Structure:** `identify_simplest` · difficulty 1 · multiple choice · context `none`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** Which of these ratios is already in its simplest form?

Options (authored order):

- 6:9 — `missed_common_factor` {"factor":3}
- 4:10 — `missed_common_factor` {"factor":2}
- ✓ 5:8
- 14:7 — `missed_common_factor` {"factor":7}

Shown as: A) 14:7, B) 6:9, C) 5:8, D) 4:10 (correct: C)

**Correct answer:** 5:8

**Explanation (shown after Check):**

1. A ratio of whole numbers is in its simplest form when the only common factor of its parts is 1.
2. 6:9 can be divided by 3, 4:10 by 2 and 14:7 by 7.
3. 5 and 8 have no common factor except 1, so 5:8 is in its simplest form.

#### simplify_07

- **ID:** `lc2_ks3_ratio_assessment.simplify_07` · version 1 · `pending_educational_review`
- **Structure:** `hcf_divide` · difficulty 1 · multiple choice · context `none`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** Write 30:72 in its simplest form.

Options (authored order):

- 15:36 — `common_factor_not_highest` {"factor":2}
- 10:24 — `common_factor_not_highest` {"factor":3}
- 12:5 — `reversed_order`
- ✓ 5:12

Shown as: A) 5:12, B) 12:5, C) 10:24, D) 15:36 (correct: A)

**Correct answer:** 5:12

**Explanation (shown after Check):**

1. The highest common factor of 30 and 72 is 6.
2. Divide both parts by 6: 30 ÷ 6 = 5 and 72 ÷ 6 = 12.
3. 5 and 12 have no common factor except 1, so the simplest form is 5:12.
4. 15:36 and 10:24 are equivalent, but they can still be simplified.

#### simplify_08

- **ID:** `lc2_ks3_ratio_assessment.simplify_08` · version 1 · `pending_educational_review`
- **Structure:** `hcf_divide` · difficulty 2 · typed · context `cooking`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** A bag of mixed nuts contains 63 g of almonds and 81 g of cashews. Write the ratio of almonds to cashews in its simplest form.

Answer format: typed ratio a:b; simplest form required; field label: "Almonds to cashews, simplest form"

Mistakes it can reveal: `common_factor_not_highest`, `reversed_order`

**Correct answer:** 7:9

**Explanation (shown after Check):**

1. Almonds come first: 63:81. Both amounts are in grams.
2. The highest common factor of 63 and 81 is 9.
3. Divide both parts by 9: 63 ÷ 9 = 7 and 81 ÷ 9 = 9.
4. 7 and 9 have no common factor except 1, so the simplest form is 7:9. Dividing by 3 only gives 21:27, which can still be simplified.

#### simplify_09

- **ID:** `lc2_ks3_ratio_assessment.simplify_09` · version 1 · `pending_educational_review`
- **Structure:** `units_then_simplify` · difficulty 2 · typed · context `mass`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** Write the ratio 400 g : 3 kg in its simplest form.

Answer format: typed ratio a:b; simplest form required; field label: "Simplest form"

Mistakes it can reveal: `no_unit_conversion`, `common_factor_not_highest`

**Correct answer:** 2:15

**Explanation (shown after Check):**

1. Both parts need the same unit. 3 kg is 3 × 1000 = 3000 g.
2. The ratio is 400:3000.
3. The highest common factor of 400 and 3000 is 200. Divide both parts by 200: 400 ÷ 200 = 2 and 3000 ÷ 200 = 15.
4. The simplest form is 2:15. Without changing the units you would get 400:3, which compares grams with kilograms.

#### simplify_10

- **ID:** `lc2_ks3_ratio_assessment.simplify_10` · version 2 · `pending_educational_review`
- **Structure:** `units_then_simplify` · difficulty 3 · multiple choice · context `drinks`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none
- **Revision:** LC-2R.D C-11: wording only ("holds 300 ml of juice" mixed contents with capacity); now compares capacities. Same quantities and options, so the exposure key is unchanged (D-11).

**Question:** A glass holds 300 ml and a jug holds 2 litres. Write the ratio of the capacity of the glass to the capacity of the jug in its simplest form.

Options (authored order):

- 150:1 — `no_unit_conversion`
- ✓ 3:20
- 6:40 — `common_factor_not_highest` {"factor":50}
- 20:3 — `reversed_order`

Shown as: A) 20:3, B) 3:20, C) 6:40, D) 150:1 (correct: B)

**Correct answer:** 3:20

**Explanation (shown after Check):**

1. Both capacities need the same unit. 2 litres is 2 × 1000 = 2000 ml.
2. The glass comes first: 300:2000.
3. The highest common factor of 300 and 2000 is 100.
4. Divide both parts by 100: 300 ÷ 100 = 3 and 2000 ÷ 100 = 20, so the simplest form is 3:20. 150:1 comes from forgetting to change litres to millilitres.

#### simplify_11

- **ID:** `lc2_ks3_ratio_assessment.simplify_11` · version 1 · `pending_educational_review`
- **Structure:** `units_then_simplify` · difficulty 3 · typed · context `time`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** A football training session lasts 2 hours. The warm-up takes 20 minutes. Write the ratio of warm-up time to the whole session in its simplest form.

Answer format: typed ratio a:b; simplest form required; field label: "Warm-up time to session time, simplest form"

Mistakes it can reveal: `no_unit_conversion`, `common_factor_not_highest`

**Correct answer:** 1:6

**Explanation (shown after Check):**

1. Both times need the same unit. 2 hours is 2 × 60 = 120 minutes.
2. Warm-up time comes first: 20:120.
3. The highest common factor of 20 and 120 is 20.
4. Divide both parts by 20: 20 ÷ 20 = 1 and 120 ÷ 20 = 6, so the simplest form is 1:6.

#### simplify_12

- **ID:** `lc2_ks3_ratio_assessment.simplify_12` · version 1 · `pending_educational_review`
- **Structure:** `identify_simplest` · difficulty 1 · multiple choice · context `none`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** Which of these ratios cannot be simplified any further?

Options (authored order):

- 9:12 — `missed_common_factor` {"factor":3}
- ✓ 7:10
- 8:20 — `missed_common_factor` {"factor":4}
- 15:5 — `missed_common_factor` {"factor":5}

Shown as: A) 15:5, B) 9:12, C) 8:20, D) 7:10 (correct: D)

**Correct answer:** 7:10

**Explanation (shown after Check):**

1. A ratio of whole numbers cannot be simplified further when the only common factor of its parts is 1.
2. 9:12 can be divided by 3, 8:20 by 4 and 15:5 by 5.
3. 7 and 10 have no common factor except 1, so 7:10 is in its simplest form.

#### simplify_13

- **ID:** `lc2_ks3_ratio_assessment.simplify_13` · version 1 · `pending_educational_review`
- **Structure:** `identify_simplest` · difficulty 1 · multiple choice · context `none`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** Three of these ratios can be simplified. Which one is already in its simplest form?

Options (authored order):

- 4:14 — `missed_common_factor` {"factor":2}
- 18:27 — `missed_common_factor` {"factor":9}
- 21:35 — `missed_common_factor` {"factor":7}
- ✓ 11:6

Shown as: A) 4:14, B) 11:6, C) 21:35, D) 18:27 (correct: B)

**Correct answer:** 11:6

**Explanation (shown after Check):**

1. Check each ratio for a common factor other than 1.
2. 4:14 can be divided by 2, 18:27 by 9 and 21:35 by 7.
3. 11 and 6 have no common factor except 1, so 11:6 is already in its simplest form.

#### simplify_14

- **ID:** `lc2_ks3_ratio_assessment.simplify_14` · version 1 · `pending_educational_review`
- **Structure:** `identify_simplest` · difficulty 1 · multiple choice · context `school`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** Four classes each wrote the ratio of pupils who walk to school to pupils who cycle. Which class's ratio is already in its simplest form?

Options (authored order):

- 10:4 — `missed_common_factor` {"factor":2}
- 12:30 — `missed_common_factor` {"factor":6}
- ✓ 9:16
- 22:33 — `missed_common_factor` {"factor":11}

Shown as: A) 12:30, B) 22:33, C) 10:4, D) 9:16 (correct: D)

**Correct answer:** 9:16

**Explanation (shown after Check):**

1. A ratio is in its simplest form when its parts have no common factor except 1.
2. 10:4 can be divided by 2, 12:30 by 6 and 22:33 by 11.
3. 9 and 16 have no common factor except 1, so 9:16 is in its simplest form.

### Equivalent ratios

#### equivalent_01

- **ID:** `lc2_ks3_ratio_assessment.equivalent_01` · version 1 · `pending_educational_review`
- **Structure:** `identify_equivalent` · difficulty 1 · multiple choice · context `none`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** Which ratio is equivalent to 3:4?

Options (authored order):

- 5:6 — `added_same_number` {"add":2}
- ✓ 9:12
- 4:3 — `reversed_order`
- 6:7 — `added_same_number` {"add":3}

Shown as: A) 6:7, B) 5:6, C) 4:3, D) 9:12 (correct: D)

**Correct answer:** 9:12

**Explanation (shown after Check):**

1. Equivalent ratios multiply or divide both parts by the same non-zero number.
2. 3 × 3 = 9 and 4 × 3 = 12, so 9:12 is equivalent to 3:4.
3. Adding the same number to both parts, as in 5:6 or 6:7, does not keep the ratio the same.

#### equivalent_02

- **ID:** `lc2_ks3_ratio_assessment.equivalent_02` · version 1 · `pending_educational_review`
- **Structure:** `scale_up_missing` · difficulty 2 · typed · context `recipe`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** A recipe uses sugar and flour in the ratio 2:5. How many grams of flour go with 8 g of sugar?

Answer format: typed whole number; unit may be typed or left out: g, gram, grams; field label: "Flour in grams"; hint: "Type the number of grams as a whole number. You can add g after it, or leave it out."

Mistakes it can reveal: `added_same_number`, `multiplied_by_known_value`

**Correct answer:** 20 g

**Explanation (shown after Check):**

1. Sugar is the first part of the ratio: 2:5 = 8:?
2. The scale factor from 2 to 8 is 8 ÷ 2 = 4.
3. Multiply the flour part by the same factor: 5 × 4 = 20.
4. Check: 8:20 divided by 4 is 2:5.

#### equivalent_03

- **ID:** `lc2_ks3_ratio_assessment.equivalent_03` · version 1 · `pending_educational_review`
- **Structure:** `scale_up_missing` · difficulty 2 · typed · context `paint`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** Yellow and blue paint are mixed in the ratio 3:7. A painter uses 28 litres of blue paint. How many litres of yellow paint are needed?

Answer format: typed whole number; unit may be typed or left out: litres, litre, l; field label: "Yellow paint in litres"; hint: "Type the number of litres as a whole number. You can add litres after it, or leave it out."

Mistakes it can reveal: `added_same_number`, `swapped_ratio_parts`

**Correct answer:** 12 litres

**Explanation (shown after Check):**

1. Blue is the second part of the ratio: 3:7 = ?:28.
2. The scale factor from 7 to 28 is 28 ÷ 7 = 4.
3. Multiply the yellow part by the same factor: 3 × 4 = 12.
4. Check: 12:28 divided by 4 is 3:7.

#### equivalent_04

- **ID:** `lc2_ks3_ratio_assessment.equivalent_04` · version 2 · `pending_educational_review`
- **Structure:** `scale_down_missing` · difficulty 2 · multiple choice · context `none`
- **Provenance:** original, written for this app (sprint LC-2); sources: none
- **Revision:** LC-2R.B R-1/A6: v1's answer (4) equalled its own scale factor (4); new numbers: factor 5, answer 4.

**Question:** Complete the equivalent ratio: 15:20 = 3:?

Options (authored order):

- 8 — `subtracted_same_number` {"subtract":12}
- ✓ 4
- 100 — `multiplied_instead_of_divided`
- 20 — `other_part_unchanged`

Shown as: A) 20, B) 8, C) 4, D) 100 (correct: C)

**Correct answer:** 4

**Explanation (shown after Check):**

1. The first part goes from 15 to 3, so it is divided by 15 ÷ 3 = 5.
2. Divide the second part by the same number: 20 ÷ 5 = 4.
3. So 15:20 = 3:4.
4. Subtracting 12 from both parts would give 3:8, which is not equivalent.

#### equivalent_05

- **ID:** `lc2_ks3_ratio_assessment.equivalent_05` · version 1 · `pending_educational_review`
- **Structure:** `simplify_then_scale` · difficulty 3 · typed · context `none`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** Complete the equivalent ratio: 4:6 = 10:?

Answer format: typed whole number; field label: "Missing number"

Mistakes it can reveal: `added_same_number`, `other_part_unchanged`

**Correct answer:** 15

**Explanation (shown after Check):**

1. 4 does not go into 10 exactly, so first simplify 4:6. The highest common factor of 4 and 6 is 2: 4 ÷ 2 = 2 and 6 ÷ 2 = 3, so 4:6 = 2:3.
2. The scale factor from 2 to 10 is 10 ÷ 2 = 5.
3. Multiply the other part by the same factor: 3 × 5 = 15.
4. Check: 10:15 simplifies to 2:3, the same as 4:6.

#### equivalent_06

- **ID:** `lc2_ks3_ratio_assessment.equivalent_06` · version 1 · `pending_educational_review`
- **Structure:** `scale_up_missing` · difficulty 2 · multiple choice · context `recipe`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** A pancake recipe uses 4 cups of flour for every 3 cups of milk. How many cups of milk are needed with 12 cups of flour?

Options (authored order):

- 11 — `added_same_number` {"add":8}
- 16 — `swapped_ratio_parts`
- ✓ 9
- 36 — `multiplied_by_known_value`

Shown as: A) 16, B) 36, C) 9, D) 11 (correct: C)

**Correct answer:** 9 cups

**Explanation (shown after Check):**

1. Flour to milk is 4:3, and flour is the part you know: 4:3 = 12:?
2. The scale factor from 4 to 12 is 12 ÷ 4 = 3.
3. Multiply the milk part by the same factor: 3 × 3 = 9.
4. Adding 8 to both parts would give 12:11, which is not equivalent to 4:3.

#### equivalent_07

- **ID:** `lc2_ks3_ratio_assessment.equivalent_07` · version 1 · `pending_educational_review`
- **Structure:** `identify_equivalent` · difficulty 1 · multiple choice · context `none`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** Which ratio is equivalent to 5:2?

Options (authored order):

- 8:5 — `added_same_number` {"add":3}
- ✓ 15:6
- 2:5 — `reversed_order`
- 10:2 — `multiplied_one_part_only` {"factor":2}

Shown as: A) 2:5, B) 10:2, C) 15:6, D) 8:5 (correct: C)

**Correct answer:** 15:6

**Explanation (shown after Check):**

1. Equivalent ratios multiply or divide both parts by the same non-zero number.
2. 5 × 3 = 15 and 2 × 3 = 6, so 15:6 is equivalent to 5:2.
3. 10:2 doubles only the first part, and 8:5 adds 3 to both parts: neither keeps the ratio the same.

#### equivalent_08

- **ID:** `lc2_ks3_ratio_assessment.equivalent_08` · version 1 · `pending_educational_review`
- **Structure:** `identify_equivalent` · difficulty 1 · multiple choice · context `recipe`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** A flapjack recipe uses oats and raisins in the ratio 4:1. Which of these mixes uses oats and raisins in the same ratio?

Options (authored order):

- ✓ 12:3
- 6:3 — `added_same_number` {"add":2}
- 8:1 — `multiplied_one_part_only` {"factor":2}
- 1:4 — `reversed_order`

Shown as: A) 1:4, B) 12:3, C) 6:3, D) 8:1 (correct: B)

**Correct answer:** 12:3

**Explanation (shown after Check):**

1. The same ratio means both parts are multiplied by the same number.
2. 4 × 3 = 12 and 1 × 3 = 3, so 12:3 is the same ratio as 4:1.
3. 6:3 adds 2 to both parts, and 8:1 doubles only the oats: both change the ratio.

#### equivalent_09

- **ID:** `lc2_ks3_ratio_assessment.equivalent_09` · version 1 · `pending_educational_review`
- **Structure:** `identify_equivalent` · difficulty 1 · multiple choice · context `none`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** Which ratio is equivalent to 20:35?

Options (authored order):

- 15:30 — `subtracted_same_number` {"subtract":5}
- 35:20 — `reversed_order`
- ✓ 4:7
- 4:35 — `divided_one_part_only` {"divisor":5}

Shown as: A) 4:35, B) 35:20, C) 15:30, D) 4:7 (correct: D)

**Correct answer:** 4:7

**Explanation (shown after Check):**

1. Equivalent ratios can also be found by dividing both parts by the same number.
2. 20 ÷ 5 = 4 and 35 ÷ 5 = 7, so 4:7 is equivalent to 20:35.
3. 15:30 subtracts 5 from both parts, and 4:35 divides only the first part: neither keeps the ratio the same.

#### equivalent_10

- **ID:** `lc2_ks3_ratio_assessment.equivalent_10` · version 1 · `pending_educational_review`
- **Structure:** `scale_up_missing` · difficulty 2 · multiple choice · context `drinks`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** A fruit punch mixes pineapple juice and lemonade in the ratio 3:8. How many litres of lemonade go with 15 litres of pineapple juice?

Options (authored order):

- 20 — `added_same_number` {"add":12}
- 8 — `other_part_unchanged`
- ✓ 40
- 120 — `multiplied_by_known_value`

Shown as: A) 40, B) 8, C) 120, D) 20 (correct: A)

**Correct answer:** 40 litres

**Explanation (shown after Check):**

1. Pineapple juice is the first part of the ratio: 3:8 = 15:?
2. The scale factor from 3 to 15 is 15 ÷ 3 = 5.
3. Multiply the lemonade part by the same factor: 8 × 5 = 40.
4. Check: 15:40 divided by 5 is 3:8.

#### equivalent_11

- **ID:** `lc2_ks3_ratio_assessment.equivalent_11` · version 1 · `pending_educational_review`
- **Structure:** `scale_down_missing` · difficulty 2 · typed · context `photos`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** A photo is 36 cm wide and 48 cm tall. A smaller copy has the same ratio of width to height and is 9 cm wide. How tall is the smaller copy?

Answer format: typed whole number; unit may be typed or left out: cm, centimetre, centimetres; field label: "Height of the copy in centimetres"; hint: "Type the number of centimetres as a whole number. You can add cm after it, or leave it out."

Mistakes it can reveal: `subtracted_same_number`, `multiplied_instead_of_divided`

**Correct answer:** 12 cm

**Explanation (shown after Check):**

1. Width to height is 36:48, and the copy is 9 cm wide: 36:48 = 9:?
2. The width goes from 36 to 9, so it is divided by 36 ÷ 9 = 4.
3. Divide the height by the same number: 48 ÷ 4 = 12.
4. Check: 9:12 multiplied by 4 is 36:48.

#### equivalent_12

- **ID:** `lc2_ks3_ratio_assessment.equivalent_12` · version 1 · `pending_educational_review`
- **Structure:** `scale_down_missing` · difficulty 2 · typed · context `none`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** Complete the equivalent ratio: 42:18 = ?:3

Answer format: typed whole number; field label: "Missing number"

Mistakes it can reveal: `subtracted_same_number`, `multiplied_instead_of_divided`

**Correct answer:** 7

**Explanation (shown after Check):**

1. The second part goes from 18 to 3, so it is divided by 18 ÷ 3 = 6.
2. Divide the first part by the same number: 42 ÷ 6 = 7.
3. So 42:18 = 7:3.
4. Subtracting 15 from both parts would give 27:3, which is not equivalent.

#### equivalent_13

- **ID:** `lc2_ks3_ratio_assessment.equivalent_13` · version 1 · `pending_educational_review`
- **Structure:** `scale_down_missing` · difficulty 2 · multiple choice · context `building`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** A builder mixes sand and cement in the ratio 30:6 by weight. A smaller batch with the same ratio uses 2 kg of cement. How many kilograms of sand does it need?

Options (authored order):

- 30 — `other_part_unchanged`
- ✓ 10
- 26 — `subtracted_same_number` {"subtract":4}
- 90 — `multiplied_instead_of_divided`

Shown as: A) 26, B) 10, C) 90, D) 30 (correct: B)

**Correct answer:** 10 kg

**Explanation (shown after Check):**

1. Cement is the second part of the ratio: 30:6 = ?:2.
2. The cement goes from 6 to 2, so it is divided by 6 ÷ 2 = 3.
3. Divide the sand by the same number: 30 ÷ 3 = 10.
4. Check: 10:2 multiplied by 3 is 30:6.

#### equivalent_14

- **ID:** `lc2_ks3_ratio_assessment.equivalent_14` · version 1 · `pending_educational_review`
- **Structure:** `simplify_then_scale` · difficulty 3 · multiple choice · context `none`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** Complete the equivalent ratio: 6:14 = 9:?

Options (authored order):

- 17 — `added_same_number` {"add":3}
- ✓ 21
- 14 — `other_part_unchanged`
- 126 — `multiplied_by_known_value`

Shown as: A) 21, B) 14, C) 126, D) 17 (correct: A)

**Correct answer:** 21

**Explanation (shown after Check):**

1. 6 does not go into 9 exactly, so first simplify 6:14. The highest common factor of 6 and 14 is 2: 6 ÷ 2 = 3 and 14 ÷ 2 = 7, so 6:14 = 3:7.
2. The scale factor from 3 to 9 is 9 ÷ 3 = 3.
3. Multiply the other part by the same factor: 7 × 3 = 21.
4. Check: 9:21 simplifies to 3:7, the same as 6:14. Adding 3 to both parts would give 9:17, which is not equivalent.

#### equivalent_15

- **ID:** `lc2_ks3_ratio_assessment.equivalent_15` · version 1 · `pending_educational_review`
- **Structure:** `simplify_then_scale` · difficulty 3 · typed · context `drinks`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** A cordial is mixed with water in the ratio 4:10. How many millilitres of water are needed for 30 ml of cordial?

Answer format: typed whole number; unit may be typed or left out: ml, millilitre, millilitres; field label: "Water in millilitres"; hint: "Type the number of millilitres as a whole number. You can add ml after it, or leave it out."

Mistakes it can reveal: `added_same_number`, `multiplied_by_known_value`

**Correct answer:** 75 ml

**Explanation (shown after Check):**

1. 4 does not go into 30 exactly, so first simplify 4:10. The highest common factor of 4 and 10 is 2: 4 ÷ 2 = 2 and 10 ÷ 2 = 5, so 4:10 = 2:5.
2. The scale factor from 2 to 30 is 30 ÷ 2 = 15.
3. Multiply the water part by the same factor: 5 × 15 = 75.
4. Check: 30:75 simplifies to 2:5, the same as 4:10.

#### equivalent_16

- **ID:** `lc2_ks3_ratio_assessment.equivalent_16` · version 1 · `pending_educational_review`
- **Structure:** `simplify_then_scale` · difficulty 3 · typed · context `none`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** Complete the equivalent ratio: 8:6 = ?:15

Answer format: typed whole number; field label: "Missing number"

Mistakes it can reveal: `added_same_number`, `other_part_unchanged`

**Correct answer:** 20

**Explanation (shown after Check):**

1. 6 does not go into 15 exactly, so first simplify 8:6. The highest common factor of 8 and 6 is 2: 8 ÷ 2 = 4 and 6 ÷ 2 = 3, so 8:6 = 4:3.
2. The scale factor from 3 to 15 is 15 ÷ 3 = 5.
3. Multiply the first part by the same factor: 4 × 5 = 20.
4. Check: 20:15 simplifies to 4:3, the same as 8:6.

### Sharing in a ratio

#### share_01

- **ID:** `lc2_ks3_ratio_assessment.share_01` · version 1 · `pending_educational_review`
- **Structure:** `part_part_share` · difficulty 2 · typed · context `money`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** Amir and Bea share £45 in the ratio 2:7. How much does Bea get?

Answer format: typed whole number; £ may be typed before it or left out; field label: "Bea's share in pounds"; hint: "Type the number of pounds as a whole number. You can type £ before it, or leave it out."

Mistakes it can reveal: `answered_other_part`, `stopped_at_one_part`

**Correct answer:** £35

**Explanation (shown after Check):**

1. Add the parts: 2 + 7 = 9 equal parts.
2. Find one part: £45 ÷ 9 = £5.
3. Bea has 7 parts: 7 × £5 = £35.
4. Check: Amir gets 2 × £5 = £10, and £10 + £35 = £45.

#### share_02

- **ID:** `lc2_ks3_ratio_assessment.share_02` · version 2 · `pending_educational_review`
- **Structure:** `part_part_share` · difficulty 2 · multiple choice · context `stickers`
- **Provenance:** original, written for this app (sprint LC-2); sources: none
- **Revision:** LC-2R.B R-2: v1 distractor 120 was larger than the total; replaced by the equal-sharing misconception (36). Options changed, new exposure key.

**Question:** 72 stickers are shared between Cal and Dee in the ratio 5:3. How many stickers does Cal get?

Options (authored order):

- 27 — `answered_other_part`
- ✓ 45
- 9 — `stopped_at_one_part`
- 36 — `shared_equally`

Shown as: A) 45, B) 36, C) 9, D) 27 (correct: A)

**Correct answer:** 45

**Explanation (shown after Check):**

1. Add the parts: 5 + 3 = 8 equal parts.
2. Find one part: 72 ÷ 8 = 9 stickers.
3. Cal has 5 parts: 5 × 9 = 45 stickers.
4. Check: Dee gets 3 × 9 = 27, and 45 + 27 = 72. Sharing equally, 72 ÷ 2 = 36 each, ignores the ratio.

#### share_03

- **ID:** `lc2_ks3_ratio_assessment.share_03` · version 1 · `pending_educational_review`
- **Structure:** `total_from_one_share` · difficulty 3 · typed · context `paint`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** Red and white paint are mixed in the ratio 2:3. Ella uses 14 litres of red paint. How many litres of paint does she make altogether?

Answer format: typed whole number; unit may be typed or left out: litres, litre, l; field label: "Total paint in litres"; hint: "Type the number of litres as a whole number. You can add litres after it, or leave it out."

Mistakes it can reveal: `known_share_used_as_one_part`, `stopped_at_other_share`

**Correct answer:** 35 litres

**Explanation (shown after Check):**

1. Red is 2 parts, and Ella uses 14 litres of red.
2. One part is 14 ÷ 2 = 7 litres.
3. The whole mix has 2 + 3 = 5 parts.
4. Altogether: 5 × 7 = 35 litres. Check: white is 3 × 7 = 21 litres, and 14 + 21 = 35.

#### share_04

- **ID:** `lc2_ks3_ratio_assessment.share_04` · version 1 · `pending_educational_review`
- **Structure:** `total_from_difference` · difficulty 3 · multiple choice · context `sweets`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** Fay and Gus share some sweets in the ratio 4:7. Gus gets 18 more sweets than Fay. How many sweets are there altogether?

Options (authored order):

- 198 — `difference_used_as_one_part`
- ✓ 66
- 42 — `stopped_at_larger_share`
- 24 — `stopped_at_smaller_share`

Shown as: A) 66, B) 198, C) 24, D) 42 (correct: A)

**Correct answer:** 66

**Explanation (shown after Check):**

1. Gus has 7 − 4 = 3 more parts than Fay.
2. Those 3 parts are 18 sweets, so one part is 18 ÷ 3 = 6 sweets.
3. Altogether there are 4 + 7 = 11 parts.
4. 11 × 6 = 66 sweets. Check: Fay gets 24 and Gus gets 42, and 42 − 24 = 18.

#### share_05

- **ID:** `lc2_ks3_ratio_assessment.share_05` · version 1 · `pending_educational_review`
- **Structure:** `part_whole_share` · difficulty 2 · typed · context `counters`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** In a bag, the ratio of green counters to all the counters is 2:9. There are 54 counters. How many are green?

Answer format: typed whole number; field label: "Number of green counters"

Mistakes it can reveal: `added_parts_for_part_whole`, `answered_other_part`

**Correct answer:** 12

**Explanation (shown after Check):**

1. 2:9 compares green with all the counters: it is part:whole. The 9 already stands for the whole bag, so do not add the parts.
2. One part is 54 ÷ 9 = 6 counters.
3. Green is 2 parts: 2 × 6 = 12 counters.
4. Check: the other 9 − 2 = 7 parts are 7 × 6 = 42 counters, and 12 + 42 = 54.

#### share_06

- **ID:** `lc2_ks3_ratio_assessment.share_06` · version 1 · `pending_educational_review`
- **Structure:** `part_whole_share` · difficulty 2 · multiple choice · context `school`
- **Provenance:** original, written for this app (sprint LC-2); sources: none

**Question:** The ratio of pupils who walk to school to all the pupils in a school is 3:10. There are 240 pupils. How many walk to school?

Options (authored order):

- 168 — `answered_other_part`
- 80 — `divided_by_part`
- ✓ 72
- 24 — `stopped_at_one_part`

Shown as: A) 24, B) 168, C) 72, D) 80 (correct: C)

**Correct answer:** 72

**Explanation (shown after Check):**

1. 3:10 is part:whole: the 10 stands for all the pupils.
2. One part is 240 ÷ 10 = 24 pupils.
3. Pupils who walk are 3 parts: 3 × 24 = 72.
4. Check: the pupils who do not walk are the other 10 − 3 = 7 parts, so 7 × 24 = 168 pupils, and 72 + 168 = 240.

#### share_07

- **ID:** `lc2_ks3_ratio_assessment.share_07` · version 1 · `pending_educational_review`
- **Structure:** `part_part_share` · difficulty 2 · multiple choice · context `money`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** A charity splits £84 between two projects in the ratio 3:4. How much does the second project get?

Options (authored order):

- 36 — `answered_other_part`
- 42 — `shared_equally`
- ✓ 48
- 12 — `stopped_at_one_part`

Shown as: A) £36, B) £42, C) £12, D) £48 (correct: D)

**Correct answer:** £48

**Explanation (shown after Check):**

1. Add the parts: 3 + 4 = 7 equal parts.
2. Find one part: £84 ÷ 7 = £12.
3. The second project has 4 parts: 4 × £12 = £48.
4. Check: the first project gets 3 × £12 = £36, and £36 + £48 = £84.

#### share_08

- **ID:** `lc2_ks3_ratio_assessment.share_08` · version 1 · `pending_educational_review`
- **Structure:** `part_part_share` · difficulty 2 · typed · context `crafts`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** A ribbon 99 cm long is cut into two pieces in the ratio 5:6. How long is the longer piece?

Answer format: typed whole number; unit may be typed or left out: cm, centimetre, centimetres; field label: "Longer piece in centimetres"; hint: "Type the number of centimetres as a whole number. You can add cm after it, or leave it out."

Mistakes it can reveal: `answered_other_part`, `stopped_at_one_part`, `shared_equally`

**Correct answer:** 54 cm

**Explanation (shown after Check):**

1. Add the parts: 5 + 6 = 11 equal parts.
2. Find one part: 99 ÷ 11 = 9 cm.
3. The longer piece has 6 parts: 6 × 9 = 54 cm.
4. Check: the shorter piece is 5 × 9 = 45 cm, and 45 + 54 = 99.

#### share_09

- **ID:** `lc2_ks3_ratio_assessment.share_09` · version 1 · `pending_educational_review`
- **Structure:** `part_whole_share` · difficulty 2 · multiple choice · context `survey`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** In a survey of 120 people, the ratio of people who chose cycling to all the people asked is 5:12. How many people chose cycling?

Options (authored order):

- 70 — `answered_other_part`
- ✓ 50
- 10 — `stopped_at_one_part`
- 24 — `divided_by_part`

Shown as: A) 10, B) 50, C) 24, D) 70 (correct: B)

**Correct answer:** 50

**Explanation (shown after Check):**

1. 5:12 is part:whole: the 12 already stands for all the people asked, so do not add the parts.
2. One part is 120 ÷ 12 = 10 people.
3. Cycling is 5 parts: 5 × 10 = 50 people.
4. Check: the people who did not choose cycling are the other 12 − 5 = 7 parts, so 7 × 10 = 70 people, and 50 + 70 = 120.

#### share_10

- **ID:** `lc2_ks3_ratio_assessment.share_10` · version 1 · `pending_educational_review`
- **Structure:** `part_whole_share` · difficulty 2 · typed · context `garden`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** The ratio of the painted length of a fence to the whole fence is 4:7. The fence is 63 m long. How many metres are painted?

Answer format: typed whole number; unit may be typed or left out: m, metre, metres; field label: "Painted length in metres"; hint: "Type the number of metres as a whole number. You can add m after it, or leave it out."

Mistakes it can reveal: `added_parts_for_part_whole`, `answered_other_part`

**Correct answer:** 36 m

**Explanation (shown after Check):**

1. 4:7 is part:whole: the 7 stands for the whole fence, so do not add the parts.
2. One part is 63 ÷ 7 = 9 m.
3. The painted length is 4 parts: 4 × 9 = 36 m.
4. Check: the unpainted length is 63 − 36 = 27 m, which is 3 parts.

#### share_11

- **ID:** `lc2_ks3_ratio_assessment.share_11` · version 2 · `pending_educational_review`
- **Structure:** `total_from_one_share` · difficulty 3 · multiple choice · context `cooking`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none
- **Revision:** LC-2R.D C-11: wording only (an unnamed cook was "she"; now "the cook"). Same numbers and options, so the exposure key is unchanged (D-11).

**Question:** A crumble topping mixes flour and oats in the ratio 3:5. A cook uses 25 g of oats. How many grams of topping does the cook make altogether?

Options (authored order):

- 15 — `stopped_at_other_share`
- ✓ 40
- 200 — `known_share_used_as_one_part`
- 5 — `stopped_at_one_part`

Shown as: A) 5, B) 200, C) 15, D) 40 (correct: D)

**Correct answer:** 40 g

**Explanation (shown after Check):**

1. Oats are 5 parts, and the cook uses 25 g of oats.
2. One part is 25 ÷ 5 = 5 g.
3. The whole topping has 3 + 5 = 8 parts.
4. Altogether: 8 × 5 = 40 g. Check: flour is 3 × 5 = 15 g, and 15 + 25 = 40.

#### share_12

- **ID:** `lc2_ks3_ratio_assessment.share_12` · version 1 · `pending_educational_review`
- **Structure:** `total_from_one_share` · difficulty 3 · typed · context `music`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** In a school orchestra, the ratio of string players to wind players is 7:4. There are 28 string players. How many string and wind players are there altogether?

Answer format: typed whole number; field label: "Number of string and wind players"

Mistakes it can reveal: `stopped_at_other_share`, `known_share_used_as_one_part`

**Correct answer:** 44

**Explanation (shown after Check):**

1. String players are 7 parts, and there are 28 of them.
2. One part is 28 ÷ 7 = 4 players.
3. Altogether there are 7 + 4 = 11 parts.
4. 11 × 4 = 44 players. Check: wind players are 4 × 4 = 16, and 28 + 16 = 44.

#### share_13

- **ID:** `lc2_ks3_ratio_assessment.share_13` · version 1 · `pending_educational_review`
- **Structure:** `total_from_one_share` · difficulty 3 · multiple choice · context `money`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** Lena and Omar share the money in a savings jar in the ratio 5:2. Omar gets £18. How much money was in the jar?

Options (authored order):

- ✓ 63
- 45 — `stopped_at_other_share`
- 9 — `stopped_at_one_part`
- 126 — `known_share_used_as_one_part`

Shown as: A) £126, B) £45, C) £9, D) £63 (correct: D)

**Correct answer:** £63

**Explanation (shown after Check):**

1. Omar has 2 parts, and he gets £18.
2. One part is £18 ÷ 2 = £9.
3. The whole jar has 5 + 2 = 7 parts.
4. Altogether: 7 × £9 = £63. Check: Lena gets 5 × £9 = £45, and £45 + £18 = £63.

#### share_14

- **ID:** `lc2_ks3_ratio_assessment.share_14` · version 1 · `pending_educational_review`
- **Structure:** `total_from_difference` · difficulty 3 · typed · context `nature`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** Pip and Rio collect shells in the ratio 2:5. Rio collects 21 more shells than Pip. How many shells do they collect altogether?

Answer format: typed whole number; field label: "Number of shells altogether"

Mistakes it can reveal: `difference_used_as_one_part`, `stopped_at_larger_share`

**Correct answer:** 49

**Explanation (shown after Check):**

1. Rio has 5 − 2 = 3 more parts than Pip.
2. Those 3 parts are 21 shells, so one part is 21 ÷ 3 = 7 shells.
3. Altogether there are 2 + 5 = 7 parts.
4. 7 × 7 = 49 shells. Check: Pip collects 14 and Rio collects 35, and 35 − 14 = 21.

#### share_15

- **ID:** `lc2_ks3_ratio_assessment.share_15` · version 1 · `pending_educational_review`
- **Structure:** `total_from_difference` · difficulty 3 · multiple choice · context `counters`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** A bag holds red and green counters in the ratio 9:4. There are 30 more red counters than green counters. How many counters are in the bag?

Options (authored order):

- 54 — `stopped_at_larger_share`
- ✓ 78
- 390 — `difference_used_as_one_part`
- 24 — `stopped_at_smaller_share`

Shown as: A) 54, B) 78, C) 24, D) 390 (correct: B)

**Correct answer:** 78

**Explanation (shown after Check):**

1. Red has 9 − 4 = 5 more parts than green.
2. Those 5 parts are 30 counters, so one part is 30 ÷ 5 = 6 counters.
3. The bag holds 9 + 4 = 13 parts.
4. 13 × 6 = 78 counters. Check: 54 red and 24 green, and 54 − 24 = 30.

#### share_16

- **ID:** `lc2_ks3_ratio_assessment.share_16` · version 1 · `pending_educational_review`
- **Structure:** `total_from_difference` · difficulty 3 · typed · context `money`
- **Provenance:** original, written for this app (sprint LC-2R.B); sources: none

**Question:** Tia and Uma share some money in the ratio 3:8. Uma gets £35 more than Tia. How much money do they share altogether?

Answer format: typed whole number; £ may be typed before it or left out; field label: "Total amount in pounds"; hint: "Type the number of pounds as a whole number. You can type £ before it, or leave it out."

Mistakes it can reveal: `difference_used_as_one_part`, `stopped_at_larger_share`

**Correct answer:** £77

**Explanation (shown after Check):**

1. Uma has 8 − 3 = 5 more parts than Tia.
2. Those 5 parts are £35, so one part is £35 ÷ 5 = £7.
3. Altogether there are 3 + 8 = 11 parts.
4. 11 × £7 = £77. Check: Tia gets £21 and Uma gets £56, and £56 − £21 = £35.
<!-- /GEN -->

---

## Appendix B: legacy practice questions (unresolved, C-6)

These 10 questions come from the app's older KS3 question bank. **Their authorship and licence are unknown.** They are used only as practice after the lesson, never count towards any objective, and are not part of the 62-question assessment pool. The explanations shown with them were written for this app.

<!-- GEN:legacy -->
#### q01

- **Reference:** `lc1_ks3_ratio_foundations.practice.q01` ← bank question `ks3_ratio_proportion_003a412057` · `practice_only` · rights unresolved (C-6)

**Question (bank text):** The ratio of red to blue is 4:6. If there are 50 beads in total, how many are red?

Options (bank order): 15, 20, 30, 25 · correct: 20

**Explanation (original, written for this app):**

1. Red has 4 parts and blue has 6 parts, so there are 4 + 6 = 10 equal parts altogether.
2. Share the total equally between the parts: one part is 50 ÷ 10 = 5 beads.
3. Red is 4 parts, so red has 4 × 5 = 20 beads.
4. Check: blue is 6 × 5 = 30 beads, and 20 + 30 = 50, which matches the total.
5. Tip: 4:6 simplifies to 2:3. Using 2 + 3 = 5 parts gives the same answer, because each of those parts is 50 ÷ 5 = 10 beads and 2 × 10 = 20.

#### q02

- **Reference:** `lc1_ks3_ratio_foundations.practice.q02` ← bank question `ks3_ratio_proportion_004d945677` · `practice_only` · rights unresolved (C-6)

**Question (bank text):** The ratio of red to blue is 2:4. If there are 90 beads in total, how many are red?

Options (bank order): 15, 60, 45, 30 · correct: 30

**Explanation (original, written for this app):**

1. Red has 2 parts and blue has 4 parts, so there are 2 + 4 = 6 equal parts altogether.
2. Share the total equally between the parts: one part is 90 ÷ 6 = 15 beads.
3. Red is 2 parts, so red has 2 × 15 = 30 beads.
4. Check: blue is 4 × 15 = 60 beads, and 30 + 60 = 90, which matches the total.
5. Tip: 2:4 simplifies to 1:2. Using 1 + 2 = 3 parts gives the same answer, because each of those parts is 90 ÷ 3 = 30 beads and 1 × 30 = 30.

#### q03

- **Reference:** `lc1_ks3_ratio_foundations.practice.q03` ← bank question `ks3_ratio_proportion_01310f1cd3` · `practice_only` · rights unresolved (C-6)

**Question (bank text):** The ratio of red to blue is 5:4. If there are 72 beads in total, how many are red?

Options (bank order): 32, 41, 40, 48 · correct: 40

**Explanation (original, written for this app):**

1. Red has 5 parts and blue has 4 parts, so there are 5 + 4 = 9 equal parts altogether.
2. Share the total equally between the parts: one part is 72 ÷ 9 = 8 beads.
3. Red is 5 parts, so red has 5 × 8 = 40 beads.
4. Check: blue is 4 × 8 = 32 beads, and 40 + 32 = 72, which matches the total.

#### q04

- **Reference:** `lc1_ks3_ratio_foundations.practice.q04` ← bank question `ks3_ratio_proportion_0075a7c05e` · `practice_only` · rights unresolved (C-6)

**Question (bank text):** The ratio of red to blue is 3:5. If there are 32 beads in total, how many are red?

Options (bank order): 8, 12, 20, 16 · correct: 12

**Explanation (original, written for this app):**

1. Red has 3 parts and blue has 5 parts, so there are 3 + 5 = 8 equal parts altogether.
2. Share the total equally between the parts: one part is 32 ÷ 8 = 4 beads.
3. Red is 3 parts, so red has 3 × 4 = 12 beads.
4. Check: blue is 5 × 4 = 20 beads, and 12 + 20 = 32, which matches the total.

#### q05

- **Reference:** `lc1_ks3_ratio_foundations.practice.q05` ← bank question `ks3_ratio_proportion_00a60910bc` · `practice_only` · rights unresolved (C-6)

**Question (bank text):** The ratio of red to blue is 7:6. If there are 52 beads in total, how many are red?

Options (bank order): 32, 30, 24, 28 · correct: 28

**Explanation (original, written for this app):**

1. Red has 7 parts and blue has 6 parts, so there are 7 + 6 = 13 equal parts altogether.
2. Share the total equally between the parts: one part is 52 ÷ 13 = 4 beads.
3. Red is 7 parts, so red has 7 × 4 = 28 beads.
4. Check: blue is 6 × 4 = 24 beads, and 28 + 24 = 52, which matches the total.

#### q06

- **Reference:** `lc1_ks3_ratio_foundations.practice.q06` ← bank question `ks3_ratio_proportion_00dff1a248` · `practice_only` · rights unresolved (C-6)

**Question (bank text):** The ratio of red to blue is 4:5. If there are 36 beads in total, how many are red?

Options (bank order): 12, 16, 20, 17 · correct: 16

**Explanation (original, written for this app):**

1. Red has 4 parts and blue has 5 parts, so there are 4 + 5 = 9 equal parts altogether.
2. Share the total equally between the parts: one part is 36 ÷ 9 = 4 beads.
3. Red is 4 parts, so red has 4 × 4 = 16 beads.
4. Check: blue is 5 × 4 = 20 beads, and 16 + 20 = 36, which matches the total.

#### q07

- **Reference:** `lc1_ks3_ratio_foundations.practice.q07` ← bank question `ks3_ratio_proportion_02b379bb44` · `practice_only` · rights unresolved (C-6)

**Question (bank text):** The ratio of red to blue is 5:6. If there are 33 beads in total, how many are red?

Options (bank order): 12, 18, 15, 13 · correct: 15

**Explanation (original, written for this app):**

1. Red has 5 parts and blue has 6 parts, so there are 5 + 6 = 11 equal parts altogether.
2. Share the total equally between the parts: one part is 33 ÷ 11 = 3 beads.
3. Red is 5 parts, so red has 5 × 3 = 15 beads.
4. Check: blue is 6 × 3 = 18 beads, and 15 + 18 = 33, which matches the total.

#### q08

- **Reference:** `lc1_ks3_ratio_foundations.practice.q08` ← bank question `ks3_ratio_proportion_009576adb9` · `practice_only` · rights unresolved (C-6)

**Question (bank text):** The ratio of red to blue is 8:6. If there are 140 beads in total, how many are red?

Options (bank order): 80, 60, 70, 90 · correct: 80

**Explanation (original, written for this app):**

1. Red has 8 parts and blue has 6 parts, so there are 8 + 6 = 14 equal parts altogether.
2. Share the total equally between the parts: one part is 140 ÷ 14 = 10 beads.
3. Red is 8 parts, so red has 8 × 10 = 80 beads.
4. Check: blue is 6 × 10 = 60 beads, and 80 + 60 = 140, which matches the total.
5. Tip: 8:6 simplifies to 4:3. Using 4 + 3 = 7 parts gives the same answer, because each of those parts is 140 ÷ 7 = 20 beads and 4 × 20 = 80.

#### q09

- **Reference:** `lc1_ks3_ratio_foundations.practice.q09` ← bank question `ks3_ratio_proportion_02850259e9` · `practice_only` · rights unresolved (C-6)

**Question (bank text):** The ratio of red to blue is 4:9. If there are 156 beads in total, how many are red?

Options (bank order): 108, 60, 48, 36 · correct: 48

**Explanation (original, written for this app):**

1. Red has 4 parts and blue has 9 parts, so there are 4 + 9 = 13 equal parts altogether.
2. Share the total equally between the parts: one part is 156 ÷ 13 = 12 beads.
3. Red is 4 parts, so red has 4 × 12 = 48 beads.
4. Check: blue is 9 × 12 = 108 beads, and 48 + 108 = 156, which matches the total.

#### q10

- **Reference:** `lc1_ks3_ratio_foundations.practice.q10` ← bank question `ks3_ratio_proportion_03739df2f5` · `practice_only` · rights unresolved (C-6)

**Question (bank text):** The ratio of red to blue is 5:8. If there are 130 beads in total, how many are red?

Options (bank order): 60, 50, 40, 80 · correct: 50

**Explanation (original, written for this app):**

1. Red has 5 parts and blue has 8 parts, so there are 5 + 8 = 13 equal parts altogether.
2. Share the total equally between the parts: one part is 130 ÷ 13 = 10 beads.
3. Red is 5 parts, so red has 5 × 10 = 50 beads.
4. Check: blue is 8 × 10 = 80 beads, and 50 + 80 = 130, which matches the total.
<!-- /GEN -->

---

## Appendix C: misconception labels

Each wrong multiple-choice option names the mistake it is designed to reveal. Typed questions list the mistakes they can reveal (`targetMisconceptions`). Labels are review information only: learners never see them, and they are not stored with learners' answers.

<!-- GEN:labels -->
| Label | Meaning | Options | Typed targets | Structures |
|---|---|---|---|---|
| `reversed_order` | Gave the two parts in the wrong order. | 14 | 7 | form_part_whole, hcf_divide, identify_equivalent, order_from_counts, part_whole_to_part_part, units_then_simplify |
| `part_whole_instead_of_part_part` | Asked for part to part, formed a part-to-whole ratio from the counts. | 2 | 1 | order_from_counts |
| `part_part_instead_of_part_whole` | Asked for part to whole, formed a part-to-part ratio from the counts. | 1 | 1 | form_part_whole |
| `part_whole_kept_for_part_part` | Copied the given part:whole ratio instead of converting it to part:part. | 2 | 2 | part_whole_to_part_part |
| `part_part_kept_for_part_whole` | Copied the given part:part ratio instead of converting it to part:whole. | 1 | 1 | form_part_whole |
| `other_part_to_whole` | Asked for one part to the whole, compared the other part with the whole. | 2 | 1 | form_part_whole |
| `other_part_to_whole_for_part_part` | Asked for part to part, compared the other part with the whole. | 4 | 0 | order_from_counts, part_whole_to_part_part |
| `part_over_other_part` | Wrote the asked part over the other part, instead of over the whole. | 4 | 0 | part_part_to_fraction |
| `other_part_over_part` | Wrote the other part over the asked part. | 4 | 0 | part_part_to_fraction |
| `other_part_fraction` | Gave the fraction of the whole for the other part. | 4 | 0 | part_part_to_fraction |
| `common_factor_not_highest` | Divided by a common factor that is not the highest, so the result can still be simplified. | 6 | 6 | hcf_divide, units_then_simplify |
| `no_unit_conversion` | Simplified without first changing both quantities to the same unit. | 2 | 3 | units_then_simplify |
| `missed_common_factor` | Chose a ratio whose parts still share a common factor; `factor` names it. | 12 | 0 | identify_simplest |
| `added_same_number` | Added the same number to both parts (additive, not multiplicative, thinking). | 7 | 5 | identify_equivalent, scale_up_missing, simplify_then_scale |
| `subtracted_same_number` | Subtracted the same number from both parts. | 3 | 2 | identify_equivalent, scale_down_missing |
| `multiplied_one_part_only` | Multiplied only one part of the ratio. | 2 | 0 | identify_equivalent |
| `divided_one_part_only` | Divided only one part of the ratio. | 1 | 0 | identify_equivalent |
| `multiplied_instead_of_divided` | Scaled the other part up when the ratio had to be scaled down. | 2 | 2 | scale_down_missing |
| `multiplied_by_known_value` | Multiplied the other part by the known value instead of by the scale factor. | 3 | 2 | scale_up_missing, simplify_then_scale |
| `other_part_unchanged` | Left the other part unscaled. | 4 | 2 | scale_down_missing, scale_up_missing, simplify_then_scale |
| `swapped_ratio_parts` | Matched the known value with the wrong part of the ratio. | 1 | 1 | scale_up_missing |
| `answered_other_part` | Asked for one share, worked out the other part's share. | 4 | 4 | part_part_share, part_whole_share |
| `stopped_at_one_part` | Gave the size of one part instead of the share or total asked for. | 6 | 2 | part_part_share, part_whole_share, total_from_one_share |
| `shared_equally` | Split the total equally, ignoring the ratio. | 2 | 1 | part_part_share |
| `added_parts_for_part_whole` | Added the numbers of a part:whole ratio as if it were part:part. | 0 | 2 | part_whole_share |
| `divided_by_part` | Divided the total by the part's number instead of the whole's. | 2 | 0 | part_whole_share |
| `stopped_at_other_share` | Asked for the total, stopped at the share that was not given. | 2 | 2 | total_from_one_share |
| `known_share_used_as_one_part` | Treated the known share as the size of one part. | 2 | 2 | total_from_one_share |
| `stopped_at_larger_share` | Asked for the total, stopped at the larger share. | 2 | 2 | total_from_difference |
| `stopped_at_smaller_share` | Asked for the total, stopped at the smaller share. | 2 | 0 | total_from_difference |
| `difference_used_as_one_part` | Treated the difference between the shares as the size of one part. | 2 | 2 | total_from_difference |

31 labels. The meanings are written for review; the defining calculation for each is recomputed by the app's tests (`test/lesson_assessment_content_test.dart`).
<!-- /GEN -->
