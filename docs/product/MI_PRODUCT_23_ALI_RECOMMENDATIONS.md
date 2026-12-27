# MI-PRODUCT-23 — Evidence-based ALI learning recommendations

24 December 2026. Base: `feature/math-intelligence-v2` @ `08aa19deab10af3f70942fe0fdb710e0a2c992d0` (post-merge CI run 51527729232 passed). Local branch `feature/mi-product-23-ali-recommendations`, not pushed.

**Educational approval: NO-GO. Public release: NO-GO.** This connects existing practice evidence to existing Topic Drills. It adds no curriculum, approval, model or readiness claim.

## 1. Phase 1 audit (what existed at 08aa19d)

| Area | Finding |
|---|---|
| "Existing ALI intelligence engine" | **None in the learner app.** `CanonicalLearnerState` explicitly has no ALI/mastery field. The only deterministic recommendation logic was the developer-only Parent Intelligence (`lib/dev/parent_intelligence/parent_support.dart`, synthetic profiles, gated off) and the parent-facing `ParentReportService.drillSuggestions` (incorrect-count ranking over unscoped history). This milestone adds a small rules module in the same deterministic, explain-every-outcome style. It does not build an AI engine |
| "Professional Readiness" experience | **Does not exist** in the codebase. The recommendation is placed on the practice results (summary) screen, the other location the brief allows |
| Practice evidence | `SessionHistoryService`: one global list (max 20) of completed sessions with stage, optional `sessionId` and `learnerScopeId`. Per answer: question text, options, correct index, selected index, raw skill label, explanation. **No question id, no curriculum topic id, no difficulty, no timing** |
| Topic/objective identifiers | Pack rows carry `topicId` (curriculum manifest tag); practice already held them in `_topicIdsByQuestionId` (display only). No objective-level ids in the main packs. All 77 manifest records have **empty `prerequisites`** |
| Launchable activities | Topic Drill via `PracticeAvailabilityResolver.resolveTopicDrill(stage, topicId)` (manifest-gated, exact tag). Structured lessons: none reachable in production (`enabledLessons=[]`, approvals empty) |
| Learner ownership | `LearnerScopeId` (`device-guest`, `learner:<id>`, account scope). History records carry it since MI-PRODUCT-14; legacy records don't |
| Progress / resume | Continue Learning checkpoint per scope (exact question ids, selections). Completed sessions recorded through `_finishSession` |
| GCSE Foundation/Higher | Both use the same KS4 pool (MI-PRODUCT-21 D-4). Eight KS4 topic drills are available. **No tier, grade or readiness data exists**, so none is used or shown |
| Goal / exam date | Onboarding `goal` is one app-wide string, not per learner; no exam date is recorded. **Not used** |

## 2. What was implemented

1. **Evidence capture.** `SessionQuestionResult` gains optional `questionId` and `topicId`, append-only. New answers (live and resumed) record the pack question id and its exact `topicId` tag. Legacy records decode unchanged, with `null`.
2. **Scoped read.** `SessionHistoryService.loadForLearnerScope(scope)` returns only that learner's sessions. Legacy unscoped records are excluded, not attributed.
3. **Rules module.** `lib/services/ali_learning_recommendation.dart` contains pure `recommendAliNextStep` plus `AliLearningRecommendationService` wiring (see §3).
4. **Summary card.** "Suggested next step" appears on the practice summary with heading, reason, optional repeated-mistake note, action button and an evidence-basis line. Nothing is shown while it loads or on error (fail closed).
5. **Launch.** The action calls `context.go('/practice', extra: {topicId, stage, autoStartTopicDrill: true, nonce})`. The new `PracticeScreen.autoStartTopicDrill` starts that exact Topic Drill immediately. If content is missing, the existing unavailable view is shown and no session starts.
6. **Loop.** The drill's answers are recorded through the unchanged completion path. The next summary recomputes from the new evidence.
7. **Copy.** Ten `aliRecommendation*` strings in UK English in `app_en.arb`. The copy never mentions AI, mastery, grades or readiness.

## 3. Recommendation rules (deterministic)

| Order | Rule | Evidence used | Action |
|---|---|---|---|
| 1 | **Practise a topic.** Per (stage, topic), the learner's latest 10 tagged answers. Flag when ≥ 3 answered and correct/answered < 70%. Rank: mistakes in ≥ 2 sessions or the same question missed twice → lowest accuracy → most answers → most recent → stage/topic id. First candidate with an available drill wins | Correctness, topic, stage, session, question id, completion | "Start *Topic* practice" |
| 2 | **Not enough evidence.** No topic flagged and < 3 tagged answers in total | Answer count | None |
| 3 | **Try a new topic.** First manifest topic at the current stage with an available drill and no recorded answers | Topics practised; manifest order | "Start *Topic* practice" |
| 4 | **On track.** Otherwise | — | None |

Deliberately unused: difficulty (uncalibrated), timing (not recorded), goal (app-wide), exam date (absent), untagged answers (never guessed). Thresholds are named constants in `AliRecommendationPolicy`.

## 4. Evidence-to-activity mapping (en-GB packs, manifest @ 08aa19d)

A recommendation can target a (stage, topic) only where the Topic Drill is available **and** answers carry that tag.

| Stage | Recommendable Topic Drills (tagged rows) | Not recommendable |
|---|---|---|
| KS2 | fractions (3,221; all `fractions_of_amount`), decimals (15), percentages (15) | 8 topics drill-unavailable. **6,779 untagged rows** (addition/subtraction 3,342, ×/÷ 3,437): Quick Start answers on these can never inform a recommendation |
| KS3 | number_place_value (1,793), fractions (18), decimals (16), percentages (20), ratio_proportion (1,748), algebra (4,921) | geometry, statistics, calculus, trigonometry, mixed review unavailable; 1,526 untagged `fractions_decimals_percent` rows |
| KS4 | number_place_value (1,089), fractions (647), decimals (15), percentages (126), ratio_proportion (667), algebra (11,124), geometry_measures (1,512), statistics_probability (2,744) | calculus, trigonometry, mixed review; 538 untagged percentage rows |
| KS5 | statistics_probability (776), calculus (6,854), trigonometry (494) | 8 topics; 863 untagged mechanics rows |

GCSE note: KS4 recommendations name a topic only. They make no Foundation/Higher, grade or readiness claim.

## 5. Remaining curriculum and product gaps (not addressed here)

1. **Topic-level only.** Packs have no objective ids, so a recommendation cannot say "common denominators" (the brief's example); it says "Fractions". Objective tagging needs the MI-CURR registry mapping plus review.
2. **No prerequisites.** All manifest `prerequisites` are empty, so no "go back to an earlier skill" routing is possible.
3. **Untagged evidence.** KS2 add/sub and ×/÷, KS3 FDP, KS4 percentage and KS5 mechanics rows (§4) need a reviewed retag before their answers can count.
4. **Thin drills.** KS3 fractions (18 rows), KS2/KS3 decimals and percentages (15–20 rows): a 10-question drill repeats items quickly.
5. **No explanations** for ~20k KS2/KS3 items (MI-PRODUCT-21). A recommended drill still gives no worked feedback on wrong answers.
6. **Lessons.** No approved lesson exists to recommend; lessons stay gated.
7. **Rest of the app.** Journey, Home totals and Family screens still read unscoped history (MI-PRODUCT-21 D-5). This milestone fixes scoping for recommendations only.
8. **Pre-existing summary issues** seen in host captures:
   - "Great work!" is shown even at 0%.
   - At 200% text the 44 pt "*N*% accuracy" headline breaks mid-word.
   - Not changed here (out of scope).
9. **Localisation.** Ten new English keys are untranslated in all other locales, adding to the existing Swiss backlog; no unapproved translations were created.
10. **Device.** Not tested on Pixel (restriction). Codex owns device acceptance.
