# MI-PRODUCT-01: Flight maths pilot, isolated APK and device acceptance plan

| | |
|---|---|
| Branch / commit | `integration/mi-product-01` @ `8077a35` |
| Status | Host acceptance **PASS**. APK built and inspected; **not installed**. A device session needs separate owner authorisation. |
| Scope | Developer-only. 3D public NO-GO, educational NO-GO. |

## 1. What is under test

These are the two challenges in the developer-only Flight Path Lab 3D panel "Maths challenges (developer preview)". The challenges and their engine checks are described in `docs/integration/MI_PRODUCT_01_CONSOLIDATION.md` §5.

| | Challenge A: Bearings | Challenge B: Route distance |
|---|---|---|
| Start | The aircraft turns to 000° (north) | 3 km E, then 4 km N; route diagram with "?" |
| Input | 000 / 090 / 180 / 270 chips or a typed bearing | Typed distance (km optional) |
| Correct | 090 (also "90", "90°") | 5 (also "5 km", "5.0") |
| On correct | The aircraft yaw and the dashed path swing to due east | "Correct: 5 km" plus the Pythagoras 3-4-5 explanation. The diagram labels 5 km. Continue / Try again. |
| On wrong | Fixed feedback. The aircraft stays north. Retry. | Fixed feedback ("7" gets the legs-sum hint). Retry. |
| Verification | Engine `unitDirection(090) = (1, 0)` exactly; clockwise turn = 90 | Engine distance and exact integer Pythagoras must agree, or no answer is claimed |
| LLM | None | None |

## 2. Isolated APK

| Property | Value |
|---|---|
| File | `qa_evidence_private/MI_PRODUCT_01/mi_product01_8077a35_debug.apk` |
| SHA-256 | `a18f1010dc69d89301fbe28f4502899f97982614bc532e70472eed52aa5bffef` |
| Size | 142,985,294 bytes (debug, arm64) |
| Package | `com.quantumlab.mathtutor.gb.product01` |
| Label | MI Product 01 (dev) |
| Version | `1.0.0-dev.product01.8077a35`, versionCode 1 |
| Target / compile SDK | 36 / 36 |
| Debuggable | Yes (debug build; required by `flightPath3dDevEntry`, which is false in release) |
| Signer | Android Debug certificate, SHA-256 `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763`, v2 verified |
| Dart defines | Exactly `ENV=prod`, `FLIGHT_PATH_3D_PROTOTYPE=true` |
| Entry point | `lib/main.dart` (not the GCSE UAT entry, not the tutor harness) |

### 2.1 Manifest and permissions

| Item | Finding |
|---|---|
| Permissions | `android.permission.INTERNET` (inherited from the main manifest, same as production) and the androidx-generated `…product01.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. No others. |
| Activities | `MainActivity` only (exported launcher, as in production). No tutor harness activity. |
| Providers / receivers | `PrintFileProvider` (not exported), `androidx.startup.InitializationProvider` (not exported), `ProfileInstallReceiver` (androidx standard, exported with the DUMP permission). All are the same as the production manifest. |
| Meta-data | `io.flutter.embedding.android.EnableFlutterGPU=true`, from the 3D overlay, merged because this is a flagged debug build |
| Queries | `com.quantumlab.dinopolo` (existing companion link) and `PROCESS_TEXT`, both inherited |
| Backup | `allowBackup` is not set in the main manifest (platform default), the same as production debug builds. Learner-data backup hardening exists only in the MI-AI identities and is not part of this build. |

### 2.2 Gradle identity guard

The identity is selected only by `-PmiProduct01=true`. These invocations were all **refused** at configuration time:

| Case | Invocation | Result |
|---|---|---|
| G1 | `-PmiProduct01=yes` | Refused: "must be omitted or exactly true" |
| G2 | Missing `FLIGHT_PATH_3D_PROTOTYPE=true` | Refused |
| G3 | `ENV=dev` | Refused |
| G4 | Extra define `MI_AI22_ENCRYPTED_STORE=true` | Refused |
| G5 | `assembleRelease` | Refused: "assembleDebug or assembleProfile only" |
| G6 | Two tasks | Refused |

Note: `flutter build apk` does not forward `ORG_GRADLE_PROJECT_miProduct01` to this project's Gradle run. Two such attempts therefore produced ordinary **production-id** debug APKs inside this worktree's `build/`. They were never installed and were deleted before the real build. Always build this identity with `gradlew -PmiProduct01=true …`, as MI-AI-23A did for `.mi22`.

## 3. Proposed Pixel 6a session (requires owner authorisation)

| Rule | |
|---|---|
| Device | Pixel 6a, owner present. Check the foreground app and any foreign adb client first. Stop if another session is active. |
| Install | `adb install` of the APK above only (new package; nothing replaced). **No** `flutter test`, `flutter run` or `flutter drive` against the device. Never uninstall or overwrite production, `.mi19`, `.mi22`, `.c1duat` or the int02 builds. |
| Data | No migration. No learner data is read or changed in other packages. |

| Step | Check | Pass criterion |
|---|---|---|
| P1 | Launch "MI Product 01 (dev)" | Home loads. Normal navigation shows no tutor or GCSE draft content. |
| P2 | Interactive Labs → Developer preview: Flight Path Lab 3D | The 3D scene starts, or the 2D fallback shows with its banner |
| P3 | Challenge A: tap 180 | "Not quite". Aircraft still points north. |
| P4 | Retry → tap 090 | "Correct". Nose and dashed path point east (compass 090), with the start marker visible. |
| P5 | Challenge A: type "90" on the keyboard | Check is reachable above the IME. Correct. |
| P6 | Challenge B: type 7 → Check | Legs-sum hint |
| P7 | Type 5 → Check | 3-4-5 explanation. The diagram shows 5 km. Continue closes the challenge. |
| P8 | Rotate portrait ↔ landscape during the challenges | No overflow. The challenge state is kept, or restarts cleanly. Record the L-1 memory reading. |
| P9 | System font 200% | All challenge controls reachable; the formula overlay hides as designed |
| P10 | Onboarding (fresh install) in landscape at 200% | Continue reachable by scrolling (L-01/L-02 on device) |
| P11 | Memory (L-1) | `dumpsys meminfo` scene and retained figures recorded against the provisional 150/120 MB budgets. **Not waived.** |
| P12 | Uninstall **only** `…gb.product01` at the end, if the owner asks | Other packages untouched |

A Lenovo 2000×1200 session would repeat P1–P10 in both orientations.

## 4. Decisions

| Item | Decision |
|---|---|
| Developer-only integrated build | Conditional GO (host) |
| Pixel session | Needs owner authorisation |
| 3D lab public / in learner navigation | NO-GO |
| Flight challenges as learner content | NO-GO (developer preview, English only, no educator review) |
| Learner-facing tutor | NO-GO |
| Public release | NO-GO |
