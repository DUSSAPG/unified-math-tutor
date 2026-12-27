# MI-DEVICE-12 — Installed-app and APK inventory, and safe cleanup proposal

26 December 2026. Read-only inventory. **Nothing was deleted, uninstalled, cleared or installed.** No device access occurred in this sprint: device state comes from Codex's recorded MI-3D-05 evidence (20 December 2026). Per-file lists with SHA-256 values are in private evidence `MI_DEVICE_12/inventory/`.

## 1. Android identities in source (candidate `integration/mi-device-12-candidate`)

| Application ID | Gradle opt-in | Allowed build | Purpose |
|---|---|---|---|
| `com.quantumlab.mathtutor.gb` | default | any (release needs signing config) | Production identity |
| `com.quantumlab.mathtutor.gb.product01` | `-PmiProduct01=true` | debug/profile; exactly `ENV=prod` + `FLIGHT_PATH_3D_PROTOTYPE=true`, optionally the curriculum-candidate viewer pair | Owner's developer product build |
| `com.quantumlab.mathtutor.gb.parentlab03` | `-PmiParent03=true` | debug; dedicated Parent lab entrypoint | Synthetic Parent Intelligence lab |
| `com.quantumlab.mathtutor.gb.family01` *(new, MI-DEVICE-12)* | `-PmiFamily01=true` | debug; `lib/main.dart`; exactly `ENV=prod` | Supervised family test |

Every identity is mutually exclusive with the others, and each has an application-ID post-check. `MI_CURR_*` and `MI_PARENT_*` defines are refused outside their own identities. The `.mi19`/`.mi22` harnesses came from the separate tutor-security branch and are not buildable from this source.

## 2. Installed Math Intelligence packages (Pixel, as recorded 20 Dec 2026 by MI-3D-05)

| Package | versionCode | Status / note |
|---|---|---|
| `gb` (production identity) | 3 | Older production-identity install; **preserve** (learner data unknown) |
| `gb.product01` | **11** (`1.0.0-dev.3d05.acffc40`) | Owner's build. Debug certificate SHA-256 `e9fbc282…0763`. 9 completed sessions + 1 unfinished checkpoint, byte-verified unchanged by MI-3D-05. App-private candidate archive present (never opened). **Preserve; upgrade target** |
| `gb.mi22` | 22 | Encrypted-store tutor harness (MI-AI-22/23) — **preserve**, potentially obsolete |
| `gb.mi19` | 19 | Keystore tutor harness (MI-AI-19/20) — **preserve**, potentially obsolete |
| `gb.parentlab03` | 2 | Synthetic Parent lab — **preserve**, potentially obsolete |
| `gb.f1euat` | 1 | GCSE-F1E isolated UAT — **preserve**, potentially obsolete |
| `gb.c1duat` | 1 | GCSE-C1D isolated UAT — **preserve**, potentially obsolete |

52 unrelated third-party packages (other projects) were recorded and are out of scope. This inventory must be re-read on the device before any installation. Codex owns Pixel access.

## 3. Host APK files (Math Intelligence only)

158 APKs, 25.3 GB in total. Each was SHA-256 hashed and cross-checked against every hash cited in repository reports, private evidence and Codex `build/mi_*` records (full 64-hex or 8-hex prefix).

| Location | Files | Size | Cited by a report |
|---|---:|---:|---|
| `qa_evidence_private/**` (sealed milestone evidence) | 44 | 7.27 GB | 42 cited; 2 MI-INT-02H release-control APKs uncited but sealed |
| Codex `build/mi_*` evidence folders (3d03, 3d05, device01, mi_ai15, parent08) | 13 | 1.62 GB | 13 / 13 |
| Ordinary `build/app/outputs/**` | 101 | 16.45 GB | see §4 |

All Math worktree `build/` directories total **150.0 GB** (86 directories). Apart from the `build/mi_*` evidence folders, this is regenerable Gradle/Flutter intermediate output.

## 4. Cleanup proposal (no action taken; needs owner approval)

### 4.1 Safe disposable build artefacts

| Item | Files | Size | Why safe |
|---|---:|---:|---|
| Ordinary `build/app/outputs` APKs **not cited anywhere** | 40 | 7.77 GB | Regenerable; no report binds their bytes |
| Ordinary `build/app/outputs` APKs cited **but byte-identical to a preserved copy** in `qa_evidence_private` or `build/mi_*` | 36 | 5.35 GB | The cited bytes survive in sealed evidence |
| `build/` intermediates (everything except `build/mi_*` and the APKs in §4.2) in non-protected worktrees | — | most of 150 GB | Rebuilt on the next build |
| Superseded MI-DEVICE-12 run-1 APKs (`MI_DEVICE_12/run1_superseded/apk`, source `6cc8b5e`) | 2 | 0.29 GB | Never installed; replaced by the final build |

### 4.2 Historical evidence to preserve

- Everything under `qa_evidence_private/` (sealed with `SHA256SUMS`), including the two uncited MI-INT-02H controls.
- Codex `build/mi_*` folders: device and preservation evidence, installed-before APK copies and the vc9/vc10/vc11 APKs.
- **20 ordinary output APKs that are the only copy of cited bytes**: 3d06, a11y_release_gate_b, create_angle_target_leak_v1, final_a11y_acceptance, fractions_of_a_set_v1, math_intelligence_reconciled_v1, parent11, parent11b, parent12, parent13 (debug/release pairs). Copy them into sealed evidence before any `build/` cleanup in those worktrees.
- WSL research lab worktrees (MI-CURR-10..21, MI-EDU-01, research) and their ignored `var/` outputs.

### 4.3 Installed apps to preserve

All seven Math Intelligence packages in §2, in particular `gb.product01` (learner history and checkpoint) and the production-identity `gb`. No uninstall is proposed.

### 4.4 Potentially obsolete application variants (owner decision; not proposed for removal here)

`gb.mi19`, `gb.mi22` (tutor-security harnesses whose milestones closed NO-GO for learner use), `gb.parentlab03` (synthetic lab), `gb.f1euat`, `gb.c1duat` (closed UAT milestones). Before any removal: read their stores back, archive any non-synthetic data, and get explicit owner approval per package.

### 4.5 Learner data and backups that must never be cleared automatically

- App-private data of `gb.product01` (shared preferences: `practice_session_history`, Continue Learning checkpoints, learner profiles, streak/fuel) and its app-private candidate archive.
- App-private data of the production-identity `gb` and of any future `gb.family01` install.
- Private QA evidence, the protected checkout (`unified_math_tutor`, including its `build/` outputs), the WIP backup branch/worktree, the paused MI-CORE-01 worktree, all Codex worktrees, WSL lab `var/` data and `.venv`.
- Sign-out and full local-data reset inside the app delete local history by design. They must never be triggered as part of an update.
