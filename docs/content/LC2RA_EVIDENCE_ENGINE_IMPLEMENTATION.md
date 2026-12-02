# LC-2R.A: Evidence engine implementation (policy 3)

Branch `feat/lc2-ks3-ratio-assessment`, based on `b3f8e5b`. This
implements [LC2R_OBJECTIVE_EVIDENCE_CONTRACT.md](LC2R_OBJECTIVE_EVIDENCE_CONTRACT.md)
under the engineering approval in
[LC2R_OBJECTIVE_EVIDENCE_CONTRACT_APPROVAL.md](LC2R_OBJECTIVE_EVIDENCE_CONTRACT_APPROVAL.md).
No questions were added and no lesson mathematics changed.

**Educational acceptance: NO-GO. Public release: NO-GO.**

## 1. Implemented policy contracts

The policy is versioned (D-14). The pack declares
`evidencePolicy: {id: lesson_objective_evidence, version: 3}`.
`LessonAssessmentPack.supportedEvidencePolicies = {2, 3}`. Binding fails
for any other version, and for policy 3 without a structure registry.

| Version | Implementation | Use |
|---|---|---|
| 1 (LC-1R at `a2f4753`) | `lib/services/evidence/lesson_evidence_v1.dart`: pure function, 5 distinct correct, 4 of the last 5, practice objective only | Change notices only |
| 2 (LC-2) | `lib/services/lesson_objective_evidence.dart` (unchanged) | Change notices; packs still declaring v2 |
| 3 (LC-2R) | `lib/services/evidence/lesson_evidence_v3.dart` | Live |

`objectiveStateUnder(policyVersion: …)` in
`lib/services/evidence/lesson_evidence_policy.dart` dispatches on the
version and throws `ArgumentError` for an unknown one.

**Content metadata (no mathematics changed).**

- Each of the 24 items gains `structureId`, `representation`,
  `contextTag`, `exposureKey` and `status`.
- `assets/lessons/ks3_ratio_structures.json` is the reasoning-structure
  registry: 15 structures across the 4 objectives, following the D-1
  mapping. That mapping is provisional and pending educator review.
- Bind-time audits:
  - A1: every structure is registered and belongs to the item's
    objective;
  - A2: a registered representation;
  - A4: the stored `exposureKey` equals the generated key
    `kind:{canonical check minus kind}|sorted options` and is unique per
    item;
  - a retired item must carry a reason.
- Known content defects are allowlisted in the registry test, not fixed
  here (LC-2R.B):
  - A5: `simplify_01` and `simplify_03` share the same check (R-7);
  - A6: `equivalent_04` (R-1).

**Thresholds (D-2), in `LessonEvidencePolicy3`.**

- T1: at least 3 demonstrated structures.
- T2: at least 1 demonstrated structure whose trailing correct run
  includes a typed answer.
- T3: those trailing runs span at least 2 distinct sessions.
- T4: at least 3 of the last 4 counted answers are correct.

**States.** The first match wins:

1. met → `thresholdMet` ("Threshold met for now");
2. some earlier prefix met but the current one does not →
   `reassessmentRequired` ("Check again");
3. nothing counted → `notAssessed`;
4. fewer than 3 structures → `attempted`;
5. otherwise → `developing`.

## 2. Exposure and session identity rules

**New records.** All are additive in `lesson_evidence_v1_<scope>`, and
no existing record is rewritten:

- `assessment_session_started`, with `sessionInstanceId`, kind, refs and
  policy version;
- `item_presented`, written before the question can be checked;
- `item_assistance`;
- `evidence_policy_seen`.

`question_answered` gains `sessionInstanceId`, `exposureKey`,
`structureId`, `assistance` and `evidencePolicyVersion`.

**Session identity.** `recordAssessmentSessionStarted` returns
`si_<micros>_<n>_<counter>`, which is stable for the life of the session.

**Resume.** `findOpenLessonSession` returns the latest started session
that has no completion and still has unanswered refs. Leaving and
re-entering resumes that session at its first unanswered question. It
does not create a new session or a new opportunity.

**Exposure (D-5, D-11).** The key leaves out wording. A wording-only
change keeps the key (the question is still "seen"); new numbers or
options give a new key (fresh). An item is exposed once it has been
presented, whether or not it was answered.

**Freshness of an answer.**

- A policy-3 record is fresh only if the key's only earlier exposure is
  this item's own presentation in the same session. A re-presentation
  after a relaunch is not fresh.
- A legacy LC-2 record is fresh only if the key had never been exposed
  before.

**Unassisted.** An answer counts only if `assistance == 'none'` and the
session has no `item_assistance` record for that ref.

## 3. Recovery behaviour

- **Spacing (D-4).** An attempt does not count if an incorrect counted
  attempt on the same structure already exists in the same session.
  Recovery therefore always happens in a later session.
- **Demonstrated (D-3).** The latest counted attempt on the structure is
  correct. After any earlier failure, that correct answer must be typed,
  or be the second of two consecutive correct answers.
- **Composer (D-9).** In `lesson_session_composer.dart`, each objective
  gets 2 fresh items from different structures. Priority:
  1. a structure in recovery;
  2. a structure never counted;
  3. demonstrated structures, oldest first.

  Ties break by the smallest item id. Slot 0 prefers multiple choice
  (typed when the structure is in recovery); slot 1 prefers the other
  format. Within a session no structure and no correct answer value
  repeats (A8).
- A new learner's first session is `notation_01, notation_04,
  simplify_01, simplify_05, equivalent_01, equivalent_02, share_02,
  share_03`.

## 4. Threshold evaluation

`evaluateObjectiveV3` builds an `EvidenceLedger` from the records:

- counted attempts;
- full history;
- exposed keys;
- bank answers;
- the latest session.

From the ledger it derives per-structure status, the threshold check
(T1–T4 above), the state and the availability. Two modes:

- **Current mode** counts only active items at their current content
  version.
- **History mode** (used to detect an earlier met threshold) also
  includes stale and retired items.

Results shows, for each objective:

- the state;
- a detail line;
- structure counts ("Kinds of question answered correctly: {demonstrated} of {attempted} tried");
- availability;
- bank history;
- the Ratio Foundations exclusion line, when relevant;
- the threshold rule (`lessonEvidenceThresholdRuleV3`).

## 5. Availability messages

| Availability | Condition | en-GB copy |
|---|---|---|
| `availableNow` | Fresh items exist, and the threshold is still reachable | "New questions for this are ready." |
| `availableNextSession` | Every fresh item is on a structure failed in the current session | "New questions for this will be ready in your next practice session." |
| `noneRemaining` | No fresh items; or answering every fresh item correctly, each in its own session, still cannot meet T1–T4 | "There are no new questions for this right now. Practice still helps, but it won't change this status until new questions are added." |

When nothing fresh remains for any objective, the composer falls back to
the legacy bank as a **practice-only** session. That session is labelled
"Practice session: these questions don't count towards any objective."
and rotates with the number of completed bank sessions.

The current pool is thin: 13 of the 15 structures have fewer than 3
variants (A7). As a result, `noneRemaining` is reached early. For
example, after the first session simplify cannot reach T1 and shows
`noneRemaining`. This is the honest outcome, not a defect. See
section 10.

## 6. Historical compatibility

**No stored record is rewritten or deleted.** Tests check this
byte-for-byte.

- **LC-1 and LC-1R bank answers** stay in history and are never
  counted. They show as "{count} earlier answers on practice questions
  are kept in your history. They don't count towards this objective."
- **LC-2 assessment answers** have no `sessionInstanceId`. Each
  `practice_attempted` record without an id opens a synthetic session
  `legacy:N`. A legacy answer counts if its key was never exposed
  before.
- **Previous-policy inference** (`previousEvidencePolicyVersion`):
  1. the latest `evidence_policy_seen` record wins;
  2. otherwise, take the last answer not written under policy 3 or
     later. If it has `itemContentVersion` → 2; if lesson
     `contentVersion` is 3 or more → 2; otherwise → 1;
  3. with no such answer → null: a new learner, acknowledged silently.

**Recalculation notice (D-6, contract 5 and 9.3).**

- Shown once on Results when a learner's states differ between the
  previous and current policy. The comparison uses only the records
  that existed before the policy change, so answers given under policy 3
  are never reported as a rule change.
- It is a polite live region. It shows:
  - the title "We've updated how this lesson checks your progress.";
  - "All your answers are kept…";
  - one line per changed objective ("{objective}: was {before}, now
    {after}.");
  - a "Why" line;
  - an expandable "What changed?" change log;
  - a 48 dp "Got it" button.
- A threshold lost through a policy change shows the recalculated state,
  never "Check again".
- An `evidence_policy_seen` record (`noticeShown` true or false) is
  written once, so the notice never repeats.
- The notice never says an answer was wrong.

## 7. Ratio Foundations exclusions

- The LC-2 mapping from Ratio Foundations to `ks3_ratio.equivalent` is
  now `status: excluded`, with `reentryConditions`:
  - `hint_exposure_recorded`;
  - `answer_reveal_exposure_recorded`;
  - `stable_question_identity`;
  - `independent_reasoning_demonstrated`.
- Policy 3 never reads Ratio Foundations records as evidence. Policy 2
  still reads them, but only to compute change notices.
- Results shows "Ratio Foundations activity is shown in Ratio
  Foundations and does not count here yet." only when the learner has
  matching Ratio Foundations records.
- The Ratio Foundations store is read-only here. Nothing in it is
  changed.
- Re-entry (D-8: cap 1 structure, never typed) is **not implemented** and
  needs its own approval.

## 8. Legacy bank handling

- `lc1_ks3_ratio_foundations.json` practice set:
  `evidenceRole: practice_only`, `evidenceRoleReason:
  provenance_unresolved_c6` (D-7).
- `LessonEvidenceRole` supports `assessment`, `practice_only` and
  `retired`. A retired bank is never offered: the composer returns empty
  refs.
- Bank answers are still recorded as history but never counted under
  policy 3.
- Making `practice` optional in `Lesson.bind` is deferred until C-6 is
  resolved.

## 9. Test results

**Analysis.** `flutter analyze` reports no issues.

**Focused lesson tests.** `test/lesson_*.dart`,
`test/ratio_foundations_*.dart` and `test/topic_hub_ratio_foundations_*.dart`:
**241 passed, 0 failed**.

New or rewritten test files:

| File | Tests | Covers |
|---|---|---|
| `lesson_evidence_v3_test.dart` | 21 | Contract scenarios 1–8, restart, D-5, revealed answer, spacing, next session, T4 impossibility, D-3, isolation, rewording, revised numbers, retired items, all exposed, legacy LC-2 |
| `lesson_evidence_policy_test.dart` | 16 | Policy 1, version inference, notice (silent, pending, D-6, new-policy answers excluded, no rewrite), unknown version |
| `lesson_session_composer_test.dart` | 8 | First session, A8 and diversity, no repeats and bank fallback with rotation, retired bank, recovery priority, resume |
| `lesson_structure_registry_test.dart` | 25 | A1–A8 audits, exposure keys, binding failures |
| `lesson_recalculation_notice_widget_test.dart` | 2 | One-time notice end to end; de-CH receives the pending draft, not hard-coded English |
| `lesson_practice_flow_widget_test.dart` | 6 | Bank practice-only, 2.0× landscape and Results, a two-session journey, mid-session resume |

**L10n gates.**

- `scripts/test_l10n_approval_gate.py`: passes. Pending counts are
  de_CH 555, fr_CH 533, it_CH 457.
- `scripts/test_release_build_gate.py`: the completeness pin fails.
  This failure predates this work (see section 10).

**Full suite.** 279 files in 4 batches, with
`practice_screen_continue_learning_resume_test.dart` excluded as before:
**3,548 passed, 0 failed** (873 + 783 + 1,096 + 796). The previous
baseline at `b3f8e5b` was 3,473 across 274 files.

## 10. Remaining LC-2R.B dependencies

1. **Content fixes:**
   - R-1 (`equivalent_04`);
   - R-2;
   - R-6;
   - R-7 (`simplify_01` and `simplify_03` share a check);
   - R-8.
2. **Pool minimums (A7, D-10).** At least 3 variants for each of at
   least 3 structures per objective, as authored variants. Until then
   `noneRemaining` is common and no objective can be a reference
   implementation.
3. **Educational review:**
   - D-1 structure mapping;
   - D-2 thresholds;
   - D-12 learner wording.
4. **Linguistic review.** 25 new or changed keys per Swiss locale are
   PENDING. Non-production locales fall back to English for the new
   keys. The rest of the LC-1/LC-2 lesson UI is still English-only in
   the Swiss locales.
5. **Release-gate completeness pin.** At `b3f8e5b` (before this work) it
   was already failing with 71 missing keys. It now fails with 66/67/67
   missing against the 26/27/27 pin. The cause is earlier English-only
   lesson and number-sense keys. The pin was not loosened.
6. **Ratio Foundations re-entry** (D-8) and **C-6** (bank provenance).
7. **No Pixel UAT** has been run, so TalkBack behaviour of the notice and
   the availability lines is unverified on a device.
