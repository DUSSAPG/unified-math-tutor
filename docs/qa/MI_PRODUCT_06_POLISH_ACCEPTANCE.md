# MI-PRODUCT-06: final UI polish acceptance (host)

| Item | Value |
|---|---|
| Date | 2026-12-16 |
| Worktree / branch | `unified_math_tutor_product01` / `integration/mi-product-01` |
| Baseline | `71c2cdd` (MI-PRODUCT-05 report), clean at start |
| Code commit | `53152f3` (fixes and tests). This report is in the following docs commit. |
| Toolchain | Flutter 3.47.7 |
| Scope | Correct the three MI-PRODUCT-05 observations: OB-1 Home subtitle, OB-2 learner stage, OB-3 fuel-card speech. Host regression only. |
| Device | **None.** No Pixel or Lenovo access, no APK built or installed. |
| Learner data | Not changed. Nothing is migrated, rewritten or deleted. |
| Result | All three observations corrected and covered by regression tests. Full suite **5,922 pass, 8 skip, 0 fail**; analyzer clean (§5). |

## 1. Phase 1: baseline

- HEAD `71c2cdd`, working tree clean, no existing MI-PRODUCT-06 commit or file.
- `sha256sum -c` passes on `qa_evidence_private/MI_PRODUCT_04` and `MI_PRODUCT_05`.
- MI-PRODUCT-05 report reviewed. Its observations are OB-1 to OB-3 below. The "Retry restarts the challenge" note is a plan erratum (behaviour by design) and needs no code change.
- Protected checkout `unified_math_tutor` (local `feature/math-intelligence-v2` at `5f49c50`, 24 uncommitted entries): fingerprint `6ffe17451c970287` at start and at the end of this milestone. It was only read.

## 2. Findings: root cause and resolution

### OB-2. Profile showed "KS2 · School Support · ks2" while the saved stage was KS3

**Authoritative stage.** `CurriculumService` (`lib/services/curriculum_service.dart`) persists the learner's stage in SharedPreferences under `selected_curriculum` (`ks2` … `ks5`). Onboarding (`stage_selector_screen`, `family_learner_context_screen`) writes it with `select()`. Home's Continue Learning card, Practice setup, the topic hub and the canonical learner state read it.

**Root cause, three parts:**

1. The Profile tile's subtitle was the ARB string `profileCurriculumSettingsSub`. In `app_en.arb` that string is a design placeholder, "KS2 · School Support · ks2". It never read the stage. Swiss locales hold generic copy ("Wähle deinen Lernpfad").
2. `CurriculumSettingsScreen` was a mock. It always opened on a hard-coded `'KS2'` and never saved a selection.
3. `CurriculumService` loaded the saved value asynchronously from its constructor, and app bootstrap did not wait for it. After a restart, any screen that read `stage` synchronously before the load finished saw the default `ks2`. Practice setup takes its initial stage this way.

**Resolution:**

| File | Change |
|---|---|
| `lib/services/curriculum_service.dart` | Idempotent `init()` that loads the saved stage once. A selection made while loading is not overwritten by the late load. `@visibleForTesting debugResetForRestart()` for restart tests. |
| `lib/core/bootstrap.dart` | `CurriculumService.instance.init()` added to the existing `Future.wait`, so the saved stage is loaded before the first screen. |
| `lib/screens/settings/profile_screen.dart` | The Curriculum Settings tile listens to `CurriculumService.instance.notifier` and shows the saved stage (`KS3`). The placeholder string is no longer used there. |
| `lib/screens/settings/curriculum_settings_screen.dart` | Opens on the saved stage. Tapping a stage saves it through `CurriculumService.select()`, the same path onboarding uses. |

- No ARB string changed and no localisation was regenerated. The stage label (`KS2` … `KS5`) is a curriculum code, shown the same in every locale.
- Nothing rewrites the stored value. Reading it at bootstrap writes nothing (tested).
- The Learning Mode choice on the same screen is still a local, unsaved control. It was a mock before and remains one. It is not part of the learner stage.

### OB-1. Home subtitle began with a stray "·"

**Root cause.** The Home hero shows `homeStreakGoalMessage` under the greeting. Every ARB that defines it (en, de_CH, fr_CH, it_CH, ko_KR) begins with "· ". The copy was written to follow another field on the same line that the layout no longer shows, so the separator had nothing before it.

