# MI-PARENT-06 — Evidence-based personalised parent maths support

Host engineering candidate only. **Educational acceptance: NO-GO. Public release: NO-GO.** This extends the existing developer Parent Intelligence workspace and five MI-PARENT-05 guides; it creates no second dashboard, route, tutor integration or educational approval.

## Baseline and audit

Isolated worktree: `<user-home>/.codex/worktrees/mi-parent-06/unified_math_tutor`; branch `codex/mi-parent-06-evidence-support`. Base: **`5c9c2c1`**, the clean MI-PARENT-05 report commit, including implementation **`9d60984ec5694032948d0b2a9b323c1e95bfb1b4`**. The accepted report records 6,025 full tests, eight existing skips, 94 enabled parent checks and clean analysis. Those deliverables, source and actual branch were inspected. This milestone tests their inherited behaviour again on the new branch.

The local history/branch/file audit found no MI-PARENT-06 implementation. MI-PARENT-05's `topicStages` provided optional links from answered/completed lesson records, but did not prioritise unfinished practice or model evidence freshness/ambiguity. This work reuses that projection/controller and existing guide view. It does not regenerate or duplicate the guides.

PR #16's reported/local commit `6cf66749b4a52b562f82674f94ba9231e9c512a7` remains a separate product line. It is not this base and no merge is assumed. Independent approval remains outstanding as supplied by the owner; this milestone performs no remote PR update or merge-status assertion. No PR #16 commit is cherry-picked, modified, pushed or merged.

The protected checkout starts at `5f49c50d97c035bafa04aacbb13f9a81f0c1cb45` with 24 existing uncommitted files. Their paths/hashes and status, plus the clean WIP backup at `4f7d9f45d103a307ce08bd050eefac409b0a973d`, are sealed before work and compared after acceptance. The original parent worktree stays clean. Final verification and exact local commits are in the host report.

## Evidence inventory and safe access

| Existing source | Supported read-only path | Limitation |
|---|---|---|
| `continue_learning_checkpoint_v1_learner:<id>` | Decode without service init; verify owner, schema, timestamps, step/payload shape, unique saved IDs, current stage pack, canonical topic tags and answer-index bounds | One checkpoint per scope; unfiltered/unknown coordinates cannot identify a guide; `contentVersion` is a stage coordinate, not a semantic content hash |
| `lesson_evidence_v1_learner:<id>` | Current-version `practice_session_completed` with real session ID, explicit scope, dated valid counts and current lesson-catalogue topic/stage | Historical records without IDs/dates/current versions cannot supply a recommendation |
| General Practice history | None for completed-topic matching | No safe durable completed-session topic/stage association established here |
| Device-wide Cheat Sheet / old history | Excluded | No ownership can be inferred or migrated from it |

The parent reader snapshots only the selected scope's raw checkpoint/list before asynchronous content reads. It never initialises `ContinueLearningService`, attempts a restore, increments resume counts, quarantines a learner record, writes an answer or creates a completion. Current pack loading may maintain its existing in-memory content diagnostics; it does not change learner persistence. References excluded by the existing pack loader's diagnostics cannot become active support. The generation-based controller still clears synchronously and discards late A→B→A replies.

## Versioned deterministic projection

`ParentSupportRecommendation` is an immutable transient model with schema **`mi-parent-support/v1`**. It carries selected learner ID, evidence source/session ID, exact stage/topic IDs, optional UTC evidence timestamp, evidence state, optional matched guide ID, explanation and explicit draft/review states. Its serialization is immutable and contains no raw saved answers, restoration payload, ability/diagnosis/mastery score or exam-readiness judgement. It is not persisted or accepted as a new progress wire format.

States: `active`, `completed`, `stale`, `ambiguous`, `unavailable`, plus explicit `missing` and `unsupported`. Content is `development_only_original_draft`; educator/stage review remain `pending`. Geometry retains arithmetic-only checks and broader mathematical review pending. Existing worked-example checks do not approve teaching quality.

Selection rules:

1. Only known lab fixture IDs `parent03_ada`/`parent03_ben` or exact `synthetic-…` developer IDs can receive personalised support. A synthetic-looking name is insufficient. This convention is not authentication.
2. Prefer a valid unfinished checkpoint (`currentStep < totalSteps`) with exact canonical topic/stage and resolvable saved question IDs. Every selected row must agree on stage/topic and valid answer shape; no display-name matching or cross-stage substitution.
3. Otherwise consider the latest dated valid completed **lesson** practice; bind the recorded content version to the successfully loaded current lesson catalogue. Do not infer General Practice completion topics.
4. Exact replay duplicates collapse. Conflicting same-session records and equal-latest timestamps remain ambiguous. An unreadable, cross-profile, undated or invalid completion prevents guessing whether an older completion is latest. Invalid checkpoints fail closed without repair. Unsupported current evidence never causes a similarly named guide substitution.
5. Evidence older than **30 days** is stale; exactly 30 days remains within the engineering window. Future timestamps and impossible calendar/time values refuse. This window is an explicit product policy, not a validated educational measure. A stale unfinished session may fall back to fresh completed practice. A valid fresh topic without a compatible guide shows unsupported rather than selecting an older convenient topic.
6. No candidate is combined across stages. Missing/ambiguous/stale/unavailable data selects no personalised guide. A manual guide remains explicitly browsing.

An injected clock makes the matcher and source tests reproducible. Scores/correctness are validated only for record integrity and never used to diagnose a learner or infer which guide they “need”.

## Supported associations

The existing guide catalogue has five exact proposed pairs: **fractions/KS2**, **percentages/KS2**, **ratio_proportion/KS3**, **algebra/KS3**, **geometry_measures/KS3**. No aliases, display-name equivalence, objective inference or KS4/KS5 transfer is added.

The lesson index currently associates ratio foundations, linear equations and coordinates/translation with KS3 ratio, algebra and geometry respectively. The reader requires the actual loaded content version (ratio is currently 6, not an assumed 1). Matching is at coarse topic/stage level only: the rectangle measurement refresher does not claim to teach a coordinates lesson or cover its objectives. Current packs independently determine which active-session pairs have actual content; a pure-model test is not proof every pair is currently playable in every pack.

## Existing parent experience

The existing progress area gains one support card with **What Your Child Is Learning**, **Why This Topic Is Shown**, **How You Can Help Today**, **Open Parent Maths Guide**, **Suggested Coaching Question** and an expandable **Optional Home Maths Activity**. Coaching/activity wording is reused from the matched MI-PARENT-05 guide. Opening uses the existing Maths Help area; Back/Close return through the inherited workspace navigation. No question is generated or submitted from the card.

Clear no-guide messages cover missing, unsupported, stale, ambiguous and unavailable evidence. Dates/states and the recommendation basis are visible. Manual Maths Help and existing optional historical record links remain labelled as browsing/refreshers, not current need. Learner selection, account/lifecycle changes and selected-profile removal clear learner-specific context. Direct construction obeys the same role/tools/PIN/build boundaries.

Fresh **dedicated synthetic lab stores only** now seed the existing fixture counts against the actual current lesson version and real ratio pack IDs. This is fixture creation, not parent evidence access. Existing ready stores are never reseeded, upgraded or rewritten; their old incompatible evidence remains a truthful unsupported/no-guide state. A coarse host clock can produce tied Ada completions, which remain ambiguous. Ben's fresh valid unfinished fixture demonstrates the active path without inventing an order.

## Ownership, isolation and remaining limits

The inherited gate is **debug + exact `ENV=dev` + explicit `MI_PARENT_PILOT=true`**, with existing Parent/Teacher role, tools switch and local PIN. The isolated Android lab retains its separate opt-in/native package checks. No build gate, dependency, authentication, billing, question bank, production route or tutor engine is changed.

Local role/PIN and synthetic-ID conventions do not establish verified parental ownership. Real-family personalised support is unavailable. Host persistence tests use actual existing writer APIs and current bundled assets with synthetic records over a mocked preferences backend. Cold restart means preference/cache reinitialisation and projection recreation, not device process-death acceptance. No APK, Pixel, Lenovo, installation, production family, push, merge or deployment is involved.

Source rights and educator acceptance remain separate. No textbook ingestion or educational-approval claim occurs. **GO** is limited to the host developer engineering candidate after the recorded checks. Educational acceptance and public release remain **NO-GO**.

## Verified source and host outcome

Implementation: `8de792fd115db2780d67097a758eb919f41c1a4a`; branch `codex/mi-parent-06-evidence-support`. Analyzer clean; 188 enabled parent checks, 154 practice/progress checks, 6 production + 6 UAT gate checks and 22 isolated-lab checks passed. Full suite: **6,051 passed / eight existing skips / zero failures**. All eight source/test hashes and the protected checkout/WIP preservation checks match. Exact commands, limitations and evidence seal are in `docs/qa/MI_PARENT_06_HOST_ACCEPTANCE.md`. Host engineering: **PASS**; educational acceptance and public release: **NO-GO**.
