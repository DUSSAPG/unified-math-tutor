# MI-PARENT-05 — Parent Maths Help

Development-only, original coaching candidates. **Educational acceptance: NO-GO. Public release: NO-GO.** Mathematical checks are not educator approval or evidence of a child's ability.

## Baseline and duplication audit

Remote `feature/math-intelligence-v2` was read with `git ls-remote` and remains `fc4eb963097d8b2a8cf01953b0d9f4db052f0f31`. The protected local branch remains at `5f49c50d97c035bafa04aacbb13f9a81f0c1cb45`, with its 24 existing uncommitted files. Its WIP backup is clean at `4f7d9f45d103a307ce08bd050eefac409b0a973d`. Neither was edited or reset.

PR #16 was inspected read-only: head `6cf66749b4a52b562f82674f94ba9231e9c512a7`, a separate product/resume/Back-navigation line. Its common ancestor with the parent pilot is the accepted `fc4eb963` development merge. The owner says the PR remains unmerged pending independent approval; its commits are not treated as target-branch content, used as this base, cherry-picked, or modified.

| Existing milestone | Evidence inspected | Reuse / disposition |
|---|---|---|
| MI-PARENT-01 | WSL inventory/blueprint at `ef81b4f9b86405c910ed802d0fc82c29ab44ff46`; WSL successor `e1eb6ac98e9df2c8492b3149ae6f2baccb725e6f` | Original product concepts; all three private parent books remain ineligible. No extraction or source text used |
| MI-PARENT-02 | `3e91aa1f5726652809c8251b371c51018327660a`, implementation and host reports | Existing dashboard, scoped progress reader/controller, five generic coaching cards and five activities, PIN/role gates, route and card patterns retained |
| MI-PARENT-03 | `95351236912e9f6744ca9a7eaeb6cb71a9f58465`, readiness/plan | Existing developer identity and synthetic lab guards retained; no Android or packaging changes |
| MI-PARENT-04 | `0dbbc3b703c1661316a941fec0f5034945d09a60`, blocked preflight report | No runtime acceptance inferred; NCLEX private-data fingerprint blocker remains unresolved |
| MI-PARENT-04R / prior MI-PARENT-05 | Relevant worktrees, local/ref histories and parent deliverables inspected | No equivalent implementation found in those inspected sources; no claim about uninspected external work |

New isolated worktree: `<user-home>/.codex/worktrees/mi-parent-05/unified_math_tutor`, branch `codex/mi-parent-05-maths-help`, base **`0dbbc3b703c1661316a941fec0f5034945d09a60`**. This deliberately extends the existing **unmerged parent pilot**, not PR #16 or an assumed merged parent feature. Eventual development-line integration must review these dependencies separately.

## Existing workspace extension

The existing `/dev/parent-intelligence` workspace gains one **Maths Help** area. There is no second dashboard or new route. The original three areas and their generic cards remain unchanged. The new topic-specific activities are original bounded contexts tied to their worked examples, not additional assessment packs.

Choose a topic, then expand:

1. Understand This Topic.
2. Worked Example.
3. How to Explain It.
4. Questions to Ask.
5. Common Mistakes.
6. Try It Together.
7. Parent Refresher.

Prerequisites, proposed audience, provenance and pending-review notices accompany the guide. Each topic has one explanation/example/refresher/activity, three coaching prompts and two misconception contrasts. Misconceptions are conditional discussion points, not diagnoses. Activities permit pausing/skipping/stopping and have no answer submission, score or completion action.

Guide choice and expansion state survive ordinary scrolling in the lazy parent list, including 320-pixel width at 200% text. The workspace owns the selected guide ID; the panel is kept alive while scrolling. Explicit learner changes, account/lifecycle changes and the existing controller boundaries clear learner-specific context. Back/Close use the existing workspace navigation.

## Versioned contract

`ParentMathsHelp` in `lib/dev/parent_intelligence/parent_maths_help.dart` is the strict, immutable JSON-serializable authoring contract. `parent_maths_help_catalog.dart` contains the five original records; `parent_maths_help_view.dart` renders them. This is not a general mathematics generator or an approval register.

| Field | V1 rule |
|---|---|
| `schemaVersion` | Exactly `mi-parent-help/v1`; unknown versions refused |
| `id` | `MI.PARENT05.<CANONICAL_TOPIC_ID_UPPERCASE>.V1`; unique across the five-topic pilot |
| `topicId`, `stageId` | Existing canonical topic/stage IDs; fixed **proposed** pilot audience pairs below, not approved objective bindings |
| `title`, `explanation`, `refresher` | Nonempty bounded original text |
| `howToExplain`, `coaching`, `misconceptions`, `prerequisites` | Bounded nonempty text lists; at least three distinct coaching prompts and two misconception indicators |
| `homeActivity` | Exactly materials, steps, prompt and boundary; ordinary household materials and optional exploration |
| `example` | Exactly kind, bounded positive integer values and claimed intermediate/results; five allowlisted mathematical families |
| `provenance` | Original authored; MI-PARENT-05 reference; no private book text included |
| `verification` | Method must match recomputed example; scope is `worked_example_only`; geometry must retain its distinct arithmetic-only/review-pending status |
| `educatorReview`, `stageReview` | Exactly `pending` in V1; inserting approval is rejected |
| `distribution`, `objectiveIds` | `development_only`; objective list must be empty |