**Resolution.**

- New `lib/shared/subtitle_fields.dart`: `joinSubtitleFields()` drops empty fields, strips separators from the edges of each field, and puts `' · '` only between fields that remain. Dots inside a field, such as "3 · 4 = 12", are kept.
- `_HeroGreeting` in `lib/screens/home/home_shell.dart` builds the subtitle with it and omits the line when it is empty.
- Style unchanged: 13 px, `secondaryText`. The ARB copy is not edited, so translators' strings are untouched.

### OB-3. Fuel-card accessibility label started with a number

**Root cause.** In the daily-mission card, the `LinearProgressIndicator` exposes its value as a percentage. The card's `InkWell` merges its children into one node, so the spoken output began with the bar's value ("60") before "Captain Number needs fuel!". The visible "3/5" text was also read as a bare fraction. On the mascot card, the fuel bar added a separate bare-number node beside the "N / 100" text.

**Resolution.**

- `_DailyMissionCard` (`home_shell.dart`):
  - the "n/5" text gets `semanticsLabel` from the existing ARB key `homeDailyGoalProgress`, which reads "3 / 5 completed" (translated in de/fr/it_CH and ko);
  - the progress bar is wrapped in `ExcludeSemantics`, because the same fact is already spoken in words.
- `MascotCard` (`lib/widgets/mascot_card.dart`): the fuel bar is wrapped in `ExcludeSemantics`. "N / 100" is still spoken once, from the visible text.
- Calculations are unchanged: `fuel / 100`, mission target 5, `MascotFuelService` untouched.
- The card is now spoken as: "Captain Number needs fuel!, Solve 5 questions to power today's mission., 3 / 5 completed". Nothing is repeated, and no bare number comes first.

**Out of scope, recorded.** The Home Continue Learning card has a decorative progress bar with a fixed value of 0.35. It is announced as "35%", which does not reflect real progress. It is not a fuel card and was not part of OB-3, so it is left unchanged and recorded as observation **OB-4** for a later milestone.

## 3. Regression tests

New file `test/mi_product06_polish_test.dart`: **22 tests, 22 pass.**

| Group | Tests |
|---|---|
| OB-2, run for KS2 and for KS3 | Restart loads the saved stage and writes nothing. Profile shows the stage and never the placeholder. Curriculum Settings opens on the stage. Practice setup preselects the stage (semantics `isSelected`). |
| OB-2, single | Home Continue Learning follows the stage. A change in Curriculum Settings is saved, shown on Profile and survives a restart. Onboarding uses `select()`. A selection made during load wins. Bootstrap awaits `CurriculumService.init()`. |
| OB-1 | Helper: empty, single field (with and without a stray separator), multiple fields, inner dots kept. Home subtitle in en_GB and de_CH: no leading "·", font size 13. |
| OB-3 | Mission card at 0/5 and 3/5: label starts with "Captain Number needs fuel!", contains the subtitle and "n / 5 completed", no "n/5", empty value; visible "n/5" and stored progress unchanged. The two fuel bars expose no bare-number label or value, and "N / 100" is present once. |

Tablet viewports and 200% text for these screens are covered by the overflow matrix below.

## 4. Responsive regression (Phase 5)

Host widget tests only. The matrix asserts no `RenderFlex` overflow. It does not clip content to hide one.

**Run A, default defines: 1,751 pass, 8 skip, 0 fail.** Suites:

- `mi_product01_overflow_matrix_test` and `mi_product01_layout_regression_test`. These cover:
  - the original MI-PRODUCT-01 overflow boxes;
  - Pixel 6a and Lenovo tablet viewports, in portrait and landscape;
  - light and dark themes, 1.0× and 2.0× text;
  - keyboard-open layouts, with Validate, Next and Finish reachable.
- Text scaling and overflow sweeps: `practice_session_system_text_scaling_test`, `system_text_scaling_sweep_test`, `polish_audit_overflow_sweep_test`.
- Product practice: `mi_product04_practice_journey_test`.
- Airplane geometry and challenges: `test/flight_path_3d/` (16 files, including challenge safe-area and reveal).
- Curriculum viewer, parser and isolation: `test/dev/`.
- Feature gating: `mi_product01_gating_test`.
- Profile, Home, identity and bootstrap regressions:
  - `profile_sign_out_widget_test`, `profile_version_footer_widget_test`, `identity_greeting_widget_test`;
  - `streak_fresh_install_test`, `home_features_widget_test`, `home_confetti_no_replay_test`, `home_theme_quick_toggle_test`;
  - `bootstrap_mental_maths_regression_test`, `practice_home_entry_unaffected_by_hub_fix_test`, `curriculum_manifest_service_test`;
  - `mi_product06_polish_test`.

