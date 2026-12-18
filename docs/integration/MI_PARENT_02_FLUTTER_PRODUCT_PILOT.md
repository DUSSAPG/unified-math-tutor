# MI-PARENT-02 — Developer-only Flutter product pilot

Educational acceptance: **NO-GO**. Public release: **NO-GO**.

## Baseline and isolation

Accepted development merge: `fc4eb963097d8b2a8cf01953b0d9f4db052f0f31`, the existing `origin/feature/math-intelligence-v2` ref. The local branch of that name remains at ancestor `5f49c50d97c035bafa04aacbb13f9a81f0c1cb45` in the protected checkout with uncommitted changes. It was not reset, updated or used as an uncommitted base.

Clean worktree created from the exact accepted merge:
`<user-home>/.codex/worktrees/mi-parent-02/unified_math_tutor`, branch `codex/mi-parent-02-pilot`, attached to this chat. Initial worktree had no changes. The protected original checkout and its uncommitted files are preservation references only. No equivalent Parent Intelligence workspace existed in the accepted tree.

MI-PARENT-01 is verified in the WSL repository at commit `ef81b4f9b86405c910ed802d0fc82c29ab44ff46` (current successor MI-CURR-08 `e1eb6ac98e9df2c8492b3149ae6f2baccb725e6f`). Its six-module blueprint and 15 draft concepts were inspected. The private original-concept specification SHA-256 is `4da5ae7d825dae017b03cdb15d556f81c80745f918418d894e48f332a2eeba71`. None of the three parental books is eligible or read as source text; this implementation copies no book passages, research chunks, inventories or provenance files into Flutter.

## Existing functionality reused

- Parent/Teacher onboarding and Profile already provide local roles and `LearnerProfilesService` identities. The pilot requires an explicit selection from that existing roster; it does not create accounts/profiles or migrate progress.
- Parent/Teacher Tools and `ParentGate` already enforce the enabled switch and a session PIN grant. The pilot reuses that gate with **no Family Studio grace access** and also requires the existing parent/teacher role.
- Profile already hosts a default-off curriculum candidate developer entry. The pilot follows its entry-card pattern using the accepted RouteLinkCard, app colours/fonts, cards and safe root Back navigation, with a stricter debug + dev gate.
- `LessonProgressService` has profile-scoped lesson evidence; `LearnerScopeId.learnerProfile` defines the scope identity. The pilot reads the existing wire records directly, without initialising a writer, creating account tokens, quarantining or clearing records.
- `ContinueLearningCheckpoint.tryDecode` supplies a corruption-tolerant read of the one unfinished practice checkpoint per scope. No restore/discard action is offered by this viewer.
- Journey, practice history and ParentReportService were inspected. Their older `practice_session_history` is device-wide and has no owner ID. **It is not read, assigned to a child or migrated.** The existing PDF report/drill suggestions are not invoked because their history cannot establish ownership here.
- Existing Family Maths, Family Studio, parent recall cards, Profile and PIN screens remain unchanged. The new drafts are not represented as approved Parent Companion Cards or a mastery ledger; the design contract's mandatory objective/availability fields are not fabricated.

## Entry and navigation

Compile/run a debug development build with:

```sh
flutter run --dart-define=ENV=dev --dart-define=MI_PARENT_PILOT=true
```

Profile → **Developer preview: Parent Intelligence** → `/dev/parent-intelligence`.
The entry and route are absent by default and in prod/UAT, profile-mode and release builds. The screen independently checks the gate, so direct construction cannot bypass it. The environment must be exactly `dev`; unknown environments do not enable it.

Use the existing Parent/Teacher Tools flow to enable tools and unlock/create the PIN if prompted. No PIN is granted by the pilot. Back from a locked gate returns to its caller; a direct locked route falls back to existing Parent/Teacher Tools. The workspace has persistent Back and Close buttons; a normal push returns to Profile, and a direct route has `/profile` as its safe fallback. Normal learner navigation gains no parent guidance or activity entry.

Three bounded areas use wrapping navigation buttons and one scrollable body:

1. **My Child's Progress:** explicit selected learner, stored session/answer counts, recent recognised topics, unfinished checkpoint and dated activity where records exist.
2. **Coach My Child:** five expandable original coaching drafts, all labelled Draft / Educator review pending.
3. **Maths at Home:** five expandable original activity candidates, with concept, proposed audience, materials, steps, conversation prompt, verification requirements and pending review labels. There is no activity-completion button or progress write.

Generic draft cards can be browsed without loading a child record. No profile is selected automatically. Changing the pilot selection does not change the app's active learner or child-name preferences. External active-profile changes, removal of the selected profile and backgrounding clear the pilot selection. Role/access changes remove the view through existing signals/gates. Reopening requires a fresh explicit selection.

## Evidence-backed fields and limits

| Display | Authoritative existing input | Meaning / limit |
|---|---|---|
| Completed practice sessions | Valid `practice_session_completed` records under `lesson_evidence_v1_learner:<id>` | Count of stored completions, not mastery or all device-wide sessions |
| Questions attempted (recorded answers) | Valid `question_answered` records in the same scope | Recorded answer events; not questions merely presented or entire completion-summary totals |
| Correct recorded answers | Those answer events with result `correct` | Recorded correctness only; assistance/justification are not inferred |
| Recently practised topics | Valid answer/completion lesson IDs resolved through existing LessonCatalogService index and a bounded display-label map | No topic guessed from a question or unknown lesson; no objective coverage claim |
| Unfinished practice | Matching scope/version decoded checkpoint, currentStep and totalSteps | The one recorded checkpoint, not a count of all historically abandoned sessions |
| Recorded activity over time (UTC) | Answer timestamps grouped into UTC dates, only shown with at least two dated groups | Observed counts only; different questions/help are not comparable attainment measures |

Completion summaries and answer events are **not added together** to inflate question counts. Existing session-instance/content identities deduplicate replays; conflicting records are excluded and flagged. Legacy records without instance IDs are deduplicated only when their canonical contents are identical; differently dated records remain distinct. Counts cannot establish unique real-world attempts where older storage has no event identity.

Schema/scope/type/count/timestamp errors are excluded, never repaired or deleted. Some unavailable/unsupported/conflicting records produce a visible partial-evidence notice. No usable records yields an honest empty state; unavailable loading yields a retry state with no previous learner's data. Unknown topics/checkpoints are not filled with guesses. No mastery score, curriculum completion, grade prediction, emotional/ability diagnosis or automatic recommendation is calculated.

## Ownership and privacy

`ParentProgressController` clears the prior snapshot synchronously before each load, including refresh, and rejects stale results by request generation as well as the returned learner ID. An A→B→A cycle cannot revive the original A request. Failed, mismatched or disposed requests cannot restore old UI. No fallback to another scope, device guest or unscoped history is permitted.

Existing profiles/roles and the local PIN are **not verified family ownership or a secure parent authentication system**. They do not establish legal parental authority or isolate unrelated families sharing a device. Consequently the pilot remains developer-only, accepts synthetic host test data and is not approved for real parental deployment. A future real-data product needs a separately reviewed existing access-contract integration; no new authentication system is introduced here. No learner records, raw answer text, email, notes or credentials are logged, uploaded, shared or migrated.

## Original draft integration

Four coaching concepts retain their MI-PARENT-01 concept IDs (`COACH.01`–`COACH.04`) with editorial MI-PARENT-02 draft wording for discussion/help/reasoning/routines. One new original draft `MI.PARENT02.COACH.PROGRESS` covers observing actual recorded actions without mastery/ability inference. MI-PARENT-01's teacher-preparation card is not relabelled as a progress card. All five are pending educational review; the static typed collection is not a runtime AI service or approved curriculum pack.

Home concepts retain `MI.PARENT01.HOME.01`–`HOME.05` (equal strips, pretend percentage price, labelled ratio drawings, a balance drawing and quarter-turn corner), expanded into original draft materials/steps/prompts. The proposed upper-KS2-transition/KS3 audience comes from the blueprint and is explicitly unapproved; no age, tier or objective is assigned automatically. Mathematical check descriptions are requirements for review, not a claim of educator approval.

English developer copy is deliberate, consistent with the existing candidate viewer. No ARB, generated localisation or translation approval changes belong to this feature. WSL content/provenance remains untouched. All six parent modules were considered; only the three requested areas are implemented. Weekly plans, teacher messaging, PDF exports, parent authentication and verified-tutor security are out of scope.

## Development tooling and remaining gates

Installed SDK used: Flutter 3.47.7 / Dart 3.13.5, required by the accepted development line's already-pinned Flutter Scene dependency. No package/model/toolchain was downloaded or upgraded. Offline pub resolution used existing shared packages. The checkout's existing relative dependencies require host links from `<user-home>/.codex/packages/{flutter_shared_models,flutter_shared_ui,coachsuite_exam_engine}` to the corresponding existing `<workspace>/Quantumlab/packages/` folders. A fourth alias, flutter_shared_theme, supports the existing transitive dependency. These are host path aliases, not vendored packages or source edits. Flutter Scene and the original pubspec/lock must remain unchanged.

Before any learner release: educator review of each coaching/activity draft, stage/prerequisite and mathematics review, parent-language/usability and accessibility/localisation review, real parent-access/privacy design and explicit production approval. Device testing is **not performed**. Recommended next step after review: separately authorised isolated synthetic-data Android acceptance on Pixel and Lenovo, preserving existing app identities/data and testing PIN, profile changes, lifecycle, rotation, large text and actual screen-reader behaviour. No installation is authorised by this report.


## Final recorded verification

- Enabled developer pilot: **39 tests passed**, including 16 layout combinations at Pixel 412×915 / 915×412 and accepted Lenovo 800×1333 / 1333×800 logical viewports, Light/Dark and 100%/200% text. All three areas are exercised, with expanded copy and Back/Close actions.
- Actual compiled prod gate: **3 passed** with the opt-in flag deliberately true. Actual compiled UAT gate: **3 passed** with the flag true. The default full suite covers the no-opt-in entry/route/screen refusal as well.
- Full Flutter suite: **5,980 passed, 8 existing skips**, zero failures (4m58s). The skips remain visible in the log; GPU/device/human acceptance is not claimed.
- Final analyzer: **No issues found** (7.7s). Offline bootstrap used existing local packages; pubspec.yaml, pubspec.lock, translations, generated baseline files, the Scene renderer and host-delivery script have no Git-content changes.
- Protected checkout: all **24 dirty/untracked files** retain their preflight hashes; the dirty file set and original HEAD are unchanged. Original 60-item archive remains SHA-256 `e9788bdfd5f70802be34a6555e0b5f17b947ea8541624ea214623402400e17fe`.
- Host renders with actual app fonts: `build/mi_parent02/screenshots/412x915_light_1x.png`, `915x412_dark_2x.png`, `800x1333_dark_2x.png`, `1333x800_light_1x.png`, plus the opposite light/100% or dark/200% variants for all four sizes. These are synthetic host images, not Pixel/Lenovo captures.

The first broad invocation found a missing Git Bash process PATH and a CRLF-sensitive existing source-text assertion. Git Bash was exposed to the test process; the affected baseline files were materialised as their exact accepted Git blobs with LF. A restoration-command failure was corrected from Git, and byte identities were checked before rerunning. The 47 checks in the two affected test files passed, followed by the clean full-suite run above. No assertion was weakened and no Scene logic changed. For reproduction, use Git Bash on PATH and an LF checkout (e.g. transient `core.autocrlf=false` when creating a clean worktree).

Durable local evidence: `build/mi_parent02/{focused.log,gate_prod.log,gate_uat.log,host_setup_recheck.log,full_suite.log,analyze.log,preservation.json,verification.json}`. The initial setup-failure log is retained separately. Build evidence is ignored by Git. No device access, APK build/installation, protected checkout edit, learner-data migration, translation approval, book processing, production activation, push or merge occurred.
