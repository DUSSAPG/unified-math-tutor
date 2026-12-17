# Flutter 3.47.7 compatibility gate for Math Intelligence (Flight 3D)

| | |
|---|---|
| Date | 2026-12-08 |
| Question | Can Math Intelligence adopt Flutter 3.47.7, the minimum the flutter_scene Flight 3D prototype needs? |
| Current SDK | Flutter 3.41.2 (framework `90673a4eef`, Dart 3.11.0) |
| Candidate SDK | Flutter 3.47.7 (framework `abaf9c5237`, engine `d8a2d6c768`, Dart 3.13.5) |
| Prototype | `spike/flight-path-3d-prototype` (`ba705fe`, plus this gate's follow-up commit) |
| **Recommendation** | **NO-GO for adopting 3.47.7 today. GO to start a separate, reviewed migration** with the three minimum steps in section 7. The technical risk is now small and fully identified. |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

**Summary.** Two changes to existing app source make the whole suite pass on 3.47.7:
- swap `lucide_icons` for `lucide_icons_flutter` (28 import lines plus the pubspec);
- fix one Settings widget.

With both applied, the result is **4,004 passed and 1 failed**. The failure is a guard test that correctly flags the experiment's own uncommitted edits. Flutter 3.41.2 still works: **3,952 passed, 0 failed, analysis clean**. Adoption is not recommended yet because of four things:
- the icon swap needs a visual review;
- the Android toolchain is at 3.47.7's minimum;
- no 3.47.7 build of Math Intelligence has run on a device;
- the decision belongs to the owner.

---

## 1. How the gate was run

Everything ran in new, detached worktrees. The protected checkout, the original Cockpit Math checkout and the existing worktrees were not modified. `pub get` ran with `--offline`, so nothing was downloaded. No device was used.

| Run | Worktree | Tree | SDK | What it shows |
|---|---|---|---|---|
| A | `unified_math_tutor_gate341` | `5f21fa2` (base, unchanged) | 3.41.2 | Whether 3.41.2 still works; a fresh baseline |
| Earlier | `unified_math_tutor_flight3d` | `ba705fe` (prototype) | 3.47.7 | The app as it stands on 3.47.7 |
| B1 | `unified_math_tutor_gate347` | `ba705fe` with the `lucide` swap, uncommitted | 3.47.7 | What the compile failure was hiding |
| B2 | the same | B1 plus the Settings fix, uncommitted | 3.47.7 | Whether two source changes are enough |
| A2 | `unified_math_tutor_gate341` | `5f21fa2` plus the migration patch, uncommitted | 3.41.2 | Whether the source migration can land before the SDK bump |

## 2. Flutter analysis

| Tree | SDK | Result |
|---|---|---|
| Base `5f21fa2` | 3.41.2 | **No issues found** |
| Prototype `ba705fe` | 3.47.7 | 16 `info`, all `depend_on_referenced_packages` |
| Prototype after this gate's pubspec fix | 3.47.7 | **No issues found**, with and without the auto-upgraded `analysis_options.yaml` |
| B1 | 3.47.7 | The same 16 infos, because B1 was cut from `ba705fe` |

**The 16 infos were the prototype's own defect, not an SDK change.**
- **Cause.** In `ba705fe` I inserted `dependency_overrides:` directly after `package_info_plus`. That moved `flutter_shared_models`, `flutter_shared_ui` and `coachsuite_exam_engine` into the overrides section. They still resolved, but no longer as direct dependencies.
- **Correction.** The earlier assessment blamed the 3.47.7 analyzer; it is now corrected.
- **Fix.** The block now sits after the dependencies. The lock file records the three packages as `direct main` again.

## 3. Full regression

| Run | Passed | Failed | Time | Failures |
|---|---|---|---|---|
| A: base on 3.41.2 | **3,952** | **0** | 4 min 56 s | none |
| Prototype on 3.47.7 | 2,262 | 129 | 9 min 47 s | 129 test files **could not compile** (`lucide_icons`; section 4.1) |
| B1: + `lucide` swap | 3,989 | 16 | 5 min 25 s | 15 on the Settings screen (section 4.2); 1 guard (below) |
| B2: + Settings fix | **4,004** | **1** | 5 min 15 s | 1 guard (below) |
| A2: base + migration patch on 3.41.2 | **3,951** | **1** | 4 min 56 s | 1 guard (below). Analysis: **No issues found**. |

B2's total is 4,005, which is 3,952 plus the prototype's 53 tests.

**The remaining failure is expected.** `fractions_of_a_set_distinction_guard_test.dart` checks that certain Panda, Create the Angle, Pitch and Binomial files have no uncommitted changes. It reported ` M lib/screens/labs/early_maths_playground_hub_screen.dart` and ` M lib/screens/labs/panda_portions/panda_portions_screen.dart`: the experiment's own uncommitted import swaps. A committed migration would not trigger it. Its first-run failure is the guard working correctly.

## 4. Genuine source incompatibilities

These are all of them: once both are fixed, nothing else fails.

### 4.1 `lucide_icons` 0.257.0 cannot compile

- **Error.** `lib/src/icon_data.dart:3: class LucideIconData extends IconData`. Flutter 3.47 makes `IconData` a `final` class: "The class 'IconData' can't be extended outside of its library because it's a final class." The message appears 258 times, once in each of 129 test files, twice per file.
- **Reach.** 25 files under `lib/` and 3 test files import it, so everything that builds the router fails.
- **Minimum fix.** Use `lucide_icons_flutter: 3.1.24`, already in the local pub cache. It declares icons as plain `const IconData(...)`, so it compiles on 3.47. All 55 `LucideIcons.*` names the app uses exist in it, and none is a deprecated alias. The change is one pubspec line plus 28 import lines (`package:lucide_icons/lucide_icons.dart` becomes `package:lucide_icons_flutter/lucide_icons.dart`).
- **Risk: glyph appearance.** The successor ships a newer Lucide font with different code points. Lucide has redrawn icons since 0.257, so a name match does not prove the same picture. This needs a side-by-side visual review of the 55 icons before release. It was not done here: the test fonts do not render the real glyphs.
- **Alternative.** Vendor a patched 0.257.0, with `IconData(codepoint, fontFamily: 'Lucide', fontPackage: 'lucide_icons')` in place of the subclass. This keeps the exact glyphs, but the app then owns a fork.

### 4.2 Settings: `ListTile` inside a coloured `DecoratedBox`

- **Error.** 3.47 adds a debug assertion: "ListTile background color or ink splashes may be invisible. The ListTile is wrapped in a DecoratedBox that has a background color." It was thrown 30 times, all from one widget: `_ToggleTile` in `lib/screens/settings/settings_screen.dart` (lines 87–103). That widget is a `Container(decoration: BoxDecoration(color: …))` around a `SwitchListTile`.
- **Effect.** It failed 15 tests across 5 files:
  - `app_bar_back_semantics_test` (4);
  - `navigation_localization_widget_test` (1);
  - `polish_audit_overflow_sweep_test` (4);
  - `system_text_scaling_sweep_test` (4);
  - `theme_representative_screens_test` (2).
- **Release behaviour.** Release builds strip assertions, so it would not crash in production. The problem it reports already exists on 3.41.2: the switch rows' tap ripple is painted underneath the card colour and cannot be seen.
- **Minimum fix, tested.** Replace the `Container` with `Material(color: cardSurface, shape: RoundedRectangleBorder(radius 14, side: divider), clipBehavior: antiAlias)` around a `Padding`. The look is the same and the ripple becomes visible. With it, those 5 files pass on 3.47.7: **801 of 801**. The fix also passes on 3.41.2 (run A2).

### 4.3 SDK-generated file differences (not incompatibilities)

| File | 3.47.7 vs committed | 3.41.2 vs committed | Verdict |
|---|---|---|---|
| `lib/l10n/app_localizations*.dart` (13) | Line endings only | No change | Generated code is identical, so **runtime localization is unchanged** |
| `linux/`, `macos/`, `windows/` plugin registrants (7) | Line endings only | Line endings only | Cosmetic. Pre-existing on both SDKs. |
| `analysis_options.yaml` | `pub get` adds excludes for `build/`, `android/`, `ios/`, `web/`, `windows/`, `macos/`, `linux/` | No change | The 3.47 tool migrates the file automatically. Harmless (no Dart in those folders). Accept it deliberately in the migration. |
| `untranslated_messages.txt` | +1,349 / −834 lines | +1,355 / −19 lines | **The committed file is stale on both SDKs.** The two SDKs also disagree (table below). Diagnostic only: it does not affect the app. |
| `pubspec.lock` | SDK floor `flutter: ">=3.47.0"` (from flutter_scene); intl, meta, matcher, test_api, vector_math pinned by the SDK | No change | Expected |

The two SDKs' `gen-l10n` report different untranslated counts for the same ARB files:

| Locale | Committed | 3.41.2 | 3.47.7 |
|---|---|---|---|
| de | 2,233 | 2,425 | **1,676** |
| da / nb / sv | 3,045 | 3,197 | **3,174** |
| ar / es / fr / id / it / ko / pt | — | same | same |

The cause is not identified. A plausible explanation is a change in how `gen-l10n` counts keys covered by a regional locale (de_CH). The Swiss l10n release gate (`build_release.ps1`, `scripts/`) reads its own backlog, not this file. Even so, the migration must regenerate this file deliberately and check the Swiss gate's figures on 3.47.

None of these files is committed by this gate: all were reverted.

## 5. Plugin and dependency compatibility

**Native plugins.** Cockpit Math has built and run these exact versions on a Pixel with Flutter 3.47.7:

| Plugin | Math Intelligence | Cockpit Math (3.47.7, device) |
|---|---|---|
| shared_preferences / _android | 2.5.5 / 2.4.23 | 2.5.5 / 2.4.23 |
| printing, pdf | 5.14.3, 3.12.0 | 5.14.3, 3.12.0 |
| flutter_native_splash | 2.4.7 | 2.4.7 |
| flutter_math_fork | 0.7.4 | 0.7.4 |
| package_info_plus | 8.3.1 | not used. **The one MI-only native plugin; unverified on a 3.47 device.** |

**Android toolchain.** MI and Cockpit are identical: Gradle 8.14, AGP 8.11.1, Kotlin 2.2.20, Java 17, compileSdk 36, minSdk 24, targetSdk 36. These are 3.47.7's template values for the SDK levels.

Against 3.47.7's `DependencyVersionChecker`:

| | MI | Error below | Warn below |
|---|---|---|---|
| Gradle | 8.14 | 8.14.0 | 9.1.0 |
| AGP | 8.11.1 | 8.11.1 | 9.0.1 |
| Kotlin | 2.2.20 | 2.2.20 | 2.3.20 |
| Java | 17 | 17 | 17 |

**MI is exactly at the error floor and below every warning threshold.** It builds today (Cockpit proves it), with deprecation warnings. The next Flutter release is likely to raise the floor. A Gradle 9 / AGP 9 / Kotlin 2.3 upgrade should be planned, but it is not required for 3.47.7. MI's `android/gradle/wrapper/gradle-wrapper.properties` also has an uncommitted change in the protected checkout. It was not inspected or touched here.

**Pure-Dart dependencies.** go_router 14.8.1, fl_chart, flutter_svg, intl and the three path packages all compile, and their tests pass on 3.47.7 (B2).

**Prototype-only dependencies.** flutter_scene, scene, flutter_gpu, flutter_gpu_shaders and hooks. These force `flutter >= 3.47.0`. See the reuse assessment, section 3.6.

## 6. Behaviour: navigation, accessibility, mathematics, learner evidence

On 3.47.7 with both fixes, **every test passes** except the guard (section 3), including:
- the navigator-key and back-navigation regressions;
- the route sweeps;
- AF-3 Back semantics;
- system text scaling at 1.3× and 1.6×;
- the theme screens;
- the practice, maths-engine and lesson-evidence tests;
- the existing Flight Path Lab tests.

Only one behaviour change was found: the Settings assertion in section 4.2. Its fix makes the tap ripple visible.

Not measured:
- on-device rendering or TalkBack on 3.47.7;
- Impeller differences between SDKs;
- frame timing.

Host tests cannot show these.

**Production lesson gates remain closed:**

| | |
|---|---|
| `assets/config/lesson_availability.json` | `production.enabledLessons: []`, `allowPendingReview: false` |
| `assets/lessons/approvals.json` | `records: []` |
| Content trees | `assets/lessons` = `a7fd5c27…` and `assets/config` = `746cb50d…`: identical at `5f21fa2` and in the prototype. No lesson content, hash or approval was changed. |
| `scripts/lesson_release_gate.py --env prod` | "lessons enabled for production: 0 · lessons with valid educational approval: 0 · RESULT: PASS" |

## 7. Minimum migration steps

Each step is a separate reviewed change, not merged automatically. Steps 1 and 2 also work on 3.41.2, so they can land first with no SDK change. Run A2 tested this: the patch on the base gives 3,951 passed, with only the guard failing on the experiment's uncommitted edits, and clean analysis.

1. **Icons** (on 3.41.2 first). Replace `lucide_icons` with `lucide_icons_flutter` 3.1.24: the pubspec plus 28 imports, as in `flutter_3_47_7_source_migration.patch`. Then:
   - visually review the 55 icons side by side (owner);
   - run the full suite on 3.41.2.
   - The alternative is a vendored, patched 0.257.0 that keeps the exact glyphs.
2. **Settings `_ToggleTile`.** Use `Material` instead of a coloured `Container`, as in the same patch. Full suite on 3.41.2.
3. **SDK bump to 3.47.7.** Change the pubspec SDK lower bound as reviewed. Then:
   - regenerate and review the lock file, `untranslated_messages.txt`, and the `analysis_options.yaml` auto-migration;
   - normalize line endings on the generated l10n and registrant files;
   - check the Swiss l10n gate figures;
   - run the full suite (expect 3,952 or more, 0 failed) and analysis (expect clean);
   - run the production release gate wrapper;
   - do one reviewed device session: build, cold start, Settings, Labs, TalkBack spot check, and `package_info_plus` (About/version).
4. **Then the Flight 3D prototype** on top, for its own device test plan (reuse assessment, section 6.4).
5. **Later, not blocking:** Gradle 9 / AGP 9 / Kotlin 2.3, before the next Flutter release.

The patch, `docs/integration/flutter_3_47_7_source_migration.patch` (30 files), is documentation for review. It is **not applied** anywhere in a committed tree.

## 8. Migration risks

| Risk | Level | Mitigation |
|---|---|---|
| Icon glyphs change with the successor font | Medium | Side-by-side review of 55 icons, or the vendored patch |
| Android toolchain exactly at 3.47.7's error floor | Medium (next release) | Plan the Gradle 9 / AGP 9 / Kotlin 2.3 upgrade |
| `package_info_plus` 8.3.1 unverified on a 3.47 device | Low | Device session, step 3 |
| `gen-l10n` untranslated counts differ by SDK (de, da/nb/sv) | Low (diagnostic only) | Regenerate deliberately; check the Swiss gate |
| Impeller or rendering differences between SDKs on the Pixel | Unknown | Device session, step 3 |
| flutter_scene git pin (prototype only) | Separate decision | See the reuse assessment, B-2 |
| Debug-only assertions in screens no test reaches | Low | The full suite covers the main screens; watch for them during the device session |

## 9. Flutter 3.41.2 remains usable

Base `5f21fa2` on 3.41.2:
- **3,952 passed, 0 failed**;
- **analysis: No issues found**;
- offline `pub get` succeeds.

The existing application needs nothing from 3.47.7. The prototype branch alone requires 3.47.

## 10. Preserved

| Item | State |
|---|---|
| Protected checkout `d:\AI\Quantumlab\apps\edex\unified_math_tutor` | HEAD `5f49c50`; fingerprint `6ffe17451c970287`, unchanged |
| Original Cockpit Math checkout | `main` `5d3a134`, 159 entries, unchanged |
| Existing Flutter worktrees | Not touched. The two gate worktrees are new and detached, with uncommitted experiment edits only. |
| Lesson content and hashes | Unchanged |
| Research lab and generated lessons | Not accessed |

Nothing was installed on the Pixel, downloaded, merged, pushed or deployed.

Educational acceptance: **NO-GO**. Public release: **NO-GO**.
