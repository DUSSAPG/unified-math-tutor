# MI-DEVICE-12 — Integration matrix, candidate build, installation plan and host acceptance

26 December 2026. Local branch `integration/mi-device-12-candidate` (isolated worktree `unified_math_tutor_device12`), base `08aa19deab10af3f70942fe0fdb710e0a2c992d0`. **Not pushed or merged. No device access, installation, uninstall or data clearing.**

**Technical result: PASS for host integration and build preparation.** Family-test suitability: **REQUIRES FIXES** (see `docs/qa/MI_DEVICE_12_FAMILY_TEST_SUITABILITY.md`). Swiss production localisation gate: **FAIL** (pre-existing). Educational approval and public release: **NO-GO**.

## 1. Verified revisions (re-established 26 Dec, not assumed)

| Item | Verified state |
|---|---|
| Remote `feature/math-intelligence-v2` | `08aa19d` (unchanged; `main` `bd513c6`) |
| Installed product01 source (vc11) | `acffc40`. Not an ancestor of `08aa19d`, but `git diff acffc40 08aa19d` touches only docs, `tool/qa` and one CI workflow. **App code and 3D assets are identical**, so the accepted aircraft/terrain is in `08aa19d` (PR #18) |
| MI-PRODUCT-22 (Codex) | `c95fb77` on `473d42f`; host PASS 6,197/9/0; **not merged** |
| MI-PRODUCT-23 / 23A | `8c787ad` / `09363be`; host PASS; not merged |
| MI-CURR-20A | Lab repo `30e8b8a` (`codex/mi-curr-20a-hold-manifest`): research hold manifest, "No holds are active in the app" |
| MI-CURR-20B | **No branch, commit or worktree exists** |
| MI-CURR-21 / MI-EDU-01 | Lab `f3881fd` / `80a1533`: educator-review candidates and review preparation; zero approvals |

## 2. Integration matrix

| Source | Decision | How |
|---|---|---|
| `08aa19d` development (incl. merged 3D aircraft/terrain) | **Included** | Base |
| MI-PRODUCT-22 `c95fb77`: owner-scoped history, truthful availability, AI-Tutor/upsell removal | **Included** (host-accepted; needed for child suitability) | `b05151f` local merge, no conflicts |
| MI-PRODUCT-23 `8c787ad` + 23A `09363be`: ALI recommendations, feedback bands, fitted headline | **Included** | `4c65b34` local merge. One conflict in `session_history_service.dart`: kept MI-22's owner-scoped `load()` and serialized append, plus MI-23's `loadForLearnerScope`. For Journey/Family/Parent cheat sheet, kept MI-22's scoped `load()` + `SessionHistoryScope` (a superset of 23A's per-screen scoping); 23A's helper remains, unused by screens |
| MI-DEVICE-12 fixes | **Included** | `6cc8b5e`: truthful Explore/onboarding/Help copy (3 keys) and the guarded `family01` identity. `f6ed927`: MI-22 l10n convention for the 3 keys (English fallbacks marked PENDING LINGUISTIC REVIEW; required list 596/574/498, 0 approvals) and MI-23/23A fixtures aligned with MI-22 scoping. Later commit: gate test pin update and docs (no app change) |
| MI-CURR-20A holds | **Not included** | Research artefact; app integration not authorised (20A handoff) |
| MI-CURR-20B | **Not available** | Does not exist |
| MI-CURR-21 KS2 explanations, MI-EDU-01, pending lessons/packages | **Excluded** | Unapproved |
| Curriculum-candidate viewer (MI-CURR-04) | **Not enabled** in either APK | Brief excludes pending curriculum packages |
| MI-CORE-01 WIP, protected-checkout WIP (`5f49c50`), tutor-security branches | **Excluded** | Paused/unaccepted |

No assets, packs, `pubspec.yaml` or lockfile changed against `08aa19d`.

## 3. Candidate source and APKs

**APK source: `f6ed92736bdefa5321318d0156b0155b2a1b452d`** (clean tree at build start). The branch HEAD may be later by test/docs-only commits.

| | product01 update | Family test |
|---|---|---|
| File (private) | `MI_DEVICE_12/apk/MI_DEVICE_12_product01_vc12_f6ed927_debug.apk` | `MI_DEVICE_12/apk/MI_DEVICE_12_family01_vc1_f6ed927_debug.apk` |
| Application ID | `com.quantumlab.mathtutor.gb.product01` | `com.quantumlab.mathtutor.gb.family01` (new, isolated) |
| Label | MI Product 01 (dev) | MI Family Test |
| versionCode / name | **12** (> installed 11) / `1.0.0-dev.d12.f6ed927` | 1 / `1.0.0-family.d12.f6ed927` |
| SHA-256 | `f5a62fc325ca23f1f78ea0f67bc00d3d13c65065fbb97dba614242ab552f5b20` | `7ac16ddca25688ad91a0420fb3a61be6b16f448fe4c695f6d2f1b742d4826b88` |
| Signer SHA-256 | `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763` (Android Debug, v2), **same as installed vc11** | same |
| min / target SDK | 24 / 36 | 24 / 36 |
| Build | debug, arm64, Gradle `-PmiProduct01=true` | debug, arm64, Gradle `-PmiFamily01=true` |
| Dart defines | `ENV=prod`, `FLIGHT_PATH_3D_PROTOTYPE=true` | `ENV=prod` only |
| Flutter GPU overlay | present (3D) | absent |

**Included features (both):** practice (Quick Start, Topic Drill, Exam Simulator with shared-pool disclosure), MI-23 ALI "Suggested next step" with drill launch, MI-23A feedback bands and fitted headline, MI-22 owner-scoped history and truthful availability, interactive labs, recall cards, Family Studio, PIN-gated parent tools, Save & Exit and resume. **product01 only:** Flight Path Lab 3D developer preview (upgraded aircraft and terrain).

**Excluded features:** curriculum-candidate viewer, lessons pending review, Parent Intelligence pilot/lab, KS2 explanation candidates, question-integrity holds (not available), any AI tutor.

## 4. Data migration and rollback

- **Storage format unchanged.** The same `practice_session_history` key and checkpoint keys are used. New answers add optional `questionId`/`topicId` fields, which older readers ignore. There is no migration step and nothing is rewritten on read.
- **Visible change on product01 (expected, not data loss):** MI-22 shows only records owned by the current identity. A parent role needs a selected registered learner; records with no owner (written before MI-PRODUCT-14) stay stored but are hidden. Some of the nine existing sessions may therefore not appear in Journey/Home totals, depending on their stored owner. Compare raw stored bytes before and after; hiding a record is expected, erasing one is not.
- **Removed from product01:** the curriculum-candidate viewer entry (its define is off). Its app-private archive is not touched.
- MI-22 removes the 20-record cap, so history grows without bound (known limitation).
- **Rollback:** reinstalling vc11 (`unified_math_tutor_3d05/build/mi_3d05/MI_3D_05_product01_vc11_debug.apk`, SHA `98994cb4…`) needs a downgrade install of a debuggable app. Data would be retained, but it **restores the old unscoped history view**. Do this only with owner approval; never uninstall to roll back (that erases learner data).

## 5. Device installation and preservation plan (for Codex, the Pixel owner; not executed)

**product01 vc11 → vc12 (in place):**

1. Confirm that no other session holds the device and that the foreground app is not being tested. Leave the existing adb reverse untouched.
2. Read back the installed package: versionCode 11, signer `e9fbc282…`. Copy the installed APK to private evidence.
3. Using `run-as` (debuggable), hash every file under `shared_prefs/` and `files/` (including `FlutterSharedPreferences.xml` and the candidate archive), and record the nine session records and the checkpoint.
4. Verify the vc12 APK SHA (`f5a62fc3…`) and signer, then run `adb install -r` **only**. No `-d`, no uninstall, no `pm clear`.
5. Before launching: versionCode 12 and the same signer; re-hash the stores, which must be byte-identical.
6. Launch with the existing learner selected and check: Home, Journey, Practice summary with the ALI card, a recommended drill, Save & Exit / resume, the 3D lab and Back. Re-hash afterwards. New records may only be appended; none may be removed.
7. Leave vc12 installed and stopped. Production `gb`, `mi19`, `mi22`, `parentlab03`, `f1euat` and `c1duat` must remain byte-unchanged.

**family01 (new package, child's device):** only after the suitability decision changes from REQUIRES FIXES (or the owner accepts the supervised protocol in writing). It installs alongside any other package and cannot replace one. Before uninstalling it later, note that this would erase the child's practice history.

## 6. Host acceptance results (private logs `MI_DEVICE_12/logs`)

| Check | Result |
|---|---|
| Analyzer | No issues found |
| Full Flutter suite | **6,248 passed / 9 skipped / 0 failed** |
| ALI end-to-end, learner isolation, save/resume, Back (CI progress set + MI-22/23/23A/DEVICE-12 tests) | 220 passed / 1 skipped |
| Parent Intelligence pilot / lab / prod refusal / UAT refusal | 270 / 282 / 177 / 177 |
| 3D regressions `test/flight_path_3d` | 226 passed / 2 skipped |
| Diorama/aircraft determinism | unittests 7 + 6 OK; both `--check` PASS |
| Release asset isolation (throwaway-signed release, deleted after) | `check_release_isolation`: PASS (14 developer markers absent, 3 controls present, curriculum asset policy PASS); Flutter GPU absent |
| Gradle identity guards | 7/7 invalid requests refused (product01=false, parent03=false, MI_PARENT define, family01=false, family01+product01, family01+3D, family01+viewer) |
| Gate script unittests | 60 OK (after pinning the new pending totals) |
| UK English / accessibility | MI-23 journey matrix (light/dark × 100%/200% × portrait/landscape, 48 dp action), MI-22 availability layouts, full a11y suites in the main suite: PASS |
| Privacy/child-safety | No network/AI/purchase/analytics code; PIN-gated parent tools; owner-scoped history; see the suitability report |
| Swiss production l10n gate | **FAIL**: untranslated 82/83/83 (de/fr/it_CH); 1,668 pending drafts (596/574/498), 0 approved. Baseline `08aa19d` was 70/71/71 and 1,584 |

The first build attempt (`6cc8b5e`) found 7 test failures caused by MI-22's stricter scoping and convention. They were fixed in `f6ed927`, and its APKs are superseded and must not be installed (`MI_DEVICE_12/run1_superseded`).
