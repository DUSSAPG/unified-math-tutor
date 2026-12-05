# GCSE-F1D — Integration Hardening Report

| | |
|---|---|
| Date | 2026-12-05 |
| Candidate branch | `integration/gcse-f1d-candidate` (local only; worktree `unified_math_tutor_gcse_f1d_candidate`) |
| Correction branch | `fix/gcse-f1a-legacy-policy-fallback` (local only; worktree `unified_math_tutor_gcse_f1d_f1a_fix`) |
| Shared baseline | `cfa385c` (= `origin/feature/math-intelligence-v2`) |
| Recommendation | **Shared-branch merge: NOT YET AUTHORISED (engineering GO subject to review).** Educational acceptance: NO-GO. Public release: NO-GO. |

Nothing was pushed, merged into a shared branch, deployed or released. The protected checkout was not touched. No content, approval, signature, curriculum mapping or WSL-lab change was made.

## 1. Exact Git ancestry

### Preflight (verified)

| Item | State |
|---|---|
| `origin/feature/math-intelligence-v2` | `cfa385c` (tree `0c29ed3`) |
| Protected checkout | HEAD `5f49c50`, 24 pending changes, fingerprint `6ffe17451c970287`. Unchanged before and after. |
| LC-3.1 `feat/lc31-ks3-algebra-foundation` | `66bba04` → `9b7bce3` → `92f63ce` (3 commits on `cfa385c`) |
| LC-4.1 `feat/lc41-coordinates-foundation` | `ae36c68` (1 commit on `cfa385c`) |
| GCSE-F1A `fix/gcse-f1a-compat-safeguards` | `502042e` on `cfa385c` |
| GCSE-F1B `fix/gcse-f1b-regression-reliability` | `f91cc24` on `502042e` (F1A is an ancestor of F1B) |
| GCSE-F1C rehearsal `rehearsal/gcse-f1c-integration` | `bf226b6` (report) on `e9f8ed8` (validated tree), clean |
| Prior integration-hardening work | None (no F1D or hardening branch or worktree existed) |
| Other worktrees | Unchanged: lc31 and lc40 hold only `untranslated_messages.txt` churn; lc30 holds an uncommitted blueprint doc. All preserved. |

None of the original branches was reset, rebased, amended or rewritten.

### Candidate graph

```
938966f  chore(integration): declare lesson capabilities for algebra and coordinates
b8c72bb  Merge fix/gcse-f1a-legacy-policy-fallback   ← 9436f6a (on 502042e)
8e8b018  Merge fix/gcse-f1b-regression-reliability   ← f91cc24 ← 502042e
138a3d8  Merge feat/lc41-coordinates-foundation      ← ae36c68
fe21144  Merge feat/lc31-ks3-algebra-foundation      ← 92f63ce ← 9b7bce3 ← 66bba04
cfa385c  shared baseline
```

The merge order is the established one: LC-3.1, LC-4.1, F1B (which includes F1A), then the F1A correction. Each source commit enters exactly once; F1A arrives only through F1B, and the correction branch's base `502042e` is already an ancestor, so its merge adds only `9436f6a`.

Trees equal to the F1C rehearsal at each step:

| Candidate | Rehearsal | Tree |
|---|---|---|
| `fe21144` | `0883312` | `cdfef95` (identical) |
| `138a3d8` | `e89c483` | identical (verified with `git diff --cached e89c483`: empty) |
| `8e8b018` | `6bd4d75` | `faafb35` (identical) |

## 2. New correction commits

### `9436f6a` fix(learning): treat packs without an evidence policy as policy 2

On `fix/gcse-f1a-legacy-policy-fallback`, a new branch whose parent is `502042e`. `502042e` and `f91cc24` are not rewritten.

- **Defect (found by F1C):** `checkLessonCapabilities` (Dart) and `capability_problem` (Python) treated an assessment pack **without** an `evidencePolicy` block as a mismatch. `LessonAssessmentPack.bind` has always bound that LC-2 shape as **policy 2** (`var policyVersion = 2; if (policy != null) {…}`).
- **Correction:** the check uses the binder's rule: absent block → 2; a block that is a map → its `version`; anything else → no version (mismatch).
- **Meaning preserved:** identical to the binder. The committed Ratio lesson (block present, policy 3) is unaffected. The existing F1A assertion that a block-less pack declared as policy 3 is a mismatch still holds, unchanged.
- **Nothing newly enabled:** the declaration is still checked against `LessonBuildCapabilities.current` before the content check. `fraction` and policy 4 stay `unsupported` (tested).
- **Tests:**
  - Dart `test/lesson_capabilities_legacy_policy_test.dart` (5 tests): accepted as policy 2; policies 1 and 3 mismatch; 5 malformed blocks mismatch; policy 4 and `fraction` unsupported; the bound lesson reports policy 2 and is available for review testing.
  - Python `scripts/test_lesson_capabilities_legacy_policy.py` (4 tests): the same cases against the release gate.
- **Negative control:** with the two source files restored to `502042e`, 2 Dart tests and 1 Python test fail; with the correction they pass.
- **On the branch:** all 389 `test/lesson_*` tests pass, `test_release_build_gate.py` 43 OK, analyze clean.

### `938966f` chore(integration): declare lesson capabilities for algebra and coordinates

Integration-only changes, taken from the F1C rehearsal (`0c63df6` + `e9f8ed8`) **without** the capability-check code that `9436f6a` now supplies:

| Change | Why |
|---|---|
| `assets/lessons/index.json`: the `lc3_ks3_linear_equations` and `lc4_ks3_coordinates_translation` rows declare `{"inputContractVersion": 2, "answerFormats": [], "evidencePolicyVersion": 1}` | F1A denies a row without a declaration. Both lessons are teaching-only (no practice, no pack), so they declare no formats and policy 1, the value `Lesson.evidencePolicyVersion` reports for them. The index is not part of any content hash. |
| `scripts/lesson_release_gate.py`: `SUPPORTED_ANSWER_FORMATS` gains `signed_integer` | LC-3.1 added `LessonAnswerFormat.signedInteger`; the Dart capabilities derive from the enum, so the Python mirror must match (drift guard in `test/lesson_capabilities_test.dart`). |
| `test/support/signed_input_fixture.dart`: the synthetic fixture row declares `{2, [signed_integer, integer], 2}` | The fixture pack has no policy block, so it binds as policy 2 (now accepted after `9436f6a`). |
| F1A tests select the Ratio row with `singleWhere` instead of `.single`; the expected format set includes `signed_integer` | The index now has 3 rows. Not weakened: `singleWhere` still fails on a missing or duplicated row and the set is compared exactly. |
| F1A/F1B tests use `lesson.practice!` (4 places, 2 files) | Semantic merge conflict: LC-3.1/LC-4.1 made `Lesson.practice` nullable. Ratio always has practice; `!` asserts it. |
| New `test/lesson_index_capabilities_integration_test.dart` (14 tests) and `scripts/test_lesson_capabilities_integration.py` (3 tests) | Every merged row's declaration is valid, describes its content, agrees with the bound lesson, is dev/UAT-only, and fails closed when missing, malformed, given `fraction` or policy 4. The rehearsal's legacy-pack cases are omitted because `9436f6a`'s tests cover them more thoroughly. |

## 3. Reviewed conflict-resolution matrix

The LC-4.1 merge into LC-3.1 produced the same 34 conflicts as in F1C. Each hunk was re-read against both sides, independently of the rehearsal. Background: LC-3.1 and LC-4.1 were built in parallel from `cfa385c` and each implemented the same four shared features (nullable `Lesson.practice`, supporting objectives, `hasQuestions` with teaching-only UI, and 4 l10n keys). Most conflicts are two versions of the same code.

Legend: **3.1** = LC-3.1 side kept; **union** = both sides combined; **+4.1** = LC-3.1 side plus a specific LC-4.1 addition.

