# MI-PRODUCT-15: Device Acceptance Plan (Continue Learning resume, product01 vc5)

| Item | Value |
|---|---|
| Status | **PLAN ONLY. Not executed.** Device testing requires separate owner authorisation. |
| APK | `mi_product15_7193470_debug.apk`, SHA-256 `761b2f94dc8c20b807bc505c9997ae4c63d8908b37961cbef6b9af2dc049885f`, 143,108,802 bytes |
| Package | `com.quantumlab.mathtutor.gb.product01` only. Never the production package. |
| Version | versionCode 5, `1.0.0-dev.product15.7193470`, upgrading the installed vc4 (MI-PRODUCT-11B) |
| Signer | Debug certificate `e9fbc282…84130763` (same as vc4) |
| Source | `integration/mi-product-15-session-resume` @ `7193470` (code), integration report `docs/integration/MI_PRODUCT_15_SESSION_RESUME_INTEGRATION.md` |
| Target device | Pixel 6a. Lenovo: NOT TESTED unless connected and separately authorised. |
| Human TalkBack | **NOT TESTED** (deferred by the owner). Not in scope. |

## 1. Restrictions

These carry over from MI-PRODUCT-11B:
- No `flutter test`, `flutter drive` or `flutter run` against the device, because they wipe app data.
- No uninstall, no `pm clear`, no data deletion.
- No production package replacement or access. No changes to unrelated apps or their data.
- Install only with `adb install -r` of the APK whose SHA-256 matches the value above.
- No real learner data. Use synthetic profiles inside product01 only.
- The device serial never appears in reports.
- No memory-limit changes, no Flutter Scene changes, no educational activation, no deployment.

## 2. Gate P: preflight (STOP if any check fails)

| # | Check | Pass condition |
|---|---|---|
| P-1 | Exclusive use | No foreign adb client, foreground session or recent foreign `run-as` activity. If exclusivity cannot be established, **STOP before installation** and ask. |
| P-2 | Before-snapshot | Package list, the production package's version, `firstInstallTime` and data-file hashes. The same for MI-19, MI-22 and product01 vc4. Settings (system/secure/global) and port mappings. All must match the MI-PRODUCT-11B "after" state. |
| P-3 | Installed product01 | versionCode 4, signer `e9fbc282…`, candidate archive present with SHA-256 `e9788bdf…0e17fe` |
| P-4 | APK identity | Host SHA-256 equals the value above. `aapt2` shows `product01`, vc5. |

## 3. Gate D: targeted acceptance

| # | Check | Steps | Pass condition |
|---|---|---|---|
| D-1 | In-place upgrade | `adb install -r` vc5 | Success. `firstInstallTime` unchanged; `lastUpdateTime` advances; versionCode 5. Before first launch, product01 shared preferences and the candidate archive are byte-identical to P-2. |
| D-2 | Legacy state after upgrade | Launch | Home shows the honest state carried over from vc4: "No practice session in progress" if vc4 left none. No invented sample lesson; no Resume without a valid checkpoint. |
| D-3 | Saved topic and stage | Start a KS3 Quick Start (synthetic learner), answer and advance past 2 questions, check a 3rd, then Exit → **Save & Exit** | Home card shows "KS3 · <saved topic>" and "KS3 practice in progress: 3 of 10 questions answered", with a Resume action |
| D-4 | Exact resume | Tap **Resume** | Opens the same session at question 3, with its checked feedback still visible and Check not offered again. Not Practice setup. |
| D-5 | Cold restart with feedback visible | `am force-stop`, relaunch, Resume | Same question and feedback; Next continues to question 4. Fuel and daily mission do not increase on restore. |
| D-6 | Cancel and Save & Exit | On a live question: Exit → **Cancel**, then Exit → **Save & Exit** | Cancel leaves the question unchanged. Save & Exit keeps the checked answers and returns to Practice setup. Home navigation works. |
| D-7 | Back behaviour | System Back on the practice question and on the exit dialog | Back on the dialog equals Cancel. No session is lost or duplicated. |
| D-8 | Completion | Resume and finish the session; tap Finish once (also try a rapid second tap) | Summary shown once. One new history record. The Continue Learning card returns to "No practice session in progress", with no Resume and no bar. |
| D-9 | Profile isolation | Add synthetic learner B (Parent/Teacher tools, PIN as configured for product01), switch to B, start and Save & Exit a session; switch back to A | B sees only B's session. A sees only A's state. No overwrite in either direction. Remove nothing afterwards; record the synthetic profiles in the report. |
| D-10 | Unavailable session (optional, needs explicit approval) | Only if the owner approves a `run-as` edit of product01's own checkpoint: replace one saved question ID | Card shows "This saved session cannot be resumed. No new session was started."; no Resume; no new session. Otherwise **NOT TESTED** (host-tested in MI-14 and MI-15). |
| D-11 | Display matrix | Portrait and landscape; dark mode; 200% font (Android font size, then restore) | No clipped or overlapping card or practice controls; Resume reachable. Restore every setting to its P-2 value. |
| D-12 | F-15-1 observation | Not reproducible by practice alone (no text input). Note any keyboard-inset overflow if a keyboard is up during navigation. | Observation only |

## 4. Gate R: regression

| # | Check | Pass condition |
|---|---|---|
| R-1 | KS3 practice (Quick Start and Topic Drill) | Questions, feedback and summary normal |
| R-2 | Airplane challenges (developer-only Flight Path Lab 3D, A and B) | Same answers and feedback as MI-PRODUCT-11B R-2 |
| R-3 | Curriculum viewer (developer-only) | 60/60 records (40 + 20), all "Educator review pending"; archive pin matches |
| R-4 | Logcat | No app exceptions, overflow reports or ANRs for product01. Do **not** clear logcat mid-test. |
| R-5 | Overflow and layout | No yellow/black overflow stripes in any D or R screen |

## 5. Gate S: preservation (after testing)

- The production package, MI-19, MI-22 and all other packages are identical to P-2.
- Settings and port mappings are restored to P-2.
- Product01 is left installed at vc5, stopped. Its data is changed only by the synthetic sessions and profiles above.
- The protected checkout fingerprint is `6ffe17451c970287`; WIP `4f7d9f4` is 24/24 byte-identical.
- Evidence goes in `qa_evidence_private/MI_PRODUCT_15_DEVICE/`, sealed with `SHA256SUMS`, with no serial.

## 6. Reporting and decision

Report each D, R and S item as PASS, FAIL or NOT TESTED. Lenovo and human TalkBack stay **NOT TESTED**.

A full PASS on P, D-1 to D-9, D-11, R and S would support opening a development-branch PR, after:
- sanitising P-15-2;
- the public-history privacy scan;
- the three required CI checks;
- the owner's merge decision.

**Educational acceptance: NO-GO. Public release: NO-GO.**
