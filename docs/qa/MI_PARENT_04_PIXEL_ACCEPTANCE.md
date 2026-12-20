# MI-PARENT-04 — Pixel 6a acceptance

**Result: BLOCKED IN PREFLIGHT — no installation or runtime acceptance.**

Educational acceptance: **NO-GO**. Public release: **NO-GO**. Future development-line integration: **NO-GO on MI-PARENT-04 evidence**, pending completion of the separately authorised device matrix and resolution of its preservation prerequisite. MI-PARENT-03 host results remain valid; they do not substitute for device acceptance.

## Baseline and exact artifact

Worktree: `<user-home>/.codex/worktrees/mi-parent-03/unified_math_tutor`.
Branch: `codex/mi-parent-03-android-readiness`.
Preflight HEAD: `95351236912e9f6744ca9a7eaeb6cb71a9f58465`; working tree clean before this report. No source, dependency, feature-gate, build or APK changes were made for MI-PARENT-04.

Approved existing artifact: `build/mi_parent03/MI_PARENT_03_debug.apk`.

| Property | Reverified result |
|---|---|
| SHA-256 | `9f7b0bc79bbc8c4e6810b5abbaef4383b82e1a61782d1a7206c7211b8878ef06` |
| Size | 127,025,417 bytes |
| Application ID | `com.quantumlab.mathtutor.gb.parentlab03` |
| Label / version | MI Parent Lab 03 / 1.0 (versionCode 1) |
| Signer certificate SHA-256 | `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763` |
| Signing | One Android Debug RSA-2048 signer; APK v2 signature verified |
| Android / engine | minSdk 24, targetSdk 36; Flutter engine arm64-v8a |
| Manifest | Debuggable, no sharedUserId; allowBackup/fullBackupContent/cleartext false; cloud and device-transfer exclusions verified |
| Permissions | INTERNET and the lab-scoped signature receiver permission; no external-storage permission |
| Provider authorities | Lab-specific printing and AndroidX startup authorities, both non-exported |
| Assets / entrypoint | Dedicated synthetic debug kernel verified; no private-book or curriculum-candidate assets |

The existing inspector was rerun against the exact approved bytes. No APK was rebuilt or re-signed. Other ABI names in APK badging arise from plugin libraries; they do not establish a runnable Flutter engine on those ABIs.

## Preflight and stopping decision

The existing twelve-case plan in `docs/qa/MI_PARENT_03_DEVICE_ACCEPTANCE_PLAN.md` was read without alteration. Owner authorisation applies to that plan subject to its preflight and preservation conditions. Human TalkBack remains deferred by owner decision.

ADB initially listed no device. Following the owner's connection reply, exactly one authorised **Pixel 6a**, reporting **Android 17** and **arm64-v8a**, was detected. Host process/socket checks found the ADB server only, without an established competing ADB client or detected Appium, Maestro, scrcpy, Flutter run/drive/attach or device instrumentation process. These are observations at the sampled times, not a claim of permanent exclusive access. No server restart, client termination, port remapping or device UI manipulation was performed.

The proposed lab package was absent. Read-only package and data-preservation inventory was then taken for all 52 third-party packages. Existing production Maths, product01, MI-19 and MI-22 support `run-as`, so their persistent-data fingerprints were recorded. Production Maths was observed at versionCode 3, versionName `1.0.0-uat.mi02.daae342`; it was not launched or altered. The owner-provided R1 name was not independently established through its UI.

**Blocker:** installed `com.example.nclex_academy_pro` is non-debuggable. Its package flags omit DEBUGGABLE and the read-only probe returned:

```text
run-as: package not debuggable: com.example.nclex_academy_pro
```

Consequently the requested NCLEX private learner-data fingerprint cannot be recorded through the available ordinary ADB interface. In total, 27 packages permit persistent-data hashing and 25 do not. Package metadata does not prove preservation of unreadable learner data. Installation was therefore withheld rather than silently accepting a weaker preservation standard. No root, backup/restore, export, permission change, app replacement or sandbox bypass was attempted.

## Original twelve-case outcomes

No Parent Intelligence UI was opened. Each case is **NOT TESTED**, not a runtime failure or an inferred host-to-device pass.

| Case | Required observation | Outcome |
|---|---|---|
| P01 | Developer-only dashboard launch, synthetic/pending status, no auto-unlock | NOT TESTED — preflight blocked |
| P02 | Exactly two synthetic learners and explicit selection | NOT TESTED — preflight blocked |
| P03 | Ada 2 completed / 5 answered / 3 correct; Ben 0 / 1 / 0 with checkpoint 1/3 | NOT TESTED — preflight blocked |
| P04 | A→B→A switching, refresh and lifecycle clear old owner data | NOT TESTED — preflight blocked |
| P05 | Wrong/correct PIN, lock, Student denial, local Parent/Teacher roles | NOT TESTED — preflight blocked |
| P06 | Rapid switching/stale-response rejection during a real load | NOT TESTED — no runtime load; race not exercised |
| P07 | All five draft coaching cards, scrolling, review labels and boundaries | NOT TESTED — preflight blocked |
| P08 | All five original Maths at Home activities and review boundaries | NOT TESTED — preflight blocked |
| P09 | Normal/200% text, portrait/landscape, reachable wrapped controls | NOT TESTED — no settings or layout changes |
| P10 | Back, Close, root Exit; no production or legacy Cheat Sheet route | NOT TESTED — preflight blocked |
| P11 | Lab-only restart retains PIN/fixtures/checkpoint and clears access/selection | NOT TESTED — lab never installed |
| P12 | Full planned installation-coexistence and preservation acceptance | NOT TESTED — only read-only preflight preservation recheck completed |

Automated on-device semantics, readable card layouts, progress accuracy/isolation, PIN behaviour, persistence and absence of invented mastery/diagnoses remain unverified on this Pixel. No screenshot or runtime log evidence exists for this attempt. Prior host coverage is recorded in MI-PARENT-03 and is not relabelled as device evidence. No legacy Cheat Sheet history was enabled.

**Human TalkBack: NOT TESTED (owner-deferred). Real parent-child ownership: NOT TESTED / NOT ESTABLISHED.** A shared local PIN and self-declared role would not establish that relationship even if the UI checks passed.

## Preservation results and evidence limits

After the blocked preflight, the read-only inventories were repeated:

- All **52** third-party package identity/UID/path inventories and selected version/install/signing metadata comparisons matched; zero mismatches.
- All **27** readable persistent-data fingerprint sets matched; zero mismatches. Hashing covered existing `shared_prefs`, `files`, `databases`, `app_flutter` and `no_backup` file trees, not transient caches, app memory or an assertion about the entire filesystem.
- Private-data integrity for the **25 non-debuggable packages**, including NCLEX, is **NOT VERIFIED**, not presumed unchanged from package metadata.
- Recorded font scale (1.0), auto-rotate, user rotation and enabled accessibility services matched; no system setting was written. No TalkBack or animation setting was changed.
- ADB forward and reverse mappings matched. No mappings were added/removed, no server was restarted and no other client was terminated.
- The lab package remains absent. No install, uninstall, reinstall, app start/stop, preference write, data clear, migration or backup/restore was executed for any device application. There is therefore no lab to leave installed or stop; the plan's conditional teardown did not apply.
- Approved APK bytes and existing MI-PARENT-03 evidence seals were retained. Only ignored MI-PARENT-04 evidence and this report were added.

Device identifiers, package dumps, filesystem hash lists and raw evidence are outside Git under ignored `build/mi_parent04/private/`. They are not attached to this report. Key evidence: `host_preflight.json`, `device_summary.json`, sampled client/socket inventories, `fingerprint_inventory.json`, `before/`, `after/`, `nclex_fingerprint_refusal.txt`, `comparisons.json`, `outcome.json`, `preservation_checks.json` and before/after port/settings/package inventories. Existing APK inspection evidence remains under ignored `build/mi_parent03/inspection/`.

## Required next decision

Do not resume installation under an assumed exception. The owner must either provide an existing authorised read-only mechanism for NCLEX/non-debuggable data fingerprints, or explicitly accept a revised preservation criterion that distinguishes package/metadata checks from unavailable private-data verification. That would be a new bounded authorisation; this report does not grant it. No app replacement or security bypass is proposed.

Until then, MI-PARENT-04 remains blocked and the twelve device cases remain outstanding. Educational content approval, real parental ownership, secure-storage assurance and human TalkBack remain separate unresolved product/educational gates. No production/UAT activation, push, merge or deployment occurred.
