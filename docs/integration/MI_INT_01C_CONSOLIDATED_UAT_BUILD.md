# MI-INT-01C — Consolidated Math Intelligence UAT APK

Date: 2026-12-08. Host build only. Nothing was installed or uninstalled,
and nothing was pushed or merged.
Educational acceptance: **NO-GO**. Public release: **NO-GO**.

## 1. Source and ancestry

Worktree `D:\AI\Quantumlab\apps\edex\unified_math_tutor_int01c`, branch
`integration/mi-int-01c-uat`. It is a new isolated worktree.

| Commit | What | Origin |
|---|---|---|
| 5f21fa2 | Integration baseline (`feature/math-intelligence-v2`, the same on origin; PR #14) | — |
| fc23283 | lucide_icons 0.257.0 → lucide_icons_flutter 3.1.24 | cherry-pick of accepted **073c44f** |
| e07e66e | Settings toggle rows paint on a Material | cherry-pick of accepted **7d3a441** |
| 830a27d | Locked Learning Analytics card sized to its content | cherry-pick of accepted **baad31b** |
| **efd73fc** | Test only: Fractions of a Set at 200% text in landscape (gap G-1) | new, this brief |
| (this report) | docs only | — |

Preflight:
- None of 073c44f, 7d3a441 or baad31b was in 5f21fa2. All three applied
  without conflict.
- The tree at 830a27d is 7d3a441 plus exactly the two baad31b files, and
  baad31b plus exactly the SDK-fix files. No other change is included.

Not included:
- the protected checkout's 24 pending changes, including its uncommitted
  Learning Analytics redesign;
- the Flutter 3.47.7 flight prototype (`spike/flight-path-3d-prototype`);
- the SDK-01 and MI-INT-01B report commits (docs only; they stay on their own
  branches);
- any feature-worktree branch.

The protected checkout is untouched: 5f49c50, fingerprint 6ffe17451c970287,
same 24 entries. The Cockpit Math checkout is untouched (159 entries).

## 2. Feature inclusion matrix (at efd73fc)

| Feature | Route | Latest source commit in build | Regression tests (all pass) |
|---|---|---|---|
| Early Maths Playground (lanes, Feed the Hungry Panda, Panda Portions) | `/math-studio/interactive-labs/early-maths-playground` (+ `/feed-the-hungry-panda`, `/panda-portions`) | integration (PR #5 reconciliation, a11y gates) | `early_maths_*` (10 files), `feed_*`/`panda_*` |
| Parent-led activities with PIN gating | Early Maths "parent-led" → `/help/parent-teacher-tools` (PIN) → `…/family-maths`; Family Studio `/family-studio` | integration | `family_maths_*`, `family_studio_pin_gating_test`, `parent_teacher_tools_screen_test`, `late_prefs_init_hardening_test` |
| Learning Analytics (Parent & Teacher tools) | `/help/parent-teacher-tools` (+ `cheat-sheet`) | **830a27d** (card fix) | `learning_analytics_unlock_card_layout_test` (10), `parent_teacher_tools_screen_test`, `parent_pin_reminder_banner_test` |
| Fraction Builder | `/math-studio/interactive-labs/fraction-builder` | 7c924dd | `fraction_builder_widget_test`, `labs_mobile_layout_test` |
| Fractions of a Set (incl. Reduce Motion fix 0b19490) | `/math-studio/interactive-labs/applied-maths-studio/fractions-of-a-set` | 0b19490 (+ test efd73fc) | 9 dedicated + **new** `fractions_of_a_set_large_text_landscape_test` (5) |
| Football Precision | `/math-studio/interactive-labs/football-precision` | 6fb6bf1 | `football_precision_scoring_test`, `football_precision_widget_test` |
| Pitch Coordinates | `/math-studio/interactive-labs/applied-maths-studio/pitch-coordinates` | d9ce1e1 | 8 `pitch_coordinates_*` files, LC-4.1 lesson link tests |
| Create the Angle | `/math-studio/interactive-labs/applied-maths-studio/create-the-angle` | d1d6b11 (target-leak fix) | 6 `create_angle_*` files |
| Football Studio launcher (opens Dino Polo) | `/interactive-studios` (Home → More → Interactive Studios) | ac876c7 | `football_studio_*`, `companion_app_contract_test`, `interactive_studios_navigation_test` |
| (also present) Binomial Volume Lab | `…/applied-maths-studio/binomial-volume-lab` | integration | `binomial_volume_*` |

The full football pitch is **not** in this APK. It is the external Dino Polo
app (`com.quantumlab.dinopolo`, Dino Football `/football`), which is preserved
for full-pitch regression and not rebuilt.

**Lessons:**
- The APK is built with `ENV=prod`, so lesson exposure follows production
  `assets/config/lesson_availability.json`: `enabledLessons: []`, and
  `approvals.json` has no records.
- No structured lesson is shown, including the three pending-review KS3
  lessons that dev/UAT builds show.
- GCSE lessons do not exist in this source line (they are only in the
  isolated C1 clones).
- `ENV=prod` also turns off the dev-only UI (`BuildFlags.enableDevUi`).

## 3. Verification (Flutter 3.41.2, framework 90673a4eef, Dart 3.11.0)

| Check | Result |
|---|---|
| `flutter analyze` (at 830a27d and at efd73fc) | No issues found |
| Full suite at 830a27d | **3,975 passed, 0 failed** (SDK-01's 3,965 + 10 Analytics card tests) |
| New test file at efd73fc | 5 passed (§4) |
| Production lesson gate (`lesson_release_gate.py --env prod`) | **PASS**: 0 lessons enabled for production, 0 approvals |
| Fraction + sports-maths regression (61 files: fraction, Fractions of a Set, Pitch Coordinates, Football Precision, Football Studio/companion, Create the Angle, Binomial, Panda, Early Maths) | 766 passed, 0 failed |
| Parent PIN + analytics-access + lesson availability (16 files) | 169 passed, 0 failed |
| Analytics card content-sized | Confirmed: locked card 122 px tall around 122 px of content in portrait (was 827 px), 81 px in landscape (was 324 px); 8 scenarios × light/dark |
| Working tree after build | Clean (build regenerated `untranslated_messages.txt` and the desktop registrants; reverted) |

## 4. Fractions of a Set: 200% text and landscape

New test `test/fractions_of_a_set_large_text_landscape_test.dart` (efd73fc):
- All 8 items, every control, at 2.0× text: Pixel 6a landscape 915×412 in
  light and dark, plus 780×360 short landscape. No exception or overflow, and
  the landscape split layout is used. **PASS.**
- A 20-counter, five-group item (d = 5, g = 4) at 2.0× in portrait and
  landscape: exactly 5 trays, dealing gives equal groups, take completes.
  **PASS.**
- **Observation, not a defect.** At 2.0× landscape the feedback card can be
  taller than the panel: 2 of 8 items at 915×412, 4 of 8 at 780×360. The
  reveal then shows the card's top, as the screen's documented contract
  says, and the learner scrolls to reach **Next**. Worth confirming on the
  device that this is acceptable.

## 5. Build identity

| Field | Value |
|---|---|
| File | `build/app/outputs/flutter-apk/app-debug.apk` (worktree); copy: session scratchpad `apks/MI_INT_01C_uat_efd73fc_debug.apk` (local path withheld) |
| **SHA-256** | **f081cf2508e118b303b9501616ac4fd4ce225d933d36de13a77a10e041c882d7** |
| Size | 202,177,071 bytes |
| Source commit | **efd73fc** (app code identical to 830a27d) |
| Command | `flutter build apk --debug --no-pub --dart-define=ENV=prod --build-name=1.0.0-uat.mi01c.efd73fc --build-number=1` (Flutter 3.41.2) |
| Package | `com.quantumlab.mathtutor.gb`, the production identity, unchanged |
| versionName / versionCode | **1.0.0-uat.mi01c.efd73fc** / 1 |
| Label / launcher | Math Intelligence / `com.quantumlab.mathtutor.gb.MainActivity` |
| SDK | min 24, target 36, compile 36 |
| Signer | Android Debug, SHA-256 `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763` (same key as every earlier debug UAT build) |

**Visible identifier:** Profile shows **"Version 1.0.0-uat.mi01c.efd73fc"**
(`PackageInfo.version`, shown outside the dev-only block). That string
carries both the build ID and the source commit, and no source change was
needed.

`versionCode` stays 1, so later normal builds can still `install -r` over it.

## 6. Device plan (NOT executed; for an approved, exclusive session)

### 6.1 Read-only inventory

Run first. If another adb client or foreign app appears, stop. Device
serials must not be written into documents.

```sh
ADB="$LOCALAPPDATA/Android/Sdk/platform-tools/adb.exe"
"$ADB" devices -l                                   # exactly one Pixel 6a
"$ADB" shell dumpsys activity activities | grep topResumedActivity
"$ADB" shell pm list packages -f -i | grep -iE "quantumlab|dinopolo|mathtutor|geometry"
for p in com.quantumlab.mathtutor.gb com.quantumlab.mathtutor.gb.c1duat \
         com.quantumlab.mathtutor.gb.f1euat com.quantumlab.dinopolo \
         com.quantumlab.labs.geometry_frontier_stereographic_spike_v1; do
  echo "== $p"
  "$ADB" shell dumpsys package "$p" | grep -E "versionName|versionCode|firstInstallTime|lastUpdateTime|installerPackageName|signatures"
  "$ADB" shell cmd package resolve-activity --brief -c android.intent.category.LAUNCHER -a android.intent.action.MAIN "$p"
  path=$("$ADB" shell pm path "$p" | head -1 | sed 's/^package://;s/\r//')
  [ -n "$path" ] && "$ADB" exec-out cat "$path" > "inv_$p.apk"   # host copy only
done
# Host side: label, version and signer of each pulled APK, and its hash for
# matching against MI-INT-01B §2.3 (e.g. which of the 3 Dino Polo builds).
for f in inv_*.apk; do sha256sum "$f"; aapt dump badging "$f" | grep -E "^package|^application-label"; apksigner verify --print-certs "$f" | grep "SHA-256"; done
```

### 6.2 Protected packages (never uninstalled, cleared or overwritten in this plan)

| Package | Role |
|---|---|
| `com.quantumlab.mathtutor.gb` | Main Math Intelligence: **only** updated in place (§6.3) |
| `com.quantumlab.dinopolo` | Full-pitch regression app (Dino Football) and Football Studio launcher target |
| `com.quantumlab.mathtutor.gb.c1duat` | GCSE Counting regression app (lesson-only shell) |
| `com.quantumlab.labs.geometry_frontier_stereographic_spike_v1` | Geometry Frontier: protected until identified |
| everything else (LedgerMind, CoachSuite apps, etc.) | Unrelated: not touched |

`com.quantumlab.mathtutor.gb.f1euat` remains a removal *candidate* only
(MI-INT-01B §5). This plan does not remove it.

### 6.3 Installation (only after approval)

1. **Check the signer.** The device copy of `com.quantumlab.mathtutor.gb`
   must be signed `e9fbc282…84130763`. If it is the release key
   (`0c22b165…`) or anything else, **STOP**: `install -r` would fail, and an
   uninstall would erase learner data.
2. **Snapshot learner data (read-only):**
   `adb exec-out run-as com.quantumlab.mathtutor.gb cat shared_prefs/FlutterSharedPreferences.xml > prefs_before.xml`.
   Keep it outside Git (`qa_evidence_private`).
3. **Install:** `adb install -r MI_INT_01C_uat_efd73fc_debug.apk`. Do not
   use `-d`, do not uninstall, do not run `pm clear`, and never run
   `flutter test`, `flutter drive` or `flutter run` against the device (they
   reinstall or wipe).
4. **Verify:**
   - `dumpsys package`: versionName `1.0.0-uat.mi01c.efd73fc`,
     **firstInstallTime unchanged**, lastUpdateTime new;
   - the installed APK hash equals f081cf25…;
   - re-read the prefs and diff them against the snapshot.
5. **Smoke test:**
   - Profile shows "Version 1.0.0-uat.mi01c.efd73fc", with no dev-UI rows
     (this confirms `ENV=prod`) and no structured lessons offered;
   - open each row of §2;
   - Interactive Studios shows Dino Polo as installed;
   - the locked Learning Analytics card is compact.

## 7. Remaining gaps

- **Device:** everything in §6 is NOT TESTED; no device was attached.
- **No device verification since 11-28** of the main package's current
  contents. U-1 to U-4 from MI-INT-01B (what is installed, which Dino Polo
  build) are still open.
- **Fractions of a Set:** "scroll to Next" at 2.0× landscape (§4) needs a
  human judgement on the device.
- **SDK-01 device checklist:** the 55 icons (redrawn bot, brain and
  sparkles), Settings ripple/focus/TalkBack, and the +1.09% APK size
  decision.
- **`ENV=prod` is not machine-checkable in the debug artefact.** It is
  confirmed by the recorded build command and by the §6.3 step 5 check.
- **Debug build:** JIT, assertions on, larger than a release build. It is not
  a performance reference.
- **The protected checkout's 24 pending changes** (including its Analytics
  redesign) remain unreconciled and are excluded.
- **TalkBack:** adb cannot drive TalkBack, so it needs a human listening pass.
