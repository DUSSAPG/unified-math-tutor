# GCSE-C1A: teaching-only GCSE Counting lesson foundation

**Date:** 2026-12-05
**Baseline:** `feature/math-intelligence-v2` at `5f21fa25568b4517b08e05b1a313bc40e7c848bb` (the PR #14 merge).
**Status:** engineering foundation only. **PROPOSED — NOT EDUCATIONALLY APPROVED.**
**Educational acceptance:** NO-GO. **Public release:** NO-GO.

This sprint prepares the engineering contract for the teaching-only GCSE Counting lesson designed in the lab blueprint GCSE-C0. It adds:
- no teaching content;
- no questions, answers or worked examples;
- no lesson asset;
- no production enablement;
- no change to any shipped file.

## 1. Preflight

| Check | Result |
|---|---|
| Shared branch HEAD (`git ls-remote`) | `5f21fa25568b4517b08e05b1a313bc40e7c848bb` (expected) |
| Protected checkout | HEAD `5f49c50`, 24 pending changes, fingerprint `6ffe17451c970287`. Unchanged and not touched. |
| WSL lab HEAD | `92c697a575947572f5c11f732efb3da306ef81de` (expected). Clean apart from the owner's untracked `Owner_Sign Off/` folder. |
| Isolation | An independent clone `unified_math_tutor_c1a` of the remote branch, on the local branch `feat/gcse-c1a-lesson-foundation`. Nothing was fetched into the shared repository. |
| Duplicate work | None. There is no `gcse_counting`, `gcse_c1a` or counting-lesson ID in `lib/`, `assets/` or `test/`, and no C1A branch locally or on the remote. The only earlier mention is the F1E report's deliberately unknown test ID `gcse_counting_unknown`. |

### Blueprint provenance (read-only export)

| Field | Value |
|---|---|
| Lab path | `docs/curriculum/GCSE_C0_COUNTING_LESSON_BLUEPRINT.md` |
| Lab commit | `92c697a575947572f5c11f732efb3da306ef81de` ("docs(curriculum): prepare teaching-only gcse counting blueprint") |
| Git blob | `b5ef4a2eb0ea606fbfb6c595eeddca30afab0c6c` |
| SHA-256 | `2ec274fc124217763e9281152c1b5b6e643e73f816f606c942cc74323e9516dd` (the lab file and the exported copy are identical) |
| Method | `git show <commit>:<path>` through `wsl`, read-only. The lab working tree, registry, educator decisions and sign-off folder were not modified. |
| Blueprint status | PROPOSED — NOT EDUCATIONALLY APPROVED. The educator checklist (E-1, E-6, E-8) is blank. |

The blueprint is not copied into this repository. The contract records its hash, and the tests pin that hash.

### Existing lesson contracts inspected

| Lesson | Shape | Capabilities (index row) |
|---|---|---|
| Ratio `lc1_ks3_ratio_foundations` | Learn, worked examples, bank practice and the LC-2 assessment pack | contract 2, formats integer/mcq/ratio, policy 3 |
| Algebra `lc3_ks3_linear_equations` | **Teaching only** | contract 2, formats `[]`, policy 1 |
| Coordinates `lc4_ks3_coordinates_translation` | **Teaching only**, with a Studio link | contract 2, formats `[]`, policy 1 |

The lesson engine already supports teaching-only lessons (`Lesson.hasQuestions == false`):
- Learn shows the "no questions yet" note and no Practise button.
- Worked examples end with **Finish lesson** (`lessonFinishButton`), not "Finish and practise".
- The direct practice route says the lesson has no questions and starts no session.

GCSE Counting can use this shell unchanged.

## 2. Lesson contract

The machine-readable contract is `docs/learning_architecture/gcse_c1a/gcse_c1a_lesson_foundation.proposed.v1.json`, schema `gcse-c1a-lesson-foundation/v1`. It is a design document: it is not under `assets/`, not listed in `pubspec.yaml` or `assets/lessons/index.json`, and the app never loads it.

| Field | Proposed value |
|---|---|
| Lesson ID | `gcse_ks4_counting_foundations` (proposed; fixed only when assets are authored) |
| Topic Hub cell | `statistics_probability` / `KS4` (an existing manifest cell; the Hub lists lessons through `LessonAvailabilityService.availableLessonsFor`) |
| Tier | `FOUNDATION_AND_HIGHER` (shared tier only) |
| Classification | `teaching_only` |
| Flow | Learn → Worked examples → Finish |
| Review status | `pending_educational_review` |
| Text locale | `en-GB` only |

### Objectives (copied from blueprint section 2, not re-derived)

| Order | Lesson objective | Registry IDs | Prerequisites |
|---|---|---|---|
| 1 | `gcse_counting.systematic_listing` | `MI.ENG.GCSE.N5` (listing part) | `MI.ENG.KS2.Y6.ALG.05`, `MI.ENG.KS3.PRB.03` |
| 2 | `gcse_counting.lists_and_tables` | `MI.ENG.GCSE.P6` | `MI.ENG.KS3.PRB.03` |
| 3 | `gcse_counting.tree_diagrams` | `MI.ENG.GCSE.P6`, `MI.ENG.GCSE.P8` | `gcse_counting.systematic_listing` |
| 4 | `gcse_counting.sample_spaces` | `MI.ENG.GCSE.P7` | `MI.ENG.KS3.PRB.04`, `gcse_counting.lists_and_tables` |
| 5 | `gcse_counting.counting_probability` | `MI.ENG.GCSE.P7`, `MI.ENG.GCSE.P8` | `gcse_counting.sample_spaces`, `MI.ENG.GCSE.P4` |

Every mapping is `proposed_unapproved`. The following are excluded entirely, not hidden:
- `product_rule` and `conditional_probability`, which are Higher only;
- `arrangements_selections`, which is beyond GCSE and practice-only.

### Teaching-only guarantees

- **Practice:** none. There is no practice set, no assessment pack and no question bank (`questionCount: 0`).
- **Answer formats:** none (`[]`). No new grading format is introduced.
- **Evidence policy:** none. The index declaration uses policy 1, which is the build's "no assessment pack" policy, not an assessment policy. Policy v4 is not referenced and is not active.
- **Records:** only the existing `lesson_viewed` and `lesson_completed` progress records. There is never a `question_answered`, session or evidence record.
- **Slots:** five section slots and five worked-example slots, one per objective. Each is `not_authored` and holds only a concept name and a blueprint section reference. Headings, paragraphs, key points, problems, steps and answers are all absent.

### Unavailable state

The lesson is disabled in development, UAT and production (`enabled: false` everywhere), and it is not in `assets/config/lesson_availability.json`. The existing availability policy therefore gives:
- no Topic Hub card;
- "This lesson is not available right now." on every lesson route, including cold deep links;
- nothing written to learner storage.

This holds even if its assets were later added to the index without a configuration change.

If it were listed for production, it would still be denied with `approvalMissing` until a real approval record exists for its exact content hash.

Before any enablement:
- educator decisions E-1, E-6 and E-8 must be recorded by a qualified mathematics educator;
- the owner must give authenticated acceptance;
- the content must be authored under blueprint section 6;
- the mapping authority must be decided (G-2);
- production also needs an approval record.

## 3. Content and accessibility preparation

### Capabilities and minimum app version

The proposed index declaration is `{"inputContractVersion": 2, "answerFormats": [], "evidencePolicyVersion": 1}`. Today's build supports it, and the tests show it fails closed if changed:

| Declaration change | Result |
|---|---|
| `fraction` or `unordered_list` format (GCSE answer types; not implemented) | `unsupported` → denied |
| Evidence policy 4 | `unsupported` → denied |
| An input contract newer than the build's | `unsupported` → denied |
| Policy 3 with no pack | `mismatch` → denied |
| Unknown field (e.g. `minimumAppVersion`) | `declarationInvalid` → denied |
| Declaration missing | `capabilityDeclarationMissing` → denied |

**Minimum app version:** there is no separate field, and none is added. Lesson assets ship inside the build, and the CG-1 capability declaration is the compatibility gate. The lesson therefore needs a build containing GCSE-F1A, which means `5f21fa2` or later on this branch.

### Mathematical rendering

The contract (`renderingContracts`) records these rules:
- **Ordered pairs:** shown as `(3, 2)` and spoken "3 then 2" through the existing `problemSpoken`, `workingSpoken` and `answerSpoken` fields. `keepMathTogether` already keeps a pair on one line.
- **Probability:** "favourable ÷ total", in words first ("3 out of 10"), then as a fraction in plain text. There is no new typesetting. `÷` is already one of `keepMathTogether`'s operators.
- **Notation not used:** no set notation (∩, ∪, complement). Multiplication is not taught as a counting rule, because the product rule is excluded.

### Accessible representations

| Section | Representation | Today's rendering | Draft description in the blueprint (unapproved) |
|---|---|---|---|
| Systematic listing | Ordered list in blocks | Text | "a list grouped into blocks; each block starts a new first choice and lists every second choice once." |
| Lists and tables | Grid and two-circle diagram | **Needs a renderer** | Grid: "a table; the row and column headings are the two choices; each cell names one outcome." Two circles: "two overlapping circles; outside, each circle's part, then the overlap." |
| Tree diagrams | Tree | **Needs a renderer** | "a tree; level one is read first, branching into level two, and so on; leaves are counted in reading order, not branches." |
| Sample spaces | Sample-space grid | **Needs a renderer** | "a grid of outcome pairs; the row value is read first, then the column value." |
| Probability by counting | Grid with favourable cells marked | **Needs a renderer** | "the same outcome grid as before; marked cells are the favourable ones; the probability is marked cells over total cells." |

### Large text

These are tested with the placeholder fixture:
- Learn and Worked examples lay out at 2.0× text in portrait and landscape on a Pixel 6a viewport with no exception.
- **Finish lesson** stays at least 48 dp tall.

Any future grid, tree or two-circle renderer must scroll or reflow at 2.0×. Its semantics label must equal its approved accessible description.

## 4. Gaps found (recorded, not fixed)

| ID | Gap | Why it is not fixed here |
|---|---|---|
| **G-1** | A worked example's `representation` is metadata only. The lesson screens render no grid, tree or two-circle diagram, and every representation is text. | A renderer is new UI. It should follow approved content and approved descriptions, not come before them. |
| **G-2** | `Lesson.bind` accepts only `curriculumObjectiveIdAuthority: "app_internal"`. The MI registry IDs (`MI.ENG.GCSE.*`) cannot be carried by a lesson asset. | Making up `app_internal` IDs would be an invented mapping. This needs an approved mapping and an authority decision. |
| **G-3** | There is no recap Finish screen. The blueprint's Finish restates the five key points. Today's Finish records completion and returns to Learn. | This is the blueprint's own open engineering question (section 3), to be decided after educator approval. |
| **G-4** | CG-1 does not reject a teaching-only declaration that lists answer formats it never uses: `["integer"]` with no pack passes. | This is harmless for C1A, because the contract and tests pin `[]`. A test records the current behaviour, so a later tightening must update it deliberately. |

## 5. Engineering artefacts

| File | Purpose |
|---|---|
| `docs/learning_architecture/gcse_c1a/gcse_c1a_lesson_foundation.proposed.v1.json` | Machine-readable proposed contract (not shipped). |
| `test/support/gcse_c1a_fixture.dart` | Builds a lesson in the proposed shape whose every string is "C1A fixture placeholder, not teaching content". Its one curriculum ID is the marker `c1a_fixture.not_a_curriculum_mapping`. It serves the lesson through an in-memory asset bundle, so nothing is written to `assets/`. |
| `test/gcse_c1a_lesson_foundation_test.dart` | Contract, provenance, shipped-state, capability, mapping and historical-lesson checks. |
| `test/gcse_c1a_teaching_only_shell_test.dart` | The real lesson screens running against the fixture: the unavailable state, the teaching-only journey, the practice route and 2.0× text. |

No file under `lib/`, `assets/`, `scripts/` or `pubspec.yaml` changed.

## 6. Validation

| Requirement | Evidence |
|---|---|
| Disabled by default | Not in the index or configuration. The real configuration gives `notEnabled` in all three environments, even with the assets added to the index. The Hub's `availableLessonsFor(statistics_probability, KS4)` is empty. The lesson, worked-examples and practice routes show the unavailable notice and leave storage byte-identical. Production listing without approval gives `approvalMissing`. |
| No Practice route offered | The fixture binds with `hasQuestions == false`, no practice sessions and no objective with practice. Learn has no Practise button. Worked examples offer Finish lesson only. The direct practice route shows "This lesson has no questions yet" with no question stem. |
| No assessment evidence written | After Learn → Worked examples → Finish, the only records are `lesson_viewed` and `lesson_completed`. The only new storage keys are the progress store (named `lesson_evidence_v1_<scope>` for historical reasons; it holds view and completion records) and the account scope token, which is identity set-up. |
| Unsupported capabilities fail closed | Six declaration variants, plus a missing declaration, as in the table in section 3. |
| Historical lessons functional | Ratio, Algebra and Coordinates keep their content hashes (`e9c87a2b…`, `c0fe3373…`, `b3433403…`). Each binds, is open for development review testing and is denied in production. `index.json` and `lesson_availability.json` match their `5f21fa2` SHA-256 (with line endings normalised). |
| No approved mappings invented | Every objective and the mapping block are `proposed_unapproved`, with an authority that is not `app_internal`. No shipped lesson asset contains `gcse_counting`, `MI.ENG.` or the proposed ID. `approvals.json` has no records. |

Results are in section 7.

## 7. Test results

| Check | Result |
|---|---|
| New C1A tests (2 files) | 43 passed, 0 failed |
| `flutter analyze` | No issues found |
| Full Flutter suite | **3,995 passed, 0 failed**: the 3,952 baseline plus the 43 new tests |
| `scripts/test_lesson_capabilities_integration` and `test_lesson_capabilities_legacy_policy` | OK |
| `scripts/lesson_release_gate.py --env prod` | PASS (0 lessons enabled, 0 approvals) |

## 8. Boundaries kept

None of the following was done:
- new GCSE questions or teaching content;
- production enablement or deployment;
- policy-v4 activation or answer-type implementation;
- educator approval, or a change to an owner signature;
- a change to the WSL lab;
- a protected-checkout modification;
- a push or merge.

## 9. Outstanding review gates

1. **Educator decisions:** E-1 (scope), E-6 (order) and E-8 (enrichment boundary) for GCSE-C0 are blank, and so is MI-P3D's E-1 to E-15 register.
2. **Owner sign-off:** the owner's authenticated acceptance is outstanding; the 45-row sign-off is unauthenticated.
3. **Content:** teaching content must be authored under blueprint section 6, after approval.
4. **Mapping authority:** the decision for the MI registry IDs (G-2).
5. **Engineering decisions,** after content approval:
   - diagram renderers (G-1);
   - a recap Finish screen (G-3);
   - optionally tightening CG-1 (G-4).
6. **Production:** an approval record for the exact content hash.
