# MI-PRODUCT-04: device acceptance plan (Pixel 6a and Lenovo tablet)

| Item | Value |
|---|---|
| Date | 2026-12-15 |
| Status | **Plan only. Not executed.** Device access, APK installation and archive delivery each need **separate owner authorisation**. |
| Build under test | The MI-PRODUCT-04 product01 development APK recorded in `docs/integration/MI_PRODUCT_04_INTEGRATED_READINESS.md` §6 (app ID `com.quantumlab.mathtutor.gb.product01`, debug-signed, viewer enabled). |
| Devices | Pixel 6a (phone, 1080×2400) and Lenovo tablet (2000×1200). No device serial is recorded in this document. |
| Out of scope | Educational acceptance (**NO-GO**), public release (**NO-GO**), L-1 memory budgets (unchanged, still open), the verified tutor (not in this build's learner navigation). |

## 1. Safety rules for the session

1. Address the isolated identity only. Every `adb` command uses `-s <serial>` and the package `com.quantumlab.mathtutor.gb.product01`. Never address `com.quantumlab.mathtutor.gb` (production) or any other installed identity.
2. Install with `adb -s <serial> install -r <apk>` only after the owner authorises it. Do **not** uninstall, clear data or replace any other app. No broad ADB cleanup.
3. Never run `flutter test`, `flutter drive` or `flutter run` against a device (integration tests uninstall the app and wipe data).
4. Before acting, check the foreground app and `adb devices`. If another session or adb client is using the device, stop and report.
5. Under TalkBack, adb-injected taps activate items directly. Do not treat them as TalkBack evidence. Do not run `logcat -c` mid-session.
6. Screenshots and logs go to `qa_evidence_private/MI_PRODUCT_04_DEVICE/` with a `SHA256SUMS` seal. Do not record learner names or the device serial in committed documents.

## 2. Preconditions (host)

| # | Check | Expected |
|---|---|---|
| H1 | `sha256sum` of the APK to install | Equals the hash in the readiness report §6 |
| H2 | `tool/mi_product04/deliver_candidate_archive.sh --check` | `archive OK: e9788bdf…17fe` |
| H3 | `aapt2 dump badging` of the APK | `package: name='com.quantumlab.mathtutor.gb.product01'`, `application-debuggable` |

## 3. Install and archive delivery (needs authorisation)

| # | Step | Expected |
|---|---|---|
| D1 | `adb -s <serial> install -r <apk>` | Success. Existing product01 data is kept (same debug key). Production app untouched (`pm path com.quantumlab.mathtutor.gb` unchanged before and after). |
| D2 | Launch, open **Profile**, scroll to the foot, open **Curriculum candidates** *before* delivery | The viewer shows **"No candidate package"** with the app-private path message. Nothing crashes. |
| D3 | `tool/mi_product04/deliver_candidate_archive.sh <serial>` | It prints the device hash equal to the pin. The file is `files/mi_curr/candidate-package.zip` inside product01's private data, mode 600. Nothing is written to `/sdcard`, `/storage` or `/data/local/tmp`. |
| D4 | `adb -s <serial> shell ls /sdcard/Download /data/local/tmp` (read-only) | No candidate archive or `.partial` file. |
| D5 | Reopen the viewer (back out and in) | The package loads. The status card shows "Development candidates only", "Mathematically verified: 60 of 60" and "Educator review: pending for all 60. Mathematical verification is not educator approval." |
| D6 | Negative: on the host, deliberately run the script against a *copy* with one changed byte (temporary copy in the scratchpad, never the repository file) | **Not to be run on device.** The script refuses before any `adb` call because the host hash does not match. This is already covered on the host (§4 of the readiness report). |

## 4. Pixel 6a cases

Run each case in **portrait and landscape**, **light and dark**, and at **font 1.0 and 2.0** (Settings → Display → Font size), unless the row says otherwise. Record one screenshot per variant that shows the stated outcome.

### 4.1 O-1 to O-4 closure (previous Pixel findings)

| # | Case | Expected |
|---|---|---|
| A1 (O-1) | Fresh profile: Home before any practice | Home reads "0 day streak" (never the old "5 Day Streak" placeholder). After one completed practice session: "1 day streak". Force-stop and relaunch: still 1. The streak is device-wide by owner decision. |
| A2 (O-2) | 3D lab → Challenge A, tap 180° | The "Not quite…" feedback scrolls into view by itself. The plane does not move. Retry appears. |
| A3 (O-2) | Challenge B, type 7, Check | The feedback is visible without manual scrolling. The typed "7" is still in the field. Retry clears feedback, not the field. |
| A4 (O-3) | Challenge A, typed answer with the keyboard open, **landscape** | The field and Check are reachable above the keyboard. The keyboard's Done key runs Check. Nothing is behind the camera cutout. |
| A5 (O-4) | Font 2.0: bearing chips and buttons | Chips at least 48 dp high, no clipped labels, a visible gap between the chip row and Check. |

### 4.2 Practice journey

| # | Case | Expected |
|---|---|---|
| B1 | Practice → choose a KS3 topic → Question 1 | Question and options readable. No overflow stripes. |
| B2 | Choose an answer → Check Answer | Feedback and explanation visible. Next Question fully visible. |
| B3 | Next → … → Finish Session | Summary screen. Progress/History shows the new session with its stage and question count. Home streak updates (A1). |
| B4 | Long question or explanation at font 2.0 | The question area scrolls. Check Answer stays reachable. |
| B5 | Exit mid-session | "Exit session?" dialog fits. Cancel keeps the question. |

### 4.3 Airplane challenges

| # | Case | Expected |
|---|---|---|
| C1 | Interactive Labs → developer 3D card → scene | 3D scene renders (not the 2D fallback). Nose points along the path after heading 090. |
| C2 | Challenge A: 180° then 090° | As in MI-PRODUCT-02 P3/P4. |
| C3 | Challenge B: 7 then 5 | As in MI-PRODUCT-02 P6/P7. Hypotenuse label changes to "5 km". |
| C4 | Rotate during a challenge | No errors. The scene keeps its state, and the open challenge resets cleanly to the chooser. |
| C5 | Memory | Record peak PSS (`dumpsys meminfo`) for information only. L-1 budgets are **not** changed or waived. |

### 4.4 Curriculum candidate viewer

| # | Case | Expected |
|---|---|---|
| V1 | Entry point | Only at the foot of **Profile**, labelled development only. Not in the bottom bar, Home, Practice, Topics or any learner path. |
| V2 | **Coverage and topics** | 40 of 60 items carry a proposed objective. 20 worked examples have none. ALG.07 20, PRB.03 4, ALEVEL.D1 16, with the enrichment level text "Beyond-GCSE enrichment; outside pilot formal coverage". |
| V3 | **Objective-linked practice (40)** | Each item shows a "Maths verified" chip and, separately, "Educator review: pending." with "Verification is not educator approval." The 16 ALEVEL.D1 items are labelled as enrichment, never as KS3. |
| V4 | **Worked examples awaiting curriculum mapping (20)** | Steps and reasons readable. No objective, stage or level shown. |
| V5 | Font 2.0 + landscape | All three sections reachable by scrolling. No clipped text. |
| V6 | TalkBack (owner-operated, physical gestures) | Section headers and item rows are announced. adb taps are **not** evidence. |

### 4.5 Isolation

| # | Case | Expected |
|---|---|---|
| I1 | Learner navigation | No verified-tutor, PIN, encrypted store or security surface. No GCSE draft lesson. |
| I2 | Production app | If installed, it is untouched: same version, same data (open it only if the owner asks). |
| I3 | `run-as com.quantumlab.mathtutor.gb.product01 ls files/mi_curr` | Only `candidate-package.zip`, no `.partial`. |

## 5. Lenovo tablet (2000×1200) cases

Repeat **A2–A5, B1–B4, C1–C4 and V1–V5** in **portrait (1200×2000) and landscape (2000×1200)**, light and dark, at font 1.0 and 2.0. Additional checks:

| # | Case | Expected |
|---|---|---|
| T1 | Navigation rail (landscape) | Rail labels hide above 1.3× text scale, by design. Use tooltips to identify items. |
| T2 | 3D lab landscape | The scene and the controls column side by side. The controls column scrolls on its own. |
| T3 | Viewer at full width | Readable line lengths. No stretched or empty cards. |
| T4 | Keyboard open in landscape (Challenge A typed answer) | Field and Check reachable. Done runs Check. |

## 6. Pass criteria and reporting

- **PASS:** every case above passes on both devices, or any failure is classified as cosmetic, with evidence.
- **Any of these fails the run:** a crash, data loss, production app touched, the archive found outside app-private storage, the viewer reachable from learner navigation, an enrichment item labelled KS3, or "verified" shown as if it were educator approval.
- Report to `docs/qa/MI_PRODUCT_04_DEVICE_ACCEPTANCE.md` with a sealed private evidence folder. Educational acceptance and public release stay **NO-GO** whatever the device result.

## 7. Cleanup

None by default. Leave product01 installed and force-stopped unless the owner asks for removal. To remove only the delivered archive (on owner request): `adb -s <serial> shell run-as com.quantumlab.mathtutor.gb.product01 rm -f files/mi_curr/candidate-package.zip`.
