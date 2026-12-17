# MI-PRODUCT-02: Pixel 6a product and airplane mathematics acceptance

| Item | Value |
|---|---|
| Date | 2026-12-15 |
| Plan | `docs/qa/MI_PRODUCT_01_FLIGHT_MATH_ACCEPTANCE_PLAN.md` §3 (12 steps) |
| Source | `integration/mi-product-01` at `948dc71`, clean worktree, not rebuilt |
| APK | `mi_product01_8077a35_debug.apk`, SHA-256 `a18f1010dc69d89301fbe28f4502899f97982614bc532e70472eed52aa5bffef` (matches the owner-approved hash) |
| Package | `com.quantumlab.mathtutor.gb.product01`, label "MI Product 01 (dev)", versionName `1.0.0-dev.product01.8077a35`, versionCode 1 |
| Signing identity | Android Debug certificate, SHA-256 `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763`. A development key, not a release key. |
| Permissions | `INTERNET`, plus the app's own `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` |
| Device | Pixel 6a on Android 17 (CP3A.261005.002.A1), shared test device. The serial is not recorded here. |
| Exclusive access | Confirmed with the owner. No other adb client or instrumentation was active on the device. TalkBack was off. |
| Private evidence | `qa_evidence_private/MI_PRODUCT_02/` (screenshots, meminfo, gfxinfo, logcat, before/after snapshots; `SHA256SUMS`) |
| Hotfixes during session | None |

## 1. Summary

- **11 of the 12 steps passed.** P12 (uninstall) was not run: the brief says to leave product01 installed and stopped.
- **No layout defect blocks a task.** No RenderFlex overflow, exception or crash appeared in the app's logcat across the session.
- **Challenge A (bearings) and Challenge B (3-4-5 route distance) behave as specified**, in portrait, in landscape, with the keyboard open, and at 200% font.
- **The 3D scene started on the device**: terrain, aircraft, start marker, compass and target path. Leaving and re-entering the lab worked twice.
- **L-1 stays OPEN WITH CHARACTERISATION.** Raw memory is recorded in §6. It was not measured with the 02I protocol, so no pass is claimed.
- **Preservation is confirmed.** Production R1 vc3, MI-19, MI-22 and all other packages are unchanged. Learner-data fingerprints and device settings match the baseline. The only package change is the added product01.

## 2. Install

- Before installing, I verified:
  - the hash;
  - the badging (package, label and version);
  - that the manifest does not name the production package.
- I ran `adb install` without `-r`, so it could not replace an existing package. It succeeded at 2026-12-15 05:45:32 (device time).
- Production `com.quantumlab.mathtutor.gb` was not touched: vc3 `1.0.0-uat.mi02.daae342`, lastUpdateTime 2026-12-12 11:35:22, before and after.

## 3. The 12 steps

| Step | Action | Result | Evidence and notes |
|---|---|---|---|
| P1 | Launch | **PASS** | Onboarding, then Home ("Good morning, Tester"). No tutor or GCSE draft surface in normal navigation. The "What's New" card is existing release-notes copy. The developer 3D card appears only at the bottom of Interactive Labs, as intended for this flagged build. O-1 below. |
| P2 | Open the developer 3D lab | **PASS** | The 3D scene started (not the 2D fallback). It showed terrain tiles, the aircraft, the white start ring with ticks (red north tick), a dashed path to the yellow target pin, a compass overlay, and the formula card. |
| P3 | Challenge A: tap 180° | **PASS** | Heading set to 000° (compass 000; East 0 km / North 200 km). Tapping 180° showed "Not quite: 180° points south…". The plane did not move (still East 0 / North 200), and Retry appeared. Retry cleared the feedback. O-2 below. |
| P4 | Retry, then 090° | **PASS** | The compass showed 090 and the readouts East 200 / North 0. The path ran from the start ring through the east tick to the target pin. On the zoom crop, the nose points along the path. "Continue to B" and "Try again" appeared. |
| P5 | Challenge A: type "90" on the keyboard | **PASS** | With the numeric keyboard open, the field stayed visible, and one scroll brought Check fully above the keyboard. Check showed "Correct. A quarter turn clockwise from north is 090°…", with East 200 / North 0. O-3 below. |
| P6 | Challenge B: 7 | **PASS** | "Not quite. 7 km is the distance flown along both legs, not the direct distance… Try again." The diagram still showed "?" on the hypotenuse. |
| P7 | Challenge B: 5 | **PASS** | "Correct: 5 km.", followed by the right-angle and Pythagoras working (3² + 4² = 25, √25 = 5) and "This is the 3-4-5 right triangle." The diagram's hypotenuse label changed to "5 km". Continue closed the challenge and returned to the A/B chooser. Also passed in landscape with the keyboard open (P8). |
| P8 | Rotate portrait ↔ landscape during the challenges | **PASS** | Landscape: the scene on the left and a scrollable controls column on the right, with no overflow. With the keyboard open in landscape, only about 170 px of the column is visible, but the field and then Check (after one scroll) fit. Challenge B answered 5 correctly there. Rotation keeps the scene state (heading 090) and resets the open challenge to the chooser, which is a clean restart. Portrait came back without errors. Memory in §6. |
| P9 | Font at 200% in the lab | **PASS** | The formula overlay hides, as designed. The mode chips wrap, and the four bearing chips fit on one row. Check, "Continue to B", "Try again" and the feedback are all reachable by scrolling. 090° showed "Correct". The font change also resets the open challenge (clean restart). O-4 below. |
| P10 | Onboarding in landscape at 200% | **PASS** | Fresh install, landscape, font 2.0. Continue was reachable by scrolling on the user-type screen and on steps 1–3. On step 4 (profile), "Start Learning" was reachable above the keyboard after typing the nickname. Home loaded. |
| P11 | Memory (L-1) | **RECORDED: L-1 OPEN WITH CHARACTERISATION** | Raw `dumpsys meminfo` figures are in §6 against the provisional limits (≤ 150 MB active, ≤ 120 MB retained at 15 s). These are observations, not the 02I protocol: no settled hub baseline, no fixed waits, and no forced GC (as instructed). Not waived. |
| P12 | Cleanup | **NOT TESTED (by design)** | The owner did not request an uninstall. product01 is left installed and force-stopped, per the brief. |

### Extra checks outside the 12 steps

| Check | Result |
|---|---|
| Practice: Quick Start → Q1 → Check Answer → Next (landscape, 200%) | PASS. The options scroll in their own column, and Check Answer stays pinned. "Great calculation!" feedback, and Next Question is fully visible. |
| Practice: Exit → "Exit session?" dialog | PASS. The dialog fits. Cancel keeps the question; Exit returns to practice setup. |
| Portrait onboarding at 1× | PASS. The footer is pinned and Continue is visible. |
| Bottom navigation at 200% | Icon-only, by design (labels hide above 1.3×). |
| 3D lifecycle: leave through system Back, re-enter, leave through the app-bar back arrow | PASS. The scene re-renders on re-entry, no errors are logged, and each exit returns to Interactive Labs. The system-Back exit was unintended: a keyboard-dismiss keypress arrived after the keyboard had already closed. It still exercised the system-Back path. |
| 2D fallback | NOT TESTED on device. It cannot be triggered safely without modifying the build or the device. Host tests cover it (MI-PRODUCT-01). |

## 4. UI and layout results

| Defect class (from the brief) | Observed |
|---|---|
| RenderFlex overflow | None. 0 matches in the app-process logcat for the session. |
| Card outside the viewport | None |
| Hidden Continue / Finish | None. Every Continue, Start Learning, Check and Next was reachable, sometimes after scrolling. |
| Clipped maths question | None. At 200%, the questions and working wrap in full. |
| Keyboard covering an action | Partly, at first: see O-3. Check was half under the keyboard until one scroll. It was never unreachable. |
| Unscrollable dialog | None. "Exit session?" fits. |
| Bottom CTA overlap | None |

