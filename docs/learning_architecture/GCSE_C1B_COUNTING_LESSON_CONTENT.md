# GCSE-C1B: original counting lesson content (draft)

**Status:**
- Draft content, pending educational review.
- Not shipped and disabled in every environment.
- Educational acceptance: **NO-GO**. Public release: **NO-GO**.

GCSE-C1B prepares the original teaching content for the teaching-only GCSE Counting lesson. The lesson was designed
in lab blueprint GCSE-C0 (sha256 `2ec274fc…`, lab commit `92c697a`). Its engineering foundation is GCSE-C1A
(`39e2898`, contract `gcse_c1a/gcse_c1a_lesson_foundation.proposed.v1.json`).

The lesson reuses the existing **Learn → Worked examples → Finish** journey and adds no new screen. It has no
Practice and no questions, writes no answers or evidence, uses no answer formats or validators, and does not invoke
policy 4.

## 1. Where the draft lives and why it is disabled

| File | Purpose |
|---|---|
| `gcse_c1b/gcse_ks4_counting_foundations.draft.json` | Lesson structure, in the real asset schema, with worked-example `check` data |
| `gcse_c1b/gcse_ks4_counting_foundations.draft.en-GB.json` | Lesson text, including spoken forms |
| `gcse_c1b/gcse_c1b_diagram_specs.draft.v1.json` | Eight diagram specs, with accessible descriptions |
| `gcse_c1b/gcse_c1b_provenance.v1.json` | Source and originality provenance, per worked example |
| `gcse_c1b/GCSE_C1B_EDUCATOR_REVIEW_PACK.md` | Educator review pack: E-1, E-6 and E-8 blank, plus review items and blockers |
| `gcse_c1b/GCSE_C1B_ACCESSIBILITY_NOTES.md` | Accessibility notes |

The draft is in the real asset schema, so it binds with `Lesson.bind` unchanged. Nothing makes it available:

- it sits under `docs/`, not `assets/`, so the build never bundles it;
- it has no row in `assets/lessons/index.json` and no entry in `assets/config/lesson_availability.json`;
- it has no approval record.

The tests serve it from disk through an in-memory index row (`test/support/gcse_c1b_draft.dart`). They check that it
is `notEnabled` in development, UAT and production under the committed configuration.

Draft curriculum fields:
- The single curriculum ID, `c1b_draft.not_a_curriculum_mapping`, is a marker, not a mapping (gap G-2).
- The MI registry IDs stay in the C1A contract only.
- The two prerequisite IDs are draft IDs with no curriculum link.

## 2. Proposed sections

| Slot | Heading | Key point (blueprint 4.x) |
|---|---|---|
| `s1_systematic_listing` | Listing outcomes systematically | A fixed order means nothing is missed and nothing is counted twice. |
| `s2_lists_and_tables` | Organised lists and tables | Putting two choices on the two sides of a grid turns listing into counting cells. |
| `s3_tree_diagrams` | Tree diagrams | Count the leaves (the ends of the branches), not the branches themselves. |
| `s4_sample_spaces` | Possibility spaces | Label the first thing and the second thing separately, then every outcome is a labelled pair. |
| `s5_counting_probability` | Probability by counting | Probability from a sample space is outcomes that match, over all outcomes: counted, not guessed. |

Each section has three short paragraphs. Each section moves from a concrete situation to the representation:
- making two choices, then the fixed-order rule;
- a table with built-in order, then counting cells, then two circles for overlapping groups;
- branches one after another, then leaves, then a third level;
- spinning two spinners, then ordered pairs, then order mattering (even for identical-looking objects);
- equally likely outcomes (fair spinners, independent spins), then words before fractions, then totals not being equally likely.

The full text is in the en-GB asset. GCSE-C1G revised the wording for MI-P6C findings C-1 and C-2 and aligned the terms (see `GCSE_C1G_TEACHING_ACCURACY_CORRECTIONS.md`); every number below is unchanged.

## 3. Worked-example specifications

All counts below are recomputed from first principles by `test/gcse_c1b_counting_content_test.dart`, using the
`check` data in the structure asset.

