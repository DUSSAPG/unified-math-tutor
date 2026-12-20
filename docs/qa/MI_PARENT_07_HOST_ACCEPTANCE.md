# MI-PARENT-07 — Host acceptance

**Host engineering only. Educational acceptance: NO-GO. Public release: NO-GO.**

| Item | Value |
|---|---|
| Worktree | `unified_math_tutor_parent07` (isolated) |
| Branch | `integration/mi-parent-07-journey` (local, not pushed) |
| Base | `52ecc0d` (MI-PARENT-06 reports; implementation `8de792f`; on `fc4eb96`) |
| Verified source commit | **`098e992097ed9606cdad71674ece334f8d065436`** |
| Reports | Committed separately after the source pin |
| Toolchain | Flutter 3.47.7, existing dependencies resolved offline; no dependency added or updated |

## Scope verified

Five developer Dart files under `lib/dev/parent_intelligence/` changed. One new test file (`test/parent_journey_test.dart`, 25 enabled checks) was added. One existing assertion in `test/parent_maths_help_screen_test.dart` now expects Back from an area to return to the overview before leaving. The integration report has the details.

No change was made to:
- the production router;
- build flags;
- the Android lab;
- learner-data writers;
- curriculum assets;
- localisation files;
- authentication, payment or tutor code.

## Regression coverage added

| Brief requirement | Covered by (`parent_journey_test.dart`) |
|---|---|
| Parent entry and exit | Every journey test opens from the Profile host route. Close leaves from inside a guide; Back from the overview leaves |
| Learner selection | Explicit Ada selection drives each journey |
| Profile switching | *switching learner mid-guide clears the journey and guide*: Ben → `missing`, unverified family → `unavailable`, no guide |
| Matching guide to valid evidence | One full journey per guide (5): topic + Key Stage label, journey card, guide title, stage audience, explanation, worked-example answer, last coaching question, first activity step, return |
| Opening and returning from a guide | Top and bottom return buttons; refresher-link variant labelled as browsing |
| Empty, stale and corrupt evidence | `missing` (Ben); `stale` (31 days, shows recorded topic); `corrupt` (`{broken` → `unavailable`); `unsupported` (probability KS3, no substitution); `ambiguous` (tied completions). Each: plain meaning, no guide button, Back leaves, prefs unchanged |
| Back navigation | System Back and AppBar Back → overview → leave; two Backs within one frame land on the overview, then a later Back leaves; return button in Coach, Home and Help areas |
| 200% text; phone and tablet | 412×915 at 1× and 2×; 320×640 at 2×; 915×412 at 2×; 800×1333 at 2×; 1333×800 at 1× and 2×. Dark theme, real app fonts. Support card ≤ 840 px; journey card reached automatically; worked example and bottom return reachable; no exceptions |
| Read-only data | Real persisted checkpoint through the existing writer. Full journey (guide, sections, system Back, Refresh, Close) leaves every stored preference byte-identical (`resumeCount` 4, `currentStep` 1). Legacy practice and Cheat Sheet history are never rendered |
| Developer-only gates | Default-off build: journey screen and dev entry refuse. Compiled prod and UAT with opt-ins true: refuse. Inherited role, Tools and PIN gate tests unchanged |
| Keyboard | Tab reaches **Open Parent Maths Guide**; Enter opens; Tab reaches the top return; Enter returns |
| Screen reader | Current area `isSelected` + `isButton` before and after opening a guide; read-only progress and journey headings are headers; return button label exposed |

**Red/green evidence.** The 200% phone, small-phone and landscape layout checks failed on the first implementation: the journey card was outside the lazily built list, so the arrival scroll silently did nothing. They passed after the stepped-reveal fix. With the lab flag on, the bottom return control at 320×640/200% was beyond the shared helper's 14,400 px drag budget. The journey test now scrolls to the true end; the app was unchanged. Earlier failing development runs are not acceptance evidence.

## Final results (all on the source sealed before commit)

| Check | Result |
|---|---|
| `flutter analyze --no-pub` | **No issues found** |
| Baseline parent suite before any change | **188 passed** (matches MI-PARENT-06) |
| All `test/parent*_test.dart`, dev + pilot | **213 passed**, 0 failed (188 inherited + 25 new) |
| Compiled prod gates, opt-ins true | **8 passed**, feature refused |
| Compiled UAT gates, opt-ins true | **8 passed**, feature refused |
| Default-off journey file | **2 passed**, feature refused |
| Isolated lab compatibility (lab flag on) + journey | **47 passed** (22 inherited + 25 journey) |
| Practice / Continue Learning / lesson-evidence regressions | **154 passed** |
| Full Flutter suite (`--concurrency=4`) | **6,053 passed, 8 existing skips, 0 failed** (MI-PARENT-06's 6,051 + 2 new default-off checks), 7 min 43 s |
| Source seal | 9 tested source/test hashes identical before and after the full run, and to the committed tree |
| Generated files | `untranslated_messages.txt` restored after the baseline run; no localisation diff |

Commands:

```text
flutter analyze --no-pub
flutter test --no-pub --dart-define=ENV=dev --dart-define=MI_PARENT_PILOT=true <all test/parent*_test.dart>
flutter test --no-pub --dart-define=ENV=<prod|uat> --dart-define=MI_PARENT_PILOT=true --dart-define=MI_PARENT_ANDROID_LAB=true test/parent_intelligence_gate_test.dart test/parent_maths_help_screen_test.dart test/parent_support_screen_test.dart test/parent_journey_test.dart
flutter test --no-pub test/parent_journey_test.dart
flutter test --no-pub --dart-define=ENV=dev --dart-define=MI_PARENT_PILOT=true --dart-define=MI_PARENT_ANDROID_LAB=true test/parent_lab_storage_test.dart test/parent_lab_android_contract_test.dart test/parent_lab_access_audit_test.dart test/parent_journey_test.dart
flutter test --no-pub --dart-define=ENV=dev --dart-define=MI_PARENT_PILOT=true <10 continue-learning / lesson-evidence files, as MI-PARENT-06>
flutter test --no-pub --concurrency=4
```

Logs are under the ignored `build/mi_parent07/`: `baseline_parent.log`, `analyze.log`, `parent_suite.log`, `gate_prod.log`, `gate_uat.log`, `gate_default.log`, `lab_compatibility.log`, `practice_progress.log`, `full_suite.log`, plus `source_seal_pre.txt` and `source_seal_post.txt`. SHA-256 prefixes:

| Log | Prefix |
|---|---|
| full suite | `f9300131` |
| parent suite | `18f3b0cd` |
| lab | `a9674613` |
| practice | `bafb3e22` |
| prod/UAT gates (identical content) | `0cdb0327` |
| analyze | `eb19862c` |

## Preservation

| Item | Result |
|---|---|
| Protected checkout | HEAD `5f49c50`, 24 dirty files, fingerprint `6ffe17451c970287`, unchanged |
| WIP backup `4f7d9f4` | Clean; blob parity with the protected dirty files **24/24** (`core.autocrlf=false`) |
| MI-PARENT-02/03/05/06 Codex worktrees | Read only; HEADs `3e91aa1`, `0dbbc3b`, `5c9c2c1`, `52ecc0d`, all clean |
| PR #16 | Remote branch still `6cf6674`; product17 worktree untouched (`36975bf`, clean) |

## Limitations

- **Parent identity.** Role, Tools switch and local PIN are not proof of parental identity. Personalised support stays limited to synthetic developer profiles.
- **Educational.** The five guides remain original drafts pending educator and stage review. Geometry still needs broader mathematical review. Educator items ED-07-1..5 are in the integration report. Topic/stage matching is coarse, and the 30-day stale window is engineering policy.
- **Host only.** Restart means preference/cache reconstruction, not Android process death. Keyboard and semantics are checked in the widget-test harness, not with TalkBack or a physical keyboard. Predictive back on Android 16 is not exercised on the host.
- No Pixel or Lenovo access, APK build or installation, push, merge, PR #16 change, production learner-data change, curriculum activation or tutor integration.

## Verdict

**Host engineering acceptance: PASS.** The developer-only Parent Intelligence workspace now supports a coherent journey, from explicit learner selection through recorded evidence and the matched guide (topic, worked example, coaching, home activity) and back to the parent workspace. Learner records stay unchanged.

**Device readiness:** suitable for a targeted check in the MI-PARENT-03 isolated lab package only, on Back, 200% arrival and TalkBack. **Educational acceptance: NO-GO. Public release: NO-GO.**
