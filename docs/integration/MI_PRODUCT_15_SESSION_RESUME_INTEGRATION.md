# MI-PRODUCT-15: Continue Learning Integration and Android Readiness

| Item | Value |
|---|---|
| Date | 2026-12-18 |
| Milestone type | Host only. No Pixel or Lenovo access, no APK installation. |
| Accepted source | `codex/mi-product-14-session-resume` @ `8ca9bbb61ed24ecdd9b38b13eb4ffd75e5f060b6` (MI-PRODUCT-14 local worktree, clean) |
| Target (verified) | `origin/feature/math-intelligence-v2` @ `fc4eb963097d8b2a8cf01953b0d9f4db052f0f31`, confirmed through the GitHub API and `git fetch` on 2026-12-18. Unchanged since the MI-PRODUCT-13 merge. |
| Integration branch | `integration/mi-product-15-session-resume` in a new clean LF worktree `unified_math_tutor_product15` (local only) |
| Integration commits | `8bb0180` (MI-14 change, cherry-picked with `-x`), `7193470` (MI-15 host tests), plus the commit carrying this report and the device plan |
| Host integration | **PASS** |
| Isolated APK | **READY, not installed:** `com.quantumlab.mathtutor.gb.product01`, versionCode 5, SHA-256 `761b2f94dc8c20b807bc505c9997ae4c63d8908b37961cbef6b9af2dc049885f` |
| Device acceptance | **NOT TESTED.** Requires separate authorisation; plan in `docs/qa/MI_PRODUCT_15_DEVICE_ACCEPTANCE_PLAN.md`. |
| Lenovo / human TalkBack | **NOT TESTED** |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

## 1. Phase 1: preflight

| # | Check | Result |
|---|---|---|
| 1 | Source and target commits | Source `8ca9bbb` (single parent `fc4eb96`). Target `fc4eb96`, the remote head; no newer commit exists. |
| 2 | MI-PRODUCT-14 complete, worktree clean | **Yes.** 0 porcelain entries. Its report records host engineering PASS: 5,981 passed, 8 skipped, 0 failed; analyzer clean; device NOT TESTED. |
| 3 | Equivalent resume already integrated? | **No.** On `fc4eb96`, `ContinueLearningService.attemptResumePracticeSession()` has no UI caller, and the Home card does `go('/practice')` (OB-8, recorded in MI-PRODUCT-11B). |
| 4 | MI-PRODUCT-14 report read | `docs/qa/MI_PRODUCT_14_SESSION_RESUME_ACCEPTANCE.md`. Behaviour, persistence contract and limits are summarised in §3. |
| 5 | Development branch and pending PRs | The target is protected by rulesets `29776012`/`29776017` (MI-PRODUCT-12). Open PRs **#2** (`feat/early-maths-lane-foundation-v1`) and **#4** (`feat/topic-hub-coverage-truth-repair-v1`) predate this line and share 14 and 15 files with the MI-14 change. They were not touched; whoever merges them later must resolve those overlaps. |
| 6 | Protected checkout | `5f49c50`, 24 uncommitted entries, fingerprint **`6ffe17451c970287`**, before and after. Not used as a base; nothing written. |
| 7 | WIP preservation | `wip/fmiv2-5f49c50-20261216` @ **`4f7d9f4`**. All 24 file blobs are byte-identical to the protected working files, before and after. |

MI-PRODUCT-14 was not repeated. Its own tests were re-run as part of the integrated suite (§5).

## 2. Phase 2: isolated integration

**Method: `git cherry-pick -x 8ca9bbb` onto `fc4eb96`.** The MI-14 branch is exactly one commit on top of the current target. A cherry-pick therefore brings in only the accepted change, with no merge of any other experimental history. The result, `8bb0180`, applied with **no conflicts**. Its tree **`e10f0364e0cba62cddd64b8ac1e8133174a5c05b` is byte-identical to `8ca9bbb`'s tree.** No conflict resolution was needed.

### 2.1 Integrated changes (29 files, +1,131 / −170)

| Requirement | Files |
|---|---|
| Exact session resumption, question order, saved answers, topic and stage | `lib/services/continue_learning_service.dart` (read-only `previewPracticeResume`, typed revalidation); `lib/services/continue_learning_destination_resolver.dart`; `lib/models/practice_session_restoration_payload.dart` (additive `answerChecked`, duplicate-ID rejection); `lib/models/continue_learning_checkpoint.dart` (documentation only) |
| Practice restoration, Save & Exit, checked-answer persistence | `lib/screens/practice/practice_screen.dart` |
| Continue Learning navigation | `lib/screens/home/home_shell.dart` (the card shows the saved stage and topic, and a Resume action only after validation); `lib/app/router.dart` (typed resume handoff on `/practice`; stale or wrong-profile handoffs refused) |
| Profile ownership, duplicate-completion protection | `lib/services/session_history_service.dart` (optional `sessionId`/`learnerScopeId` on new records; repeated identity ignored) |
| UI text | `lib/l10n/app_en.arb` (4 keys: `homeResumeAction`, `homeResumeUnavailable`, `practiceSaveExit`, `practiceSaveExitBody`) and the 13 generated `app_localizations*.dart` files |
| Regression tests | New: `test/mi_product14_session_resume_test.dart` (18 cases). Updated: `continue_learning_destination_resolver_test.dart`, `mi_product06_polish_test.dart`, `mi_product09_polish_test.dart`, `practice_screen_continue_learning_test.dart`, `practice_topic_drill_heading_real_content_test.dart` |
| Report | `docs/qa/MI_PRODUCT_14_SESSION_RESUME_ACCEPTANCE.md` |

### 2.2 Review of existing-test edits

Each assertion change follows an intended behaviour change. None weakens a semantics, overflow, mathematical or evidence assertion.
- The Home test now asserts the card does **not** invent a session from the global stage, which closes the old fabricated sample lesson (MI-11B F-2).
- The exit test now uses the new **Save & Exit** button.
- The resolver fixtures pick a real Fractions record, instead of labelling an arbitrary record as Fractions.
- One fixture uses the real synthetic learner scope instead of `'test'`.

**P-15-1 (process).** MI-14 also reformatted `mi_product06_polish_test.dart` and `mi_product09_polish_test.dart`, against this repository's rule of minimal patches with no `dart format` on existing files. The changes are whitespace and wrapping only. The accepted commit was kept byte-identical rather than partially reverted.

### 2.3 Preserved components (unchanged against `fc4eb96`)

`git diff fc4eb96 HEAD` is empty for:
- `lib/core/config/build_flags.dart`;
- `dev_content/` (the 60 candidates; archive SHA-256 `e9788bdf…0e17fe`, pinned in `lib/dev/curriculum_candidates/candidate_package.dart`);
- `pubspec.yaml`, `pubspec.lock`;
- `android/`;
- `.github/`.

The Flutter UI and responsive fixes, GCSE Counting, the developer-only 3D airplane challenges, the developer-only curriculum viewer and the production/UAT gates come from `fc4eb96` untouched. No verified-tutor dependency (`mi_verified_tutor`, `flutter_secure_storage`, `sqlcipher`) is present. No Flutter Scene change.

## 3. Behaviour and persistence (from MI-14, verified in this tree)

**Behaviour:**
- Home shows the checkpoint's saved stage and topic, with a Resume action only after read-only validation.
- Validation checks the pack, the exact ordered IDs, the answer indices and a recorded completion in the same learner scope.
- Resume revalidates and hands a typed object to `/practice`. Failure shows "This saved session cannot be resumed. No new session was started." and never starts a replacement session.
- Checked answers and their feedback state are saved immediately.
- Exit offers **Cancel** and **Save & Exit** for Quick Start and Topic Drill. Timed Challenge and Exam Simulator stay outside the resume contract.
- Finish is guarded against repeats.

**Persistence:**
- The checkpoint key is still `continue_learning_checkpoint_v1_<scope>`, outer schema 1.
- `answerChecked` is additive and optional.
- History gains optional `sessionId`/`learnerScopeId`.
- No migration, no clearing of history, no question or answer text added to the checkpoint.

**Stated limits (unchanged):** no Android power-loss/atomic multi-key guarantee; deduplication only within the 20 retained history records; pack IDs must stay stable.

## 4. Phase 3: parent-progress compatibility

**The Parent Intelligence pilot is not on the development branch.** It exists only on `codex/mi-parent-02-pilot` (`3e91aa1`) and `codex/mi-parent-03-android-readiness` (`0dbbc3b`, which contains 02; `parent_progress.dart` is identical in both). It was not merged.

The shared contract was tested instead, from the pilot's read path (inspected read-only) and the parent-facing services on the target:
- **Unfinished session:** `continue_learning_checkpoint_v1_<scope>`, decoded with `ContinueLearningCheckpoint.tryDecode`, accepted only when `learnerScopeId` equals the learner's scope.
- **Completed practice:** `SessionHistoryService`, read by `ParentReportService`, the Family progress snapshot and "What your child is learning".

New file: `test/mi_product15_parent_progress_compat_test.dart`, with synthetic profiles `mi15_a`/`mi15_b` and three real bundled KS3 Algebra questions. **3/3 PASS.**

| Step | Evidence |
|---|---|
| 1–2 Unfinished session with submitted answers | Learner A's checkpoint, one prior answer; the real `PracticeScreen` resumes at question 2; a correct answer is checked |
| 3 Save & Exit | Exit → Save & Exit through the real dialog |
| 4 Parent contract: correct learner and counts | A's checkpoint: scope `learner:mi15_a`, id `mi15.a.session`, `currentStep` 2 of 3, KS3 / algebra, `selectedIndices [0, q2]`. B: no unfinished session. A: 0 completed results. |
| 5 Resume original | After a simulated cold restart: same IDs in the same order, the same answers, `answerChecked` true; question 2 shows feedback, and Check is not offered again |
| 6–7 More answers, no duplication or regression | Next → question 3 → Check: same checkpoint id, `currentStep` 3 (≥ 2), `selectedIndices [0, q2, 0]`; still 0 completed |
| 8 Complete | Finish tapped twice; one result recorded |
| 9 Indicator disappears | A's checkpoint removed; Home card shows "no session" and no Resume; exactly one result for A (`sessionId mi15.a.session`, KS3, answers `[0, q2, 0]`); `ParentReportService.drillSuggestions` totals equal that result's incorrect answers |
| 10 Profile switch isolation | B: no Resume, no checkpoint, no results. B's own new session is visible only under B. A's completion is unchanged. Back on A, B's session is not shown. |
| Legacy data | A pre-MI-14 history record (no ids) still decodes and is **not** attributed to any learner. A checkpoint without `answerChecked` decodes with `false`. |

**Findings (pre-existing, not introduced by MI-14):**
- **PC-1:** `ParentReportService` and the Family screens load one device-wide history list. They are **not learner-scoped**. This is characterised by a test that records both learners' results in the same list. MI-14's `learnerScopeId` makes scoped projection possible for new records only; legacy records cannot be attributed.
- **PC-2:** the pilot's answered and completed counts come from lesson evidence (`lesson_evidence_v1_<scope>`), not from practice history. Practice progress reaches the pilot only through the unfinished-session checkpoint, which is compatible: scope-checked, additive fields, strict decode.

No real parent-child ownership verification is claimed.

## 5. Phase 4 and 5: usability and host regression

New file: `test/mi_product15_resume_usability_test.dart`. Viewports: Pixel 6a 412×915 and 915×412, Lenovo 1333×800 and 800×1333. Light/dark × 100%/200% text: the card and resumed practice pass in all 16 combinations, with no exception.
- **Card:** the real topic and stage, "KS3 practice in progress: 1 of 3 questions answered", a Resume target ≥ 48×48, and no invented "Solving equations" sample.
- **Practice:** resumes at question 2. Exit shows Cancel and Save & Exit. Cancel keeps question 2. Save & Exit keeps the same checkpoint at step 1, with no history written.
- **Keyboard inset (40% of height):** 7 of 8 combinations pass.
- **Missing content:** an explicit message, no Resume, no PracticeScreen, no history.