Unknown/missing fields, duplicate identities, mismatched topic/family/stage, invalid numerical parameters, false intermediate/results and unsupported approval/verification claims fail closed. Validated nested data is immutable, including aliases returned by serialization. Problem text, mathematical reasoning steps and answer display are derived from validated numerical fields; free-text overrides of those calculations are not accepted. Human explanation/progression quality is not machine-certified.

## Pilot mathematics and review boundaries

| Guide / proposed audience | Worked example / result | Numerical evidence | Review state |
|---|---|---|---|
| Fractions / KS2 | 3/4 of 12 counters = 9 | Existing ExactFraction equivalence plus equal-group calculation; independent allocation count in tests | Existing-helper-backed exact checks passed; teaching/stage review pending |
| Percentages / KS2 | 25% of 80 counters = 20 | Existing ExactFraction and integer cross-product; independent quarter-count test | Existing-helper-backed exact checks passed; teaching/stage review pending |
| Ratio and proportion / KS3 | Share 30 in ratio 2:3 → 12 and 18 | Existing simplestRatio helper plus total/unit checks; independent exhaustive split enumeration | Existing-helper-backed exact checks passed; teaching/stage review pending |
| Introductory algebra / KS3 | 3x + 4 = 19 → x = 5 | Existing AlgebraForm exact solution and separate substitution; independent bounded solution enumeration | Existing-helper-backed exact checks passed; teaching/stage review pending |
| Geometry and measurement / KS3 | 6 cm × 4 cm rectangle: area 24 cm², perimeter 20 cm | New bounded unit-grid/boundary counts, independently cross-checked in tests | `independent_arithmetic_only_review_pending`: numerical checks pass; **mathematical/geometry review still required** |

These are five bounded refreshers, not complete Fractions/Percentages/Ratio/Algebra/Geometry coverage. KS labels are proposed parent-refresher audiences with stage suitability pending; there are no invented curriculum objective IDs or educator approvals. Geometry is explicitly a rectangle-area/perimeter refresher. Supplementary misconception/activity facts are checked separately: eighths versus quarters of equal wholes, two quarters = 50%, ratio part-to-whole, the x=2 counterexample to combining 3x+4 as 7x, and the 7×3 versus 6×4 equal-perimeter contrast.

The four existing-helper-backed results do not approve all explanation text, coaching effectiveness, activity design, prerequisites or stage alignment. None is learner-validated. Common elementary ideas are not claimed globally novel: the wording/scenarios were authored here without reading or paraphrasing private book passages. Universal originality screening against unavailable books is not claimed.

## Read-only progress connection

`ParentProgressSnapshot.topicStages` is an additive, transient projection, not a new stored learner record. The existing reader/controller still validates scoped evidence and removes conflicting records from the projection without repairing storage.

A guide link requires all of:

- Explicit selected learner and matching evidence scope under `lesson_evidence_v1_learner:<id>`.
- A valid existing answer/completion record, not merely a presented/unanswered question or an unfinished checkpoint.
- A lesson ID present in the existing catalog with a successfully bound current lesson.
- Matching current contentVersion, canonical topic ID and stage from that catalog.
- A guide with the same topic and proposed stage.

The button says **Optional refresher**. It does not say a child is weak, needs that guide, has mastered the topic, or completed a curriculum objective. Historical/unknown/mismatched records create no guide association; existing historical count behaviour remains unchanged. Fractions/percentages may still be browsed manually without matching lesson evidence. A geometry-topic link is not a claim that a rectangle refresher teaches a recorded coordinates lesson.

No learner attempts, saved answers, checkpoints, completion percentages, progress writes or migrations are added. Existing unowned device-wide history remains excluded; broader legacy-history ownership is not solved by this feature. Pending/failing/stale A→B→A responses cannot restore an old owner's guide links. Generic browsing is separate from selecting learner evidence.

## Access, production isolation and future integration

The inherited gate remains **debug + exact ENV=dev + explicit MI_PARENT_PILOT=true**. Existing Parent/Teacher role, tools switch and local PIN checks remain. The help view also refuses direct construction outside those boundaries. Normal production/UAT entry points do not gain a guide route or activate content. No flags, Android identities, pubspec files or packages were changed.

A local role/PIN is not authenticated parental identity or legal parent-child ownership. No conversational AI, authentication service or payment functionality is introduced. English draft content is intentionally labelled; no localization or educator approval is implied.

The parent branch does not contain PR #16's later resume/Back changes. Compatibility evidence therefore consists of the inherited baseline resume suite and byte-identical preservation of checkpoints, including extra checked-answer metadata, during parent browsing. Full combined integration with PR #16 must be tested only after independent approval. No Pixel/Lenovo, APK, private research book processing or production store was accessed.

Exact implementation commit, observed test counts, preservation results and host screenshots are pinned in `docs/qa/MI_PARENT_05_HOST_ACCEPTANCE.md`. Device accessibility/TalkBack, secure storage, real parent identity, educator decisions and development-line integration remain outstanding. Educational acceptance and public release remain **NO-GO**.
