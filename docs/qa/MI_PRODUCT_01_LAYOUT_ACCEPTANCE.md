# MI-PRODUCT-01: Layout acceptance (host)

| | |
|---|---|
| Branch / commit | `integration/mi-product-01` @ `8077a35` |
| Toolchain | Flutter 3.47.7, host `flutter test` only (no device) |
| Verdict | **PASS (host).** All reproduced overflow defects are fixed, and each has a regression test. Device confirmation is pending owner authorisation. |

## 1. Viewports and conditions

| Viewport | Logical size | Why |
|---|---|---|
| Pixel 6a portrait | 412 × 915 | Primary test phone |
| Pixel 6a landscape | 915 × 412 | Shortest common height |
| Lenovo 2000×1200 landscape | 1333 × 800 (DPR 1.5) | Tablet |
| Lenovo 2000×1200 portrait | 800 × 1333 | Tablet |

- **Text:** Android system scale 1.0× (default) and 2.0× (200%, the platform maximum). Both go through the app's real `readingSizeAppBuilder`.
- **Keyboard:** a closed keyboard, and an open one simulated as a 300 dp (portrait) or 200 dp (landscape) bottom inset on every text-entry route.
- **Safe area and navigation:** the real `appRouter`, including the bottom-navigation shell.

## 2. Screens covered

The overflow matrix (`test/mi_product01_overflow_matrix_test.dart`) covers every route in the shared polish-audit sweep, plus:
- the Topic Learning Hub;
- the Number Sense Lab;
- the Entrance Exam hub, skills and review;
- the Applied Maths Studio labs.

That includes the home dashboard, student and parent onboarding, topics, practice, the Formula Library, the Exam Packs, Rewards and Progress (Journey), Learning Analytics (parent/teacher tools), Recall Cards, the Visual Maths, Math Studio and Interactive Labs routes, and Family Studio.

Practice-question flows (questions, answer options, Check Answer / answer validation, Next Question) for KS2–KS5 run in `test/practice_session_system_text_scaling_test.dart`, now extended to 2.0× and to both tablet orientations.

The 3D Flight Path Lab controls and challenges run in `test/flight_path_3d/`.

## 3. Defects reproduced and fixed

The first matrix run found 12 failing cases (see the evidence file `overflow_matrix_before_fix.txt`).

| ID | Screen | Failing cases | Root cause | Fix | Regression test |
|---|---|---|---|---|---|
| L-01 | Onboarding: user type | Pixel landscape 2.0× (132 px) | Fixed footer (Continue, sign-in, guest) taller than the viewport | `AdaptiveFooterLayout`: pinned when it fits, otherwise scrolls with the body | `mi_product01_layout_regression_test`: "user type" ×4 |
| L-02 | Onboarding shell: study profile, family preferences, all steps | Landscape 2.0× (26–228 px); landscape with keyboard at 1.0× (41 px) and 2.0× | Same | `OnboardingShell` uses `AdaptiveFooterLayout` | "study profile" ×4, "family preferences Finish" ×4, plus a "portrait 1x keeps the footer pinned" guard |
| L-03 | Privacy & Data | 2.0× on all 4 viewports (21 px right) | Section header `Row` with unbounded `Text` | `Expanded` header text, which wraps | "privacy section headers wrap" |
| L-04 | Tutor | Pixel portrait 2.0×, with and without keyboard (26–78 px right) | Action/credit chip `Row` wider than the `Wrap` | `Flexible` chip label | "tutor action chips stay inside" ×2 |
| L-05 | Parent/teacher tools (Learning Analytics), locked | Landscape with keyboard at 2.0× (34 px bottom) | Locked card in a bounded, non-scrolling body | Locked state in a `SingleChildScrollView` | "parent/teacher tools locked card scrolls" |

Every regression test scrolls the primary control into view. It then asserts that the control is fully on screen above the keyboard and receives a hit-test at its centre. With the fixes stashed, 9 of the regression cases fail; with them applied, all pass.

Nothing is hidden by clipping. Branding, theme colours and navigation are unchanged. On tall portrait screens the footer stays pinned exactly as before.

## 4. Matrix outcome after the fixes

| Suite | Cases | Result |
|---|---|---|
| `mi_product01_overflow_matrix_test` (routes × 4 viewports × 2 scales, plus keyboard) | 696 | **696 pass** |
| `mi_product01_layout_regression_test` | 18 | 18 pass |
| `practice_session_system_text_scaling_test` (KS2–KS5 × 4 viewports × 1.6/2.0×) | 32 | 32 pass |
| `system_text_scaling_sweep_test` (Gate B, 1.3/1.6×) | 308 | 308 pass |
| `polish_audit_overflow_sweep_test` | 288 | 288 pass |
| `rc1_responsive_hardening_test` | 6 | 6 pass |

## 5. Host acceptance summary (Phase 6)

| Area | Suite(s) | Result |
|---|---|---|
| Analyzer | `flutter analyze` | No issues |
| Full suite | `flutter test` | 5,160 pass, 0 fail, 2 skipped (pre-existing) |
| Widget overflow / responsive | §4 | Pass |
| Navigation lifecycle | Route sweeps through the real router; existing navigator-key and back-stack tests in the full suite | Pass |
| GCSE Counting regressions | 51 lesson/GCSE test files, 825 tests | Pass |
| 3D geometry, camera orientation, compass, start marker, fallback, GPU lifecycle | `test/flight_path_3d/` (181 tests, 2 pre-existing skips) | Pass |
| Flight challenges | 11 maths + 12 widget tests | Pass |
| Feature gating / production isolation | `mi_product01_gating_test` (12), `flutter_gpu_manifest_isolation_test`, `flight_path_3d_dev_entry_test` | Pass |

## 6. Not covered on host

- **Real IME behaviour.** The keyboard is simulated as a view inset.
- **TalkBack.** Not exercised; F-DEV-2 (GCSE Learn scroll) is open from C1E.
- **Device rendering of the 3D scene and L-1 memory.** These need a Pixel session.
- **Locales other than English.** Long German or Swiss strings were not swept at 2.0×. The Swiss l10n gate is still NO-GO.
- **Protected-checkout WIP UX.** The Recall Cards chip reveal and the Visual Maths side-by-side landscape layout raise no overflow here but were not integrated (see the consolidation report, §3.3).