| # | File | Resolution | Justification |
|---|---|---|---|
| 1 | `assets/config/lesson_availability.json` | union | Dev and UAT list all three lessons; **production stays `[]`**. Allow-pending flags unchanged. |
| 2 | `assets/lessons/index.json` | union | Both rows, LC-3.1 first. The Coordinates row registers `geometry_measures @ KS3` for the Topic Hub; no other cell changes (test #34). |
| 3 | `docs/l10n_approvals/README.md` | 3.1 + note | Notes that LC-4.1 uses 4 of LC-3.1's 8 keys. Counts stay 566/544/468. |
| 4 | `docs/l10n_approvals/required_keys.json` | 3.1 + source | LC-4.1's 4 keys ⊂ LC-3.1's 10 new keys (556 + 10 = 566 per de-CH; LC-4.1 alone gave 556 + 4 = 560). Only the description and source string mention LC-4.1. |
| 5 | `lib/l10n/app_en.arb` | 3.1 | The English **text** of the 4 shared keys is identical on both sides; only `@` descriptions differ. LC-3.1 also adds 6 signed-input keys LC-4.1 lacks. |
| 6–8 | `lib/l10n/app_de_CH.arb`, `app_fr_CH.arb`, `app_it_CH.arb` | 3.1 (draft kept, **not chosen**) | Both sides are unapproved `PENDING LINGUISTIC REVIEW` drafts. LC-3.1's draft is kept only as the placeholder already counted in `required_keys.json`. The 6 differing strings are routed to linguistic review (§6); no translation was judged. |
| 9–21 | `lib/l10n/app_localizations*.dart` (13 generated files) | regenerated | Re-derived with `flutter gen-l10n` from the merged ARBs: no difference from the resolution. |
| 22 | `lib/models/lesson/lesson.dart` (9 hunks) | +4.1 | 8 hunks are comment wording or LC-3.1-only fields (`representation`, kept). `hasQuestions` and nullable `practice` are identical on both sides. **Added from LC-4.1:** bank practice may not target a supporting objective. This is stricter and consistent with "a supporting objective is never assessed". No committed lesson trips it (Ratio's practice targets an assessed objective; Algebra and Coordinates have no practice). |
| 23 | `lib/models/lesson/lesson_assessment.dart` (2 hunks) | 3.1, message merged | Same rule on both sides (an item may not target a supporting objective). The message is `item X assesses supporting objective "Y", which the lesson teaches as a supporting idea and does not assess.`, so both branches' substring tests pass. Message only, no behaviour change. |
| 24 | `lib/screens/lessons/lesson_practice_screen.dart` (3 hunks) | 3.1 | Comment; and `lesson.practice!.evidenceScopeText` versus `?.`. The `!` is guarded by `id == lesson.practice?.objectiveId`, which is false when practice is null, so it cannot throw. Teaching-only lessons never start or record a session (`initState` returns before `_startSession`); that logic is outside the conflict and identical on both sides. |
| 25 | `lib/screens/lessons/lesson_screen.dart` (3 hunks) — **Algebra layout** | 3.1 + 4.1 key | LC-3.1 puts the "Supporting idea" note **inside** the objective bullet. That bullet sits in `MergeSemantics` (objective and note read as one item), `Expanded` (wraps at large text) and `ExcludeSemantics` around the bullet glyph. LC-4.1 used a separate unmerged `Text`, which is a weaker screen-reader experience. LC-4.1's test key `lessonObjectiveSupporting-<id>` is attached to LC-3.1's note `Text`. The "no questions yet" note (`Key('lessonNoQuestionsNote')`, same key and text on both sides) appears inside the objectives card (LC-3.1) rather than replacing the Practise button with a separate card (LC-4.1). Both hide Practise when `!hasQuestions`. **Visual placement differs from LC-4.1's design; device review requested (§6).** |
| 26 | `lib/screens/lessons/lesson_worked_examples_screen.dart` (7 hunks) | 3.1 | Same behaviour on both sides: Finish → practice if `hasQuestions`, otherwise pop or `go(lessonPath)` (the same navigation, written differently); "Finish lesson" records completion, which is never evidence. `_Spoken`: both use `Semantics(label: spoken, excludeSemantics: true)`. LC-3.1 wraps a child; LC-4.1 builds the `Text`. The widget keys LC-4.1's tests use still resolve (the full suite passes). |
| 27 | `lib/screens/topics/topic_learning_hub_screen.dart` (1 hunk) — **Topic Hub** | 3.1 | Comment only. The card logic (`lessonHubCardReasonNoQuestions` for teaching-only lessons; no practice promised) is identical on both sides and merged automatically. |
| 28 | `lib/services/evidence/lesson_session_composer.dart` (1 hunk) — **evidence persistence** | 3.1 | Comment only. All evidence and persistence files (`lesson_evidence_v1/v3.dart`, `lesson_objective_evidence.dart`, `lesson_practice_resolver.dart`) auto-merged to exactly LC-3.1's content. `git diff` LC-3.1↔LC-4.1 over `lib/services/` shows only comments plus LC-3.2's `variable` getter, which exists only on LC-3.1's side. No difference in evidence or learner-record semantics. |
| 29 | `scripts/test_l10n_approval_gate.py` | 3.1 | `EXPECTED_PENDING` 566/544/468; see #4. |
| 30 | `scripts/test_release_build_gate.py` (2 hunks) | 3.1 | The same counts (1,578) in a docstring and an assertion. |
| 31 | `test/lesson_availability_policy_test.dart` | union | Expects all three lessons in dev/UAT. Production assertion unchanged. |
| 32 | `test/lesson_content_correctness_test.dart` | 3.1 | Formatting-only difference; identical assertion. |
| 33 | `test/lesson_hub_card_scope_test.dart` | union | Exactly `ratio_proportion@KS3`, `algebra@KS3` and `geometry_measures@KS3` have a lesson among the 77 cells. |
| 34 | `test/lesson_model_contract_test.dart` | union | Expects the 3 rows; the Ratio row is selected by id instead of `first`. |

**Lesson content is not involved:** neither branch touches the other's lesson or pack assets. All `assets/lessons/lc3_*` and `lc4_*` files are byte-identical to `92f63ce` and `ae36c68`, and the Ratio assets are unchanged since `cfa385c`.

**Disputed meaning not resolved automatically:** the Swiss alternatives (§6) and the Learn-screen placement of the teaching-only note (§6) are recorded for human review; the candidate does not decide them.

## 4. Final candidate tree and commit

| | |
|---|---|
| Branch | `integration/gcse-f1d-candidate` (local) |
| Validated commit | **`938966f`**, tree **`d2b0774a40482e0fafb9c308b81cb2ab62370da5`** |
| Report commit | the docs-only commit after `938966f` that adds this file; no code or asset change |

**Difference from the F1C rehearsal tree `e9f8ed8`:** comment wording in the two capability checks; the rehearsal's two legacy-pack test cases (1 Dart, 1 Python) are replaced by `9436f6a`'s dedicated tests (5 Dart, 4 Python). Logic and assets are otherwise identical.

**The final candidate includes all of the following:**

| Required | Where |
|---|---|
| Correct legacy evidence-policy fallback | `9436f6a` (Dart and Python), via merge `b8c72bb` |
| Optional-practice compatibility | LC-3.1/LC-4.1 nullable `practice` with `hasQuestions`; the F1A/F1B tests are adapted in `938966f` |
| `signed_integer` capability support | Dart from `LessonAnswerFormat` (LC-3.1); Python `SUPPORTED_ANSWER_FORMATS` in `938966f`; drift guard passes |
| Consistent Dart/Python release-gate declarations | drift guard in `test/lesson_capabilities_test.dart`; both integration suites accept all 3 rows |
| Fail-closed unsupported content | missing, malformed, `fraction` and policy 4 are denied for every row (§5) |
| Safe learner-evidence version handling | F1A CG-2 record predicate and F1B policy-seen hardening, unchanged and tested (§5) |

## 5. Complete verification results

All on `938966f` (final tree, after every change). **Nothing failed.**

| Check | Result |
|---|---|
| `flutter analyze` (whole project) | **No issues found** |
| Full Flutter suite (`flutter test --timeout 90s`) | **3,923 pass / 0 fail / 0 skipped**, exit 0, 2 min 27 s, no hung process |
| Count reconciliation | Rehearsal 3,919 − 1 (duplicate legacy case removed from the integration test) + 5 (`9436f6a` Dart tests) = **3,923, exact**. No test was dropped. |
| Focused, Ratio (20 files: `lesson_*` Ratio model/content/journey/practice/policy-3/evidence, `ratio_foundations_*`, `lc2r*`) | 286 / 0 |
| Focused, Algebra (`lesson_lc31_*`, `lesson_lc32_*`, `algebra*`; 8 files) | 123 / 0 |
| Focused, Coordinates (`lesson_lc41_*`, `pitch_coordinates*`; 10 files) | 197 / 0 |
| Focused, capability and persistence (`lesson_capabilit*`, `lesson_capability*`, `lesson_evidence_contract*`, `lesson_policy_seen*`, `lesson_index_capabilities*`, `lesson_progress*`, `lesson_availability*`; 10 files) | 147 / 0 |
| Focused, resume (`practice_screen_continue_learning*`; 2 files, the F1B hang fix) | 4 / 0 |
| Python | `test_release_build_gate` 43 OK; `test_l10n_approval_gate` 22 OK (pending 566/544/468); `test_lesson_capabilities_integration` 3 OK; `test_lesson_capabilities_legacy_policy` 4 OK; autofill 3, KS5 3, split 3, translate 4, all OK |
| Production gate (`lesson_release_gate.py --env prod`) | **PASS: 0 lessons enabled for production, 0 approvals** |

**Content hashes (Python `identity()`; the Dart content-hash tests in the suite agree):**

| Lesson | Candidate | Recorded / source |
|---|---|---|
| Ratio `lc1_ks3_ratio_foundations` | `e9c87a2bdbd9d10a…a4cd63fd16e8` | LC-2R.E manifest: same |
| Algebra `lc3_ks3_linear_equations` | `c0fe3373ec6bab2b…fd154a1e49f6b` | LC-3.1 doc and `92f63ce`: same |
| Coordinates `lc4_ks3_coordinates_translation` | `6404b998f83cd30d…55626e4a5e0e016` | `ae36c68`: same |
| LC-3.2 contract (LF-normalised) | `8e513db04e002fd6…dd744` | LC-3.2 report: same |

All lesson asset files are byte-identical to their source branches, and the Ratio assets to `cfa385c`.

**Unknown formats, policy versions and old learner records:**

- **Unknown formats and policies:** every merged row fails closed when its declaration is missing, malformed, adds `fraction`, or declares policy 4 (`lesson_index_capabilities_integration_test`, Python integration and legacy suites, and F1A `lesson_capabilities_test`). Policy 4 is not in `LessonBuildCapabilities.current` or `SUPPORTED_EVIDENCE_POLICIES`.
- **Direct-navigation bypass:** cold deep links to denied lessons are refused (`lesson_capability_routes_test`, LC-4.1 production deep-link tests). Teaching-only practice routes start and record nothing.
- **Old learner records:** records without metadata (LC-1/LC-2) are still supported. Records with unknown contract, format or policy are kept but excluded from evidence (CG-2, `lesson_evidence_contract_compat_test`). A `policyVersion` of 0, a negative value or a malformed value no longer crashes Results (F1B, `lesson_policy_seen_*`).

**Tests weakened:** none. The edits to existing tests are `.single` → `singleWhere(id)` (still fails on a missing or duplicate row), exact-set expectations extended by `signed_integer`, and `practice!` (asserts presence). Each is listed in §2.

**Not run:** device, Pixel or TalkBack checks (§6).

## 6. Outstanding device and linguistic review

**Linguistic review (all Swiss lesson keys remain `PENDING LINGUISTIC REVIEW`; no approval records exist).** The candidate ships LC-3.1's drafts. LC-4.1 proposed different drafts for 6 strings, which a reviewer should consider:

| Locale | Key | LC-3.1 draft (in candidate) | LC-4.1 alternative |
|---|---|---|---|
| de-CH | `lessonNoQuestionsYet` | Diese Lektion hat noch keine Aufgaben, deshalb wird noch kein Lernziel beurteilt. Die Lektion zu lesen oder eine Aktivität zu nutzen, zählt nicht als Nachweis. | Diese Lektion hat noch keine Aufgaben, deshalb wird keines ihrer Lernziele beurteilt. Das Lesen der Lektion oder eine Aktivität zählt nicht als Nachweis. |
| de-CH | `lessonHubCardReasonNoQuestions` | Erklärungen und Musterbeispiele (noch keine Aufgaben) | Erklärungen und Beispiele mit Lösungsweg (noch keine Aufgaben) |
| fr-CH | `lessonObjectiveSupporting` | Notion d'appui : expliquée ici, mais pas évaluée séparément. | Notion d'appui : expliquée ici, mais pas évaluée seule. |
| fr-CH | `lessonNoQuestionsYet` | Cette leçon n'a pas encore de questions : aucun de ses objectifs n'est donc évalué. Lire la leçon ou utiliser une activité ne compte pas comme preuve. | Cette leçon n'a pas encore de questions, donc aucun de ses objectifs n'est évalué. Lire la leçon ou utiliser une activité ne compte pas comme élément de preuve. |
| it-CH | `lessonObjectiveSupporting` | Idea di supporto: spiegata qui, ma non valutata separatamente. | Idea di supporto: spiegata qui, ma non valutata da sola. |
| it-CH | `lessonNoQuestionsYet` | Questa lezione non ha ancora domande, quindi nessuno dei suoi obiettivi viene valutato. Leggere la lezione o usare un'attività non conta come prova. | Questa lezione non ha ancora domande, quindi nessuno dei suoi obiettivi viene valutato. Leggere la lezione o usare un'attività non conta come elemento di prova. |

The other 6 shared Swiss strings are identical on both sides. For de-CH `lessonHubCardReasonNoQuestions`, neither draft matches the existing de-CH term for "worked example" (`workedExample`: "Gelöstes Beispiel"). `SWISS_TERMINOLOGY_GUIDANCE.md` has no entry for the term. This is a terminology decision for the reviewer.

**Device review (not done; no device was used in F1D):**

1. Pixel and TalkBack pass on the merged Learn screen for Ratio, Algebra and Coordinates. Check that the objective and its "Supporting idea" note are read as one item, and the placement of the teaching-only note (inside the objectives card instead of LC-4.1's separate card).
2. Worked examples for Algebra (`5x − 3 = 27`) and Coordinates (`(−4, 3)`): spoken forms, and Finish lesson returning to the Learn screen.
3. Large text (2.0×, landscape) on the same screens. Host widget tests cover this; a device check does not exist yet.
4. Topic Hub: KS3 Geometry & Measures and KS3 Algebra cards ("no questions yet"), dev/UAT build only.

**Approvals (unchanged, all blank):** LC-2R.E educator review (Ratio); LC-3.1/LC-3.2 educator decisions (D-3/D-4/D-12, review form `92f63ce`); LC-4.1 educator review; Swiss linguistic approvals; WSL owner sign-offs (`464dca3` line). F1D creates and changes none of them.

## 7. GO / NO-GO

| Gate | Decision |
|---|---|
| Engineering integration candidate | **GO, subject to review.** Every Phase 5 check passed on `938966f`. |
| Shared-branch merge | **NOT YET AUTHORISED.** Owner instruction required. Before merging: (1) a reviewer confirms the §3 matrix, especially #22 (extra LC-4.1 validation) and #25 (LC-3.1 Learn-screen layout); (2) the §6 device pass is done or explicitly deferred by the owner; (3) the merge uses this candidate (or `fix/gcse-f1a-legacy-policy-fallback` is reviewed with it), not the F1C rehearsal branch. |
| Educational acceptance | **NO-GO.** Educator reviews for Ratio, Algebra and Coordinates are not done. |
| Public / production release | **NO-GO.** 0 lessons enabled; all Swiss lesson drafts are pending; no approvals. |

**Local branches created by F1D** (none pushed):

- `fix/gcse-f1a-legacy-policy-fallback` (`9436f6a`, worktree `unified_math_tutor_gcse_f1d_f1a_fix`)
- `integration/gcse-f1d-candidate` (worktree `unified_math_tutor_gcse_f1d_candidate`)

The F1C rehearsal branch `rehearsal/gcse-f1c-integration` is superseded by this candidate but is kept, unchanged.
