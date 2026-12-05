# GCSE-F1B — Regression Reliability and Defensive Record Handling

Status: test-harness repair plus one defensive record-handling fix.
No GCSE content, grading, lessons, validators or policy 4.
Educational acceptance, production integration and public release: **NO-GO**.

## Baselines

| Item | Value |
|---|---|
| Repository | DUSSAPG/unified-math-tutor |
| Start commit | `502042e` (GCSE-F1A, branch `fix/gcse-f1a-compat-safeguards`) |
| This work | branch `fix/gcse-f1b-regression-reliability`, isolated worktree `unified_math_tutor_gcse_f1b_reliability` |
| Protected checkout | HEAD `5f49c50`, 24 pending changes, fingerprint `6ffe17451c970287`. Verified before work and after commit. |
| WSL contract | `464dca3` (not touched) |

Existing solutions were checked first. The repository already fixes this class of hang by preloading real assets outside fake async: `preloadLesson`, `preloadCrashRegressionCatalogs`, and the LC-2 "decide availability outside any fake-async zone" rule. Phase 2 reuses that pattern. It adds no new mechanism.

---

## 1. Phase 2 — the full-suite hang

### Before

The file is `test/practice_screen_continue_learning_resume_test.dart`, at `502042e`.

| Run | Result |
|---|---|
| Whole file | Test 1 hangs, hitting the binding's 10-minute wall-clock timeout. Tests 2 and 3 then fail immediately with *"Reentrant call to runAsync() denied"*. The `flutter_tester` process never exits, so the full-suite runner hangs until it is killed. |
| Test 1 alone ("resumes into…") | **Timed out at 10:00** (606 s wall clock) |
| Test 2 alone ("completing the final question…") | pass (1 s) |
| Test 3 alone ("a checkpoint whose content no longer exists…") | pass (<1 s) |

The behaviour is identical on the pristine `cfa385c` tree (measured in GCSE-F1A). It is pre-existing and unrelated to the F1A or F1B changes.

### Root cause, confirmed independently

1. **Instrumented run (F1A).** The hang is inside `await tester.runAsync(() => ContinueLearningDestinationResolver.resolvePracticeSession(...))`.
2. **Narrow probe (F1B).** The probe evicted only one entry, `assets/packs/en-GB/KS2_bank_ok_10000.jsonl`, from the `rootBundle` cache immediately before that call, leaving every other cached asset in place. Result: **all 3 tests pass.** (Temporary file, deleted.)
3. **Mechanism.**
   - `CachingAssetBundle` caches each asset's string `Future` for the whole process.
   - Test 1's Quick Start is the first code to load the KS2 pack, and it does so inside the widget test's fake-async zone, so the cached `Future` belongs to that zone.
   - The resolver then awaits the same cached `Future` from `runAsync`, which runs in the real zone. The completion callback is scheduled on the fake zone's microtask queue.
   - Only `pump()` drains that queue, and `pump()` cannot run while the test is awaiting `runAsync`. The test therefore deadlocks.
   - Tests 2 and 3 fail only because test 1's `runAsync` is never released.

### Fix (test fixture only)

One `setUpAll` in the test file loads every practice-stage pack (`KS2`…`KS5`) once in the real zone, through the same `PackRegistryService` and `JsonlPackLoader` calls the app uses. The cached `Future`s therefore belong to the real zone, and both fake-async and `runAsync` callers can await them.

- No production code changed. The production cache behaviour is correct: a device has no fake clock.
- No assertion was removed or weakened, and no sleep or timeout was added. All three tests still exercise real Quick Start, real persistence and the real resolver.
- The file documents why the preload exists.

### After

| Run | Result |
|---|---|
| Whole file, ×10 consecutive runs | **10/10 pass**, 3/3 tests each run, 3–4 s per run |
| Test 1 alone, ×3 | 3/3 pass (2 s each) |
| Test 2 alone, ×3 | 3/3 pass (2 s each) |
| Test 3 alone, ×3 | 3/3 pass (1 s each) |
| In the full suite | see §4; no hang, and the runner exits normally |

---

## 2. Phase 3 — malformed `evidence_policy_seen` versions

### Investigation

The only consumer is `pendingPolicyAcknowledgement`, called from `_ResultsViewState.initState` in `lesson_practice_screen.dart`, with no `try`/`catch`.

`previousEvidencePolicyVersion` takes the latest `evidence_policy_seen` whose `policyVersion` is an `int`. Before F1B:

| Stored value | Before F1B |
|---|---|
| 1, 2 | Valid; notice computed |
| ≥ 3 (current or future, e.g. 4, 99) | Returns null: "already acknowledged"; nothing recomputed. Safe. |
| 0 or negative int | `objectiveStateUnder(0)` throws `ArgumentError`. **Uncaught in Results `initState`, on every visit**, because the acknowledgement that would clear it is never written. |
| Non-int (`"3"`, `3.0`, `null`, bool, list) | Ignored; the previous version is inferred from answers. Safe. |
| Answer record with `evidencePolicyVersion` 0 or negative | Same `ArgumentError` (the declared value was trusted). |

Those values are never written by any build. They can arrive only through corruption, a hand edit, or a restore from an unknown source (see CG-4). The defect is real but has a low likelihood.

### Contract check: no new policy needed

LC-2R contract §5 says:

- an acknowledgement records "which policy version's result the learner has been shown";
- with no acknowledgement, the previous version is inferred from the last answer recorded before the current policy.

An unreadable version records nothing that was shown. Treating it as absent is exactly what the code already did for non-int values. Future versions already mean "acknowledged". **The safe behaviour is supported by the existing contract**, so this is not an invented policy.

### Change

`lib/services/evidence/lesson_evidence_policy.dart`:

- **Acknowledgements.** A `policyVersion` counts only if it is an `int` that is either at or above the current version (the established "acknowledged" meaning) or a policy this build evaluates (`LessonBuildCapabilities.current.evidencePolicyVersions` = {1, 2, 3}, from F1A). Anything else is ignored, so the latest *readable* acknowledgement wins.
- **Answers.** A declared `evidencePolicyVersion` is used only if this build evaluates it. Otherwise the existing inference continues from the same record (`itemContentVersion` → 2, lesson content ≥ 3 → 2, else 1).
- Total change: +17 / −3 lines. Records are only read, never written.

| Defensive principle | Evidence |
|---|---|
| No uncaught exception | `returnsNormally` for 0, −1, −99, `"3"`, `3.0`, `null`, `true`, `[3]`, and for answer versions 0 and −2. The Results widget opens normally twice with stored `policyVersion` 0 and −1. |
| Original record preserved | JSON before == after in every unit case. In the widget test the stored history is byte-identical and the bad record is still present (`[bad, 3]`). |
| No automatic upgrade or regrading | No record is rewritten. The only write is the normal append of the current policy's acknowledgement, which is what every learner gets once. |
| No unsupported evidence contribution | Acknowledgements are not evidence. The counted ledger and every objective state are identical with and without four noisy acknowledgements (0, −1, `"3"`, 4). |
| No accidental proficiency claim | States are computed only by the existing policy functions over the same records. The notice reports the recalculated state "as is" (D-6). |
| Legacy records keep their behaviour | The existing `lesson_evidence_policy_test`, the recalculation-notice widget tests and the inference cases (bank → 1, LC-2 → 2, content v3 → 2, the latest acknowledgement wins) pass unchanged. Valid declared versions 1 and 2 are still returned. |
| Future versions | 4, 5, 99 → still "acknowledged" (null), as before. |

### Items for a separate decision (not implemented)

- **Notice after a corrupt acknowledgement.** An LC-1/LC-2 learner whose only acknowledgement is unreadable sees the one-time recalculation notice, as a learner with no acknowledgement would. It could arguably be suppressed. That is an educational/UX decision; the contract behaviour was used here.
- **Future acknowledgement suppresses the notice.** A restored `policyVersion` 4 on a build whose current policy is 3 hides that build's notice. This is pre-existing and safe (display only), but a decision for CG-4.
- **Pre-existing difference between contract and code.** Contract §5 says that if the earlier policy "cannot be determined, M = 2". The code infers 1 for LC-1 bank answers. This is unchanged and recorded here for the educator/owner.

### Before and after

The two new files run together (17 unit tests and 2 widget tests).

| Code | Result |
|---|---|
| `lesson_evidence_policy.dart` at `502042e` (before) | **10 pass / 9 fail.** The failures are exactly the crash cases: acknowledgement 0, −1, −99; a later unreadable record; a new learner with only an unreadable record; answer version 0 and −2; and both Results widget tests (0 and −1). |
| With the F1B change (after) | **19 / 19 pass** |

The 10 tests that pass on both sides cover non-int values, future versions (4, 5, 99), valid declared versions, and the evidence-unchanged check. They confirm that established behaviour is preserved.

