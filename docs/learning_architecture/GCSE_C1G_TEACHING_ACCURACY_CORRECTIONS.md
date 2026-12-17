# GCSE-C1G: focused teaching-accuracy corrections

- **Status:** draft content, pending educational review. UAT only; disabled in production.
- **Educational acceptance:** **NO-GO**
- **Public release:** **NO-GO**

| | |
|---|---|
| Branch | `feat/gcse-c1g-teaching-accuracy`, off `c9a8449` (GCSE-C1E) |
| Audit | MI-P6C, lab commit `5faa424`, findings C-1 and C-2; also A-4, TQ-1 and TQ-10 |
| What changed | the en-GB lesson text, the C1C overlay text, the diagram specs, the provenance record, the review pack's file hashes, the readable content summary and the embedded UAT copies |
| What did not change | the structure file (sha256 `991919806b47…`). It holds every number, code and `check` record. Also unchanged: the slot contract with both profiles and `selectedProfile: null`; curriculum IDs; availability configuration; lesson index; every decision and approval field, all still blank |

## 1. Before and after

### C-1: order and probability

Section 4 (Sample spaces), paragraph 3.

| Before | After |
|---|---|
| Order matters when the two things can be told apart. The pairs (3, 2) and (2, 3) are different outcomes, in different cells of the grid. | The order in a pair matters. The pairs (3, 2) and (2, 3) are different outcomes, in different cells of the grid. Keep the first and the second apart even when the two things look exactly the same, such as two identical coins or two identical dice: call one the first and the other the second. If (3, 2) and (2, 3) were joined into one outcome, the outcomes would no longer be equally likely, and a probability found by counting them would be wrong. |

**Why it changed.** The old sentence is true, but its converse is false for probability. Read the other way round, it invites the error of treating two identical coins as {HH, HT, TT}, which gives 1/3 each instead of 1/4, 1/2 and 1/4.

The spoken form in the overlay was changed to match. It uses "3 then 2" and "2 then 3", and it contains no brackets.

### C-2: equally likely cells need fair and independent spins

| Where | Before | After |
|---|---|---|
| Section 5, paragraph 1 | When every outcome in a sample space is equally likely, the probability of an event is the number of outcomes that match the event, out of the total number of outcomes. | When every outcome in a possibility space is equally likely, the theoretical probability of an event is the number of outcomes that match the event, out of the total number of outcomes. For two spinners, every cell of the grid is equally likely only when two things are both true. Each spinner is fair, so each of its sections is equally likely. The two spins are independent, so the result of one spin does not change the result of the other. |
| Example 5, problem (added sentence) | none | The spinners are spun separately, so the result of one does not affect the other. |
| Example 5, answer (added sentence) | none | They are equally likely because each spinner is fair and one spin does not change the other. |
| Example 6, step 1 | Both spinners are fair, so every cell of the grid is equally likely. Count all the cells. | Each spinner is fair, so each of its sections is equally likely. The two spins are independent: the result of one does not change the other. Fair spinners and independent spins together make every cell of the grid equally likely. Count all the cells. |

**Basis.** DOC-0003 P7 ("…with equally likely outcomes") and P8 ("…and know the underlying assumptions"). The lesson now states the assumption. It still does **not** teach P8: there is no multiplication of probabilities, no probability tree, and no "independent events" or "dependent events".

### Terminology, aligned with the verified documents (A-4)

| Where | Before | After |
|---|---|---|
| Section 4 heading | Sample spaces | Possibility spaces |
| Section 4, paragraph 1 | A sample space is a list of every possible outcome… A sample-space grid is… | A possibility space, also called a sample space, is a list of every possible outcome… Its outcomes are mutually exclusive: no two of them can happen at the same time. A possibility-space grid is… |
| Section 2, paragraph 3 | …a two-circle diagram helps. | …a Venn diagram helps. It is also called a two-circle diagram. |
| Example 3, step 1 | Draw a box for the whole club with two overlapping circles inside it: one circle for… | Draw a Venn diagram: a box for the whole club with two overlapping circles inside it, one circle for… |
| Summary and objectives | two-circle diagrams; sample space | Venn diagrams (a two-circle diagram); possibility space (a sample space) |
| Example 5 and 6 titles and problems; overlay grid and two-circle titles | A sample space…; Climbing club in two circles | A possibility space…; Climbing club Venn diagram |

**Sources:**
- "Possibility spaces" and "Venn diagrams": DOC-0003 P6 and P7.
- "Mutually exclusive": DOC-0003 P4 and DOC-0002.
- "Sample spaces": DOC-0002.

**Kept on purpose.** The familiar terms "sample space" and "two-circle diagram" stay as stated synonyms. The section 5 key point still says "sample space", because the key points restate the blueprint's key points verbatim, and an existing test pins them.

### The reason the totals are not equally likely (TQ-10)

| Before | After |
|---|---|
| Two spinners can give the same total in several different ways, so the totals are not equally likely… | Two spinners can make some totals in more ways than others, so the totals are not equally likely… |

### A tree is only ever a diagram (TQ-1)

The garden's first choice was a **tree** (apple, birch, cherry), so Example 4 said "draw one branch for each tree". It is now a **flower**: aster, bluebell, crocus. The codes A, B and C, the hedges H and L, and the bench W and S are unchanged, and so are all counts.

Every phrase that changed:
- "one tree and one hedge" → "one kind of flower and one kind of hedge";
- "Trees: A, B, C" → "Flowers: A, B, C";
- "Example 4: A tree for the garden" → "Example 4: A tree diagram for the garden";
- "first a tree, then a hedge" → "first a flower, then a hedge";
- "A tree can grow another level… This is where trees are most useful" → "A tree diagram can grow… tree diagrams are most useful";
- overlay level name "Tree" → "Flower", and tree titles → "Tree diagram for a flower and a hedge" and "Tree diagram with a bench added".

"Leaf" is kept. Whether to replace it is educator question P6C-Q6.

### Example 7 keeps its total of 4

No change. A test now records why the total stays at 4. At a total of 3 or 6, the wrong method ("6 totals, so 1 out of 6") gives the right answer, 2/12, by coincidence. At 4 it is visibly wrong: 3/12 against 2/12.

## 2. Five and seven examples

Both profiles are still in the slot contract, and `selectedProfile` is still `null` (R-3). Every correction applies to both profiles:
- **C-1** is in Learn.
- **C-2** is in Learn, Example 5 and Example 6, which both profiles contain.

Example 7 (MC-EQLIKELY) and Example 3 (the only Venn example) are still shown only by the seven-example profile. The coverage consequence recorded in MI-P6C A-5 is unchanged.

## 3. Proposed follow-on lesson, not added here: Combined events

P8 teaching is deliberately **not** in this lesson. It is recorded here as a proposal for an educator to scope.

- **Requirement:** DOC-0003 P8, underlined, which means assessed for all students: "calculate the probability of independent and dependent combined events, including using tree diagrams and other representations, and know the underlying assumptions". Also P4: sum to one, and mutually exclusive events.
- **Proposed content:**
  - probabilities on tree branches;
  - independent events, and dependent events without replacement;
  - a tree whose levels branch unevenly;
  - sum to one and the complement.
- **Builds on:** this lesson's grids and trees, and the independence assumption stated here.
- **Feeds into:** P9 (Higher only) and A level AL-M1 and AL-M2.
- **Open decisions:** scope and tier (E-1); its place in the sequence (E-6); MI-P6C question P6C-Q3.

## 4. Tests

**New file: `test/gcse_c1g_teaching_accuracy_test.dart`** (27 tests)

| Group | What it checks |
|---|---|
| C-1 | The old wording is gone from text and overlay. The identical-objects rule and the reason for it are present, in both written and spoken forms. **Mathematics:** two identical coins give 4 equally likely ordered outcomes, while merging gives counts 1, 2, 1. Merging the spinner pairs also gives unequal counts. |
| C-2 | Section 5, Example 5 and Example 6 state both conditions with their meanings. No learner string infers equally likely cells from fairness alone. **Mathematics:** fair, independent spins give 1/3 × 1/4 = 1/12 for every cell; a dependent pairing gives probabilities 1/3 and 0 and still sums to 1. |
| A-4 | The official terms are present, the synonyms are kept, "mutually exclusive" is explained, the totals reason is exact, and the blueprint key point is kept. |
| TQ-1 | "Tree" appears only as "tree diagram(s)" in learner text. No apple, birch or cherry appears in the text, overlay, specs or provenance contexts. The codes are unchanged. |
| Example 7 | The total of 4 and the 1/6 claim are kept. The cells per total are 1, 2, 3, 3, 2, 1. The test checks that totals of 3 and 6 would hide the error. |
| Preserved | The structure sha is unchanged. Every answer keeps exactly its pre-C1G numbers. Both profiles exist and none is selected. The overlay is pinned to the corrected text. The UAT build embeds the corrected text. The lesson is available in `uat` only and production has no enabled lessons. No P8 vocabulary was added. |

**Changed existing tests:**
- **`test/gcse_c1b_counting_content_test.dart`, curriculum-boundary guard:**
  - "independent" was a banned word. It is now allowed only in section 5 paragraph 1 and Example 6 step 1, and only together with "does not change".
  - "dependent events" is now banned.
  - Every other ban is unchanged: multiplication, "product", "without replacement", "complement", set notation and tier names.
- **`test/gcse_c1c_teaching_components_test.dart`:** the expected tree reading now begins "1. Flower: aster, bluebell, crocus."

**Re-pinned hashes:**

| File | New sha256 |
|---|---|
| Text | `2826b5b7…` |
| Diagram specs | `b2ad0622…` |
| Provenance | `3a60b1fe…` |
| Overlay `textSha256` | updated to match the text |
| Embedded UAT copies | regenerated with `dart run tool/gcse_c1d_embed_uat_content.dart` |
| Lesson content hash | `e8f9fddb…`, which replaces `50d1fb83…` |

The review pack lists the superseded hashes.

## 5. Not done, and why

- **The MI-P6B decision package** in the WSL lab still names the C1E file blobs and the content hash `50d1fb83…`. Those pins describe C1E, which is unchanged. Refreshing the lab package is a separate, lab-side step.
- **Leaf terminology, Venn as its own section, the repeated 1/4 answer, the P4 sum-to-one step:** these are MI-P6C items for educator judgement (P6C-Q6 to Q9), not critical corrections.
- **Device:** no device run. The lesson is the same UAT-only build as before.
- **Not touched:**
  - the protected checkout;
  - the WSL research corpus;
  - private chunking outputs and provenance.
- **No push, merge or deploy.**
