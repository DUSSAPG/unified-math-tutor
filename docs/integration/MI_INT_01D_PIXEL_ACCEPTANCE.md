# MI-INT-01D — Controlled Pixel 6a UAT Acceptance

**Date:** 2026-12-09
**Candidate:** MI-INT-01C consolidated UAT APK, built from `efd73fc` (branch `integration/mi-int-01c-uat`, report commit `97e4fac`)
**Device:** Pixel 6a, Android 17, 1080x2400, density 420
**Status of this document:** Committed locally as documentation only, by owner decision after device acceptance. No source change, rebuild, install or further device session. Not pushed.

## 1. Decisions

| Decision | Result |
|---|---|
| Artifact integrity | **PASS** |
| Installation | **PASS** |
| Learner-data preservation | **PASS** |
| Functional acceptance | **PASS with observations.** PIN-dependent items NOT TESTED |
| Accessibility acceptance (automated/visual) | **PASS with observations.** Human TalkBack is NOT TESTED (pending) |
| Educational acceptance | **NO-GO** (unchanged: no structured lesson is educationally approved) |
| Public release | **NO-GO** |

## 2. Constraints observed

- No uninstall, `pm clear`, downgrade, data clearing, signer change, `flutter run` or `flutter test` against the device.
- No device credential was entered or changed. The owner unlocked the device manually.
- No parent PIN was created. The app has no remove-PIN API, and turning parent tools off keeps the stored hash, so any test PIN would have been permanent. All PIN-dependent tests are therefore **NOT TESTED**.
- The APK was not rebuilt. No source, dependency, SDK, curriculum, approval-status or Dino Polo changes were made.
- Device serials are omitted. Private evidence (screenshots, prefs snapshots, dumpsys output) is stored outside Git in `qa_evidence_private/MI_INT_01D_2026-12-09/`.

## 3. Gate A — Artifact preservation: PASS

Durable copy: `uat_artifacts/MI_INT_01C_efd73fc/`. `SHA256SUMS.txt` was re-verified at the end of the session (OK).

| Property | Value |
|---|---|
| sha256 | `f081cf2508e118b303b9501616ac4fd4ce225d933d36de13a77a10e041c882d7` |
| size | 202,177,071 bytes |
| package | `com.quantumlab.mathtutor.gb` (production identity, unchanged) |
| versionName / code | `1.0.0-uat.mi01c.efd73fc` / 1 |
| build | debug, `--dart-define=ENV=prod`, Flutter 3.41.2 |
| signer (sha256) | `e9fbc282…a84130763` (same as the installed app) |

## 4. Gate B — Read-only inventory: PASS

- The Pixel 6a was the only device. There was no foreign adb client and no concurrent session.
- 373 packages before the session and 373 after.
- Every Quantumlab package shares signer `e9fbc282…`.

| Package | Version | APK sha256 (prefix) | After session |
|---|---|---|---|
| `com.quantumlab.mathtutor.gb` | 1.0.0 (pre-install) | 89628760… | replaced by candidate (Gate D) |
| `…mathtutor.gb.c1duat` (GCSE Counting UAT) | 1.0.0-c1euat | d15b0840… | unchanged |
| `…mathtutor.gb.f1euat` | 1.0.0-f1g | 3a720858… | unchanged |
| `com.quantumlab.dinopolo` | 1.0.0 | 27c20fb6… (= dino-polo-create-angle-progress-compatible-v1) | unchanged |
| geometry frontier spike | — | 14d72e1d… | unchanged |

## 5. Gate C — Learner-data preservation: PASS

- **Data stores:**
  - `shared_prefs/FlutterSharedPreferences.xml` holds the learner state.
  - `files/profileInstalled` exists.
  - `app_flutter` contains only build assets.
  - `databases`, `no_backup` and external storage are empty.
  - There is no PIN, and parent tools are off.
- **Before snapshot:** prefs sha `923eabcf…`.
- **Final diff against the before snapshot** (38 → 38 entries; nothing added or removed). Every change is one the authorisation permits:

| Key | Before → After | Cause |
|---|---|---|
| `captain_number_mission_date` | 2026-12-08 → 2026-12-09 | daily rollover on first launch of the day |
| `labs_attempts_default_footballPrecision` | 1 → 2 | controlled test kick |
| `labs_attempts_default_fractionBuilder` | 2 → 3 | controlled test mission |
| `labs_completed_default_fractionBuilder` | 1 → 2 | controlled test mission |

Learner identity, streak, curriculum stage, the `reduce_motion` flag and all other preferences are unchanged. Topic-hub stage chips are local widget state only (checked in source: `_selectStage` uses setState and writes no prefs). The Early Maths starting-point buttons were deliberately not tapped.

## 6. Gate D — Controlled install: PASS

- `adb install -r` returned `Success`.
- After install:
  - versionName is `1.0.0-uat.mi01c.efd73fc`;
  - the signer is unchanged;
  - `firstInstallTime` is unchanged (2026-10-11 15:10:27);
  - the installed APK hash equals `f081cf25…`;
  - the prefs file is byte-identical to the pre-install snapshot.

## 7. Gate E — Functional acceptance

The navigation root for labs is Home → Math Studio → Visual Maths → Interactive Labs.

| # | Feature | Entry route | Render | Primary interaction | Back/exit | Result |
|---|---|---|---|---|---|---|
| 1 | App version identity | More → Profile | Shows `Version 1.0.0-uat.mi01c.efd73fc`. No dev-UI rows (no Release Notes), consistent with ENV=prod | — | Back → previous | **PASS** |
| 2 | Learning Analytics (locked card) | More → Learning Analytics | Card sized to its content in portrait, landscape, dark, and dark at 200% (no full-screen stretch) | — | Back → Profile/More | **PASS** |
| 2b | Learning Analytics (unlocked) | requires parent PIN | — | — | — | **NOT TESTED** (no PIN; creation forbidden) |
| 3 | Fraction Builder | Interactive Labs → Fraction Builder | Mission 1 of 8 | 1 of 2 filled → Check → "Nice work — that's right"; Next → Mission 2 of 8 | Back → Interactive Labs | **PASS** (obs. O-2, O-3) |
| 4 | Fractions of a Set (latest) | … → Applied Maths Studio → Fractions of a Set | Item 1 portrait, item 2 landscape at 200% | Answer → Confirm → Deal → groups ready → choose trays → Take → reveal + Next | Back → Applied Maths Studio | **PASS** |
| 5 | Football Precision | Interactive Labs → Football Precision | Pitch, zone and power controls | Start Precision Round → Take Kick 1 → attempts, total and average update | Back → Interactive Labs | **PASS** |
| 6 | Pitch Coordinates | Applied Maths Studio → Pitch Coordinates | Origin choice → 0–8 grid | Corner start; player at (4, 3) → entered (4, 3) → "Yes, that's correct" + Next | Back → Applied Maths Studio | **PASS** |
| 7 | Create the Angle | Applied Maths Studio → Create the Angle | Pitch, targets 30/45/60/90 | 30° → Check → "30 degree target, created"; 45° also created with animations removed | Back → Applied Maths Studio | **PASS** |
| 8 | Early Maths Playground | Interactive Labs → Early Maths Playground | Start-point cards, activities, For grown-ups | Abacus: built 34 → "You built 34: 3 tens and 4 ones" | Back → Early Maths Playground | **PASS** |
| 9 | Parent-led activities | Early Maths Playground → Parent-led activities | Gated: shows the locked "Unlock Learning Analytics" card | — | Back → Early Maths Playground | Gate **PASS**; activities **NOT TESTED** (PIN) |
| 10 | Football Studio launcher | More → Interactive Studios | "Football Studio is installed and ready to open." | Open → Dino Polo home (Play / Football Studio / Math Missions) in the foreground | System Back → MI Interactive Studios | **PASS** |
| 11 | Full pitch stays in Dino Polo | — | The launcher opens Dino Polo; MI contains no full-pitch game. Nothing inside Dino Polo was tapped | — | — | **PASS** |
| 12 | Restart persistence | `am force-stop` + launcher relaunch | Home restored ("5 Day Streak", greeting) | Prefs byte-identical before and after restart (sha `9ad70552…`) | — | **PASS** |
| 13 | Settings rows | More → Settings | Rows render; press-and-cancel ripple visible; no toggle; prefs unchanged | — | Back | **PASS** |
| 14 | Lucide icons (SDK-01) | Interactive Labs hub | Icons render, with no missing-glyph boxes | — | — | **PASS** |

## 8. Gate F — Accessibility and SDK-01

| Check | Result |
|---|---|
| Light theme (default) | **PASS**: all Gate E screens |
| Dark theme (system night mode, restored) | **PASS**: Topics and the Learning Analytics card render correctly |
| Portrait / landscape | **PASS**: analytics card in both; FoS split layout in landscape |
| 200% text (font_scale 2.0, restored) | **PASS**: analytics card wraps and stays content-sized; FoS usable in landscape |
| **FoS at 200% landscape: reachability of Next** | **PASS.** After Take on item 2 (4/10 of 20), the feedback card ("4/10 of 20 is 8." / "Yes, that's correct.") and **Next were fully on screen without scrolling**, matching the accepted reveal contract. See O-1 for intermediate controls |
| Reduce Motion | **PASS**: OS "remove animations" (all three animator scales 0, restored to 1.0). Create the Angle snapped immediately and Check worked. The in-app `reduce_motion` preference was not changed |
| TalkBack, spoken announcements, focus order | **NOT TESTED.** These need a human tester and must not be claimed from adb |
| Back navigation | **PASS** on every screen visited (app-bar Back and system Back) |

**Device settings restoration (verified against `settings_before.txt`):**
- font_scale 1.0;
- accelerometer_rotation 1;
- user_rotation 0 (`cmd window user-rotation` = free);
- night mode no;
- animator, transition and window scales 1.0;
- TalkBack and accessibility services off;
- high-text-contrast 0;
- density 420;
- screen_off_timeout 1800000.

All match the baseline.

## 9. Gate G — Lesson safeguards: PASS

- **Configuration:** `assets/config/lesson_availability.json` gives production `enabledLessons: []` with `allowPendingReview: false`, and `assets/lessons/approvals.json` contains no approvals. The APK was built with `ENV=prod`.
- **Device check:** the host hub for each of the three pending lessons showed no lesson card:
  - `lc1` (Ratio & Proportion, KS3): only the long-standing "Ratio scaling foundations" slice card, which is not an LC lesson;
  - `lc3` (Algebra, KS3): Practise, Learn and Explore only;
  - `lc4` (Geometry & Measures, KS3): "No activities are available".
- **Developer-only options:** none visible. Profile has no Release Notes or dev rows, and Settings shows only the two production switches.
- **Admin Console:** not implemented in the baseline. `AdminConsoleScreen` exists as a placeholder, but its route is only a commented suggestion in `lib/routes/route_suggestions.dart` and is not registered in the router. The Admin Console contract is therefore **N/A**.

## 10. Observations (non-blocking, pre-existing, no fix in scope)

| ID | Observation |
|---|---|
| O-1 | FoS at 200% landscape: "Confirm my answer" and, after dealing, "These groups are ready" start below the fold of the right-hand panel and need a scroll. The panel is a visible ScrollView, so this is reachable but less discoverable. Next itself was on screen |
| O-2 | Fraction Builder and Football Precision "Related …" chips show raw IDs (e.g. `ratio-bar-model-visual`, `statistics_probability`) instead of display names |
| O-3 | Fraction Builder: after Next to Mission 2, the guide line still shows Mission 1's "That's it!" message |
| O-4 | Algebra KS3 hub Explore card reads "algebraBalance is mapped to this topic and stage." (internal ID in learner copy) |
| O-5 | Learning Analytics in landscape: the body does not apply the left cut-out inset (card at x=42 vs Back at x=143). Cosmetic |

## 11. Final environment state

- **Device:**
  - candidate installed (`1.0.0-uat.mi01c.efd73fc`);
  - all protected apps byte-identical to the inventory;
  - 373 packages;
  - settings at baseline;
  - learner data preserved (§5).
- **Protected checkout** `unified_math_tutor`: HEAD 5f49c50, 24 pending entries, fingerprint `6ffe17451c970287` (unchanged).
- **Cockpit Math checkout:** 5d3a134, 159 entries (unchanged).
- **`unified_math_tutor_int01c`:** documentation commit of this report on top of 97e4fac. No source changes.
- Nothing was pushed, merged or deployed.

## 12. Owner decision and outstanding items

Owner decision (2026-12-09): accept this report as documentation. Retain the verified APK `1.0.0-uat.mi01c.efd73fc` (sha256 `f081cf25…`).

Open items:

1. **Human TalkBack:** remains **NOT TESTED** (FoS feedback announcement, focus order to Next, Learning Analytics card, Settings switches).
2. **Parent PIN-dependent flows** (unlocked Learning Analytics, parent-led activities): remain **NOT TESTED** until a safe PIN reset/removal mechanism exists.
3. **Observations O-1 to O-5:** remain **open**.
4. **Educational acceptance:** NO-GO. **Public release:** NO-GO.