### Observations (none block a task)

| ID | Observation | Severity |
|---|---|---|
| O-1 | A fresh install shows a "5 Day Streak". It looks like an existing default or demo value, not something this build introduced. | Low (copy/data) |
| O-2 | In portrait, challenge feedback appears below the visible area and is not scrolled into view automatically. The learner has to scroll to read "Not quite…" or "Correct…". | Low–medium (UX) |
| O-3 | In portrait with the keyboard open, Check is about half covered until the user scrolls. In landscape with the keyboard, only about 170 px of the controls column is visible, so you scroll there too. | Low–medium (UX) |
| O-4 | At 200%, the floating "Bearing (degrees)" label sits tight against the bottom of the bearing chips. Not clipped. | Cosmetic |
| O-5 | Rotation and font-scale changes reset the open challenge to the A/B chooser. The plan accepts this as a clean restart. The scene state is kept. | Informational |

No hotfix was made during the session. O-2 and O-3 are candidates for a reviewed follow-up: scroll feedback into view, and call `ensureVisible` on Check when the field gains focus.

## 5. Airplane interaction results

| Requirement | Result |
|---|---|
| Starts north | Yes. Challenge A sets heading 000°, the compass shows 000, and the readouts are East 0 / North 200. |
| 090 turns the aircraft east | Yes. Compass 090, East 200 / North 0, and the path passes through the east tick. |
| Path and nose aligned | Yes, on zoom crops of the portrait scene (consistent with the geometry accepted in 02G). |
| A wrong entry does not move the plane | Yes. After 180° the readouts stayed East 0 / North 200. |
| Feedback and retry work | Yes, for A (Retry, Try again) and B (Retry, Try again, Continue). |
| Challenge B: 3 km E, 4 km N, answer 5 | Yes. 7 gives the legs-sum hint, and 5 gives the 3-4-5 explanation with a 5 km diagram label. The result is the same in portrait and landscape. |
| Deterministic validation | Each input gave the same, rule-based feedback. The panel says "Answers are checked by fixed rules." |
| 3D lifecycle | Entering, leaving and re-entering all worked. Compass, terrain, aircraft and start marker were present on every entry. |

## 6. Performance observations (raw; L-1 not waived)

`dumpsys meminfo` for the product01 process, in KB. Deltas are against the labs-hub snapshot taken just before the first lab entry. That snapshot was not settled for 60 s, so these readings are not comparable with the 02I protocol.

| # | State | TOTAL PSS | Δ PSS | Graphics | GL mtrack | Δ GL | EGL mtrack |
|---|---|---|---|---|---|---|---|
| 0 | Labs hub, before the lab | 563,679 | n/a | 98,248 | 36,064 | n/a | 62,184 |
| 1 | In the lab, portrait | 669,665 | +106.0 MB | 177,000 | 114,816 | +78.8 MB | 62,184 |
| 2 | Hub, about 3 s after the first exit | 667,855 | +104.2 MB | 169,216 | 96,668 | +60.6 MB | 72,548 |
| 3 | Lab re-entered | 705,661 | +142.0 MB | 200,868 | 128,320 | +92.3 MB | 72,548 |
| 4 | Lab, landscape, Challenge B | 692,393 | +128.7 MB | 195,804 | 133,620 | +97.6 MB | 62,184 |
| 5 | Lab, back in portrait | 706,374 | +142.7 MB | 188,448 | 136,628 | +100.6 MB | 51,820 |
| 6 | Lab, portrait, font 200% | 692,758 | +129.1 MB | 192,420 | 130,236 | +94.2 MB | 62,184 |
| 7 | Hub, about 5–10 s after the final exit | 660,912 | +97.2 MB | 159,212 | 97,028 | +61.0 MB | 62,184 |