| Id | Objective | Setting and numbers | Steps | Result | Check data (`kind`) |
|---|---|---|---|---|---|
| `we1_systematic_listing` (Example 1) | systematic_listing | Garden: flower A/B/C (aster, bluebell, crocus), hedge H/L (holly, laurel) | codes → block A → blocks B, C → 2 + 2 + 2 = 6 | 6: AH, AL, BH, BL, CH, CL | `fix_and_vary_list` |
| `we2_lists_and_tables` (Example 2) | lists_and_tables | Same garden, flowers as rows, hedges as columns | headings → cells row by row → 2 + 2 + 2 = 6 cells → match with list | 6, the same as the list | `table_cells` |
| `we2b_two_circle_counting` (Example 3) | lists_and_tables | Climbing club: 18 members, 11 indoors, 9 outdoors, 4 both | overlap 4 → 11 − 4 = 7 → 9 − 4 = 5 → either 16, neither 2 → check 18 (11 + 9 = 20 double-counts) | 7 / 5 / 4 / 2 | `two_circle_regions` |
| `we3_tree_diagrams` (Example 4) | tree_diagrams | Same garden, then a bench W/S (wood, stone) | level 1 → level 2 → leaves 1–6 → 9 branches is not the count → level 3 → 12 leaves, counted in twos | 6, then 12 | `tree_leaves` |
| `we4_sample_spaces` (Example 5) | sample_spaces | Two fair spinners, 1–3 and 1–4, spun independently | headings → 12 pairs row by row → 4 + 4 + 4 = 12 → (3, 2) and (2, 3) differ; (4, 1) is impossible | 12 ordered pairs | `sample_space` |
| `we5_counting_probability` (Example 6) | counting_probability | Example 5 space; event: total of 5 | 12 cells → mark (1, 4), (2, 3), (3, 2) → 3 → "3 out of 12", P(event) = 3/12 → 1/4 | 3/12 = 1/4 | `probability_by_counting` |
| `we5b_unequal_totals` (Example 7) | counting_probability | Example 5 space; the claim "6 totals so 1 out of 6" | totals 2–7 → cells per total 1, 2, 3, 3, 2, 1 → sum 12 → total 4: 3/12 = 1/4 → claim 1/6 = 2/12 | the claim is wrong | `unequal_totals` |

Representation metadata:
- Example 1 is `text_context`; the others are `diagram`.
- Representation is metadata only, because there is no renderer (G-1).
- The diagrams are carried as linear working text, and each has a spec in the diagram specs file.

Spoken forms:
- Every working, problem or answer containing an ordered pair, a fraction, a minus sign or a letter code has a
  spoken form.
- Ordered pairs are spoken "a then b". Probabilities are spoken "the probability of … is n out of m".

**Deviation from the C1A contract (review item R-3).** Blueprint 4.2 and 4.5 each ask for a second, short example.
These are drafted as `we2b_two_circle_counting` and `we5b_unequal_totals`, each placed straight after its contract
slot. The contract file itself is not changed. Whether to amend it is part of the review.

## 4. Curriculum boundaries

- **Pending educational review:** E-1, E-6 and E-8 stay blank in the review pack.
- **Excluded content, enforced by test:**
  - no product rule: no ×, "multiply" or "times", and counting is done by addition or by counting in twos;
  - no conditional probability;
  - no arrangements, selections, permutations, combinations, factorials or nCr;
  - no set notation (∩, ∪ or complement).
- **No claims:** no Foundation or Higher alignment, exam board, past paper or textbook is named or claimed.

## 5. Verification

The two new test files hold 46 focused tests. The full suite, `flutter analyze` and the three lesson release gates
were run. Results are in the commit report.

What the tests check:
- the draft binds through the real binder;
- it follows the contract's slots and order;
- it is disabled everywhere;
- it has no Practice, formats or policy;
- the arithmetic is correct;
- the curriculum boundaries hold;
- spoken forms are present;
- unbreakable runs are at most 14 characters;
- every diagram has a spec;
- provenance and originality, including no sentence shared with any shipped lesson;
- the review pack stays blank and records hashes;
- the Ratio, Algebra and Coordinates content hashes, and the index and configuration bytes, are unchanged;
- on the real Learn and Worked examples screens: disabled routes, header semantics and order, all seven examples in
  order, the spoken grid, Finish recording only view and completion, 2.0× text in portrait and landscape in light and
  dark themes, and 4.5:1 text contrast.

## 6. Implementation readiness

The content is **ready for educator review only**. Shipping it would need, in order:

1. Educator decisions E-1, E-6 and E-8 and review items R-1 to R-10, recorded by a qualified mathematics educator.
2. The owner's authenticated acceptance of that review.
3. The owner's policy decision on AI-drafted content (blocker B-2).
4. A curriculum mapping and ID-authority decision (G-2).
5. A resolution of R-3, which may mean a C1A contract amendment.

After those, engineering would:
- move the two asset files into `assets/lessons/` with a final content hash;
- add the index row with the C1A capability declaration;
- enable the lesson for development review testing only;
- run the device checks for TalkBack, 200% text and dark theme.

Production would also need an approval record for the exact hash. The renderer (G-1), recap screen (G-3) and spoken
Learn text (G-5) are optional engineering improvements, not prerequisites.
