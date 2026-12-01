# LC-2R: Objective Evidence Contract (proposal)

Status: **PROPOSAL, not approved.** This is a design document only. It
changes no code, content or stored learner records, and it is not a
production contract.

| | |
|---|---|
| Baseline | `feat/lc2-ks3-ratio-assessment` at `b3f8e5b` (LC-2) |
| Solves | Review corrections R-3 (stuck states), R-4 (Ratio Foundations rung 2 hint exposure), R-5 (Ratio Foundations rung 3 duplicating rung 2) |
| Also addresses | R-9 (reasoning diversity), R-10 (recalculation notice), C-6 handling of legacy-bank evidence |
| Educational status | Pending. No educator has approved any rule, threshold, structure or wording here. |
| Release | Public release remains NO-GO. |

The decisions that need approval are listed in section 11. Every number in
this document is a proposed default, not a decision.

---

## 1. Why LC-2's policy must be replaced

The LC-2 policy (`lesson_objective_evidence.dart`, called *policy 2* below)
counts only the **first answer ever given in each evidence group**, and an
objective has only 4–5 groups. Three problems follow:

1. **Stuck states (R-3).** Once every group has been answered, nothing can
   change the state. A learner with two wrong first answers in simplifying
   can never reach the threshold, yet is told "Developing: keep practising".
   "Check again" can never be cleared either.
2. **Assisted answers count (R-4).** Ratio Foundations rung 2 shows the
   worked answer behind "Show hint" before the learner answers, and its
   records carry no hint flag.
3. **False variety (R-5, R-9).**
   - Ratio Foundations rung 3's first counted item is always scale-up, the
     same reasoning as rung 2.
   - Groups are author-chosen labels, so "plain" and "in context"
     simplifying count as different evidence although the method is the
     same.
   - The equivalent-ratios threshold can therefore be met using a single
     method.

The replacement keeps LC-2's good properties: states are derived on read,
records are append-only, evidence is isolated per objective, and stale item
versions are excluded. It changes **what an opportunity is** and **what
counts as variety**.

---

## 2. Core concepts

| Term | Meaning |
|---|---|
| **Item** | One authored question with a stable `id` and an integer `contentVersion` (as in LC-2). |
| **Reasoning structure** | The mathematical method an item requires, e.g. `ks3_ratio.share.part_whole_share`. Defined in a structure registry (section 6). Several items can share one structure. |
| **Variant** | An item of a structure that differs from its siblings only in numbers, story context, representation or response format. Variants are fresh **opportunities**, never new **structures**. |
| **Exposure key** | A value that changes only when what the learner must recall changes: the numbers, the answer, or the option set. A wording-only version bump keeps the exposure key. |
| **Exposure** | The learner has seen an item's question. This is recorded when the item is presented, or inferred from an answer for old records. |
| **Opportunity** | A first, unassisted answer to an item the learner had **not been exposed to before** (judged by exposure key), at the item's current version. Only opportunities count as evidence. |
| **Counted attempt** | An opportunity that also meets the spacing rule (section 3.3). |
| **Session instance** | One run of a practice session from start to Results. It is identified by `sessionInstanceId`, inferred for old records. |
| **Evidence policy** | A versioned, immutable, pure function from (records, content catalogue) to objective states. Policies 1 (LC-1R), 2 (LC-2) and 3 (this proposal) are all retained so that changes can be explained. |

The key change: **the unit of evidence is an opportunity on a fresh item,
grouped by reasoning structure**, instead of "the first answer per group,
forever". A learner who fails a structure gets a fresh opportunity when an
unseen variant of that structure exists. When none exists, the app says so
(section 4.3).

---

## 3. Objective-evidence rules (policy 3)

All rules are evaluated per objective, over the learner's records in stored
(chronological) order. Parameter values are proposed defaults; see D-2 and
D-3.

### 3.1 Eligibility of an answer (is it an opportunity?)

An answer record `a` for item `i` is an **opportunity** only if all of these
hold:

1. **Known and active.** `i` is in the lesson's current catalogue, its
   status is `active`, and its source's `evidenceRole` is `assessment`
   (legacy-bank and retired items are excluded; see section 8).
2. **Objective match.** `a.objectiveId` equals `i.objectiveId` (as in LC-2).
3. **Current version.** `a.itemContentVersion` equals `i.contentVersion`.
4. **Fresh.** No earlier record for this learner exposed them to any item
   with the same exposure key: neither a presentation nor an answer, in any
   version.
5. **Unassisted.** `a.assistance` is `none`. Any hint, worked step or answer
   shown before submitting makes the answer ineligible, and the item still
   counts as exposed.
6. **Readable.** Only marked answers are recorded at all, as today.

Ineligible answers are still stored and shown in history. They still give
feedback, and they still count as practice. They never count as evidence.

### 3.2 Per-structure status

For each reasoning structure `s` of the objective, take the counted attempts
on `s` in order:

- **Not attempted:** none.
- **Demonstrated:** the latest counted attempt is correct and the recovery
  rule is satisfied.
  - **Recovery rule (anti-guessing):** if any earlier counted attempt on `s`
    was incorrect, the demonstrating attempt must either be **typed**, or be
    the second of **two consecutive correct counted attempts** on `s`
    (D-3).
- **Not demonstrated:** the latest counted attempt is incorrect, or the
  recovery rule is not yet met.

### 3.3 Spacing rule (a retry is not an immediate re-guess)

An opportunity on structure `s` is **counted** only if no incorrect counted
attempt on `s` exists in the **same session instance**. After a failure, the
next counted attempt on that structure must come from a later session (D-4).
This makes sure the learner has seen the explanation and moved on before the
retry counts. Two different structures in one session are unaffected.

### 3.4 Threshold

An objective's **threshold is met** when all of these hold:

| # | Condition | Default |
|---|---|---|
| T1 | Demonstrated structures | ≥ 3 distinct structures |
| T2 | Of those, structures whose demonstrating attempt was typed | ≥ 1 |
| T3 | Demonstrating attempts span distinct session instances | ≥ 2 |
| T4 | Correct answers among the objective's last 4 counted attempts | ≥ 3 |

T4 keeps recent failures on other structures visible. T3 stops the threshold
being met in a single sitting.

### 3.5 States

The states are evaluated in this order, and the first match wins:

1. **Threshold met:** T1–T4 hold now.
2. **Reassessment required:** under **this policy version**, the threshold
   was met after some earlier prefix of the records, and it is not met now.
   - Two causes: a later counted attempt broke T1 or T4, or an item behind a
     demonstration was revised, so that evidence became stale.
   - A *policy change* never produces this state. See section 5 and D-6.
3. **Not assessed:** no counted attempt on any structure of the objective.
4. **Attempted:** counted attempts cover fewer than 3 distinct structures
   (too narrow to judge).
5. **Developing:** counted attempts cover ≥ 3 structures, and the threshold
   is not met and never was under this policy.

There is no whole-lesson state, and no state is ever stored.

### 3.6 What counts as a fresh opportunity for recovery

After an incorrect counted attempt on `s`, the learner gets a fresh
opportunity when there is an item `j` such that:

- `j` has structure `s`;
- `j` is active and its evidence role is `assessment`;
- the learner has never been exposed to `j`'s exposure key;
- `j`'s numeric signature differs from every variant of `s` the learner has
  seen;
- the spacing rule allows it (a later session).

Structures that were never attempted are opportunities too.

---

## 4. Reassessment eligibility and the "no eligible questions" case

### 4.1 Availability, computed alongside the state

For every objective that is not threshold met, the policy also returns an
**availability** value:

| Availability | Meaning |
|---|---|
| `availableNow` | At least one eligible fresh item could change the state in the next session the learner starts. |
| `availableNextSession` | Eligible items exist, but every one is blocked by the spacing rule *in the current session instance*. |
| `noneRemaining` | Even if the learner answered **every** remaining eligible item correctly, the threshold could not be met. |

### 4.2 Reachability check (deterministic)

`noneRemaining` is decided by an optimistic simulation:

1. Take the current counted attempts.
2. Append one correct, typed-where-possible, counted attempt for every
   remaining eligible fresh item, in composer order (section 7.3), each in a
   new session.
3. Evaluate T1–T4. If the threshold is still not met, the result is
   `noneRemaining`.

This is a pure function of the records and the catalogue.

### 4.3 What the learner is told

- When availability is `noneRemaining`, the app **must not** say "keep
  practising" or suggest that more practice will change the status.
- The state stays as it is (Attempted, Developing or Reassessment required).
  The encouragement line is replaced by a factual availability line (section
  9.2).
- Practice may still be offered, labelled as **practice that does not count
  towards this objective**.
- When the catalogue later gains new variants, availability is recomputed
  automatically. No record changes.

---

## 5. Policy-version semantics

- Each pack declares `evidencePolicy: {id: "lesson_objective_evidence",
  version: 3}`. Lessons without a pack use their lesson-level default.
- Policy implementations are **immutable once released** and are kept in
  code as pure functions: 1 = LC-1R rule (≥5 distinct correct bank answers
  and ≥4 of the last 5 right), 2 = LC-2 at `b3f8e5b`, 3 = this proposal.
- A change in behaviour always creates a **new version**. Parameters belong
  to a version; they are never configuration.
- **No derived state is ever stored.** The learner store gains only an
  acknowledgement record (section 6.3) saying which policy version's result
  the learner has been shown.
- **Change notice.** When Results is shown under version N, and the learner's
  last acknowledged version for that lesson is M < N:
  1. Compute each objective's state under M and under N.
  2. If any state differs, show the recalculation notice (section 9.3) once
     for that lesson, then write `evidence_policy_seen {version: N}`.
  3. If nothing differs, write the acknowledgement silently.
  - Learners with no acknowledgement record but with answers recorded
    before policy 3 shipped are treated as M = the policy in force when
    their last answer was recorded. This is derived from the release date
    table in code. If that cannot be determined, M = 2 (D-6).
- **The recalculated state is shown as is.** A threshold met under M but not
  under N is not turned into "Reassessment required". The notice explains
  the change instead (D-6).

---

## 6. Data schema (additive)

All additions are optional fields or new record types. Nothing existing is
renamed, removed or rewritten.

**Forward compatibility.** `LessonProgressService._load` already keeps every
well-formed record for the learner's scope, and queries filter by `type`.
So the current build ignores new record types and new fields.

### 6.1 Content catalogue: pack item (structure JSON)

```jsonc
{
  "id": "lc2_ks3_ratio_assessment.share_05",          // unchanged
  "objectiveId": "ks3_ratio.share",                   // unchanged
  "contentVersion": 1,                                // unchanged
  "evidenceGroup": "share.part_whole",                // kept, read only by policy 2
  // NEW (policy 3):
  "structureId": "ks3_ratio.share.part_whole_share",  // must exist in the registry
  "representation": "text_context",                   // closed list, see 6.2
  "contextTag": "counters",                           // free tag, audit only
  "exposureKey": "share_part_whole:2/9:54",           // generated from check data
  "status": "active"                                  // active | retired
  // "retiredReason": "..."                            // required when retired
}
```

- `exposureKey` is generated by the pack tool from `check` (kind + all
  numbers) and asserted in tests. It is never hand-typed.
- Pack level:
  - `"evidencePolicy": {"id": "lesson_objective_evidence", "version": 3}`
  - `"structureRegistry": "assets/lessons/structures/ks3_ratio.json"`
  - each `externalEvidence[]` entry gains `"status": "excluded"` with
    `"reentryConditions": [...]` (section 7).
- Lesson level, `practice` (legacy bank):
  - `"evidenceRole": "practice_only"` — values `assessment`,
    `practice_only` or `retired`;
  - `"retiredRefs": [{"contentRef": "...", "retiredAtLessonVersion": 4,
    "reason": "provenance_unresolved"}]`.
  - Making `practice` optional in `Lesson.bind` is a separate contract step
    (D-7).

### 6.2 Reasoning-structure registry (new file, per topic)

```jsonc
{
  "registryVersion": 1,
  "reviewStatus": "pending_educational_review",
  "structures": [
    {
      "structureId": "ks3_ratio.share.part_whole_share",
      "objectiveId": "ks3_ratio.share",
      "method": "Given a part:whole ratio and the whole amount, divide by the whole-part count and multiply by the part.",
      "requiredSteps": ["interpret_part_whole", "find_one_part", "multiply_part"],
      "allowedRepresentations": ["text_context", "bare_symbolic", "bar_model"],
      "notTheSameAs": ["ks3_ratio.share.part_part_share"],
      "reviewStatus": "pending_educational_review"
    }
  ]
}
```

The `representation` values are `bare_symbolic`, `text_context`,
`ratio_table`, `bar_model`, `diagram` and `counters_visual`. The list is
closed, and extending it needs a registry version bump.

### 6.3 Learner records (store `lesson_evidence_v1_<scope>`, unchanged key)

`question_answered` gains optional fields:

| Field | Values | Old records (inferred at read time, never written back) |
|---|---|---|
| `sessionInstanceId` | string | The index of the nearest preceding `practice_attempted` record for the lesson |
| `assistance` | `none` / `hint_before_answer` / `worked_step_before_answer` / `answer_revealed` | `none` for lesson practice. The lesson practice screen has never offered anything before Check. Verified at `b3f8e5b`. |
| `exposureKey` | string, snapshot | Read from the catalogue at `itemContentVersion`. Missing for bank answers. |
| `structureId` | string, audit snapshot only | Not needed. The catalogue is authoritative. |
| `evidencePolicyVersion` | int, the policy in force when answered; audit only | Inferred from the release table |

New record types (`schemaVersion` 1, append-only):

- `item_presented` {`lessonId`, `contentRef`, `itemContentVersion`,
  `exposureKey`, `sessionInstanceId`, `timestamp`}. This makes a question
  seen without being answered count as exposure (D-5).
- `evidence_policy_seen` {`lessonId`, `policyVersion`, `timestamp`}.
- `practice_attempted` gains an optional `sessionInstanceId`.

### 6.4 Ratio Foundations

**Its storage contract is not changed in this task.** Re-entry (section 7)
would later need these additive fields in `ratio_foundations_evidence_v1`:
`assistance`, `generatorContentHash`, `subtypeId`. Until they exist, its
records are read by policy 3 for display only.

---

## 7. Ratio Foundations exclusions

### 7.1 Policy 3 default

- All Ratio Foundations rungs, including 2 and 3, are **excluded** from
  threshold calculations.
- The pack keeps the mapping, with `status: excluded`, so the decision is
  visible and auditable.