- **Active readings** (rows 1 and 3–6): the largest is +142.7 MB PSS. All are below the 150 MB active limit, but only by 7 MB at that peak, and the method differs from 02I.
- **Retained readings** (rows 2 and 7): +97–104 MB PSS. They were taken within about 10 s, not at the 15 s point, and below the 120 MB limit.
- **GL mtrack does not return to the hub level after exit** (+61 MB). This matches the 02J characterisation (GC-only release). No GC was forced, and no threshold was changed.
- **Frame timing** (`dumpsys gfxinfo`, the whole app session from install to the final lab exit, not the lab alone):
  - 348 frames;
  - janky 32 (9.2%);
  - 50th / 90th / 95th / 99th percentile: 5 / 18 / 23 / 30 ms;
  - 25 missed vsync, 12 slow UI thread, 0 slow bitmap uploads, 0 slow draw commands.
  - These were taken from a debug build, so they are indicative only.

## 7. Unresolved device defects

- **No blocking device defect was found.**
- O-2 and O-3 (§4) are open UX items for a reviewed change.
- L-1 stays OPEN WITH CHARACTERISATION.

## 8. Preservation

| Check | Result |
|---|---|
| product01 | Force-stopped, with no process running. Left installed (vc1, 05:45:32). |
| Production R1 | vc3 `1.0.0-uat.mi02.daae342`. lastUpdateTime 2026-12-12 11:35:22 and firstInstallTime 2026-10-11 15:10:27 are unchanged. |
| MI-19 / MI-22 | vc19 (installed 2026-12-14 06:13:35) and vc22 (installed 2026-12-14 18:08:57), both unchanged |
| Learner-data fingerprints (run-as, files excluding cache, hashed) | Production 6 files `b0023f0c5554c47f`, MI-19 22 files `6fed42bc767e8ac3`, MI-22 24 files `4713eb19b45a9075`. All three are identical to the baseline. |
| Third-party packages | 49 before, 50 after. The only difference is the added `com.quantumlab.mathtutor.gb.product01`. NCLEX and all other apps are present at the same version codes. |
| Device settings (system, secure and global; volatile keys excluded) | 574 lines, identical to the baseline. During testing I changed font_scale, user_rotation and accelerometer_rotation, then restored them to 1.0, 0 and 1. |
| Protected checkouts | Main checkout `5f49c50`, 24 entries, fingerprint `6ffe17451c970287`. Cockpit `5d3a134`, 159 entries. int02 `1d07776`, c1g `26ca317`, mi_ai15 `b2c6ddc`, Codex mi-ai-14 `4300876` and Codex mi-ai-25 `10a537a` are all clean. product01 `948dc71` was clean until this report was written. All unchanged. |
| Uninstalls, data clears, production reinstall, broad adb cleanup | None |

## 9. Limits of this acceptance

- **Pixel 6a only.** No tablet acceptance: the Lenovo 2000×1200 session (P1–P10 in both orientations) was not run.
- **Not complete accessibility acceptance.** Large text and keyboard reachability were checked, but TalkBack was off and was not tested.
- **Debug-signed developer build.** It says nothing about release signing or the production configuration.
- **Not a review of the educational content.** The challenge wording was checked only for the specified behaviour.

## 10. Recommendation

| Decision | Outcome |
|---|---|
| Developer build `.product01` (`a18f1010…`) on Pixel 6a: product flows and airplane challenges | **GO (developer acceptance)**, with O-2 and O-3 recommended for a reviewed follow-up |
| L-1 memory | **OPEN WITH CHARACTERISATION** (not waived) |
| Educational acceptance | **NO-GO** |
| Learner-facing verified tutor | **NO-GO** |
| Public 3D lab | **NO-GO** |
| Public release | **NO-GO** |
| Tablet and complete accessibility claims | **Not made** |

No merge, push or deployment was done. The report is committed locally only.