---

## 3. Exact changes

| File | Change |
|---|---|
| `test/practice_screen_continue_learning_resume_test.dart` | +16 lines: a documented real-zone `setUpAll` preload of the four practice-stage packs. No assertion changed. |
| `lib/services/evidence/lesson_evidence_policy.dart` | +17 / −3: unreadable policy versions are ignored; added the `_evaluable` helper and a doc paragraph. |
| `test/lesson_policy_seen_robustness_test.dart` | **New**, unit tests (see §4). |
| `test/lesson_policy_seen_results_widget_test.dart` | **New**, 2 widget tests on real Results (`policyVersion` 0 and −1). |
| This report | **New** |

Existing files were patched minimally and were not reformatted. F1A capability gating and evidence-version isolation are untouched; their tests pass (§4).

---

## 4. Regression verification

| Run | Result |
|---|---|
| `flutter analyze` (whole project) | **No issues found** |
| Resume tests (`practice_screen_continue_learning_resume_test.dart`) | 3/3; ×10 together and ×3 each alone, all pass (§1) |
| New Phase 3 tests (2 files) | **19 / 0** |
| Focused regression, 40 files: every `lesson_*` (F1A capability gating, CG-2 evidence-version isolation, policy notice, availability, routes), every `ratio_foundations_*`, `algebra_balance_widget_test`, the 8 `pitch_coordinates_*` files, and both continue-learning practice files | **591 / 0**, 0 skipped |
| Python `scripts/test_release_build_gate.py` | **43 / 0 OK** |
| Full Flutter suite (`flutter test --timeout 90s`, 291 files) | **3,744 pass / 0 fail / 0 skipped**, exit 0 in 4 min 45 s. No hanging process; no `flutter_tester` left for this worktree afterwards. |

**Before and after, full suite:**

- At `502042e`: 3,722 pass / 3 fail, and the runner never exits.
- With F1B: 3,744 pass / 0 fail, and the runner exits normally.

That is 3,722 plus the 3 repaired resume tests plus 19 new tests.

The LC-3.1 Algebra lesson (`66bba04`) and the LC-4.1 Coordinates lesson (`ae36c68`) are not on this baseline, so their own suites cannot be run here. The Algebra and Coordinates regressions available on `502042e` are `algebra_balance_widget_test` and the Pitch Coordinates suites, and they are included above.

---

## 5. Remaining CG-3 and CG-4 decisions (unchanged from F1A unless noted)

- **CG-3.** Any `result` other than `correct` counts as incorrect. Rule needed: any new outcome ships under a new `inputContractVersion`. Optional hardening (treat an unknown result as unsupported) needs authorisation.
- **CG-4.** Auto Backup is on by default. Decisions still needed:
  - explicit `dataExtractionRules` / `fullBackupContent`;
  - whether children's evidence may be cloud-backed;
  - enforcing record `schemaVersion`;
  - F1A/F1B as the minimum build in circulation before GCSE formats ship.
- **CG-4 residual closed by F1B:** an `evidence_policy_seen` version of 0 or below no longer crashes Results.
- **New (§2):** whether a corrupt acknowledgement should re-show the notice; whether a future acknowledgement should suppress it.
- **Educator and owner decisions, all blank:** E-1 to E-15 (including S12 and E-12), C-6, C-9, D-3/D-4/D-12, and the MI-P3B.3A owner sign-off.

## 6. Limitations

- The resume fix removes the deadlock at its source in this file. Any **other** test that first loads a real asset inside fake async and later awaits it from `runAsync` can hit the same trap. The full suite shows no other such case today. The rule is recorded in the test comment.
- Host tests only. There was no device or TalkBack run; Results UI and copy are unchanged.
- Corrupt-record handling covers `evidence_policy_seen.policyVersion` and `question_answered.evidencePolicyVersion`. Other record fields were not audited here (CG-2 already covers contract, format and policy on answers).

## 7. Integration prerequisites

1. Merge order: F1A (`502042e`) then F1B. Both are local and unpushed.
2. When LC-3.1 or LC-4.1 is merged:
   - add capabilities to the index rows (F1A);
   - add `signed_integer` to the Python gate's `SUPPORTED_ANSWER_FORMATS`;
   - re-run the F1A/F1B tests.

   A new evidence policy version must be added to `LessonAssessmentPack.supportedEvidencePolicies`; `_evaluable` follows automatically.
3. Educator sign-off, an approval record and a reviewed production configuration are still required before any lesson ships.