**Dark theme.** The MI-PRODUCT-01 matrix pumps only the default light theme. MI-06 therefore adds `test/mi_product06_dark_overflow_matrix_test.dart`. It uses the same harness with the app's real `AppTheme.light()` / `AppTheme.dark()` and `ThemeMode.dark` (asserted per test). It runs every shared polish-audit route, including Home, Profile, Profile → Curriculum and Practice, on the four Pixel 6a and Lenovo viewports at 1.0× and 2.0× text. Result: **576 pass, 0 fail.** Light coverage is Run A's matrix.

**Run B, the product01 build defines** (`ENV=prod`, `FLIGHT_PATH_3D_PROTOTYPE=true`, `MI_CURR_CANDIDATE_VIEWER=true`, `MI_CURR_CANDIDATE_PACKAGE=<app-private path>`): **369 pass, 9 skip, 0 fail.** Suites: gating, `test/flight_path_3d/`, `test/dev/`, `mi_product06_polish_test`, `mi_product04_practice_journey_test`.

The skips are existing, deliberate skips that apply under each build configuration, for example gating cases that only apply with the flag off. None is new in MI-PRODUCT-06.

## 5. Full host suite and analyzer (Phase 7)

Final tree (all MI-06 changes, including both new test files), Flutter 3.47.7, default defines:

| Check | Result |
|---|---|
| `flutter test` (full suite) | **5,922 pass, 8 skip, 0 fail** (6 min 08 s). Before the dark matrix was added: 5,346 / 8 / 0. The difference of 576 is exactly the new dark matrix. |
| `flutter analyze` | **No issues found.** A first run flagged 2 infos: deprecated `containsSemantics` in the new test. They were replaced with `isSemantics` and the test was re-run. |
| Skips | 8. These are existing, deliberate skips: GPU-context, flag-dependent and tool-presence skips. None is added by MI-06. |
| `untranslated_messages.txt`, ARB, generated l10n | Unchanged |

`percentages_content_integrity_test`, a known load-sensitive test, passed in both full runs.

## 6. Changed files

| File | +/− |
|---|---|
| `lib/core/bootstrap.dart` | +3 / −0 |
| `lib/services/curriculum_service.dart` | +23 / −6 |
| `lib/screens/settings/profile_screen.dart` | +14 / −7 |
| `lib/screens/settings/curriculum_settings_screen.dart` | +10 / −2 |
| `lib/screens/home/home_shell.dart` | +30 / −13 |
| `lib/widgets/mascot_card.dart` | +12 / −8 |
| `lib/shared/subtitle_fields.dart` | new, 15 lines |
| `test/mi_product06_polish_test.dart` | new, 22 tests |
| `test/mi_product06_dark_overflow_matrix_test.dart` | new, 576 tests |

The edits were made by hand as minimal patches. No formatter was run on existing files. No ARB, generated localisation, Gradle, pubspec or L-1 budget file changed.

## 7. Still to accept on hardware (not tested here)

| Item | State |
|---|---|
| OB-1 to OB-3 on Pixel 6a | **NOT TESTED.** Host-verified only. The fixes need a rebuilt developer APK and a short Pixel re-check. |
| Lenovo tablet | **NOT TESTED** (also not tested in MI-PRODUCT-05). Host viewports only. |
| TalkBack, human listening (OB-3, and V6 from the MI-05 plan) | **NOT TESTED.** Widget tests verify the semantics tree, not speech. |
| Restart on device with a KS3 learner | **NOT TESTED.** Host restart simulation only. |
| OB-4 (Continue Learning bar spoken as "35%") | Open, out of scope |

## 8. Recommendation

| Decision | Outcome |
|---|---|
| OB-1, OB-2, OB-3 | **Corrected (host-verified)** |
| Developer-only Math Intelligence | **CONDITIONAL GO**, conditional on the §7 device re-check |
| Mainline merge | **Requires separate authorisation.** See `docs/integration/MI_PRODUCT_06_SELECTIVE_MERGE_READINESS.md`. |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |
