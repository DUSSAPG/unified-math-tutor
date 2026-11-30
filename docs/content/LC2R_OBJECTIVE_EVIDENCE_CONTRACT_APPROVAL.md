# LC-2R: Objective Evidence Contract — approval record

This record sits beside the proposal
[LC2R_OBJECTIVE_EVIDENCE_CONTRACT.md](LC2R_OBJECTIVE_EVIDENCE_CONTRACT.md).
The proposal text is **not** edited. Any wording in it that says
"proposal" or "requires approval" is kept on purpose, as the record of
what was proposed.

## Scope of this approval

| Approval | Status |
|---|---|
| Engineering approval for implementation (LC-2R.A brief) | **Granted** for D-1 to D-14 as recommended in proposal section 11 |
| Educational acceptance | **NO-GO**: not granted |
| Linguistic approval (any locale) | **Not granted**. Swiss drafts stay PENDING LINGUISTIC REVIEW |
| Public release | **NO-GO** |

This record does not show any review by an educator, linguist or native
speaker. None has taken place.

## Decisions

| ID | Decision (as recommended in proposal section 11) | Engineering | Outstanding review |
|---|---|---|---|
| D-1 | Structure mapping for the 24 items (15 structures) | Approved for implementation | **Pending educational review**: the mapping is provisional until an educator confirms it |
| D-2 | Thresholds T1–T4: 3 structures, 1 typed, 2 sessions, 3 of the last 4 | Approved | Covered by educational acceptance (NO-GO) |
| D-3 | Recovery: a typed correct answer, or 2 consecutive multiple-choice correct answers | Approved | — |
| D-4 | Spacing unit is the session instance | Approved | — |
| D-5 | A presented-but-unanswered item counts as exposed | Approved | — |
| D-6 | Recalculated state plus a one-time notice, never "Check again" for a policy change | Approved | — |
| D-7 | Legacy bank is `practice_only` now. `retired` only if C-6 is resolved negatively | Approved | C-6 still open |
| D-8 | Ratio Foundations stays excluded until the conditions in proposal section 7.2 hold | Approved | Re-entry needs its own approval |
| D-9 | A deterministic composer replaces fixed assessment sessions | Approved | — |
| D-10 | Pool minimums as the gate for "reference implementation". Authored variants first | Approved as the gate | **Not met.** See LC-2R.B |
| D-11 | A wording-only change keeps the exposure key; new numbers or options give a new key | Approved | — |
| D-12 | Learner-facing wording (proposal section 9) | Implemented as en-GB source copy plus Swiss drafts | **Pending educational and linguistic review** |
| D-13 | History lines are shown to learners, neutrally worded | Approved | Wording is part of D-12 |
| D-14 | Policy 1 is restored as a pure function for change notices | Approved | — |

## Conditions attached to this approval

- No new questions and no change to lesson mathematics. The pack gains
  metadata only: structure, representation, context tag, exposure key
  and status.
- No Swiss string may be marked approved. Every draft added under LC-2R.A
  carries the PENDING LINGUISTIC REVIEW marker.
- Implementation detail and test results are in
  [LC2RA_EVIDENCE_ENGINE_IMPLEMENTATION.md](LC2RA_EVIDENCE_ENGINE_IMPLEMENTATION.md).
