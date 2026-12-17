# MI-PRODUCT-09: product progress accuracy, accessibility, tablet layout and PR readiness

| Item | Value |
|---|---|
| Date | 2026-12-16 |
| Branch / worktree | `integration/mi-product-08-dev`, `D:/AI/Quantumlab/apps/edex/unified_math_tutor_product08` |
| Base | `a0ad014` (MI-PRODUCT-08 report) |
| Fix commit | `54b4ce3` (plus the commit adding this report) |
| Scope | Host only. No device access, no APK build or installation, no push, no PR. |
| Result | OB-4, OB-5 and OB-6 corrected with host-verified tests. T-1 disposed of: root cause measured, smallest change made. Full suite **5,963 / 8 skip / 0 fail on both runs**; analyzer clean. |
| Recommendation | Remote PR **preparation**: **GO, subject to owner push approval**. PR **merge**: **NO-GO until** the release-build check and the physical-device checks in §7 are done or explicitly accepted. Educational acceptance: **NO-GO.** Public release: **NO-GO.** |

## 1. Baseline (Phase 1)

| Check | Result |
|---|---|
| HEAD | `a0ad014` on `integration/mi-product-08-dev`, clean |
| Earlier MI-09 or equivalent repairs | None. No branch, commit or report; `home_shell.dart:1415` still had `value: 0.35`. |
| Reports read | MI-PRODUCT-08 integration report, MI-07 acceptance and merge gate, MI-06 polish acceptance |
| Preserved WIP | `wip/fmiv2-5f49c50-20261216` = `4f7d9f4`. **24 of 24** blobs equal the protected files' raw bytes (`git hash-object --no-filters`), checked against the sealed MI-08 `blob_identity.txt` at both start and end. |
| Protected checkout | `5f49c50`, fingerprint `6ffe17451c970287` at start and end. Not modified. |
| Evidence and APKs | All sealed sets verify (30 at start; 31 with MI-PRODUCT-09). This includes the MI-04 and MI-07 APKs. |

## 2. OB-4: truthful Continue Learning progress (Phase 2)

**Root cause.** `_ContinueLearningCard` drew `LinearProgressIndicator(value: 0.35)` under a fixed, per-stage topic suggestion. No learner data fed it, so every learner saw 35 % at all times.

**Evidence that exists.** The app already persists exactly one resumable activity per learner scope, `ContinueLearningService` (`continue_learning_checkpoint_v1_<scope>`), and its summary model was written for "a future Home consumer". `PracticeScreen` saves it after each answered question and deletes it when the session finishes (`markCompleted`). The only activity type is `practiceSession`. Nothing else in the app records progress toward a "topic" that this card could honestly show.

**Definition** (`lib/shared/continue_learning_progress.dart`):

| Term | Meaning |
|---|---|
| Numerator `answered` | Questions answered in the current learner's in-progress Practice session: the checkpoint's `currentStep`, the index of the next unanswered question |
| Denominator `total` | Questions in that same session: `totalSteps` |
| Excluded | Topic completion, answer accuracy and streak. They are never mixed in. |
| No evidence | No checkpoint, a non-practice activity, `total ≤ 0`, or `currentStep` outside `0..total`. Then there is **no** progress value. |

**Card behaviour** (`home_shell.dart`, `_ContinueLearningProgressRow`; it rebuilds on `ContinueLearningService.updateSerial`):

| State | Shown |
|---|---|
| Session in progress | "KS3 practice in progress: 3 of 10 questions answered" and a bar at 0.3. The bar is excluded from semantics, so the card is spoken with the numbers, never a bare "30 %". |
| Loaded, no session (fresh profile, or a session just finished) | "No practice session in progress", with no bar |
| Service not yet loaded, or unusable counts | Nothing. No claim is made. |

The stage topic suggestion and the tap target (`/practice`) are unchanged. Nothing is written to storage: the card only reads. No learner data is migrated.

