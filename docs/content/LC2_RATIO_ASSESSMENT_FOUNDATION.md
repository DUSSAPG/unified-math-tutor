# LC-2: Original KS3 Ratio Assessment Foundation

Status: **engineering complete locally; educational review PENDING.**
Public release: **NO-GO.**

Branch `feat/lc2-ks3-ratio-assessment`, built on LC-1R (`a2f4753`).
Lesson: `lc1_ks3_ratio_foundations` (lesson content now version 3).
Pack: `lc2_ks3_ratio_assessment` (pack content version 1).

No item in this pack has been reviewed by an educator, and none is marked
as reviewed. Every item carries `reviewStatus: pending_educational_review`.
This document does not approve anything educationally.

## 1. Original question count

**24 original questions**, all written for this app in LC-2.

- Structure (ids, answers, check data, misconception tags, sessions):
  `assets/lessons/lc2_ks3_ratio_assessment.json`
- Learner text (prompts, explanation steps, answer text, input labels,
  objective labels and evidence scopes): `assets/lessons/lc2_ks3_ratio_assessment.en-GB.json`
- Registered in `assets/lessons/index.json` under the lesson's
  `assessment` entry and bound to the lesson by `LessonCatalogService`.
- Ids are stable and namespaced: `lc2_ks3_ratio_assessment.<objective>_0N`.

The existing question bank was not changed. LC-2 touches none of the 1,748
bank records or their pack files. The lesson's 10 bank references are
unchanged. They are still played as the lesson's last 2 practice sessions.

## 2. Distribution by objective

| Objective | Items | Multiple choice | Typed | Difficulty 1 / 2 / 3 | Evidence groups | Question structures (check kinds) |
|---|---|---|---|---|---|---|
| `ks3_ratio.notation` | 6 | 3 | 3 (ratio) | 2 / 4 / 0 | 5 | ratio from counts (part:part and part:whole), part:part → fraction, part:part → part:whole, part:whole → part:part |
| `ks3_ratio.simplify` | 6 | 3 | 3 (ratio, simplest form required) | 3 / 2 / 1 | 4 | plain, in context, with unit conversion (cm/m, min/h), identify the simplest |
| `ks3_ratio.equivalent` | 6 | 3 | 3 (whole number) | 1 / 4 / 1 | 5 | identify equivalent, missing value (scale up, scale down, simplify then scale) |
| `ks3_ratio.share` | 6 | 3 | 3 (whole number) | 0 / 4 / 2 | 4 | part:part share, part:whole share, total from one share, total from a difference |

The contexts are pencils and pens, a netball record, juice, a class, a
chess club, counters, school staff, lengths, film times, recipes, paint,
money, stickers, sweets and pupils walking to school.

**Difficulty** is set by rule, not by judgement: the number of distinct
reasoning steps from a closed vocabulary of 21 steps. 1–2 steps give
difficulty 1, 3 steps give 2, and 4 or more give 3 (`reasoning_step_count_v1`).
`LessonAssessmentPack.bind` rejects any item whose difficulty does not
match its steps. Notation has no difficulty-3 item. This is a known gap
for review.

**Sessions.** There are 3 assessment sessions of 8 items. Each session has
exactly 2 items per objective, 1 multiple choice and 1 typed, and never
repeats an evidence group. Every item is used exactly once across the 3
sessions. Practice rotates through 5 sessions in this order: assessment
1, 2, 3, then bank 1, 2.

## 3. Multiple-choice and typed coverage

- 12 multiple-choice items, 4 options each. Every wrong option names the
  misconception that produces it: 25 distinct misconception tags, such as
  reversed order, part:part read as part:whole, a common factor that is
  not the highest, adding the same number, the other share, or the
  difference used as one part. `bind` fails if a wrong option has no tag,
  or if the correct option has one.
- 12 typed items: 6 ratios and 6 whole numbers. Each has a visible
  label, which TalkBack also reads, plus helper text and an error message.
  - **Ratio answers** must be in the form `a:b`, with whole-number parts
    above zero. Spaces are allowed. Notation items accept any equivalent
    form in the right order. Simplify items require the simplest form, and
    an equivalent answer that is not simplest gets its own feedback:
    "That ratio is equivalent, but it is not in its simplest form…". It
    is recorded as incorrect, with `detail: equivalent_not_simplest`.
  - **Whole-number answers** may have surrounding spaces and a leading £.
    Decimals, negatives, units, words and anything over 9 digits are
    unreadable.
  - **Unreadable input** is explained in an error message and is never
    marked or recorded.

## 4. Mathematical verification

`test/lesson_assessment_content_test.dart` has 39 tests. It recomputes
everything from each item's check data, independently of the scratch
generator that wrote the pack:

- Every correct answer, for all 13 check kinds. Two kinds are checked by
  property: an equivalent-choice answer must be equivalent to the given
  ratio, and an identify-simplest answer must have HCF 1.
- Every distractor equals the value its named misconception produces, with
  parameters such as the factor used or the number added checked as well.
- No wrong option is accepted as equivalent to the answer. The one
  exception is the "common factor not highest" distractors on simplify
  items, which must be equivalent but not simplest.
- Simplest-form conditions:
  - simplify inputs are not already simplest;
  - answers are simplest and equivalent to the input;
  - typed simplify items require the simplest form;
  - the identify-simplest distractors' common factors match their tags.
- Equivalent transforms: each completed missing-value ratio is equivalent
  to the given one. Each scaling method's precondition holds, for example
  "simplify then scale" has no whole-number scale factor.
- Part:whole sharing: the part is smaller than the whole. The total is not
  divisible by part + whole, so wrongly adding the parts cannot give a
  whole-number share.
- No division by zero, and no non-positive values or answers.
- Typed-answer acceptance: correct, equivalent, not simplest, wrong order,
  zero parts, malformed input, decimals, £ and spaces. Every typed item
  accepts its own answer and rejects a near miss.
- Explanation arithmetic: every `a op b = c` statement (×, ÷, +, −, with an
  optional £) and every `a:b = c:d` statement in every explanation step is
  re-evaluated, over 50 statements in all. Every "highest common factor of
  a and b is c" statement is checked.
- Each item's answer text shows the marked answer.
- `bind` rejects packs with duplicate ids, unknown objectives, mismatched
  difficulty, missing provenance, misconception-tag errors, zero-part
  answers, typed items without labels, sessions with repeated groups or
  unknown items, version mismatches, missing evidence scopes, or a wrong
  lesson.

No mathematical errors were found. That is an engineering check, not an
educator's review of the wording, the pedagogy or how well each
misconception is chosen.

## 5. Provenance records

- The pack records `authorship: original` and `sources: []`, with a note
  that no book, extract, question bank or third-party resource was used,
  copied or paraphrased.
- Every item has its own `provenance {authorship: original, sources: []}`,
  its own `contentVersion` and its own `reviewStatus`.
- A test checks that no bank content reference or source question id
  appears anywhere in the pack.
- No book ingestion, chunking or paid LLM calls were used.

## 6. Evidence thresholds

The evidence model is `lib/services/lesson_objective_evidence.dart`. It is
made of pure functions, and states are **derived when read** from records
the app already stores, so changing the policy never rewrites learner
data.

- **Per objective only.** A record counts only for the objective of the
  item it refers to. A record whose objective does not match its item is
  skipped, so sharing success can never count for any other objective.
- **First answer per evidence group.**
  - An evidence group is a set of structurally identical items.
  - All 10 bank questions together form a single group, because they share
    one template.
  - Each Ratio Foundations rung is its own group.
  - Repeats, retries and near-duplicates are never independent evidence.
- **Stale answers.** An answer recorded under an older item version, or
  without one, does not count. The group's next current answer counts
  instead.
- **Threshold met** requires all three of:
  - at least 3 distinct groups answered correctly first time;
  - at least 1 of those a typed answer;
  - at least 3 of the last 4 counted answers correct.
- **States:**

| State | Shown as | When |
|---|---|---|
| Not assessed | "Not assessed yet" | No counted evidence |
| Attempted | "Attempted: not enough evidence to judge yet" | Fewer than 3 counted groups |
| Developing | "Developing: keep practising" | Enough to judge, threshold not met |
| Threshold met | (unchanged LC-1R string) | Threshold met now |
| Reassessment required | "Check again: newer answers or updated questions mean this needs reassessing" | Met at some point (history includes stale answers), not met now |

- There is no whole-lesson "mastered" flag. Results lists all 4 objectives,
  each with its state, its count of question types answered right first
  time, the threshold text and the evidence scope.
- `test/lesson_objective_evidence_test.dart` covers each rule:
  first-per-group, the typed requirement, recent consistency,
  reassessment by a drop and by a version change, stale and unversioned
  answers, isolation between objectives, mismatched and unknown records,
  the bank as one group, the Ratio Foundations mapping and time-ordered
  merging.

These thresholds were chosen by engineering. They need an educator's
review (see section 9).

## 7. Ratio Foundations integration status

The lesson is **linked, for equivalent ratios only**. The Ratio Foundations
records met all four of the brief's conditions:

| Condition | Met by |
|---|---|
| Stable identity | `taskFamilyId` `ratio_scaling_foundations`, `taskFamilyVersion` 1, `rung` |
| Correctness recorded | `result` |
| Repeats distinguishable | `itemIndexInRung` and `seed` |
| Objective mapping | Ratio Foundations' own `objectiveId` `ratio_scaling_and_equivalence` |

- The mapping is declared in the pack's `externalEvidence`. Only rungs 2
  and 3 count, each as one multiple-choice group, for
  `ks3_ratio.equivalent`.
- Rung 1 is excluded because its yes/no items can be guessed.
- Records from another task-family version, family or objective are
  ignored.
- Because the threshold needs a typed answer, Ratio Foundations alone can
  never meet it. A test checks this.
- The lesson practice screen now initialises and reads the existing Ratio
  Foundations service. Ratio Foundations code, storage keys and records
  are unchanged. No history was fabricated: only records the learner
  actually produced are read.

## 8. Learner progress compatibility

- No stored progress needed migrating, and no breaking change was made.
- New `question_answered` fields are additive: `itemContentVersion`,
  `answerFormat` and optional `detail`. `sourceQuestionId` is now optional,
  since assessment items have none. Bank answers keep the LC-1 record shape.
- Records are still stored under `lesson_evidence_v1_<scope>`, scoped per
  learner.
- Existing LC-1 and LC-1R (content version 1 and 2) records load unchanged.
  Viewed, completed and session counts still read. Stored bank answers
  still count, as one sharing group. New records are appended, and the old
  ones are kept verbatim, as a test shows.
- Session rotation now cycles 5 sessions instead of 2. For an existing
  learner, rotation continues from the number of sessions they have
  completed, so their next session is chosen by the new order. This is
  deterministic, and no record is changed.
- The lesson's content version is now 3, because the sharing objective,
  summary and one paragraph were reworded to cover part:whole. Lesson
  views and completions under versions 1 and 2 still count. Content
  version is not a factor in objective evidence: only item versions are.

## 9. Outstanding educator review

None of the following has been reviewed by an educator:

1. All 24 items: prompts, contexts, explanation steps, answer text and input
   labels.
2. The misconception taxonomy and the choice of each distractor.
3. The difficulty rule (reasoning-step count) and the closed reasoning
   vocabulary. Notation has no difficulty-3 item.
4. The evidence threshold (3 groups, 1 typed, 3 of the last 4 right) and
   its labels, especially the wording of "Threshold met" and "Reassessment
   required".
5. Whether simplify items should require the simplest form, as they
   currently do, and whether notation items should accept equivalent
   forms, as they currently do.
6. The Ratio Foundations mapping: rungs 2 and 3 as evidence for equivalent
   ratios, and the exclusion of rung 1.
7. The lesson content version 3 wording changes for part:whole sharing.
8. The LC-1 review findings that LC-1R left open.

Also not done in LC-2:

- no Pixel or ADB run;
- no TalkBack listening test (accessibility is covered only by widget
  semantics tests);
- no Swiss or other locale text for the pack (it is en-GB only; other
  locales fall back to en-GB text);
- no linguistic review.

## 10. Remaining C-6 licensing issue

C-6 is still **open**. The lesson's last 2 practice sessions still play 10
questions from the existing KS3 bank. The curriculum manifest labels that
bank's cells `existing_licensed_bank`, but that label is written
automatically by `tool/generate_curriculum_manifest.dart` and is not
evidence of a licence. LC-2 neither resolves nor changes this: no bank
record was edited, removed or relicensed. The original pack does reduce how
much objective evidence depends on the bank, because the bank now counts as
only 1 sharing group. A provenance or licence decision for those 10
questions is still needed before any public release.

## Verification summary

- `flutter analyze`: no issues.
- Lesson and ratio tests: 194/194 passing, across 18 files.
- Full suite in 4 batches, excluding the known-hanging
  `practice_screen_continue_learning_resume_test.dart`: **3,473 passed, 0 failed** (274 files: 865 + 726 + 1,094 + 788).
- New test files:
  - `test/lesson_assessment_content_test.dart`;
  - `test/lesson_objective_evidence_test.dart`.
- Extended tests:
  - `test/lesson_practice_flow_widget_test.dart`: the 2.0× landscape
    Results test, and an assessment journey test covering the objective
    label, the labelled typed field, the disabled Check button, unreadable
    input, not-simplest feedback, Check via Done, and the threshold being
    met for all 4 objectives over two sessions, with records checked;
  - `test/lesson_progress_service_test.dart`;
  - `test/lesson_model_contract_test.dart`;
  - `test/lesson_content_correctness_test.dart`.
