# MI-PRODUCT-01: Product consolidation, UI repair and 3D airplane maths pilot

| | |
|---|---|
| Date | 2026-12-14 |
| Worktree | `unified_math_tutor_product01` (new, isolated) |
| Branch | `integration/mi-product-01` (local only; not pushed, not merged) |
| Baseline | int02 `1d07776` (`integration/mi-int-02-flutter-flight`) |
| Toolchain | Flutter 3.47.7 (required by the pinned flutter_scene) |
| flutter_scene | `855a0d530be3599c1c1ad09e019701999a0e683f`, unchanged |
| Result | Developer-only integrated build: **Conditional GO** (host acceptance passed). Pixel testing needs separate owner authorisation. |

## 1. Final decisions

| Decision | Status |
|---|---|
| Developer-only integrated build | **Conditional GO.** Host acceptance passed (§7). No device run yet. |
| Pixel / Lenovo device testing | **Needs separate owner authorisation.** The Pixel was not touched. |
| Learner-facing verified tutor | **NO-GO.** Not integrated (§5, §6). |
| 3D Flight Path Lab, public | **NO-GO.** Developer-only. L-1 stays open with characterisation. |
| Educational release (GCSE Counting, tutor explanations) | **NO-GO.** Draft content; 0/41 explanation decisions made. |
| Public release | **NO-GO.** |

## 2. Inventory (Phase 1)

All checkouts were read-only in this milestone except the new worktree.

| Line | Location | HEAD / branch | State | Accepted changes | Open defects | Decision |
|---|---|---|---|---|---|---|
| Protected original | `unified_math_tutor` | `5f49c50` `feature/math-intelligence-v2` | 24 uncommitted entries (WIP) | None of the WIP is committed or accepted | — | **Not touched.** WIP not imported (§3.3). |
| MI-INT-01E/01F UI repairs | int02 ancestry | `2f207fc` (01E O-1..O-5), `a6b9cdb` (01F report) | clean | 01E learner polish, 01C/01F UAT fixes | TalkBack / PIN NOT TESTED in 01D | Included via baseline |
| MI-INT-02J 3D Flight Path Lab | `unified_math_tutor_int02` | `1d07776` `integration/mi-int-02-flutter-flight` | clean | SDK 3.47.7, dev-only 3D lab, GPU overlay + 2D fallback, handedness fix `94c1390`, compass `b0e6831`, start marker `6809c82`; 02G/02H accepted | **L-1** memory (OPEN, characterised; budgets 150/120 MB) | **Baseline** |
| GCSE Counting C1A–C1G | separate clone (`unified_math_tutor_c1a` git dir), worktrees c1a–c1g | `26ca317` `feat/gcse-c1g-teaching-accuracy` | clean | Lesson foundation, teaching components, recap route, isolated UAT entry (fails closed outside ENV=uat), primary-button contrast fix `b8b7c0e`, C1G accuracy corrections | **F-DEV-2** TalkBack cannot scroll Learn (FAIL); content AI-drafted (B-2), educator decisions blank | **Integrated** (merge `2196ba6`) |
| Verified tutor MI-AI-15..24 | `unified_math_tutor_mi_ai15` | `b2c6ddc` `feat/mi-ai-24-rollback-migration-safety` | clean | Package `mi_verified_tutor`, dev harness, Android miAi19/miAi22 identities | R-2 open, F-24-1, SEC-01..07, ED-01..05 open | **Left isolated** |
| MI-AI-25 | Codex worktree `mi-ai-25` | `b2c6ddc` | another session | — | — | Not touched |
| Existing MI-PRODUCT-01 | — | — | none found | — | — | Created new |

Ancestry: the GCSE C1 lineage and int02 both start at `5f21fa2`. The MI-AI lineage branches from `8e9caa5`, which is in int02's ancestry.

Overlap: between `5f21fa2..26ca317` (70 files) and `5f21fa2..1d07776` (110 files), the only shared path is `lib/app/router.dart` (the C1C `recap` route). Git merged it automatically, with no conflict.

## 3. Integration (Phase 3)

### 3.1 Commits on `integration/mi-product-01`

| Commit | Content | Source |
|---|---|---|
| `1d07776` | Baseline: 01C/01E/01F repairs, SDK 3.47.7, dev-only 3D lab | int02 |
| `2196ba6` | `--no-ff` merge of GCSE Counting C1A–C1G (9 commits, `39e2898..26ca317`) | c1 clone, imported as `import/gcse-c1g` |
| `8077a35` | MI-PRODUCT-01 layout repairs, flight challenges, boundary interface, isolated identity, tests | this milestone |
| (this commit) | The three MI-PRODUCT-01 reports | this milestone |

The integration priority from the brief was followed:

1. Layout and navigation repairs. These are the baseline plus §4.
2. Practice and diagnostic flows. These are the baseline, extended to 2.0× tests.
3. GCSE Counting components. Merged, but the content stays draft and gated.
4. Compatible curriculum UI. This was already in the baseline: the Topic Hub, the LC lessons, and coverage truth.
5. The developer-only 3D lab. Still gated.

### 3.2 Gates preserved

- The 3D route and developer entry exist only when `BuildFlags.flightPath3dDevEntry = FLIGHT_PATH_3D_PROTOTYPE && !kReleaseMode`. The challenges live inside that screen. This is covered by `test/mi_product01_gating_test.dart`.
- GCSE Counting draft content is assembled only by `lib/uat/gcse_c1d/main_gcse_c1d_uat.dart`, which fails closed unless `ENV=uat`. `lib/main.dart` imports nothing under `lib/uat/`.
- No `mi_verified_tutor` package, tutor harness, secure storage, keystore or auth dependency is in this branch. This is enforced by test.

### 3.3 Not integrated

| Item | Reason |
|---|---|
| Protected checkout WIP (Recall Cards intrinsic list and chip reveal, Learning Analytics reading-width card, Visual Maths landscape layout, KS4 percentage mapping, l10n edits) | Uncommitted, not accepted. The checkout must not be modified. The matrix (§4) finds no overflow on these routes in the consolidated branch. The Recall Cards chip reveal and the Visual Maths side-by-side layout remain candidate UX improvements for a later, owner-approved milestone. |
| Verified tutor (MI-AI-15..24) | Unfinished security (R-2, SEC-01..07) and educational (ED-01..05) blockers. Android identity and harness code must not reach learner navigation. |
| MI-AI-25 Codex work | Another session's work. |

### 3.4 Environment note

The new worktree first checked out with CRLF line endings (the system `core.autocrlf=true`). int02's checkout is LF. A source-reading test (`compass_annotation_test`) matched `\n` and failed only for that reason. Unmodified files were re-checked out with a per-command `-c core.autocrlf=false`; no Git configuration was changed. After that the baseline matched int02.

## 4. UI overflow repairs (Phase 2)

Summary below; full matrix in `docs/qa/MI_PRODUCT_01_LAYOUT_ACCEPTANCE.md`. 12 failing cases were reproduced, from 7 root causes. All are fixed without clipping, and each has a regression test that fails on the unfixed code (9/9 confirmed by stashing the fixes).

| # | Screen | Condition | Defect | Fix |
|---|---|---|---|---|
| L-01 | Onboarding: user type | Pixel landscape 2.0× | Fixed footer taller than the viewport: RenderFlex overflow 132 px; Continue off-screen | New `AdaptiveFooterLayout`. The footer is pinned only when it fits, otherwise it scrolls with the content. |
| L-02 | Onboarding shell (study profile, family preferences, every step) | Pixel landscape 2.0×; landscape with keyboard at 1.0× | Same pattern: overflow 26–228 px; Continue/Finish unreachable | `OnboardingShell` uses `AdaptiveFooterLayout` |
| L-03 | Privacy & Data | 2.0× on every viewport | Section header `Row` with unbounded text: 21 px right overflow | Header text `Expanded`, wraps |
| L-04 | Tutor action/credit chips | Pixel portrait 2.0× (keyboard open or closed) | Chip `Row` wider than its `Wrap` line: 26–78 px right overflow | Chip label `Flexible`, wraps |
| L-05 | Parent/teacher tools, locked | Landscape with keyboard at 2.0× | Locked card in a bounded body: 34 px bottom overflow | Locked state scrolls |

Viewports: Pixel 6a 412×915 and 915×412; Lenovo 2000×1200 at DPR 1.5 (1333×800 and 800×1333). Each at Android text 1.0× and 2.0×, with the keyboard open and closed.

## 5. 3D airplane mathematics pilot (Phase 4)

Both challenges are developer-only. They live in a panel inside the 3D lab screen and move the aircraft only through the heading slider's own setter, `model.setHeading`. Bearing orientation, nose/path alignment, terrain/camera geometry, compass, start marker, the 2D fallback and the frame-timing probe are unchanged; all existing flight tests pass. Grading is pure Dart and deterministic. There is no LLM.

- **Challenge A (bearings).** Pressing "A: Bearings" points the aircraft north (000°). The prompt reads: "Turn clockwise to bearing 090°."
  - The learner taps 000/090/180/270 or types a bearing.
  - 090 is graded correct, and the aircraft yaw and the dashed path update to due east (yaw −π/2, north component 0).
  - A wrong answer gives fixed feedback (with an anticlockwise hint for 270) and does not move the aircraft. Retry is available.
  - The answer is self-checked against `FlightPathMath.unitDirection` (exact at the cardinal bearings).
- **Challenge B (route geometry).** The prompt reads: "3 km east, then 4 km north. What is the direct distance?"
  - A route diagram shows both legs, the right-angle mark and a dashed direct line.
  - The verified answer of 5 km must agree two ways: (a) the navigation engine (`FlightPathMath.destination` ×2 + `missDistanceKm`) and (b) independent exact integer Pythagoras. If either disagrees, or for a non-Pythagorean route, the challenge refuses to claim an answer (tested).
  - "7" gets a legs-sum hint. "5" is correct and shows the 3-4-5 explanation, with Continue and Try again.

Tests: `test/flight_path_3d/flight_math_challenges_test.dart` (maths) and `flight_math_challenges_widget_test.dart`. The widget test covers the 3D view and the 2D fallback, four viewports × 1.0/2.0×, with the keyboard open.

L-1 is unchanged and not waived. The challenges add no scene nodes, meshes or GPU resources.

## 6. Curriculum and verified-tutor boundary (Phase 5)

The pipeline is documented as a host-test interface only, in `lib/dev/verified_practice/verified_practice_boundary.dart`. Nothing in `lib/` imports it (enforced by test).

| Question | Answer in this branch |
|---|---|
| How a reviewed problem becomes a practice item | `VerifiedPracticeBoundary.toPracticeItem` requires a registered deterministic grader for the topic, `mathematicallyVerified` and `curriculumReviewed`. Otherwise it returns a typed refusal. |
| How the verifier grades | A `DeterministicGrader` per topic returns correct, incorrect or unreadable. Never an LLM. In MI-AI this is the `mi_verified_tutor` engine (`verify.dart`, exact rationals), which stays isolated. |
| How explanations are displayed | `displayableExplanation` returns nothing unless the explanation's review is `approved`. All 41 MI-AI-15 explanation differences are pending (0/41; ED-01). |
| How progress is recorded | `AttemptRecorder` records only problem id and grade, for graded attempts. No mastery, cause or misconception is inferred (ED-05). Only an in-memory recorder exists here. The encrypted learner-scoped store (MI-AI-22..24) is not activated. |
| How unsupported topics are handled | Refused with `unsupportedTopic`, and no item is created. |
| Incomplete security requirements | SEC-01 authenticated identity; SEC-02..04 per the MI-AI-21 register; SEC-05 production signing; SEC-06 deletion/retention; SEC-07 release-build Android checks. Also R-2 (rollback freshness on device) and F-24-1 (directory fsync). |

No secure storage, auth, private book chunks or unapproved explanations are in this branch.

## 7. Host acceptance (Phase 6)

| Check | Result |
|---|---|
| `flutter analyze` (3.47.7) | No issues |
| Full host suite, `8077a35` | **5,160 passed, 0 failed, 2 skipped** (both skips pre-existing) |
| Post-merge baseline (`2196ba6`, before fixes) | 4,386 passed, 1 failed (CRLF artefact, §3.4), 2 skipped |

The per-suite table is in `docs/qa/MI_PRODUCT_01_LAYOUT_ACCEPTANCE.md` §5.

## 8. Isolated APK (Phase 7)

| | |
|---|---|
| Application id | `com.quantumlab.mathtutor.gb.product01`. Distinct from production `…gb`, `…gb.mi19` and `…gb.mi22`. |
| Label | MI Product 01 (dev) |
| Version | `1.0.0-dev.product01.8077a35` (versionCode 1) |
| Build | Flutter 3.47.7, `gradlew -PmiProduct01=true -Ptarget=lib/main.dart -Ptarget-platform=android-arm64 -Pdart-defines=<ENV=prod, FLIGHT_PATH_3D_PROTOTYPE=true> assembleDebug` |
| SHA-256 | `a18f1010dc69d89301fbe28f4502899f97982614bc532e70472eed52aa5bffef` (142,985,294 bytes) |
| Signing | Android Debug certificate, v2 scheme verified |
| Installed | **No.** No device was accessed. |

Full manifest and permission inspection, and the Gradle guard refusals, are in `docs/qa/MI_PRODUCT_01_FLIGHT_MATH_ACCEPTANCE_PLAN.md` §2. Private evidence is in `qa_evidence_private/MI_PRODUCT_01/` with SHA256SUMS.

## 8a. Protected checkouts after the milestone

| Checkout | Expected | Observed |
|---|---|---|
| Protected original | `5f49c50`, 24 entries, fingerprint `6ffe17451c970287` | Same. Unchanged. |
| Cockpit Math | `5d3a134`, 159 | Same |
| int02 | `1d07776`, clean | Same |
| GCSE c1g | `26ca317`, clean | Same |
| MI-AI lineage | `b2c6ddc`, clean | Same |
| Codex mi-ai-14 | `4300876`, clean | Same |
| WSL research lab | `fa87acf`, 1 entry | **`378240e`, 1 entry.** Moved by another session. This milestone ran only read-only `git` queries there. Not modified here. |

No APK was installed, uninstalled or overwritten, and no learner data was touched.

## 9. Blockers carried forward

| ID | Blocker | Owner action |
|---|---|---|
| L-1 | Flutter Scene memory: rotation allocates a second size set, release is GC-only | Stays open. Provisional dev budgets 150/120 MB. |
| F-DEV-2 | GCSE Learn not scrollable with TalkBack (C1E) | Fix before any GCSE UAT |
| B-2 / E-1..E-15 | GCSE content AI-drafted; educator decisions blank | Educator review |
| ED-01..05 | 0/41 explanations approved; curriculum mapping, provenance, presentation and confidence policy open | Educator / product |
| SEC-01..07, R-2, F-24-1 | Verified tutor security | MI-AI lineage |
| D-PIX | No device run of this build | Owner authorises a Pixel session (see the acceptance plan) |