- Results may show a neutral line: "Ratio Foundations activity is shown in
  Ratio Foundations and does not count here yet."

### 7.2 Why

| Condition for re-entry | Current state (verified at `b3f8e5b`) |
|---|---|
| Hint exposure recorded | **Not met.** Rung 2 shows "Show hint" before answering. It displays the explanation (which contains `b × k = answer`), and `recordAttempt` stores no hint flag. |
| Answer-reveal exposure recorded | **Not met.** There is no field for it. |
| Stable question identity | **Partly met.** `(taskFamilyVersion, rung, seed, itemIndexInRung)` is deterministic, but a generator code change without a version bump would silently change items. Needs `generatorContentHash`. |
| Independent reasoning demonstrated | **Not met.** Rung 2 and rung 3 scale-up are the same method. Rung 3's first item (index 0, even) is always scale-up. The generator can produce `a = b` or a first term of 1, which is trivial. |

### 7.3 Re-entry design (future, needs approval)

- Each Ratio Foundations sub-type maps to a registry structure:
  `r2` → `ks3_ratio.equivalent.scale_up_missing`; `r3up` → same;
  `r3down` → `ks3_ratio.equivalent.scale_down_missing`.
- Records with assistance other than `none` are excluded.
- Ratio Foundations answers are multiple choice, so they can never be a
  structure's only typed evidence (T2).
- Proposed cap: at most 1 Ratio Foundations-demonstrated structure may count
  towards T1 (D-8).

### 7.4 Preservation

- Ratio Foundations progress is unaffected: its stages, achievements,
  storage, seed and diagnostics.
- Its own "advance to the next rung" logic is untouched.
- Excluding it from lesson evidence changes only lesson Results.

---

## 8. Historical-data handling and the legacy bank

### 8.1 Principles

1. Records are never deleted, reordered or rewritten. The store only grows.
2. Everything is recomputable from (records + catalogue + policy version).
3. An excluded or retired source is **hidden from evidence, not from
   history**.

### 8.2 Legacy bank (10 refs, `lc1_ks3_ratio_foundations.practice.q01`–`q10`)

- Proposed `evidenceRole: practice_only` from policy 3 onwards. The bank
  sessions can still be played, labelled as practice, but never count
  (C-6 is open, and all 10 share one template).
- If C-6 is resolved negatively, set the role to `retired`. This removes the
  sessions from rotation, lists the refs under `retiredRefs`, and drops the
  bank from session composition.
- **Historical display** (Results, collapsed history line):
  - practice only: "{n} earlier answers on practice questions are kept in
    your history. They don't count towards this objective."
  - retired: "{n} earlier answers are kept in your history. Those questions
    have been withdrawn, so they no longer count."
- Bank answers are shown in history with their original result. They are
  never relabelled.

### 8.3 Excluding a previously counted question

- Set the item's `status: retired` with a reason, and bump the pack
  `contentVersion`.
- Policy 3 drops it from evidence. If that breaks a demonstration that was
  met, the state is **Reassessment required**, because the threshold was met
  under the same policy and the cause is content. This matches section 3.5.
- No answer is lost.

### 8.4 Session rotation for existing learners

- Policy 3 replaces fixed rotation with the composer (section 10.3).
- The `nextSessionIndex` behaviour for bank sessions is kept, for practice
  only.

---

## 9. Learner-facing status

### 9.1 States and copy

This en-GB copy is a draft. It needs educator review and l10n review (D-12).

| State | Primary text | Detail line |
|---|---|---|
| Not assessed | "Not assessed yet" | "None of your answers count towards this yet." |
| Attempted | "Started: not enough evidence yet" | "Your counted answers cover {n} of the {k} kinds of question needed." |
| Developing | "Developing" | "Some kinds of question still need a correct first try." |
| Threshold met | "Threshold met for now" | "You answered {n} different kinds of question correctly on your first try, across {sessions} sessions. This is a check on your answers so far, not a final grade." |
| Reassessment required | "Check again" | "A newer answer, or an updated question, means this needs fresh evidence." |

Availability line, shown for every state except Threshold met:

| Availability | Text |
|---|---|
| `availableNow` | "New questions for this are ready." |
| `availableNextSession` | "New questions for this will be ready in your next practice session." |
| `noneRemaining` | "There are no new questions for this right now. Practice still helps, but it won't change this status until new questions are added." |

- Wording rule: never "mastered", "complete", "certified" or "passed".
- "For now" and "so far" are intentional.

### 9.2 Transitions (examples use the proposed structure mapping in section 10.1)

| From → To | Example (simplifying; structures H = HCF divide, U = units then simplify, I = identify simplest) |
|---|---|
| Not assessed → Attempted | Session 1: `simplify_01` ✓ (H). One structure. |
| Attempted → Developing | Session 1: `simplify_01` ✗ (H), `simplify_04` ✗ (U); session 2: `simplify_06` ✓ (I). Three structures attempted, one demonstrated. |
| Developing → Threshold met | Session 3: `simplify_02` ✓ typed (H recovered: typed), `simplify_05` ✓ typed (U recovered). Three demonstrated, 2 typed, sessions 2–3, last 4 = ✗✓✓✓. |
| Threshold met → Reassessment required | `simplify_04` is revised to v2 (new numbers, new exposure key), and the learner's U evidence came from `simplify_04` v1. U's evidence is stale, so T1 fails, after having been met under policy 3. |
| Reassessment required → Threshold met | A later session gives `simplify_04` v2. It is fresh (new exposure key) and answered ✓, so U is demonstrated again. |
| Any → (availability `noneRemaining`) | See scenario 8. |

### 9.3 Recalculation notice (section 5)

Shown once per lesson, per policy version, when any objective's state
differs. It is a dismissible card at the top of Results, announced politely
to screen readers and focusable.

> **We've updated how this lesson checks your progress.**
> All your answers are kept. Some statuses have been worked out again under
> the new rules:
> • Equivalent ratios: was *Threshold met*, now *Started: not enough evidence yet*.
> Why: answers from other activities and repeated kinds of question no
> longer count on their own. [What changed?]

"What changed?" expands to a plain-language list generated from a
per-version change log string, not free text. The notice never says the
learner did something wrong.

---

## 10. Mathematical diversity

### 10.1 What makes a new reasoning structure

| Difference between two items | New structure? | New opportunity? |
|---|---|---|
| Different numbers only | No | Yes, if the exposure key is new |
| Different story nouns or context only | No | Only if the numbers also differ (otherwise it is memorisable) |
| Different representation (text vs ratio table vs bar model) | No. It is recorded as `representation`. | Yes |
| Multiple choice vs typed | No. It is recorded as the response format. | Yes |
| Different known/unknown position (e.g. first part known vs second part known) | No, unless the registry entry argues a different method (D-1) | Yes |
| **Different mathematical method** (different `requiredSteps` sequence, e.g. scale up vs scale down vs simplify then scale) | **Yes** | Yes |

### 10.2 Audit rules (tests, run on every pack change)

| # | Rule |
|---|---|
| A1 | Every item's `structureId` exists in the registry, under the same objective. |
| A2 | Every item's `reasoning` steps contain its structure's `requiredSteps`, in order. |
| A3 | Two items whose `check` data are identical apart from numbers, and whose `reasoning` is the same, must share a `structureId`. Splitting them needs a registry `notTheSameAs` entry with an approved justification. |
| A4 | `exposureKey` equals the generated value from `check`. Two items with the same key must be versions of the same `id`. |
| A5 | Within a structure, variants have pairwise different numeric signatures **and** different correct answers. (This catches the current `simplify_01` and `simplify_03`, which are both 2:3.) |
| A6 | No answer may equal an intermediate value of its own method, such as the scale factor or one part. (This catches the current `equivalent_04`, where 4 is both.) |
| A7 | Pool minimums (section 10.4) hold for any objective whose pack declares policy 3. |
| A8 | No two items in one composed session share a structure or a correct answer. |

### 10.3 Session composer (replaces fixed sessions under policy 3)

The composer is a pure function of (records, catalogue, session ordinal) and
returns item ids. For each objective, it chooses up to 2 items:

1. a structure needing recovery whose spacing allows it;
2. then a structure never attempted;
3. then a demonstrated structure whose demonstration is oldest.

It prefers 1 multiple-choice and 1 typed item per objective, and fresh items
before practice-only ones. Ties break by item id. It is deterministic and
testable, and it never invents questions (D-9).

### 10.4 Content-pool requirements

These are the minimums for an objective that uses policy 3 and claims to be
a **reference implementation**:

- ≥ 3 structures (T1 must be reachable). Recommended ≥ 4, so one weak
  structure doesn't block the threshold.
- ≥ 3 variants per structure: one for the first try, plus two recovery
  opportunities. Each structure needs ≥ 1 typed variant where a typed answer
  makes sense.
- A structure with only multiple-choice variants (e.g. "identify the
  simplest") is allowed. At least 2 other structures must then have typed
  variants.

**The current 24 items against these minimums**, using the proposed mapping
(D-1):

| Objective | Proposed structures (variants) | Meets ≥ 3 variants? |
|---|---|---|
| Notation | order from counts (`n01`, `n02`); form part:whole (`n04`, `n05`); part:part → fraction (`n03`); part:whole → part:part (`n06`) | No (2/2/1/1) |
| Simplifying | HCF divide (`s01`, `s02`, `s03`); units then simplify (`s04`, `s05`); identify simplest (`s06`) | HCF only |
| Equivalent | identify equivalent (`e01`); scale-up missing (`e02`, `e03`, `e06`); scale-down missing (`e04`); simplify then scale (`e05`) | Scale-up only |
| Sharing | part:part share (`h01`, `h02`); part:whole share (`h05`, `h06`); total from one share (`h03`); total from difference (`h04`) | No (2/2/1/1) |

With the current pool, policy 3 is **honest but thin**. Many learners who
miss a single-variant structure would correctly see `noneRemaining`. Meeting
the pool minimums is a content task for a later sprint. No questions are
added here.

---

## 11. Open policy decisions requiring approval

| ID | Decision | Recommendation |
|---|---|---|
| **D-1** | Structure mapping for the 24 items (section 10.4), including merging simplify "plain" and "in context", merging notation `n04` and `n05`, and treating known-first vs known-second scale-up as one structure | Approve the mapping as shown, subject to educator review |
| **D-2** | Threshold parameters T1–T4 (3 structures, 1 typed, 2 sessions, 3 of the last 4) | Approve as the policy 3 defaults |
| **D-3** | Recovery rule after a failure: a typed correct answer, or 2 consecutive multiple-choice correct answers | Approve |
| **D-4** | Spacing unit: later session instance vs later calendar day | Session instance (simpler, testable offline) |
| **D-5** | Whether a presented-but-unanswered item counts as exposed (needs `item_presented`) | Yes, to close the look-up-and-return route |
| **D-6** | On a policy change: show the recalculated state plus a one-time notice, vs mapping a lost threshold to "Reassessment required" | Recalculated state plus notice |
| **D-7** | Legacy-bank role under policy 3: `practice_only` vs `retired`, and making `practice` optional in `Lesson.bind` | `practice_only` now. `retired` plus an optional `practice` block if C-6 is resolved negatively. |
| **D-8** | Ratio Foundations: stay excluded until the section 7.2 conditions hold; on re-entry, cap at 1 structure and never count it as typed | Approve |
| **D-9** | Replace fixed assessment sessions with the deterministic composer | Approve. Fixed sessions cannot offer recovery. |
| **D-10** | Pool minimums (≥ 3 structures, ≥ 3 variants each) as the gate for "reference implementation"; authored variants only vs educator-approved seeded templates | Authored variants first. Seeded templates only after a separate review. |
| **D-11** | Exposure-key semantics: a wording-only bump keeps the exposure key (still seen); a change of numbers or options gives a new key (fresh) | Approve |
| **D-12** | Learner-facing wording (section 9), including renaming "Threshold met" to "Threshold met for now" | Educator and linguistic review required |
| **D-13** | Whether history lines about excluded or retired answers are shown to learners, or only to parents and teachers | Show to learners, neutrally worded |
| **D-14** | Whether policy 1 (LC-1R) needs to be restored as a pure function purely for change notices (LC-1R was removed in LC-2) | Yes. Small and deterministic, and it lets the notice explain changes for any learner. |

---

## 12. Validation scenarios

### 12.1 How to read them

- **Notation:** ✓ correct, ✗ incorrect, (T) typed, (M) multiple choice.
  `S1`, `S2`… are session instances.
- **Structures** follow the section 10.4 mapping:
  - Simplifying: H = HCF divide, U = units then simplify, I = identify
    simplest.
  - Equivalent: Q = identify equivalent, SU = scale-up missing, SD =
    scale-down missing, ST = simplify then scale.
  - Sharing: PP = part:part share, PW = part:whole share, OS = total from
    one share, DF = total from difference.
  - Notation: O = order from counts, W = form part:whole, F = part:part →
    fraction, R = part:whole → part:part.
- **Policy 2 = LC-2 as shipped; policy 3 = this proposal.**

Every scenario becomes a golden fixture: a records JSON file plus the
expected states for each policy version (section 13).

### 12.2 Scenario summary

| # | Scenario | Objective | Policy 3 state | Availability |
|---|---|---|---|---|
| 1 | Succeeds first time | Sharing | Threshold met | n/a |
| 2 | Fails two early, recovers | Simplifying | Threshold met | n/a |
| 3 | Repeats memorised questions | Simplifying | Developing | `noneRemaining` |
| 4 | Uses a hint | Equivalent | Attempted | `availableNow` |
| 5 | Only one reasoning structure | Equivalent | Attempted | `availableNow` |
| 6 | Old bank answers | Sharing | Not assessed | `availableNow` |
| 7 | Returns after a policy change | Equivalent | Attempted, with notice | `availableNow` |
| 8 | Exhausts eligible questions | Notation | Developing | `noneRemaining` |

### 12.3 Scenario details

**1. Learner succeeds initially (sharing).**
- S1: `share_02` ✓(M, PP), `share_05` ✓(T, PW).
  - State: Attempted (2 structures). Availability `availableNow`.
- S2: `share_04` ✓(M, DF), `share_03` ✓(T, OS).
  - T1: 4 ≥ 3. T2: 2 typed. T3: S1 and S2. T4: 4 of the last 4.
  - State: **Threshold met**.

**2. Learner fails two early questions and later recovers (simplifying).**
- S1: `simplify_01` ✗(M, H), `simplify_04` ✗(M, U).
  - State: Attempted (2 structures, 0 demonstrated).
- S2: `simplify_06` ✓(M, I).
  - State: **Developing** (3 structures attempted, 1 demonstrated).
  - Availability `availableNow`: H has `simplify_02` and `simplify_03`, U
    has `simplify_05`.
- S3: `simplify_02` ✓(T, H) recovers H (typed). `simplify_05` ✓(T, U)
  recovers U (typed).
  - T1: 3. T2: 2 typed. T3: S2 and S3. T4: last 4 = ✗✓✓✓ = 3.
  - State: **Threshold met**.
- Policy 2, same records: H's group spent ✗ and U's group spent ✗, so it
  would be stuck at Developing forever. That is R-3.

**3. Learner repeats memorised questions (simplifying).**
- S1: `simplify_01` ✗(M, H). The explanation shows 2:3.
- S2: the learner reopens practice, and `simplify_01` is served as practice
  only, because no fresh H item was chosen. Answered ✓.
  - Not an opportunity: same exposure key, so not fresh. Stored as practice.
- S2: `simplify_03` ✓(T, H) is fresh, with different numbers but the same
  answer, 2:3.
  - Under policy 3 it counts and recovers H (typed).
  - Audit rule A5 flags the pair as a content defect, because the answer is
    memorisable. The pool fix is outside this task.
- After the pool fix, assume `simplify_03` has a different answer and is
  answered ✓. The result is the same, and nothing memorised was counted.
- Final state, if U and I are also attempted with `simplify_04` ✓ and
  `simplify_06` ✗ in S2:
  - Structures: H demonstrated, U demonstrated, I not demonstrated
    (`simplify_06` is I's only variant).
  - T1: 2 → not met. State: **Developing**. Availability `noneRemaining`:
    the I structure has no fresh variant, and nothing else can raise T1 to 3.
- This is exactly the case where the app must not say "keep practising".

**4. Learner uses a hint (equivalent).**
- Ratio Foundations: rung 2 ✓ with the hint revealed, rung 3 ✓ (scale-up).
  - Policy 3: both excluded (section 7).
  - Policy 2: both counted.
- Lesson S1: `equivalent_02` ✓(T, SU).
- Policy 3: **Attempted** (1 structure). Availability `availableNow`.
- Policy 2, same records: rung 2, rung 3 and `equivalent_02` give 3 groups,
  1 typed, so **Threshold met**. That is R-4 and R-5.
- If lesson practice ever adds hints, an answer with `assistance:
  hint_before_answer` is stored and shown. It is excluded from evidence, and
  the item counts as exposed.

**5. Equivalent-ratio tasks using only one reasoning structure.**
- S1: `equivalent_02` ✓(T, SU), `equivalent_06` ✓(M, SU).
- S2: `equivalent_03` ✓(T, SU).
- Ratio Foundations: r2 ✓ and r3up ✓, both excluded.
- Policy 3: 1 structure (SU) → **Attempted**, even though there are 3
  correct counted attempts. Availability `availableNow` (Q, SD, ST unseen).
- Policy 2: groups `missing_known_first` (`equivalent_02`; `equivalent_06`
  is a duplicate) and `missing_known_second` (`equivalent_03`), plus Ratio
  Foundations rungs 2 and 3, give 4 groups → **Threshold met** on one method.

**6. Learner has old bank answers (sharing).**
- Stored: LC-1 v1 records, 10 bank answers all ✓, plus 2 completed bank
  sessions.
- State by policy:
  - Policy 1 (LC-1R): Threshold met (≥ 5 distinct correct, 4 of the last 5).
  - Policy 2 (LC-2): Attempted (the bank is 1 group).
  - Policy 3: the bank is practice only, so **Not assessed**. Availability
    `availableNow`.
- History line: "10 earlier answers on practice questions are kept in your
  history. They don't count towards this objective."
- The recalculation notice (section 9.3) appears once, with "was Threshold
  met, now Not assessed yet". All 10 records stay byte-identical.

**7. Learner returns after a policy change (equivalent).**
- Stored under policy 2: Ratio Foundations r2 ✓, `equivalent_02` ✓(T),
  Ratio Foundations r3 ✓, so Threshold met under policy 2. The learner has
  `evidence_policy_seen {version: 2}`, or it is inferred.
- The learner opens Results under policy 3 and is recalculated to
  **Attempted** (1 structure).
- The state is not "Reassessment required" (D-6).
- A one-time notice reads: "Equivalent ratios: was Threshold met, now
  Started: not enough evidence yet". Then `evidence_policy_seen {version:
  3}` is appended. Availability `availableNow`.
- After S2 (`equivalent_01` ✓ M Q, `equivalent_04` ✓ M SD) and S3
  (`equivalent_05` ✓ T ST):
  - 4 structures (SU, Q, SD, ST), 2 typed, 3 sessions, last 4 all ✓.
  - State: **Threshold met**.

**8. Learner exhausts all eligible questions (notation).**
- S1:
  - `notation_01` ✓(M, O)
  - `notation_04` ✓(T, W)
  - `notation_03` ✗(M, F)
  - `notation_06` ✗(T, R)
  - State: Developing (4 structures, 2 demonstrated).
- S2: `notation_02` ✓(T, O), `notation_05` ✓(M, W).
  - These are fresh variants of structures that are already demonstrated.
- F and R have no remaining variants.
  - Reachability check: the best case is 2 demonstrated, below T1 = 3.
  - State: **Developing**. Availability **`noneRemaining`**.
  - Copy: "There are no new questions for this right now. Practice still
    helps, but it won't change this status until new questions are added."
- When a later pack adds a fresh F variant, availability becomes
  `availableNow`, with no record changes.
- If every item of every structure has been seen, the composer serves only
  practice-only items, labelled as such, and every unmet objective shows
  `noneRemaining`.

---

## 13. Migration and test strategy

### 13.1 Migration

- **No storage migration.** Policy 3 is a new pure evaluator, shipped beside
  policies 1 and 2.
- New fields are written only from the release onwards. Old records use the
  read-time inferences in section 6.3, which are never written back.

### 13.2 Implementation phases (each its own approved brief and commit)

1. Structure registry plus item tags (`structureId`, `representation`,
   `contextTag`, generated `exposureKey`) and audit rules A1–A8. Content
   metadata only; no behaviour change. The A5 and A6 failures are fixed in
   this phase (R-1, R-7).
2. Policy 3 evaluator, plus policies 1 and 2 retained, plus the golden
   fixtures from section 12, plus the reachability check.
3. Recording: `sessionInstanceId`, `assistance`, `exposureKey`,
   `item_presented`, `evidence_policy_seen`.
4. Session composer (D-9), with the legacy-bank `practice_only` role.
5. Results UI: states, availability lines, history lines, the recalculation
   notice, and accessibility semantics.
6. Ratio Foundations exclusion flag in the pack (`status: excluded`). Ratio
   Foundations re-entry is a separate future brief.

### 13.3 Tests

| Test | What it checks |
|---|---|
| Golden scenarios | The 8 scenarios × policies 1/2/3, as record fixtures plus expected state and availability |
| Determinism | Evaluating twice, or on a reloaded store, gives identical results. The composer returns the same ids for the same inputs. |
| Append safety | Appending ineligible records (practice only, assisted, repeated, excluded source) never changes any objective's state. Appending never shrinks the store. |
| Isolation | Records for one objective never change another's state |
| Compatibility | LC-1 (v1), LC-1R (v2 content) and LC-2 record fixtures load. Their counts and history lines render. Stored bytes are unchanged after a session. |
| Reachability | Constructed pools where `noneRemaining` must and must not be returned |
| Copy | No status string contains "mastered", "complete", "passed" or "certified". `noneRemaining` never shows "keep practising". |
| Notice | Shown once per policy version, only when a state differs. Screen-reader announcement and focus order are checked. |

---

## 14. What this proposal does not do

- It changes no code, content or records.
- It adds no new questions and changes no Ratio Foundations storage.
- It does not resolve C-6. It only defines how bank evidence is shown once
  excluded.
- It does not approve any educational content, threshold or wording.

---

## 15. Amendments

Sections 1 to 14 are unchanged above. Amendments are recorded here, never
by rewriting the original text.

### A-1 (LC-2R.C, 2026-12-01): composer, answer order and typed input

Engineering authorisation only (LC-2R.C brief). Educational review is still
required. Details and evidence: `LC2RC_EDUCATIONAL_CORRECTIONS.md`.

1. **Section 10.3, recovery format (F-1).** For every structure needing
   recovery, in every slot, the composer prefers a fresh typed item. It uses
   a multiple-choice item only when that structure has no fresh typed item
   left (or none whose answer differs from the session's other answers,
   A8). Outside recovery, the "1 multiple-choice and 1 typed per objective"
   preference is unchanged. Thresholds T1 to T4, spacing, D-3 and the
   priority order are unchanged.
2. **Answer order (C-2).** A pack may declare
   `optionOrder: {method: "seeded_shuffle_v1", salt}`. Options are then
   shown in a fixed per-item order derived from the salt, the item id and
   its exposure key. The authored order stays the data of record. The
   exposure key (D-11) already ignores option order, so identities,
   exposures and records are unaffected.
3. **Typed input contract 2 (C-4).**
   - Any readable number is a marked, recorded answer: correct only if its
     value equals the answer. This includes decimals, fractions, mixed
     numbers, negatives, zero, and thousands commas.
   - Only empty input, unreadable input and a unit the item does not accept
     are explained without marking.
   - A ratio with a zero, negative or non-whole part is marked incorrect.
   - New records carry `inputContractVersion: 2` and an optional `detail`.
     Older records have neither and are read unchanged.
   - This changes marking only, never the evidence rules.
