# LC-2R.B: Ratio assessment content and recovery

**Date:** 2026-12-01.

**Branch:** `feat/lc2rb-ratio-content`, off `d391223` (LC-2R.A, evidence policy 3).

**Scope:** local engineering and educational-content development only. This sprint:
- adds original assessment items;
- corrects five existing items;
- adds typed-answer unit handling (R-8);
- revises two lesson explanations (R-6).

The policy-3 engine is unchanged:
- the thresholds T1–T4;
- the recovery rule (D-3);
- spacing;
- exposure, availability and composer rules.

The engine still matches the accepted LC-2R.A baseline. The sprint changed no ARB or localisation keys, no Firebase or billing code, and no WSL pipeline files. It used no Ollama, GPU or source books, and did no Pixel/ADB testing.

> **Status:** every item, the structure registry and the lesson remain `pending_educational_review`. This sprint grants **no educational approval and no release approval.** Public release remains **NO-GO**.

---

## 1. Final question count

| | LC-2 (`d391223`) | LC-2R.B |
|---|---|---|
| Pack `contentVersion` | 2 | **3** |
| Items | 24 | **62** (24 kept, 5 of them revised; 38 new) |
| Multiple choice / typed ratio / typed integer | 12 / 6 / 6 | **35 / 12 / 15** |
| Lesson (`lc1_ks3_ratio_foundations`) `contentVersion` | 3 | **4** (R-6 text) |

| Objective | Items | Typed | Multiple choice | Structures |
|---|---|---|---|---|
| `ks3_ratio.notation` | 16 | 6 | 10 | 4 |
| `ks3_ratio.simplify` | 14 | 6 | 8 | 3 |
| `ks3_ratio.equivalent` | 16 | 7 | 9 | 4 |
| `ks3_ratio.share` | 16 | 8 | 8 | 4 |

The fixed LC-2 policy-2 `sessions` rotation is unchanged. It still lists only the original 24 items and is used only for records written before policy 3.

## 2. Objective and reasoning-structure coverage

All 15 registered structures have items, and every item maps to a structure of its own objective:

| Structure | Items | Typed | Choice | LC-2 + new | Contexts |
|---|---|---|---|---|---|
| notation.order_from_counts | 4 | 2 | 2 | 2 + 2 | stationery, sport, transport, tiles (visual description) |
| notation.part_part_to_fraction | 4 | 0 | 4 | 1 + 3 | drinks, garden, bare, music |
| notation.form_part_whole | 4 | 2 | 2 | 2 + 2 | class, club, fruit, drinks |
| notation.part_whole_to_part_part | 4 | 2 | 2 | 1 + 3 | counters, sport, books, transport |
| simplify.hcf_divide | 5 | 3 | 2 | 3 + 2 | bare, school staff, cooking |
| simplify.units_then_simplify | 5 | 3 | 2 | 2 + 3 | length, time, mass, drinks |
| simplify.identify_simplest | 4 | 0 | 4 | 1 + 3 | bare, school |
| equivalent.identify_equivalent | 4 | 0 | 4 | 1 + 3 | bare, recipe |
| equivalent.scale_up_missing | 4 | 2 | 2 | 3 + 1 | recipe, paint, drinks |
| equivalent.scale_down_missing | 4 | 2 | 2 | 1 + 3 | bare, photos, building |
| equivalent.simplify_then_scale | 4 | 3 | 1 | 1 + 3 | bare, drinks |
| share.part_part_share | 4 | 2 | 2 | 2 + 2 | money, stickers, crafts |
| share.total_from_one_share | 4 | 2 | 2 | 1 + 3 | paint, cooking, music, money |
| share.total_from_difference | 4 | 2 | 2 | 1 + 3 | sweets, nature, counters, money |
| share.part_whole_share | 4 | 2 | 2 | 2 + 2 | counters, school, survey, garden |

### Diversity is tested, not just counted

`test/lesson_lc2rb_content_audit_test.dart` requires each structure to have at least 3 variants with **distinct ratios in lowest terms**. Rescaled copies (4:6, 6:9, 8:12) and changed story nouns do not count as new variants. The audit also requires distinct check and answer data.

That rule found a real weakness in the new pool, which was corrected in this sprint (section 3).

`test/lesson_structure_registry_test.dart` (A7) also requires, for each objective:
- at least 3 structures;
- at least 3 items per structure;
- at least 2 contexts per structure;
- at least 2 typed structures;
- for every structure that is not choice-only, at least 2 typed and 1 choice item.

### Choice-only structures

These have no typed form, by design:
- **`part_part_to_fraction`:** the app has no typed fraction input.
- **`identify_simplest` and `identify_equivalent`:** these are selection tasks by nature.

They can be recovered only by two consecutive correct answers (D-3). Every objective still has at least 2 typed structures.

### Representation

The new items use only `text_context` and `bare_symbolic` representations. No rendered visual exists; `tiles_visual_description` is a context tag for a text description.

## 3. Content corrections

| Item | Finding | Before (v1) | After (v2) |
|---|---|---|---|
| `notation_03` | R-7: reused the lesson's worked numbers | 3:5 → 3/8 | 2:9 → **2/11** |
| `notation_06` | R-7: reused the lesson's worked numbers | part:whole 3:8 | 5:12 → **5:7** |
| `simplify_03` | R-7/A5: same answer as `simplify_01` | → 2:3 | 32:40 → **4:5** |
| `equivalent_04` | R-1/A6: answer equalled its own scale factor | factor 4, answer 4 | 15:20 = 3:? → **4** (factor 5) |
| `share_02` | R-2: distractor 120 was larger than the total | distractor 120 | distractor **36** (`shared_equally`) |

**Revision metadata.** Each revised item:
- is at `contentVersion` 2;
- has a new exposure key;
- records the reason in `provenance.revision`.

**R-6 (lesson text, lesson `contentVersion` 4):**
- **Equivalent ratios:**
  - a scale-down worked example: 24:40 = 3:? → 5;
  - a non-whole scale-factor example: 10:4 = 15:? → simplify to 5:2 → 6;
  - a key point: "If the scale factor is not a whole number, simplify the ratio first."
- **Sharing:**
  - rewritten into conditional paragraphs covering part:part with a total, part:whole with a total ("do not add the parts"), total from one share, and total from a difference;
  - new key point: "Find one part first. Add the parts only when the ratio is part:part and you need the number of parts in the whole; a part:whole ratio already gives it."

**R-8 (typed units).** Typed integer items may declare `acceptedUnits` (lower-case words) together with an `inputHint` and an `invalidAnswerHint` that name the unit.
- A bare number, or the number followed by one of the item's own units, is marked normally.
- Anything else is explained, never marked or stored.
- `£` is accepted only on money items.
- Malformed declarations fail bind loudly.
- Declared on: `equivalent_02` (g), `equivalent_03` (litres), `share_03` (litres), `equivalent_11` (cm), `equivalent_15` (ml), `share_08` (cm), `share_10` (m).
- Money hints on: `share_01`, `share_16`.

**Phase 2 audit correction (this session).** The diversity audit found that three of the four `equivalent.simplify_then_scale` variants were the same ratio, 2:3, rescaled (4:6, 6:9, 8:12). Two of them, `equivalent_14` and `equivalent_16`, also completed to the same pair, 14:21.

Both are new, unreleased LC-2R.B items (`contentVersion` 1, never shipped), so no learner history is affected. They were rewritten:

| Item | Before | After | Answer |
|---|---|---|---|
| `equivalent_14` | 6:9 = 14:? | 6:14 = 9:? (lowest terms 3:7) | 21 |
| `equivalent_16` | 8:12 = ?:21 | 8:6 = ?:15 (lowest terms 4:3) | 20 |

The structure now covers 2:3, 3:7, 2:5 and 4:3. Simplifying first is still required in every variant. Distractors, explanations and exposure keys were updated, and bind regenerates and checks the keys (A4).

## 4. Mathematical verification

All verification is deterministic Dart over the raw JSON. No LLM was used to check arithmetic.

