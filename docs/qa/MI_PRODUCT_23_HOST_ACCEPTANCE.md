# MI-PRODUCT-23 — Host acceptance and regression report

24 December 2026. Branch `feature/mi-product-23-ali-recommendations`, base `08aa19d`. Host only: no Pixel, no APK, no push.

**Result: host PASS.** Educational approval NO-GO; public release NO-GO; device acceptance NOT TESTED (Codex owns device work).

## 1. Acceptance criterion

> A learner must be able to complete real mathematics practice, receive an evidence-based recommendation, open an available learning activity and have subsequent progress reflected in the next recommendation.

`test/mi_product23_ali_journey_test.dart` shows this through the real `appRouter`, the real KS3 pack and the real manifest:

1. A KS3 Fractions Topic Drill is answered all wrong. The summary shows "Practise Fractions — You answered 0 of your last 10 Fractions questions correctly."
2. "Start Fractions practice" opens the recommended drill (`autoStartTopicDrill`, stage KS3, topic `fractions`).
3. That drill is answered all right. Two records are saved, and the next recommendation is no longer Fractions.
4. Switching to a second learner shows "not enough evidence" (profile isolation).

## 2. Brief test matrix

| Requirement | Evidence | Result |
|---|---|---|
| Correct / incorrect patterns | engine tests: threshold at 70%, on-track, ranking | PASS |
| Sparse evidence | engine: < 3 tagged answers, untagged/legacy ignored | PASS |
| Repeated mistakes | engine: ≥ 2 sessions or same question twice ranks first; note shown | PASS |
| Available routes | real resolver: KS3 fractions → action | PASS |
| Unavailable routes | engine never gives an action for an unavailable drill; journey: KS3 geometry auto-start fails closed, no session | PASS |
| Profile isolation | `loadForLearnerScope`; journey learner switch | PASS |
| Save / resume | journey: Save & exit inside recommended drill → resume; all 10 answers keep `topicId` | PASS |
| Navigation / Back | journey: system Back from summary → setup; second session Close | PASS |
| Light/dark, larger text | journey: light/dark × 1.0/2.0 × portrait/landscape; action button ≥ 48 dp and hit-testable; screenshots | PASS |
| 3D regression | `test/flight_path_3d` 226 passed / 2 skipped; diorama unittests 7 + 6 OK | PASS |
| Parent regression | CI dart-define suites: pilot 270, lab 282, refused prod 177, refused UAT 177 | PASS |
| Progress/resume (CI set + MI-23) | 188 passed / 1 skipped | PASS |
| Full suite | `flutter test --no-pub`: **6,214 passed / 9 skipped / 0 failed** (baseline 6,180 + 34 new) | PASS |
| Analyzer | "No issues found" (after adding the existing tool/qa `ignore_for_file` convention to the capture tool) | PASS |
| Gate script unittests | 60 OK | PASS |
| Swiss l10n production gate | FAIL at baseline and on branch (1,584 pending drafts, same as baseline). Untranslated count goes from 70/71/71 to 80/81/81 (de/fr/it_CH) because of the 10 new English keys. No unapproved translations added | Unchanged blocker |

## 3. Host UI evidence (private)

Stored in `qa_evidence_private/MI_PRODUCT_23/screens/`, rendered with the app fonts by `tool/qa/mi_product23_ali_capture_test.dart`:

| File | State |
|---|---|
| 01_practise_light_1x | Practise Fractions, light, 100% |
| 02_practise_dark_2x | Practise Fractions, dark, 200% |
| 03_repeated_light_1x | Repeated-mistake note |
| 04_try_new_dark_1x | "Try Number & Place Value next" |
| 05_need_more_light_1x | Not enough evidence, no button |

Harness artefact: the "Back to Practice" label shows as boxes because Roboto is not loaded in the harness. This is not an app defect.

## 4. Pre-existing findings (not changed)

- The summary shows "Great work!" at 0% accuracy.
- At 200% text, the 44 pt "*N*% accuracy" headline breaks mid-word.

## 5. Integrity

- Protected checkout fingerprint, WIP blob parity and Codex worktrees were checked before commit (see the milestone report).
- Logs and screenshots are in `qa_evidence_private/MI_PRODUCT_23/`, sealed with `SHA256SUMS`.
