# MI-PRODUCT-23A — Focused product hardening

24 December 2026. Branch `feature/mi-product-23a-hardening` off the MI-PRODUCT-23 candidate `8c787ad` (base `08aa19d`). Local only: no push, merge, APK or Pixel.

## Integration-readiness decision

**Code: technically ready for review as a PR into `feature/math-intelligence-v2`.** All host checks pass.

**Production release: BLOCKED** by the Swiss localisation gate, which already failed at `08aa19d` (see §4). Educational approval and public release remain **NO-GO**. Device acceptance is **NOT TESTED** (Codex owns device work).

## 1. "Great work!" at 0%

The summary showed one fixed line, "Great work! Keep practising to improve your score.", at any score. It now picks one of three bands (`practiceSummaryBand`):

| Band | Rule | Copy (en-GB) |
|---|---|---|
| low | correct < half of answered, including 0% | "Not quite this time. Every question you try helps, so have another go." *(new)* |
| partial | half or more, not all (also 0 questions) | existing key and its existing translations, unchanged |
| full | every answer correct | "Great work! You got every question right." *(new)* |

The confetti was already suppressed at 0 correct; that is unchanged.

## 2. Headline breaking mid-word at 200%

The 44 pt "*N*% accuracy" headline is now one line inside `FittedBox(scaleDown)`. It shrinks only when it would not fit the width, and it is never clipped or broken. The journey layout matrix (light/dark × 100%/200% × portrait/landscape) asserts `didExceedMaxLines == false` and that the headline fits the screen width.

## 3. Cross-learner history audit (Home, Journey, Family)

| Surface | Reads | Finding | Action |
|---|---|---|---|
| Home | Continue Learning (per-scope key), streak, mascot fuel, greeting | No practice-history read; resume preview matches `learnerScopeId` | None |
| Journey (This week, Achievements, Daily goal) | `SessionHistoryService.load()` unfiltered | **Confirmed**: learner B saw A's activity | **Fixed** |
| Family › Progress snapshot (recent topics, areas to revisit) | unfiltered | **Confirmed** | **Fixed** |
| Family › What your child is learning | unfiltered | **Confirmed** | **Fixed** |
| Parent cheat sheet + PDF export (PIN-gated parent tool) | unfiltered | **Confirmed** (all learners mixed, unlabelled) | **Fixed**: now the active learner only |
| `CanonicalLearnerState` evidence counts | unfiltered | Latent: no UI consumer | Recorded, not changed |
| Streak (Home, Journey), mascot fuel / daily mission (Home) | one device-wide counter | **Confirmed shared across learners**, but no record of who earned them | **Not changed: owner decision** (scoping would reset everyone or guess ownership) |
| Interactive lab completions (Family snapshot) | keyed per active learner | Already scoped | None |

**Fix.** The new `loadCurrentLearnerSessionHistory()` returns only records whose `learnerScopeId` equals `ContinueLearningService.currentLearnerScopeId`, the scope practice records are written with. It returns nothing before the scope is resolved (fails closed). Journey also re-reads when the learner changes.

**Legacy records** (no `learnerScopeId`, written before MI-PRODUCT-14) are not deleted, reassigned or shown to anyone. A device that only has legacy history will show empty Journey and Family history until new practice is recorded.

**Proof.** `test/mi_product23a_hardening_test.dart` seeds learner A, learner B and a legacy record, then checks all four surfaces show A only, and that Journey follows a switch to B. **Negative control:** with the four screens reverted to `8c787ad`, all four screen tests fail (`logs/negative_control_unscoped_screens.txt`).

## 4. Swiss localisation gate (`scripts/check_enabled_l10n.py`, env=prod)

The gate fails for **two independent reasons**, both present at the merged baseline:

| | 08aa19d (baseline) | 8c787ad (MI-23) | this branch |
|---|---|---|---|
| Untranslated keys de_CH / fr_CH / it_CH | 70 / 71 / 71 | 80 / 81 / 81 | 82 / 83 / 83 |
| Pending drafts without linguistic approval | 1,584 (de 568, fr 546, it 470), 0 approved | same | same |
| Result | FAIL | FAIL | FAIL |

- **Baseline untranslated keys** (de_CH): 40 `lesson*`, 26 `numberSense*`, 2 `homeResume*` and 2 `practiceSaveExit*`. fr_CH and it_CH also lack `practiceExamSwissGymnasium`.
- **New from MI-23:** 10 `aliRecommendation*` keys.
- **New from 23A:** `practiceSummaryEncouragementLow` and `practiceSummaryEncouragementFull`.
- **Approval backlog:** even with every key translated, no Swiss string has a valid linguistic approval record.

No translations were invented. The gate was not modified. **The gate does not pass.** Clearing it needs Swiss translations for the 82/83 keys plus a qualified reviewer's approvals for the 1,584-draft backlog.

## 5. ALI recommendations preserved

The MI-23 engine and routing are untouched. The MI-23 journey test still drives practise → recommendation → drill → updated recommendation, now also asserting the low and full feedback lines.

## 6. Regression results (`qa_evidence_private/MI_PRODUCT_23A/logs`)

| Check | Result |
|---|---|
| Analyzer | No issues found |
| Full suite | **6,223 passed / 9 skipped / 0 failed** (8c787ad: 6,214; +9 new) |
| Learner isolation and feedback (`mi_product23a_hardening_test`) | 9 / 9 |
| Progress/resume CI set + MI-23/23A | 197 passed / 1 skipped |
| Parent Intelligence: pilot / lab / refused prod / refused UAT | 270 / 282 / 177 / 177 |
| 3D: `test/flight_path_3d` | 226 passed / 2 skipped |
| 3D: diorama unittests + `--check` | OK |
| Gate script unittests | OK |
| Accessibility: 200% text, landscape, dark, button ≥ 48 dp, Back | in the MI-23 journey matrix, PASS |
| Swiss l10n gate | **FAIL** (pre-existing, §4) |

Host screenshots are in `MI_PRODUCT_23A/screens`:
- `01`: 100% session, full copy.
- `02`: 0% session, dark, 200%: low copy, headline on one line.

## 7. Open items for the owner

1. Per-learner streak and mascot fuel: whether to start per-learner counters, and what to do with the existing device-wide value.
2. Whether legacy unscoped history should ever be shown (for example to a single-learner device) or attributed, which needs an explicit owner rule.
3. The Swiss translations and approvals in §4.