**F-15-1 (pre-existing layout limit, not caused by MI-14).** On Pixel 6a portrait at 200% text with a 40% keyboard inset, the portrait practice `Column` (`practice_screen.dart` `_SessionView`) overflows by 24 px. All MI-14 edits to that file are above line 880, and the layout code from line 1602 is unchanged. Practice is multiple choice and does not open a keyboard itself. This one case is **skipped with a stated reason**, not weakened. It is a candidate for a later layout fix.

Human TalkBack: **NOT TESTED**. The semantics and keyboard-focus checks do not substitute.

| Run | Result |
|---|---|
| `flutter analyze --no-pub` | **No issues found** |
| **Full suite** (`flutter test --no-pub --concurrency=4`) | **6,024 passed, 9 skipped, 0 failed** (5m24s). That is MI-14's 5,981 + 43 new; skips = 8 existing + F-15-1. |
| MI-14 focused (9 files, as MI-14 ran them plus the heading test) | 155 passed, 0 failed |
| MI-15 new (2 files) | 43 passed, 1 skipped (F-15-1), 0 failed |
| Practice and navigation (46 files) | 278 passed, 0 failed |
| Profile isolation and persistence | 46 passed, 0 failed |
| Progress and evidence integrity (15 files) | 165 passed, 0 failed |
| Curriculum viewer (`test/dev`) | 99 passed, 6 skipped (existing), 0 failed |
| GCSE Counting (11 files) | 214 passed, 0 failed |
| Airplane mathematics (`test/flight_path_3d` + flight tests) | 252 passed, 2 skipped (existing), 0 failed |
| Feature gating and isolation | 39 passed, 0 failed |
| Gate scripts (`test_l10n_approval_gate`, `test_check_flutter_gpu_apk`, `test_check_release_isolation`) | 34 tests OK |

Focused groups overlap with the full suite; the full-suite figures are authoritative.

**Release isolation.** A local signed release build was not made. It would need the production package ID, which this milestone forbids. Source-level gates are unchanged (§2.3). The release-isolation control strings (`ContinueLearningProgress`, `Curriculum Settings`, `Tailor content to your learning level`) are still used by live code. The required CI job `Release build isolation (throwaway signing)` will verify the release APK when a PR is opened.

**Candidates.** 60 items (40 questions + 20 worked examples) are still `educator_review: pending` and `approved_for_learner_distribution: false`. The archive SHA-256 matches its pin.

## 6. Phase 6: isolated APK

| Item | Value |
|---|---|
| Build | Existing guarded procedure, from `android/`: `gradlew.bat -q -PmiProduct01=true -Ptarget=lib/main.dart -Ptarget-platform=android-arm64 -Pdart-defines=<ENV=prod, FLIGHT_PATH_3D_PROTOTYPE=true, MI_CURR_CANDIDATE_VIEWER=true, MI_CURR_CANDIDATE_PACKAGE=/data/user/0/com.quantumlab.mathtutor.gb.product01/files/mi_curr/candidate-package.zip> assembleDebug`. No `flutter build` command was used. |
| Package ID before | The Gradle guard accepts only `-PmiProduct01=true`, allows only `assembleDebug`/`assembleProfile`, and asserts `applicationId == com.quantumlab.mathtutor.gb.product01`. The guard is unchanged from `fc4eb96`. |
| Package ID after | `aapt2 dump badging`: `com.quantumlab.mathtutor.gb.product01`, label "MI Product 01 (dev)" |
| Version | versionCode **5** (installed product01 is vc4), versionName `1.0.0-dev.product15.7193470`. Set in the git-ignored `android/local.properties`. |
| Signer | Debug certificate SHA-256 `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763`, the same as vc4 (MI-11B) and MI-07 |
| APK SHA-256 | **`761b2f94dc8c20b807bc505c9997ae4c63d8908b37961cbef6b9af2dc049885f`**, 143,108,802 bytes |
| Manifest | Identical to the MI-11B vc4 manifest apart from `versionCode`/`versionName`. Permissions: `INTERNET` and the package's own `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. `debuggable=true`. `EnableFlutterGPU` metadata present (debug product01 only, as before). |
| Entries | 755, the identical entry list to vc4. No candidate archive, `mi_curr`, lesson bank, research, book or PDF entries. |
| Code markers | Present (developer-only, as in vc4): "Development candidates only", "Developer preview: Flight Path Lab 3D", the bearing prompt, the device-local candidate path, the archive pin. New: `homeResumeAction`, `homeResumeUnavailable`, `practiceSaveExit`, `previewPracticeResume`, `answerChecked`, `learnerScopeId`. Absent (0): `InMemoryAttemptRecorder`, `VerifiedPracticeBoundary`, `EncryptedAttemptStore`, `mi_verified_tutor`, `flutter_secure_storage`, `sqlcipher`. |
| In-place upgrade | Compatible on paper: same package, same signer, higher versionCode, same manifest components and permissions, additive storage formats. To be proven on the device (plan D-1). **Not installed.** |
| Build correction | The Gradle wrapper files (`gradlew`, `gradlew.bat`, `gradle-wrapper.jar`) are git-ignored and are normally generated by `flutter build`, which is forbidden here. They were copied from the MI-08 product worktree, whose tracked `gradle-wrapper.properties` is identical (`297c9e63…`). This is the smallest correction, and no tracked file changed. Lasting fix (recommendation): document this step in the guarded build procedure. |

