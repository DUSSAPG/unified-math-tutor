# GCSE-C1B educator review pack: draft "Counting outcomes" lesson

**Status:**
- Draft content: **PENDING EDUCATIONAL REVIEW — NOT APPROVED**.
- Educator checklist: **BLANK — NO DECISION RECORDED**.
- Educational acceptance: **NO-GO**. Public release: **NO-GO**.
- The lesson is disabled in development, UAT and production, and is not shipped.

This pack is for a qualified mathematics educator. It asks you to review the original teaching text drafted for the
teaching-only GCSE Counting lesson. The lesson has five Learn sections, seven worked examples and a Finish button.
It has no Practice, no questions and no evidence. Nothing here claims an approved Foundation or Higher alignment,
and nothing here approves a curriculum mapping.

## 1. Files under review

Each SHA-256 is computed over the file with LF line endings.

| File | SHA-256 |
|---|---|
| `gcse_ks4_counting_foundations.draft.json` (structure) | `991919806b4737e1aa94d4837771344c3de9f3a3bf76644458f9f1d9b9edae4d` |
| `gcse_ks4_counting_foundations.draft.en-GB.json` (text) | `2826b5b763d44066affac716ac303f5407054d4718a61d6129eec8e9129f98bf` |
| `gcse_c1b_diagram_specs.draft.v1.json` | `b2ad0622e2a8733ddd700b6bf5eee6db3e3fdb4d65ba512e23cbd35b890accac` |
| `gcse_c1b_provenance.v1.json` | `3a60b1fedfec91c618b192d2d68dc6dc12cab5b1a2feccf4fe5e3272a5847dde` |

The app's lesson content hash for this draft is `e8f9fddb422ebf2a82d946e475776dca7ff017e2e597057ec5974582316c2459`. An approval record would have to name this hash.

**Revised by GCSE-C1G (2026-12-06).** The text, diagram specs and provenance were corrected for MI-P6C findings C-1 and C-2, with terminology and the garden setting aligned. The structure file is unchanged, and so is every number, code and answer. The before-and-after wording is in `../GCSE_C1G_TEACHING_ACCURACY_CORRECTIONS.md`. The superseded C1B hashes, kept so that no review is matched to the wrong text, are:
- text `5cbbcd6f24b2b6c5bbcaf0329b5e4d6fde3a6fcacc0b30d2df36ca7617a413e3`;
- diagram specs `e0c0a317c9db7cb77029a24aee70c1ca0f6ac70b499755f1348e8b85e139a385`;
- provenance `b527cedf8c9ab12da52e313383f530bfc1cb61d7a52f657c95bc611d805e4ce1`;
- lesson content hash `50d1fb83a24d0f71c7c74270964c949f90545d61fd1b881bb517e14d0faf5033`.

No review had been recorded against them: every checklist field below was blank before this revision and is still blank.

There is a readable copy of every section and example in `../GCSE_C1B_COUNTING_LESSON_CONTENT.md`.

## 2. What was drafted

| Learn section | Worked examples | Misconceptions addressed |
|---|---|---|
| 1. Listing outcomes systematically | Example 1: listing plantings in a fixed order (3 flowers, 2 hedges, 6 outcomes) | MC-MISS, MC-DOUBLE |
| 2. Organised lists and tables | Example 2: the same plantings in a table (6 cells, matched to the list); Example 3: two overlapping groups (climbing club: 18, 11, 9, 4 → 7, 5, 4, 2) | MC-DOUBLE |
| 3. Tree diagrams | Example 4: a tree diagram for the garden (6 leaves, not 9 branches); a third level for a bench (12 leaves) | MC-TREE-LEAF |
| 4. Possibility spaces (sample spaces) | Example 5: two fair, independently spun spinners with 3 and 4 sections (12 ordered pairs; 3 then 2 and 2 then 3 are different; 4 then 1 is impossible) | MC-ORDER |
| 5. Probability by counting | Example 6: P(total of 5) = 3 out of 12 = 3/12 = 1/4; Example 7: the claim "6 totals, so 1 out of 6" checked by counting (total of 4: 3/12, not 2/12) | MC-ORDER, MC-EQLIKELY |

## 3. Educator checklist (blueprint section 7)

**Status: BLANK — NO DECISION RECORDED.**

| # | Decision | What the draft does | Agree | Change | Reject | Notes |
|---|---|---|---|---|---|---|
| E-1 | Foundation/Higher scope | Teaches only the five shared objectives. It does not mention the product rule, conditional probability, or arrangements and selections, and it does not use multiplication as a counting rule. Counts are made by listing, by counting cells row by row with addition, and by counting leaves. | ☐ | ☐ | ☐ | |
| E-6 | Teaching order and difficulty progression | Listing → tables and two circles → trees → sample spaces → probability. Each step starts from a concrete setting (garden, club, spinners) before the general representation. | ☐ | ☐ | ☐ | |
| E-8 | Beyond-GCSE enrichment boundary | No enrichment content of any kind. | ☐ | ☐ | ☐ | |

## 4. Content review items (not separately numbered in the blueprint)

| # | Item | Question for the reviewer |
|---|---|---|
| R-1 | Learn sections 1–5 | Are the explanations mathematically correct and at the right level for a shared-tier lesson? |
| R-2 | Examples 1–7 | Is the working correct and complete, and does each example move from the concrete setting to the representation? |
| R-3 | Two extra examples | The C1A contract has five worked-example slots. Blueprint 4.2 and 4.5 each ask for a second, short example, drafted as Example 3 (two circles) and Example 7 (unequal totals). Should they stay as separate examples (the contract would need amending), be folded into their slots, or be cut? |
| R-4 | Two-circle order | The example fills the overlap first, which is the method taught. The blueprint's accessible description reads the outside first, then each circle's part, then the overlap. Is this mismatch acceptable? |
| R-5 | Fraction simplification | Examples 6 and 7 simplify 3/12 to 1/4. Keep it, or stop at 3/12? |
| R-6 | Implicit product rule | Example 4 says "each old leaf becomes 2 new leaves" and counts the 12 leaves in twos. Example 5 counts cells as 4 + 4 + 4. Do these stay clear of teaching the product rule (E-1)? |
| R-7 | Originality | The settings and numbers were written for this draft. Please flag any example that closely resembles a textbook, specification or past-paper item you know. |
| R-8 | Spoken forms | Planting codes are spoken with "with" (aster with holly). Ordered pairs and tree paths are spoken with "then". Is this distinction right? |
| R-9 | Prerequisites | The two prerequisite statements are draft wording and are not linked to curriculum IDs. |
| R-10 | Accessibility | See `GCSE_C1B_ACCESSIBILITY_NOTES.md`, especially gap G-5 and the device checks not yet done. |

## 5. Review blockers

- **B-1:** E-1, E-6 and E-8 are blank. A qualified mathematics educator must record them, and the owner must give
  authenticated acceptance.
- **B-2:** This text was drafted by an AI assistant. Blueprint section 6 rule 3 requires a separate owner policy
  decision before model-authored text can become final content. Until then the text is a draft only.
- **B-3:** There is no curriculum mapping (gap G-2). The asset carries a draft marker ID, not a curriculum ID.
- **B-4:** There are no diagram renderers (gap G-1). Diagrams are linear text only.
- **B-5:** There is no recap Finish screen (gap G-3). The existing Finish lesson button is used.
- **B-6:** Learn paragraphs have no spoken forms and no maths layout (gap G-5). The draft works around this through
  its wording.
- **B-7:** TalkBack, 200% font size and dark theme have not yet been checked on a device.
- **B-8:** Production would also need an approval record in `assets/lessons/approvals.json` for the exact content
  hash. None exists or is proposed here.

## 6. Reviewer record

| Field | Value |
|---|---|
| Reviewer name | |
| Role and qualification | |
| Date | |
| Documents reviewed (SHA-256) | |
| Overall decision | |
| Signature | |
