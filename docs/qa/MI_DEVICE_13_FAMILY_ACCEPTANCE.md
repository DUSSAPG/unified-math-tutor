# MI-DEVICE-13: family01 vc2 controlled device acceptance

**Result: install and preservation PASS. Learner-facing operation:
owner-observed PASS (partial).**

Continued supervised family testing is authorised by owner decision.
Educational approval and public release remain **NO-GO**.

Date: 2026-12-26.

> **Publication note (MI-INTEGRATION-02).** This is the publication-safe
> version of the report. Household device details (model, configuration,
> installed-app inventory and the existing learner data on the device) are
> withheld. The full report is kept in private QA evidence only.

## 1. Device

The target was a household Android tablet confirmed by the owner. It was not
the shared development phone. It was the only device attached at install
time, and every command addressed it explicitly. No device identifier is
recorded here.

## 2. Before state

The device already held other apps, including an existing Math Intelligence
installation with real learner data. There was no family01 or product01
installation. Before installing, the package list and a SHA-256 of every
existing app data file were recorded privately. Learner data was fingerprinted
only; no values were copied.

## 3. Preflight

| Check | Result |
| --- | --- |
| APK checksum | `a20c2faba3ccc6c48243b946d5e31b06a87cd8e0b3367876a65e20b16cc4927c`, matching the MI-CURR-20B report exactly. **PASS** |
| Package identity | `com.quantumlab.mathtutor.gb.family01`, vc2, `1.0.0-family.c20b.c159f94`, label "MI Family Test", source `c159f94`. **PASS** |
| Signing | Debug signer, scheme v2. No existing family01 install, so no compatibility constraint applied. **PASS** |
| Install type | **Fresh install** of a separate package. Nothing was replaced or updated. |
| Data migration | None required. family01 starts empty; existing app data stays in its own sandbox. |
| family01 vc1 | Never installed. |

## 4. Installation

A plain `adb install` of the vc2 APK, with no `-r`, no `-d` and no uninstall.
Result: `Success`. Installed state: `versionCode=2`,
`versionName=1.0.0-family.c20b.c159f94`.

## 5. Preservation evidence

| Check | After install | Final, after owner use |
| --- | --- | --- |
| Package list | Only `gb.family01` added | Only `gb.family01` added |
| Existing app versions | Unchanged | Unchanged |
| Existing app data (every file fingerprinted) | Byte-identical | Byte-identical |
| Device settings | Not changed | Not changed |

No app was uninstalled and no data was cleared. The one temporary file the
session created was removed.

## 6. Device acceptance outcomes

Automated UI testing could not start because the device was on its lock
screen. The lock was not bypassed and no settings were changed. The
learner-facing checks were done by the owner, supervised.

| Area | Outcome | Evidence |
| --- | --- | --- |
| Installation | **PASS** | Section 4 |
| Preservation of existing apps and data | **PASS** | Section 5 |
| Launch, onboarding and navigation | **PASS (owner-observed)** | Owner report; launcher starts in the log |
| Crashes, ANRs, Flutter errors | **PASS** | Log since install: 0 fatal exceptions, 0 ANRs, 0 Flutter exceptions or overflows |
| KS2 and KS3 practice, results feedback | **Partial (owner-observed)** | Not every maths section was tested |
| ALI recommendation and launch | NOT TESTED on device | Host-tested (MI-CURR-20B) |
| Save and resume | NOT TESTED on device | Host-tested |
| Learner-profile separation | NOT TESTED on device | Host-tested |
| Larger text, layouts, light/dark themes | NOT TESTED on device | Host-tested |
| Question counts; absence of held questions | NOT TESTED on device | Holds compiled into this exact APK (MI-CURR-20B §8); counts verified on the host |
| Absence of developer-only features | Verified from the build | `ENV=prod` only; no 3D define, no GPU overlay; Parent Intelligence and dev UI off |

A made-up test identity was used. No real personal information was entered.

## 7. Remaining limitations

- Most learner-facing checks were not exercised on the device (NOT TESTED
  rows); they rely on host tests and the owner's partial observation.
- `allowBackup` is on by Android default, so family01 data is included in
  device auto-backup.
- Streak and fuel counters are device-wide, not per learner.
- All 68 integrity holds are still `PENDING` review; the 13 precision items
  still need an educator decision.
- An older Math Intelligence installation on the device predates the
  integrity holds and was deliberately left untouched.
- The APK is debug-signed and debuggable: suitable for this controlled family
  test only, not for distribution.

## 8. Recommendation

**Continue supervised family testing of family01 vc2.** Before any wider use,
a full on-device pass of the NOT TESTED rows is recommended. The older
installation is not recommended for family testing because it lacks the
integrity holds.

A PASS authorises continued supervised family testing only. Educational
approval and public release remain **NO-GO**.