**Localisation.** There are two new keys, `homeContinueSessionProgress` (placeholders `stage`, `answered`, `total`) and `homeContinueNoSession`.
- English is the template.
- The `de_CH`, `fr_CH` and `it_CH` texts are drafts marked **PENDING LINGUISTIC REVIEW** and listed in `docs/l10n_approvals/required_keys.json`.
- The pinned gate counts in `scripts/test_l10n_approval_gate.py` and `scripts/test_release_build_gate.py` were updated: 566/544/468 → **568/546/470**, total 1,578 → **1,584**.
- Other locales fall back to English through gen-l10n, as for every recent key.
- The production l10n gate still FAILs. It already did, because of the pre-existing Swiss drafts.

## 3. OB-5: selected-stage accessibility (Phase 3)

**Root cause.** The four stage chips were bare `GestureDetector`s. They had no button role, no selected flag and no focus, so keyboard and switch users could not reach them. The selection was also copied once into local state when the screen opened.

**Repair** (`curriculum_settings_screen.dart`):
- Each chip is a `Semantics(container, button, selected, inMutuallyExclusiveGroup)` over a `Material` + `InkWell`. That gives focus, the Enter/Space activate action and an ink response, with a minimum size of **48 × 48 dp**. The visual style (border, colour, weight) is unchanged.
- The screen listens to `CurriculumService.notifier`, so the selected state always follows the saved stage, including a change made elsewhere while the screen is open. A tap still updates the screen immediately and saves through `CurriculumService.select`.
- The Learning Mode options get the same `selected` semantics; their check icon was silent. Their local-only behaviour is unchanged (see OB-7).

Human TalkBack acceptance is **not** claimed (§7).

## 4. OB-6: Curriculum Settings tablet geometry (Phase 4)

**Root cause.** The body was `Center` → `ConstrainedBox(maxWidth: 430)` → `SingleChildScrollView` → a start-aligned `Column`.
- Short content was therefore centred vertically, about 400 px below the app bar on the Pixel.
- The Key Stage card shrink-wrapped its chip row, so it was narrower than the Learning Mode card.
- Tablets got a fixed 430 px phone column.

**Repair.** The body is now `SingleChildScrollView` → `Align(topCenter)` → `ConstrainedBox(maxWidth: AppResponsive.contentMaxWidth(context))` → a stretched `Column`.
- Content starts 16 dp below the app bar.
- Both cards share one width:

  | Viewport | Width |
  |---|---|
  | Phone | Full width |
  | 600–1023 px | 680 px |
  | ≥ 1024 px | 760 px |

- Cards are centred horizontally. The existing app-wide reading-width helper keeps line lengths readable.
- Colours, radii and type are unchanged.

## 5. T-1: KS4 percentages test (Phase 5)

**Bounded profile.** A temporary test, removed afterwards and never committed, measured on the host with nothing else running:

| Operation | Time |
|---|---|
| `JsonlPackLoader.load(KS4)`: 18,462 rows parsed + quarantine | 0.99 / 0.83 / 0.80 s (3 calls) |
| Manifest load | 38 ms |
| Topic loop: 11 KS4 topics × (Topic Drill, Quick Start), 16 ready outcomes | **13.6 s** |
| Plain `File` read + decode of the same pack | 0.23 s |

**Root cause.** Every *ready* resolver outcome calls `JsonlPackLoader.load`, which parses the whole stage pack again; nothing caches parsed rows. The single test did about 21 full parses: 1 global, 16 topic outcomes and 4 locales. That took about 29 s alone, at the 30 s default limit. Under full-suite parallel load it exceeded the limit once (MI-08 run 1). In the MI-09 full-suite log the same work spans about 34 s (256 s → 290 s).

**Production assessment.** The app parses one pack per Practice launch, about 0.8–1 s on the host. That is a known cost, not a correctness defect, and the test's repetition is test-only. Caching parsed packs in production would change memory use, the mutability of returned rows and the per-load quarantine diagnostics. That is not justified by this finding, so it is recorded as **P-1** (performance follow-up) and was not changed.

**Change.** The single test is split into four tests with **identical assertions**:
1. global Quick Start (17,921 rows, no inexact row);
2. Topic Drill for every KS4 manifest topic;
3. topic Quick Start for every KS4 topic;
4. every locale through the loader, with the audit trail.

No timeout was extended, nothing was skipped and no assertion was removed.

| Measurement | Before | After |
|---|---|---|
| Time per test | ~29 s alone, ~34 s under load (one test) | ≤ ~7 s alone, ≤ ~14 s under full-suite load (four tests) |
| Tests in the file | 13 | 16 |
| File total | 29 s | 29 s, unchanged |

## 6. Verification (Phase 6)

All runs on Flutter 3.47.7 / Dart 3.13.5 in the clean worktree.

| Run | First run | Rerun |
|---|---|---|
| `flutter analyze` | No issues | — |
| **Full suite** | **5,963 pass, 8 skip, 0 fail** (430 s) | **5,963 / 8 / 0** (412 s) |
| `mi_product09_polish_test.dart` (new, 38) | 38 / 0 | — |
| Same 38 against the **pre-fix** Home and Settings code | 5 pass / **33 fail** (all OB-4 widget, OB-5 and OB-6 cases), showing the tests detect the defects | — |
| Light and dark layout matrices: MI-01 overflow and layout, MI-06 dark matrix, text-scaling sweeps, polish audit, theme representative screens | 2,030 / 0 | — |
| Curriculum viewer (`test/dev/`) | 99 / 6 skip / 0 | — |
| Airplane mathematics (`test/flight_path_3d/`) | 221 / 2 skip / 0 | — |
| GCSE Counting (11 files) | 214 / 0 | — |
| Gating, MI-06 polish, MI-04 practice journey | 50 / 0 | — |
| Practice, navigation, navigator-key, progress, Continue Learning, canonical learner state | 412 / 0 | — |
| Swiss and localisation tests | 63 / 0 | — |
| T-1 file | 16 / 0 | — |
| Product01 defines (`ENV=prod`, 3D flag, viewer flag, package path), with MI-09 | 407 / 9 skip / 0 | — |
| Gradle guard `-PmiProduct01=false` | Rejected ("must be omitted or exactly true") | — |
| `test_l10n_approval_gate.py` | 3 failures: the pinned counts (expected after adding drafts) | **22 / 0** after the pin update |
| `test_release_build_gate.py` | 1 failure: the same pinned counts | **43 / 0** after the pin update |
| `check_enabled_l10n.py --env prod` | FAIL: 1,584 pending drafts, 0 missing keys. Production stays blocked, as before. | — |

The full suite rose from 5,922 to 5,963, which is exactly the 38 new tests plus 3 from the T-1 split. All 60 curriculum candidates remain educator-pending, and the archive hash `e9788bdf…` is unchanged (`test/dev/`).

## 7. Remaining requirements before merging

| ID | Requirement | Status |
|---|---|---|
| R-3 / R-6 | Real **release build**: `build_release.ps1`, or CI with signing, plus `check_flutter_gpu_apk.py` and a check of the release menus showing the 3D lab and viewer unreachable | **NOT RUN.** It needs signing material, which this task must not touch. Host `!kReleaseMode` tests pass. The release wrapper will fail anyway on the l10n approval gate until the Swiss drafts are approved. |
| A-1 | Lenovo physical tablet acceptance, including the OB-6 layout | **NOT TESTED.** Host viewport tests are not physical acceptance. |
| A-2 | Human TalkBack acceptance, including OB-5 and the OB-4 spoken card | **NOT TESTED.** Semantics are host-verified only. |
| D-P | Pixel re-check of OB-4, OB-5 and OB-6 on an APK of `54b4ce3` (guarded product01 path) | Not done. Device access is out of scope. |
| L-10N | Linguistic review of the 6 new Swiss drafts (2 keys × 3 locales) | Pending. It joins the existing 1,578. |
| R-1 | Flutter 3.47.7 on CI and developer machines | Needed for the PR |
| R-2 | `flutter_scene` pin `855a0d5` | Unchanged. Mirror or vendor before public release. |
| L-1 | 3D GPU memory | **OPEN WITH CHARACTERISATION.** Budgets unchanged. |
| P-1 | Production re-parses the stage pack on every Practice launch (~0.85 s on the host per load) | Performance follow-up. Not a defect. |
| OB-7 | Curriculum Settings "Learning Mode" choice is local state only and is not saved | Recorded, not changed (no new features) |
| D-1 | Stale comment naming `mi_product01_boundary_test.dart` | Doc nit (MI-08) |
| E | GCSE Counting educator sign-off; 60 candidates educator-pending | Educational acceptance |

## 8. Branch topology (end of MI-PRODUCT-09)

| Ref | SHA | Where |
|---|---|---|
| `origin/feature/math-intelligence-v2` (target) | `5f21fa2` | Remote, re-read with `git ls-remote` at the end of this task |
| `integration/mi-product-01` (MI-07 source) | `113ce4a` | Local |
| **`integration/mi-product-08-dev`** (PR source) | `54b4ce3` + this report | Local. **59 ahead of the target, 0 behind** before this report; still a fast-forward. |
| `wip/fmiv2-5f49c50-20261216` | `4f7d9f4` | Local. Byte-exact WIP preservation, not for merge. |
| Protected `feature/math-intelligence-v2` | `5f49c50` + 24 entries | Untouched, fingerprint `6ffe17451c970287` |
| tag `pre-mi-product-08-5f21fa2` | `5f21fa2` | Local rollback anchor |

The WIP data is protected. The protected checkout was only read, by the fingerprint and `hash-object` checks. Its byte-exact copy on `4f7d9f4` still matches 24 of 24.

**WIP overlap added by MI-09.** MI-09 changes 14 files that are also among the WIP's 24 entries:
- `lib/l10n/app_en.arb`: MI-09 adds two keys after `homeContinueKs5Subtopic`. The WIP's ARB changes are to other keys (Appearance, Early Maths and others) and touch no `homeContinue*` key.
- the 13 generated `lib/l10n/app_localizations*.dart` files.

These files already diverge between the WIP and the 81 mainline commits it predates. When the WIP is later rebased, follow MI-07 §4 step 6:
1. merge the ARB by key;
2. run `flutter gen-l10n`;
3. never hand-merge the generated files.

The one real code conflict remains `parent_teacher_tools_screen.dart`, which MI-09 does not touch.

**Rollback.**
- Before a push: move `integration/mi-product-08-dev` back to `a0ad014` in its own worktree, which drops the two MI-09 commits. Nothing on the remote changes.
- After a merge: `git revert` the MI-09 commits in a new PR.

## 9. Evidence

`D:/AI/Quantumlab/apps/edex/qa_evidence_private/MI_PRODUCT_09/` holds 15 files sealed with `SHA256SUMS`:
- both full-suite logs;
- all targeted-run logs;
- the MI-09 test log on the fix and on the pre-fix code;
- `SUMMARY.txt`.

It contains no device serial and no signing material.

## 10. Decision

| Decision | Outcome |
|---|---|
| OB-4, OB-5, OB-6 host fixes | **PASS** |
| T-1 | **Disposed of.** Measured cause (repeated full-pack parsing in one test); split into four tests with the same assertions; no timeout change; P-1 recorded. |
| Development integration remains safe and reproducible | **Yes.** Still a fast-forward of `5f21fa2`; gates unchanged; full suite stable twice. |
| Remote push of `integration/mi-product-08-dev` and PR **preparation** | **GO, subject to separate owner approval** of the push |
| PR **merge** into `feature/math-intelligence-v2` | **NO-GO for now.** It requires R-3/R-6 (release-build check), D-P (Pixel re-check of the MI-09 UI), CI green on Flutter 3.47.7, and A-1/A-2 completed or explicitly accepted as open by the owner. Use a merge commit. |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |
