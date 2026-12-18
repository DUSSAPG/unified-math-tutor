# MI-PARENT-03 — Isolated Android acceptance plan

**Execution status: NOT TESTED — host-only preparation.** No Pixel, Lenovo or other Android device has been accessed. This plan is not permission to install. Educational acceptance: **NO-GO**. Public release: **NO-GO**.

## Authorisation and preservation prerequisites

Request a separate bounded device authorisation identifying the exact APK SHA-256/signer/package/version, device model/ABI and this matrix. Confirm the device is free from other testing. Only then inventory relevant installed packages and preserve their version/signing/install metadata: production, product01, MI-19, MI-22, Dino Polo and every other existing regression app. No existing app is to be modified, uninstalled, cleared, migrated or re-signed.

Expected new package is `com.quantumlab.mathtutor.gb.parentlab03`, label MI Parent Lab 03. Verify the approved file's checksum/signature/manifest before touching the device. Confirm compatible SDK/ABI; do not assume the host viewport proves hardware compatibility. If that package is already installed, **stop** for preservation review; do not silently use -r or replace its data. A later fresh install must address only this package and fail if a pre-existing copy would be replaced. No sharedUserId or production private-data access is permitted.

Use only the two fixed synthetic profiles and a disposable lab PIN. No real child name, email, account sign-in, homework, raw answers or family relationship is entered. Do not attempt to import data or resolve a blocked fixture by editing storage. Record original device text size/orientation/accessibility settings before any separately authorised change; restore them afterwards. Do not change TalkBack without a separate human check/authorisation.

## Original bounded matrix

Every result starts **NOT TESTED**. On execution record PASS / FAIL / NOT TESTED with evidence, not an assumed host-to-device pass.

| Case | Procedure and expected outcome | Current outcome |
|---|---|---|
| P01 Launch | Fresh launch shows MI Parent Lab 03, synthetic-only status and pending review; no normal app navigation or auto-unlock | NOT TESTED |
| P02 Two profiles | After creating/unlocking the lab PIN, preview has Ada/Ben synthetic only, no automatic selection; no arbitrary profile import | NOT TESTED |
| P03 Progress isolation | Ada: 2/5/3, no checkpoint. Ben: 0/1/0, checkpoint 1/3. Only selected owner's records/topics appear; no mastery/coverage score | NOT TESTED |
| P04 Profile switching | Switch A→B→A, refresh, Back/reopen and background/foreground. Old records/name association clears before loading; no incorrect owner flash | NOT TESTED |
| P05 PIN and roles | Wrong PIN refuses; correct PIN permits. Lock refuses a direct preview. Student role is denied; Parent/Teacher are local test roles only. No authenticated-parent claim | NOT TESTED |
| P06 Stale response | Try rapid switching during a real load. No stale owner response may appear. Host deterministic race tests remain primary controlled evidence; if the race is not observable, record NOT EXERCISED, not a fabricated race pass | NOT TESTED |
| P07 Coaching | All five original coaching drafts open/scroll and show pending educator review; no answer bypass or child diagnosis | NOT TESTED |
| P08 Maths at Home | All five activities expose concepts, proposed audience, materials, steps, conversation/check requirements and pending review; pause/stop implied valid, no progress write | NOT TESTED |
| P09 Readability | Portrait/landscape at normal and manually authorised 200% system text; light/dark as available. No hidden PIN action, learner selector, text, Back or Close; restore settings | NOT TESTED |
| P10 Back/exit | Back and Close from preview return safely to lab; root Exit closes only this app; hardware Back safe. No route into production/legacy Cheat Sheet | NOT TESTED |
| P11 Restart | Force-stop/relaunch **only the lab**, if authorised. Same PIN hash/fixture counts/checkpoint retained; session access locked, selection cleared. No reseed, duplicate events or real-data migration | NOT TESTED |
| P12 Preservation | Compare installed-package metadata before/after; no production/product01/MI-19/MI-22/Dino/other app changes. Capture synthetic evidence, then remove only the newly installed lab if separately authorised | NOT TESTED |

Failure/incompatible fixture: stop, record safe unavailable screen/log classification without raw values, and preserve the lab data for review. No pm clear, shared-preference overwrite, broad uninstall, downgrade or reset. An interrupted first seed is intentionally preserved and refused; this is not justification to manipulate unrelated apps.

## Explicitly unaccepted areas

- **Real parental ownership: NOT TESTED / NOT ESTABLISHED.** Device-local roles, roster and PIN are not a verified parental relationship or secure multi-family account boundary.
- **Human TalkBack: NOT TESTED.** Host text/semantics/layout evidence is not a human spoken-maths acceptance. A later authorised human check must inspect PIN/selector/action labels, child-name context, review badges and reading order without premature disclosure.
- Actual Android startup, process-death persistence, install coexistence, storage isolation on the device and user acceptance are unexecuted. No secure-storage or debugger/root resistance claim.
- Educator approval and public release remain NO-GO even if this future device matrix passes.

## Evidence and teardown scope

Use synthetic screenshots only. Capture selected owner + counts, both review-labelled collections, normal/200% portrait/landscape and Back/Close results. Recent own-process crash/ANR/Flutter/routing/storage errors may be inspected only under the later authorisation; do not collect unrelated app logs or real learner records. Never publish the PIN or raw preferences.

Teardown, if authorised: verify the current installed package is the newly installed lab with the approved identity, then remove **only** `com.quantumlab.mathtutor.gb.parentlab03`. Confirm absence and that unrelated package metadata is unchanged. If any preservation issue arises, stop before removal and report. No teardown command is executed in MI-PARENT-03.

A separate device request should quote the final artifact identity/hash/signing block from the readiness report and explicitly authorise fresh installation, these twelve cases, bounded own-process logs, manual setting changes/restoration and isolated-app removal. This report grants none of those actions.

## Prepared artifact pin

Use only `build/mi_parent03/MI_PARENT_03_debug.apk` from this worktree, package `com.quantumlab.mathtutor.gb.parentlab03`, version 1.0 (1), SHA-256 `9f7b0bc79bbc8c4e6810b5abbaef4383b82e1a61782d1a7206c7211b8878ef06`, certificate SHA-256 `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763`. ARM64 Flutter engine, Android 24+, target 36, debug only. Read the readiness report's inspected manifest/permissions/backup and storage limitations before a separate authorisation. All twelve device outcomes remain **NOT TESTED**.