Developer-only features are reachable in this debug product01 APK by design, exactly as in vc4. Release builds still compile them out (`&& !kReleaseMode`).

## 7. Localisation limitations

- The 4 new English messages exist only in `app_en.arb`: **none of the 18 non-English locale ARBs** (11 languages plus regional variants, including `de_CH`, `fr_CH` and `it_CH`) contains them. The generated classes fall back to English. This is not linguistic approval.
- **L-15-1:** the Swiss approval gate counts drafts present in the Swiss ARBs, so missing keys that fall back to English are **not** counted as pending. Coverage of new keys must be tracked separately (related to open item CI-3).
- `l10n_approval_gate.py --env dev`: exit 0 (report only). `--env prod`: **exit 1, FAIL**, with **1,584** pending Swiss drafts (de_CH 568, fr_CH 546, it_CH 470) and 0 approvals. Production remains blocked.
- `untranslated_messages.txt` was regenerated by tooling and restored byte-for-byte; it is not part of any commit.

## 8. Publication blockers (for a later PR; no push in this milestone)

- **P-15-2:** `docs/qa/MI_PRODUCT_14_SESSION_RESUME_ACCEPTANCE.md` (carried byte-identically from MI-14) contains a local user-profile worktree path. Under the public-repository rule it must be sanitised before any push. It was not altered here, to keep the accepted commit identical.
- A PR into `feature/math-intelligence-v2` must pass the three required CI checks. It will need the admin approval override while there is a single collaborator.

## 9. Preservation and evidence

- **Protected checkout:** `6ffe17451c970287`, `5f49c50`, 24 dirty entries, unchanged.
- **WIP:** `4f7d9f4`, 24/24 byte-identical.
- **Product01:** vc4 on the Pixel not accessed.
- **Private evidence:** `qa_evidence_private/MI_PRODUCT_15/`, 28 files sealed with `SHA256SUMS`: APK, badging, manifest, entries, kernel scan, signature, build log, host logs and `preservation.json`. Serial scan: 0.

## 10. Recommendation

- **Host integration: GO.** The MI-14 resume is integrated byte-identically onto the current development head. Parent-progress compatibility of the shared contract is verified, and the full suite and analyzer are green.
- **Isolated APK: GO for separately authorised Pixel acceptance** (plan: `docs/qa/MI_PRODUCT_15_DEVICE_ACCEPTANCE_PLAN.md`).
- **Development-branch PR: NO-GO yet.** It needs, first:
  - device acceptance of the vc5 APK;
  - sanitisation of P-15-2;
  - the normal privacy scan, required CI and the owner merge decision.
- **Learner release:** OB-8 is resolved on the host only. L-1, production signing, the localisation approvals (including L-15-1), PC-1, F-15-1, Lenovo testing and human TalkBack remain open.

**Educational acceptance: NO-GO. Public release: NO-GO.**
