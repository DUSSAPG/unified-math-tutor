# LC-1 — KS3 Ratio Learning Foundation

Status: **engineering baseline committed locally on `feat/lc1-ks3-ratio-learning`** (not pushed
or merged). Educational content is still pending review.
Public release remains **NO-GO**.

> **Review outcome (2026-11-29):** educational acceptance is **NO-GO**, and the engineering commit
> is GO. Three objectives have no assessment evidence, sharing practice is narrow, the bank's
> provenance is unresolved and the human educator review is outstanding. See
> `LC1_KS3_RATIO_EDUCATIONAL_REVIEW_APPENDIX.md`.

| Item | Value |
|---|---|
| Baseline | `origin/feature/math-intelligence-v2` at `82bb687` |
| Branch | `feat/lc1-ks3-ratio-learning` (local only) |
| Worktree | `unified_math_tutor_lc1_ks3_ratio` |
| Content review status | `pending_educational_review` |
| Text locales | `en-GB` only |
| Curriculum mapping | England National Curriculum, KS3 Ratio, proportion and rates of change |

---

## 1. Contracts

LC-1 adds a lesson system **next to** the existing contracts. It does not change them. The question
engine, the practice packs, the curriculum manifest and the Topic Hub capability registry are all
unchanged. Nothing had to break, so no contract decision is needed before review.

### 1.1 Lesson content: two files per lesson

The structure and the learner-facing text are kept in separate files. A new language needs only a
new text file. The structure is never copied.

| File | Holds | Never holds |
|---|---|---|
| `assets/lessons/index.json` | `lessonId`, `topicId`, `stage`, the structure asset, and a text asset per locale | prose |
| `assets/lessons/lc1_ks3_ratio_foundations.json` | schema and content versions, review status, curriculum mapping and objective IDs, provenance, objectives, prerequisites, sections, worked-example checks, the practice set, Studio links | learner-facing prose (a test enforces this) |
| `assets/lessons/lc1_ks3_ratio_foundations.en-GB.json` | title, summary, objective and prerequisite text, section text, worked-example steps, practice explanations, Studio link text | practice references, curriculum mapping (a test enforces this) |

### 1.2 Stable identifiers

| Kind | ID |
|---|---|
| Lesson | `lc1_ks3_ratio_foundations` (`contentVersion` 2 since LC-1R, `schemaVersion` 1) |
| Curriculum objectives | `eng_nc.ks3.ratio.notation_and_simplest_form`, `eng_nc.ks3.ratio.divide_in_a_ratio`. These are **app-internal identifiers** (`curriculumObjectiveIdAuthority: app_internal`). They are not identifiers published by the Department for Education. Coverage of both is declared `partial` in `curriculumCoverage`. |
| Learning objectives | `ks3_ratio.notation`, `ks3_ratio.simplify`, `ks3_ratio.equivalent`, `ks3_ratio.share` |
| Prerequisites | `number.times_tables_and_division`, `number.common_factors` (topic `number_place_value`) |
| Sections | `notation`, `simplify`, `equivalent`, `share` |
| Worked examples | `we1_simplify`, `we2_equivalent`, `we3_share` |
| Practice set | `lc1_ks3_ratio_foundations.practice_v1` |
| Practice items | `lc1_ks3_ratio_foundations.practice.q01` … `q10` |
| Studio link | `ratio_foundations` → `/topics/hub/ratio-foundations` |

### 1.3 Code

| File | Role |
|---|---|
| `lib/models/lesson/lesson.dart` | Typed model. `Lesson.bind(structure, text)` throws a `FormatException` on any of these: missing text, an unknown objective or link, a duplicate `contentRef`, a repeated or unknown session item, a lesson ID or content version mismatch, an unsupported schema, or an unknown review status. Incomplete content fails loudly and never renders half-empty. |
| `lib/services/lesson_catalog_service.dart` | Reads the offline index from the asset bundle. It finds lessons by topic and stage and picks the text locale: exact match first, then same language, then `en-GB`. |
| `lib/services/lesson_practice_resolver.dart` | Resolves practice items through the existing `PracticeAvailabilityResolver.resolveTopicDrill`, so quarantine and tagging rules apply unchanged. A missing or re-tagged record is skipped and never replaced by a guess. |
| `lib/services/lesson_progress_service.dart` | Per-learner evidence, scoped the same way as `RatioFoundationsProgressService`. |
| `lib/screens/lessons/` | Learn, Worked Examples and Practice screens, plus shared widgets |

### 1.4 Localisation

- The 35 new UI strings (`lesson*`) were appended to `app_en.arb` only. The change is purely
  additive: no existing key changed and the file was not reformatted. The generated localisation
  files were regenerated.
- Other locales fall back to English through the existing gen-l10n fallback. The Swiss ARB files
  were not touched, and no translation was approved.
- Lesson text exists in `en-GB` only. When the app runs in any other locale, Learn and Practice
  show the existing English-content notice ("This lesson is in English").
- **No Swiss curriculum alignment is claimed.** The structure file contains no Lehrplan reference
  and no `-CH` locale, and a test asserts both.

---

## 2. Lesson count

**1 lesson:** `lc1_ks3_ratio_foundations`, titled "Ratio: notation, simplifying and sharing"
(UK English).

| Section | Objective | Content |
|---|---|---|
| What a ratio tells you | `ks3_ratio.notation` | Order matters; a:b compares parts and is not a fraction of the whole |
| Simplifying a ratio | `ks3_ratio.simplify` | Divide every part by the highest common factor |
| Equivalent ratios | `ks3_ratio.equivalent` | Multiply or divide every part by the same number; links to Ratio Foundations |
| Sharing in a ratio | `ks3_ratio.share` | Total parts → value of one part → each share → check. The assessed objective is part:part only. One part:whole illustration (3:8 of 40 counters) is taught but not assessed. |

## 3. Validated worked examples

**3 of 3 validated.** Each example has a machine-checkable `check` block in the structure file. The
tests recompute every value independently instead of trusting the stored numbers.

| ID | Problem | Verified working |
|---|---|---|
| `we1_simplify` | Write 18:24 in its simplest form | HCF(18, 24) = 6 → 3:4; 3 and 4 share no common factor |
| `we2_equivalent` | 2:7 = 10:? | Scale factor 10 ÷ 2 = 5 → 7 × 5 = 35 → 10:35 |
| `we3_share` | Share £96 in the ratio 5:3 | 5 + 3 = 8 parts; £96 ÷ 8 = £12; 5 × 12 = £60, 3 × 12 = £36; check £60 + £36 = £96 |

The short examples inside the Learn section text are checked too
(`section examples in the Learn text are correct too`).

## 4. Deduplicated questions selected

**10 questions**, taken from the existing KS3 ratio records in
`assets/packs/en-GB/KS3_bank_ok_10000.jsonl`.

- The **1,748 source records were not altered.** A test asserts the count, and each record is read
  through the existing mapper.
- Every source record uses the same template ("The ratio of red to blue is a:b. If there are N
  beads in total, how many are red?"). All 1,748 are arithmetically valid. There are 637 distinct
  stems and 43 distinct simplified ratios.

**Selection rule `lc1_v1`.** It is deterministic, and a test reproduces it from the raw pack:

1. keep only records whose arithmetic is valid;
2. keep one record per stem (the lowest ID);
3. keep one record per simplified ratio;
4. walk the records by ID to fill a difficulty quota of 3 / 4 / 3 (difficulty 1 / 2 / 3);
5. never repeat a bead total.

| Ref | Source ID | Diff. | Ratio | Total | Red |
|---|---|---|---|---|---|
| q01 | `ks3_ratio_proportion_003a412057` | 1 | 4:6 | 50 | 20 |
| q02 | `ks3_ratio_proportion_004d945677` | 1 | 2:4 | 90 | 30 |
| q03 | `ks3_ratio_proportion_01310f1cd3` | 1 | 5:4 | 72 | 40 |
| q04 | `ks3_ratio_proportion_0075a7c05e` | 2 | 3:5 | 32 | 12 |
| q05 | `ks3_ratio_proportion_00a60910bc` | 2 | 7:6 | 52 | 28 |
| q06 | `ks3_ratio_proportion_00dff1a248` | 2 | 4:5 | 36 | 16 |
| q07 | `ks3_ratio_proportion_02b379bb44` | 2 | 5:6 | 33 | 15 |
| q08 | `ks3_ratio_proportion_009576adb9` | 3 | 8:6 | 140 | 80 |
| q09 | `ks3_ratio_proportion_02850259e9` | 3 | 4:9 | 156 | 48 |
| q10 | `ks3_ratio_proportion_03739df2f5` | 3 | 5:8 | 130 | 50 |

- **Sessions.** There are two sessions of 5: [q01, q02, q04, q05, q08] and
  [q03, q06, q07, q09, q10]. Each item is used exactly once, and no session repeats a stem, a
  simplified ratio or a total. The session shown rotates with the number of completed sessions.
- **Marking.** Marking is unchanged: `selectedIndex == correctIndex`, using the same
  `questionFromPackJson` mapper and the same `answer_index` as the existing drill.
- **Review status.** This does not mean the other 1,738 records were reviewed. Only these 10
  received explanations, and even these are pending educational review.

## 5. Explanation coverage

**10 / 10 selected questions** have an original step-by-step explanation in the en-GB text file:

1. *a + b = n* (total parts)
2. *t ÷ n = p* (one part)
3. *a × p = red*
4. *Check: b × p = blue, and red + blue = t*
5. a **Tip** step for the 3 ratios not given in simplest form (q01 4:6, q02 2:4 and q08 8:6). It
   notes that the simplified ratio gives the same answer.

For each question, a test parses every step and recomputes its arithmetic from that question's own
source record. The source record's `rationale` and `hint` fields are left as they are.

## 6. Navigation and Studio integration

**Journey:** Topics → KS3 Ratio & Proportion **Topic Hub** → **Lesson** card → **Learn** →
**Worked examples** → **Finish and practise** → **Practice** (5 questions: Check, feedback,
explanation) → **Results** → **Back to lesson** or **Practise again**.

- **Routes.** The lesson routes are nested under the existing `hub` route, so they inherit the
  Topics shell branch and its navigator:
  - `/topics/hub/lesson/:lessonId`
  - `/topics/hub/lesson/:lessonId/examples`
  - `/topics/hub/lesson/:lessonId/practice`

  Lesson screens use `push`. No StatefulShellBranch route is pushed from outside the shell (the
  RC2 navigator-key rule).
- **Hub card.** The Hub shows a "Lesson" card only where the lesson index lists a lesson. Today
  that is exactly one of the 77 manifest cells, which a test asserts. KS4 Ratio shows no card. All
  existing Hub capability sections are unchanged.
- **Ratio Foundations.** The "Equivalent ratios" section links to the existing Studio activity at
  `/topics/hub/ratio-foundations`. The activity's own objective is
  `ratio_scaling_and_equivalence`, so the link is shown only where it is relevant.
- **Returning to the lesson.** The learner can get back to the lesson from practice in two ways:
  the AppBar Back (tooltip "Back") and the "Back to lesson" button on Results. "Finish and
  practise" replaces the examples screen, so Back from practice lands on Learn.
- **Accessibility conventions kept:**
  - headings are `Semantics(header: true)`;
  - buttons are at least 48 dp high;
  - answer options are announced as a mutually exclusive group with a selected state, and as
    "Correct answer" / "Your answer" after Check;
  - feedback is a live region;
  - Check stays disabled until an option is selected.
- **Settings.** The lesson screens have no animation and no mascot, so **Reduce Motion** and
  **Quiet Study Mode** show identical content without motion or sound (tested).
- The question engine was not changed.

### 6.1 Progress evidence

Evidence is stored in the existing `SharedPreferences` per-learner scope, under
`lesson_evidence_v1_<scope>`. It is local only, with no Firebase and no external storage. Each
record carries `learnerScopeId`, `lessonId` and `contentVersion`. Corrupt records and records from
another scope are skipped.

| Evidence | Recorded when |
|---|---|
| `lesson_viewed` | the Learn screen opens |
| `lesson_completed` | the learner taps "Finish and practise" after the worked examples |
| `practice_attempted` | the first Check in a session |
| `question_answered` | each Check, with `objectiveId`, `contentRef`, `sourceQuestionId` and the result |
| `practice_session_completed` | Results, with the score |

**Objective evidence state** (`ObjectiveEvidenceState`, revised in LC-1R) is derived from the
evidence on read and never stored as a fact:

| State | Meaning | Results text |
|---|---|---|
| `notAssessed` | the lesson has no practice for this objective (today: notation, simplify and equivalent) | "Not assessed: this lesson has no practice for this yet" |
| `noEvidence` | the objective has practice, but nothing has been answered yet | "No practice answers yet" |
| `practiceAttempted` | fewer than 5 answers: too few to judge | "Practice attempted: not enough answers to judge yet" |
| `belowThreshold` | at least 5 answers, threshold not met | "Evidence below the threshold: keep practising" |
| `thresholdMet` | **≥ 5 distinct questions answered correctly** and **≥ 4 of the last 5 answers correct** | "Evidence threshold met in this practice" |

**Completing a lesson never counts as evidence.** A test confirms that viewing and completing the
lesson still gives `noEvidence`. Repeating the same correct question five times gives only
`belowThreshold`. `thresholdMet` is not a claim that the whole objective is mastered.

The Results screen lists **all four objectives** with their actual states. For sharing it also
shows the lesson's narrow scope statement: "This evidence comes from one kind of question only:
finding the first part when a total is shared in a two-part ratio." The screen also states the
threshold itself.

Stored evidence is unchanged by LC-1R: the same prefs key, record schema and event types. Answers
recorded under content version 1 still count, because they refer to the same stable practice
items (tested).

## 7. Rights and provenance

- **Lesson text and worked examples.** Authored originally for this sprint (`authorship:
  original`, `sources: []`). No book was ingested, chunked, quoted or paraphrased, and no
  shadow-library material was used. A test asserts there are no references to z-lib, Meltzer, CGP
  or Math – No Problem!
- **Practice explanations.** Original, generated from each record's own numbers by a fixed
  template.
- **Practice questions.** These are existing in-repo records referenced by ID and **not copied or
  modified**. Their provenance is whatever the KS3 bank already has. **No licence or
  source-register entry exists for that bank** (finding carried over from the Curriculum and Book
  Pipeline Inventory). LC-1 neither fixes nor worsens this, but it must be resolved before public
  release.
- No paid LLM calls were made. The content was hand-authored. A local, one-off script derived the
  explanation arithmetic and the selection from the pack file.

## 8. Test results

Seven new test files, **59 tests** at LC-1. LC-1R adds 18 more, for **77**; see the appendix for
the LC-1R results. The LC-1 counts were:

| File | Tests | Covers |
|---|---|---|
| `test/lesson_model_contract_test.dart` | 21 | index and pubspec, stable IDs, England-only mapping, real manifest cell, objective and route references, provenance, structure/text split, 11 bind-failure cases, locale resolution |
| `test/lesson_content_correctness_test.dart` | 13 | worked-example arithmetic, section examples, source count unchanged, valid records, deduplication, selection-rule reproduction, sessions, unchanged marking, explanation coverage and per-step arithmetic |
| `test/lesson_progress_service_test.dart` | 9 | evidence types kept distinct, completion ≠ mastery, mastery rule, rotation, persistence, corrupt and foreign records, no write before init |
| `test/lesson_practice_flow_widget_test.dart` | 3 | real resolver binding; full 5-question flow to Results and evidence; 2.0× text in landscape with Reduce Motion |
| `test/lesson_journey_navigation_test.dart` | 1 | real `appRouter`: Hub → Learn → Studio → Worked examples → Practice → back |
| `test/lesson_hub_card_scope_test.dart` | 2 | lesson card in exactly one of 77 cells; no card on KS4 |
| `test/lesson_accessibility_test.dart` | 10 | no overflow at 1.0×, 1.3× and 2.0× (portrait and landscape); headings; Reduce Motion and Quiet Study Mode; de-CH English notice |

**Results:**

- `flutter analyze`: **No issues found.**
- Targeted regressions: lesson, Topic Hub, capability resolver, Ratio Foundations, practice,
  router and navigator-key, and l10n completeness (including `as1_swiss_localisation_test` and
  `brand_role_alignment_test`). **55 files, 347 / 347 passed.**
- Full suite, in 4 batches (one command line is too long for Windows): **272 files,
  3,397 / 0 passed** (864 + 663 + 1,082 + 788). That is the previous 3,338 plus the 59 new
  tests, with no other change in count.
- Documented exclusion kept: `test/practice_screen_continue_learning_resume_test.dart` (the known
  pre-existing hang). No test was weakened, skipped or removed.
- **No on-device testing.** No Pixel, no ADB and no TalkBack run were done. Screen-reader
  behaviour was checked only through the semantics tree in widget tests.

## 9. Outstanding pedagogical review

**Not reviewed: everything in this lesson is pending educational review.** No review has been
recorded or claimed. The reviewer should check:

1. Accuracy and level of the section text and the three worked examples for KS3 learners.
2. Whether the notation section's "a ratio is not a fraction of the whole" framing suits KS3.
3. Explanation wording for the 10 practice items, especially the Tip step on non-simplest ratios.
4. **Practice gap:** only `ks3_ratio.share` has practice. Notation, simplify and equivalent show as
   **not assessed** because the bank has a single template (sharing / finding one part). Their
   practice must be authored, not repurposed (Build Confidence content rule).
5. Whether the mastery threshold (5 distinct correct, 4 of the last 5) is right for KS3.
6. Template monotony: all 10 questions are red/blue beads.
7. The bank's missing licence and source-register entry (section 7).

## 10. Recommended next objective

**LC-2: close the KS3 Ratio practice gap.** Author a small, original, reviewed item set for
`ks3_ratio.simplify` and `ks3_ratio.equivalent`, including a missing-value item type. Add it as a
dedicated pack referenced by the existing lesson practice contract. Do not rewrite the bank. This
lets all four objectives be assessed, and it can only go ahead after the LC-1 educational review.

After that, the next lesson should reuse the same contracts unchanged. A good candidate is KS3
direct proportion (unitary method and best-buy comparisons), in the same `ratio_proportion`
manifest cell. It would need its own authored practice, because the existing bank has no
proportion template.