- **`lesson_assessment_content_test.dart`** recomputes:
  - every answer and every distractor from the item's check data, per named misconception;
  - every `a op b = c` and `a:b = c:d` statement in every explanation;
  - every highest-common-factor claim.

  It also checks typed acceptance (including R-8), money items, R-7 (no reuse of lesson numbers) and bind failures.
- **`lesson_lc2rb_content_audit_test.dart`** (new, independent) uses its own gcd and its own solver, with no app helpers. It checks that:
  - the **prompt states exactly the numbers the answer is computed from** (no missing or extra numbers, on all 62 items);
  - every marked answer equals the independently solved answer (54 solved, 8 judged by property);
  - the unit conversion factor agrees with real unit sizes;
  - multiple-choice items have 4 distinct options, exactly one correct, and every wrong option names its misconception;
  - explanations have at least 2 steps and reach the marked answer;
  - ids and exposure keys are unique, objective and structure mappings are valid, and the diversity rule holds;
  - original provenance with no sources, and `pending_educational_review`, are present on the pack, the registry and every item, and nothing claims approval;
  - `simplify_09` is a fresh typed units-then-simplify variant that is not a rescaled copy of the LC-2 variants.
- **`lesson_structure_registry_test.dart`** (A5–A7) checks:
  - no shared answer or numbers within a structure;
  - no answer equal to its own scale factor or one part;
  - the pool minimums.
- **`lesson_content_correctness_test.dart`** re-checks the lesson's worked examples, all section arithmetic and the R-6 methods.

## 5. Recovery scenarios

`test/lesson_lc2rb_recovery_scenarios_test.dart` runs every scenario against the real 62-item pool, the real composer and the real policy-3 ledger. Each session is one the composer chose, opened and closed as the app records it: started, then `item_presented` before each answer, then completed. **No scenario creates a session boundary that the app would not.**

| # | Scenario | Result |
|---|---|---|
| 1 | Initial success | Session 1: every objective `attempted`, with new questions available now. Session 2: all four `thresholdMet` (at least 3 structures, at least 1 typed, 2 sessions, 3 of the last 4 right). One session can never meet the threshold. |
| 2 | Two early mistakes (both sharing answers wrong) | The two failed structures come back first, as fresh variants: `share_01` (typed) and `share_11` (multiple choice). After session 2 only part:part sharing is recovered, because one correct multiple-choice answer after a failure does not recover (D-3). The objective is not met (2 of the last 4 right). It is met after session 3. |
| 3 | Recovery through fresh variants | `simplify_05` (units-then-simplify) failed in session 1. The composer put **`simplify_09`** (typed, 400 g : 3 kg → 2:15) first in session 2. One correct typed answer, fresh, unassisted and in a later genuinely composed session, recovered the structure, and simplifying met the threshold. Two counter-checks: one correct multiple-choice variant does **not** recover the structure, and answering `simplify_09` in the failing session (including after an interruption and resume) does not count, because spacing applies within a session. |
| 4 | No credit for memorised repeats | Re-answering a seen item in a new session is never counted, and the composer never offers it again. |
| 5 | No credit for hinted answers | An answer after a recorded `hint_before_answer`, or recorded with `worked_step_before_answer`, is never counted and never recovers. The item still counts as seen. |
| 6 | Interrupted session | Resume continues the same session instance with its answers. An item shown before an abandonment and answered in a different session is not a fresh opportunity. |
| 7 | Exhausted pool | A learner who keeps failing sharing exhausts the fresh sharing items. Availability becomes `noneRemaining` and the bank is offered as practice only, which never counts. The other three objectives meet the threshold. |
| 8 | Historical records | LC-2 answers to unchanged items still count. v1 answers to the five revised items are stale history only (section 7). |
| 9 | Policy recalculation | Three correct groups (one typed) in one LC-2 session met policy 2. Under policy 3 the same records are recalculated: 3 structures but 1 session, so not met. It is not `reassessmentRequired` either, because it was never met under policy 3. One more composed session meets it. |
| 10 | Objective isolation | Failing and recovering sharing leaves the other objectives' evidence identical to a clean learner's. An answer recorded against the wrong objective is ignored. |

**Recovery eligibility and threshold attainment are separate.**
- A structure is *demonstrated again* by one typed answer, or by two consecutive correct answers.
- The objective is met only when T1–T4 also hold.

Scenarios 2 and 3 assert both, separately.

**Hints in the app.** The app has no hint or reveal path before an answer: `recordItemAssistance` has no caller in `lib/`. Scenario 5 therefore tests the engine guarantee that any future hint path must respect.

## 6. Session-composer behaviour (unchanged code, new pool)

The composer gives 2 items per objective, chosen in priority order:
1. a structure in recovery;
2. a structure that has never been counted;
3. the oldest demonstrated structure.

The first slot prefers a typed variant when its structure is in recovery. No two items in a session share a structure or an answer (A8; checked in the widget journey). When nothing fresh is left, the composer falls back to the bank as practice only.

What changed with the 62-item pool:

- **A fresh learner:**
  - session 1 is unchanged (`notation_01, notation_04, simplify_01, simplify_05, equivalent_01, equivalent_02, share_02, share_03`);
  - the widget journey now meets the threshold for **all four** objectives in two sessions, where LC-2 left simplifying with no questions remaining;
  - simplifying recovers through `simplify_09`;
  - `test/lesson_practice_flow_widget_test.dart` asserts this end to end.
- **Recovery:**
  - recovery after a failed part:whole share now uses a fresh typed variant (`share_10`);
  - recovery after a failed scale-down uses `equivalent_11`;
  - on the LC-2 pool these were multiple choice or absent.
- **Exhaustion and thin-pool behaviour** is still covered. Engine tests bind the LC-2 pool through `bindRatioLessonLc2Pool()`, which retires every item numbered 07 and above in a test fixture only.

**Finding F-1 (composer, not changed):**
- *What happens:* only the first recovery slot prefers typed. When two structures of one objective are in recovery, the second may be offered as multiple choice even if a typed variant is fresh (scenario 2: `share_11`), so recovery takes one more session.
- *Why it is not a defect:* this follows the LC-2R.A composer contract and D-3.
- *Recommendation:* the educational and contract review should decide whether every recovery slot should prefer typed. No code was changed.

## 7. Historical-data compatibility

- **Records are never rewritten.** Policy 3 recalculates from stored records (scenario 9).
- **The five revised items** (`notation_03`, `notation_06`, `simplify_03`, `equivalent_04`, `share_02`, now v2):
  - answers stored against v1 are stale;
  - they stay in history, may trigger "Check again" under contract 3.5, and are never counted.
- **Revised items count as seen.** LC-2 records carry no exposure key, so the ledger maps an old answer to the item's *current* key. A learner who answered v1 is therefore never offered v2: one fewer fresh variant in that structure. This errs on the side of never repeating a question. With the larger pool every objective is still reachable (scenario 8 asserts `availableNow` for all four).
- **`equivalent_14` and `equivalent_16`** were rewritten before any release, at `contentVersion` 1, so no stored answer refers to their old content.
- **Rotation and helpers:**
  - the LC-2 `sessions` rotation is untouched;
  - LC-1 bank answers remain practice history only;
  - `test/lesson_objective_evidence_test.dart` now defaults its answer helper to each item's current version, so the policy-2 tests exercise current items, and stale versions are still tested explicitly.

## 8. Educational-review requirements

Before any educational sign-off, a qualified mathematics educator must review:

1. **All 62 items:** stems, contexts, answers, distractors, explanations and the misconception each wrong option targets. That includes the 38 new items and the 5 revisions.
2. **The structure registry and item mapping (D-1).** In particular:
   - whether `simplify` with 3 structures is enough;
   - whether `reversed_part_whole` ("the other part to the whole") is labelled clearly;
   - whether the choice-only structures are acceptable.
3. **The thresholds (D-2).** They are unchanged, but the larger pool means they are now reachable for all four objectives.
4. **Learner-facing wording (D-12):**
   - the R-8 unit hints;
   - the R-6 lesson paragraphs;
   - the availability lines.
5. **Finding F-1** (typed preference for every recovery slot).
6. **The R-6 sharing explanation**, as a teaching sequence for KS3.

## 9. Existing bank provenance limitations

- **C-6 is still open.** The legacy KS3 question bank behind the lesson's two practice sessions has no recorded authorship, generation or licence.
- **The bank is isolated from evidence.** It stays practice only and never counts towards evidence. Nothing from it was used, copied or paraphrased in this sprint (`no bank question is reused or referenced by the pack`).
- **What C-6 blocks.** Bank use beyond labelled practice is blocked until C-6 is decided, and so is making `practice` optional in `Lesson.bind`.

## 10. Remaining release blockers

1. **Educational review** of section 8, including D-1, D-2 and D-12. Nothing in the pool is approved.
2. **C-6** bank provenance and licence.
3. **Swiss linguistic review.** No keys were added in this sprint. The earlier LC-2R.A keys remain PENDING, and the assessment items are English text in every locale (de-CH shows the "lesson is in English" notice).
4. **The release-gate completeness pin** fails as it did before this sprint, with the same pre-existing English-only lesson and number-sense keys. The pin was not loosened.
5. **No Pixel or TalkBack UAT** of the R-8 hints, the availability lines or the larger journey. Widget tests cover:
   - semantics labels;
   - minimum 48 dp targets;
   - 1.3× and 2.0× text;
   - Reduce Motion and Quiet Study Mode.
6. **Ratio Foundations re-entry (D-8)** is unchanged.

Public release: **NO-GO.**

---

## Verification

Commands were run in `unified_math_tutor_lc2rb_ratio` on 2026-12-01.

| Check | Result |
|---|---|
| Lesson suites, 16 files: LC-1, LC-1R, LC-2, LC-2R.A, LC-2R.B content, recovery and widget | **239 passed, 0 failed** |
| `flutter analyze` | No issues found |
| Full selected suite: 281 files in 4 batches, all `test/**/*_test.dart` except the documented hanging `practice_screen_continue_learning_resume_test.dart` | **3,577 passed, 0 failed** (865 + 797 + 1,066 + 849). LC-2R.A had 3,548 across 279 files. |
| `scripts/test_l10n_approval_gate.py` | 22 run, OK |
| `scripts/test_release_build_gate.py` | 26 run, **1 failure, pre-existing and unchanged:** the completeness pin finds `{de_CH: 66, fr_CH: 67, it_CH: 67}` missing keys against the `{26, 27, 27}` pin. LC-2R.A recorded the same numbers. This sprint adds no keys, so it is not a defect of this sprint. The pin was not loosened. |

**Files left out of the commit.** These working-tree changes are tooling output, not sprint work, and were neither committed nor discarded:
- `untranslated_messages.txt`, regenerated by gen-l10n for earlier LC-1/LC-2 keys;
- the Linux, macOS and Windows plugin registrants, which differ only in line endings.

### Test changes in this sprint (no test was weakened)

| Test file | Change |
|---|---|
| `lesson_accessibility_test.dart` | Pins the new R-6 sharing key point text, which replaced "Add the parts, find one part, then multiply." |
| `lesson_practice_flow_widget_test.dart` | On the 62-item pool, simplifying no longer runs out after a failure. Session 1 now expects `availableNow`, and session 2 expects all four objectives to meet the threshold, with simplifying recovered through `simplify_09`. The version pin reads each item's current version. A new R-8 widget test checks: no feedback before Check, the unit hint, a wrong unit explained without marking, and the number with its unit accepted. |
| `lesson_evidence_v3_test.dart`, `lesson_session_composer_test.dart` | Thin-pool and exhaustion assertions now bind the LC-2 pool explicitly. The same assertions are kept, and real-pool counterparts were added. |
| `lesson_objective_evidence_test.dart` | The answer helper defaults to the current item version. Stale (`version: 0`) and missing-version cases are still asserted. |
| `lesson_assessment_content_test.dart`, `lesson_structure_registry_test.dart`, `lesson_content_correctness_test.dart`, `lesson_model_contract_test.dart` | Updated for 62 items and the new versions. A5/A6 are now strict (empty), and A7 is strict. New tests cover the R-6, R-7 and R-8 rules. |
| New: `lesson_lc2rb_content_audit_test.dart`, `lesson_lc2rb_recovery_scenarios_test.dart` | The independent audit, and the ten scenarios. |
