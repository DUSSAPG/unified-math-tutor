# MI-PRODUCT-10: GitHub push and review PR

| Item | Value |
|---|---|
| Date | 2026-12-16 |
| Repository | `DUSSAPG/unified-math-tutor` on GitHub, **public**. The account has admin and push permission. |
| Pushed branch | `integration/mi-product-10-pr` → **`faf9e448ed8a034f21ca53b32691bd6ceb3eca89`** (before this report commit) |
| PR | **#15**, https://github.com/DUSSAPG/unified-math-tutor/pull/15, open, not draft |
| Base | `feature/math-intelligence-v2` @ **`5f21fa25568b4517b08e05b1a313bc40e7c848bb`**, unchanged since MI-03 (`git ls-remote`, re-read before the push) |
| Compare | `integration/mi-product-10-pr` @ `faf9e44`: 60 commits, 262 files, +31,909 / −388. GitHub reports `mergeable: clean`. |
| Decision | PR creation: **DONE.** PR merge: **NO-GO** (§6). Educational acceptance: **NO-GO.** Public release: **NO-GO.** |

## 1. Preflight (Phase 1)

| Check | Result |
|---|---|
| Source | `integration/mi-product-08-dev` @ `c038a54`, clean worktree |
| Already pushed or submitted? | No. Neither branch existed on the remote, and no open or closed PR had either head (PRs #1–#14 listed; #2 and #4 are unrelated open PRs). |
| Remote and ownership | `origin` = `https://github.com/DUSSAPG/unified-math-tutor.git`. Repository `private: false`. Permissions: admin, maintain, push. |
| Target | `5f21fa2`: not moved, so no re-plan was needed |
| Protected checkout | `5f49c50`, fingerprint **`6ffe17451c970287`**, at start and before the push |
| Preservation branch | `wip/fmiv2-5f49c50-20261216` = `4f7d9f4`, **24 of 24** blobs equal the protected raw bytes |
| Evidence seals | **31 of 31** sealed sets verify |
| `gh` CLI | Absent. The GitHub REST API was used with the stored Git credential, which was never printed or written to disk. |

## 2. Pre-push content audit and history sanitisation

The repository is public, so the whole push range `5f21fa2..c038a54` was scanned before anything was pushed:
- the full diff (1.8 MB) and the commit messages;
- the device serial, read from private scratch storage and never written into a script or document;
- the user's e-mail address;
- token and private-key patterns, signing files, APK/AAB files, and private-evidence or private-research paths;
- the committed GCSE-C1E screenshots, viewed one by one.

| Finding | Location | Disposition |
|---|---|---|
| **The Pixel's device serial** | `docs/learning_architecture/GCSE_C1E_DEVICE_ACCEPTANCE_APPENDIX.md:13`, introduced by `53c9653` (GCSE-C1E, 2026-12-06) | **Blocked the push.** Owner decision: sanitised copy. |
| A local absolute temp path containing the Windows user name | `docs/integration/MI_INT_01C_CONSOLIDATED_UAT_BUILD.md:99`, introduced by `97e4fac` | Sanitised with the same owner decision |
| E-mail, tokens, keys, signing files, APKs | — | None. Commit author and committer are the GitHub noreply address, as in the existing public history. |
| Committed device screenshots (`docs/qa/evidence/GCSE_C1E_PIXEL_2026-12-06/`) | Accepted earlier as part of GCSE-C1E | App-only content. No serial (`git grep`). The launcher shots show the app, not personal data. |
| `dev_content/mi_curr_03/candidate-package.zip` | MI-CURR-04 | Generator-produced items. Provenance fields are hashes and version stamps only. No exam-board, past-paper, PDF, research-chunk or private-research text. Marked development-only, NO-GO. |

**Sanitisation method:**
- `integration/mi-product-08-dev` was **not modified**; it remains the locally verified source at `c038a54`.
- A new branch `integration/mi-product-10-pr` was created at `c038a54` and rewritten with `git filter-branch --index-filter`, limited to `5f21fa2..`. Only the two lines changed:
  - "Pixel 6a `<serial>`" → "Pixel 6a (serial in private evidence only)";
  - the absolute path → "session scratchpad `apks/MI_INT_01C_uat_efd73fc_debug.apk` (local path withheld)".
- Verification of all 60 commit pairs, old ↔ new in topological order:
  - author, committer, both dates and the message are identical;
  - the parent count is identical, and the GCSE merge is preserved (`2196ba6` → `f972c34`);
  - `git diff old new` lists only those two files;
  - no commit tree in the new range contains the serial or the user name.
- The tip-to-tip diff `c038a54..faf9e44` is exactly 2 files, +2/−2.
- The `refs/original` backup ref was deleted after confirming it equalled `c038a54`.
- Nothing was force-pushed: the branch is new on the remote. The rewrite happened before any publication.

**Effect on evidence references.** 9 commits kept their SHA, because they predate `97e4fac`. 51 commits have new SHAs. The in-repo reports quote the original SHAs (for example `113ce4a`, `54b4ce3`); use the map below. The trees of the accepted commits are unchanged apart from these two documentation lines, so every host and device result attached to an original SHA applies to its mapped commit.

## 3. PR content (Phase 3)

**Title:** "Math Intelligence — Consolidated Flutter Product and UI Repairs".

The body covers:
- the Flutter UI repairs, and the responsive-layout and overflow work;
- learner-stage and progress accuracy;
- GCSE Counting (gated);
- the developer-only airplane pilot and curriculum viewer;
- the Flutter 3.47.7 migration;
- regression results and Pixel evidence;
- risks, blockers and merge gates;
- the history-sanitisation note with key SHA mappings.

It states explicitly that:
- the tutor-security work is **not included**;
- the 60 candidates are **not educator-approved**;
- public 3D stays **disabled**;
- **L-1 remains open**;
- **no production rollout** is authorised.

`maintainer_can_modify` is false. No reviewers were requested.

## 4. CI and repository rules (Phase 4)

| Item | Result |
|---|---|
| GitHub Actions workflows | **None** (`actions/workflows`: 0; no `.github/` in the tree) |
| Check runs and statuses on `faf9e44` | **0 check runs, 0 statuses.** GitHub reports the combined state as `pending` with 0 contexts, which means none exist. |
| Branch protection on `feature/math-intelligence-v2` | **Not protected** (404 "Branch not protected"); repository rulesets: none |
| Required reviews | None configured |
| Flutter SDK in CI | Not applicable: there is no CI. Local verification used Flutter 3.47.7 / Dart 3.13.5. |
| Checks on the expected commit | No checks exist. The PR head is confirmed to be `faf9e44` by the API. |

Because nothing enforces review or checks, **the only protection against an early merge is the owner's own decision.** No check was bypassed: none exists.

## 5. Local test results attached to the PR

These ran on the pre-sanitisation tip `c038a54` (MI-PRODUCT-09 report). The trees differ from `faf9e44` only in two documentation lines:
- analyzer clean;
- full suite **5,963 pass / 8 skip / 0 fail, twice**;
- MI-09 regression tests 38 / 0;
- layout 2,030; viewer 99 / 6 skip; airplane 221 / 2 skip; GCSE 214; practice, navigation and progress 412; gating 50;
- product01 defines 407 / 9 skip;
- l10n gate tests 22 / 0; release-gate tests 43 / 0.

## 6. Merge gates: PR stays open, merge **NO-GO**

| # | Gate | Status |
|---|---|---|
| 1 | **Release-build isolation check:** a signed release build (`build_release.ps1` or a signed CI build), `check_flutter_gpu_apk.py`, and a menu check that the 3D lab and candidate viewer are unreachable | **Open.** It needs signing material, which is out of scope. The release wrapper also stops at the l10n approval gate until the Swiss drafts are approved. |
| 2 | **Controlled Pixel re-check** of the MI-PRODUCT-09 fixes (OB-4, OB-5, OB-6) | **Open** (host-verified only) |
| 3 | **CI on Flutter 3.47.7** | **Open. The repository has no CI.** The owner must add CI or explicitly accept the local results in §5. |
| 4 | **Lenovo** physical testing and **human TalkBack** acceptance | **Open.** Not tested; can be accepted explicitly as outstanding. |
| 5 | Protected work and topology re-verified immediately before the merge; use a merge commit | **Open** (verified at PR creation, §1 and §7) |

**Tracked, not resolved:**
- **OB-7:** the Learning Mode preference is not saved.
- **P-1:** each Practice launch re-parses the KS4 pack (~0.85 s on the host).
- **L-1:** retained graphics memory, open with characterisation.
- **Educational review:** 60 candidates pending; GCSE Counting sign-off.
- **Localisation:** 1,584 Swiss drafts pending linguistic approval.

## 7. Protection confirmation

| Item | State at PR creation |
|---|---|
| Protected checkout `D:/…/unified_math_tutor` | `5f49c50`, fingerprint `6ffe17451c970287`. Not modified, not pushed. |
| `wip/fmiv2-5f49c50-20261216` (`4f7d9f4`) | Local only, **not pushed**, 24 of 24 identical |
| `integration/mi-product-08-dev` (`c038a54`) | Local only, **not pushed** (it contains the serial in history), unchanged |
| Tutor-security branches (`b2c6ddc`, `10a537a`, `4300876`) | Not pushed, not ancestors |
| Private QA evidence, research sources, serials, credentials | Not pushed (§2) |
| Tags (`pre-mi-product-08-5f21fa2`) | Local only, not pushed |

## 8. SHA map (`integration/mi-product-08-dev` → `integration/mi-product-10-pr`)

| Original | Pushed | Subject |
|---|---|---|
| `fc23283` | `fc23283` | fix(deps): migrate lucide_icons 0.257.0 to lucide_icons_flutter 3.1.24 |
| `e07e66e` | `e07e66e` | fix(settings): paint toggle row colour on a Material so ink is visible |
| `830a27d` | `830a27d` | fix(parent-tools): size the locked Learning Analytics card to its cont |
| `efd73fc` | `efd73fc` | test(fractions-of-a-set): cover 200% text in landscape |
| `97e4fac` | `a84a638` | docs(integration): MI-INT-01C consolidated UAT build report |
| `8e9caa5` | `9efa4a1` | docs(integration): add MI-INT-01D Pixel 6a acceptance report |
| `2f207fc` | `d8994b0` | fix(learner-polish): resolve MI-INT-01D observations O-1 to O-5 |
| `a6b9cdb` | `4fac386` | docs(integration): add MI-INT-01F consolidated UAT acceptance report |
| `52d6179` | `d1a18a5` | build(sdk): adopt Flutter 3.47.7 in the MI-INT-02 worktree |
| `3aeae18` | `286f7ab` | spike(flight-path-3d): flutter_scene Flight Path Lab prototype reusing |
| `a844f6d` | `2a3bd83` | spike(flight-path-3d): Flutter 3.47.7 compatibility gate; fix pubspec  |
| `cb50d11` | `97f8ece` | test(flight-path-3d): MI-INT-02 integration checks for the 3D lab |
| `c28d5b2` | `53a315c` | docs(integration): add MI-INT-02 Flutter 3.47.7 and flight integration |
| `daae342` | `f97a554` | docs(integration): add MI-INT-02A Android readiness and 3D validation  |
| `79b321e` | `e2db6f7` | docs(integration): MI-INT-02B R1 Pixel acceptance (Flutter 3.47.7, 3D  |
| `afe459a` | `42174fc` | feat(flight-path-3d): developer-only entry for device testing (MI-INT- |
| `b024f5a` | `773e5dc` | docs(integration): MI-INT-02C 3D Flight Path Lab Android preparation |
| `67fcf97` | `80be9a8` | docs(integration): MI-INT-02D 3D Flight Path Lab Pixel acceptance (R2  |
| `dbb9c0f` | `00eda48` | fix(flight-path-3d): scoped Flutter GPU opt-in and complete 2D fallbac |
| `f6b7471` | `dc1d919` | docs(integration): MI-INT-02E GPU opt-in and fallback repair report |
| `4454471` | `7e2b182` | docs(integration): MI-INT-02E-R2 Pixel retest report (NO-GO, D-3 mirro |
| `94c1390` | `fc5ca8c` | fix(flight-path-3d): correct mirrored 3D bearings (MI-INT-02F D-3) |
| `2ceb0f7` | `44a04d7` | docs(integration): MI-INT-02F mirrored bearings repair report (D-3, vc |
| `b13de37` | `4d73e47` | docs(integration): MI-3D-ENGINE-01 renderer review (keep flutter_scene |
| `1edf3af` | `96ba010` | docs(integration): Cockpit Math 3D east/west mirror defect notice (MI- |
| `974c59e` | `a9f7938` | docs(integration): MI-INT-02G Pixel 3D orientation acceptance (D-3 clo |
| `b0e6831` | `68f255f` | fix(flight-3d): draw compass as projected annotation layer (MI-INT-02H |
| `6809c82` | `f7ccb2b` | fix(flight-3d): rest the start marker on the start tile (MI-INT-02H O- |
| `5fda2c5` | `397c86d` | docs(integration): MI-INT-02H Pixel rendering and resource acceptance |
| `4640f01` | `b39e27f` | docs(integration): record MI-INT-02H owner decision and provisional bu |
| `169600a` | `b4d2e8b` | docs(integration): MI-INT-02I post-rotation memory measurement plan |
| `8e674f3` | `c665893` | docs(integration): MI-INT-02I Pixel post-rotation memory acceptance |
| `fc3538b` | `4eb0986` | docs(integration): MI-INT-02I owner disposition and Session 2 retest a |
| `c5942b1` | `7f6e7de` | docs(integration): MI-INT-02I PID-aware low-memory stop detector |
| `b33f03e` | `89fe263` | docs(integration): MI-INT-02I Session 2 retest 2 addendum (protocol v2 |
| `1d07776` | `9707b8d` | docs(integration): MI-INT-02J Flutter Scene GPU resource lifecycle aud |
| `39e2898` | `39e2898` | docs(learning): prepare teaching-only gcse counting lesson foundation |
| `9e5e217` | `9e5e217` | docs(gcse-c1b): draft original counting lesson content (disabled) |
| `ba05744` | `ba05744` | feat(lessons): add accessible teaching components and recap finish |
| `23d3489` | `23d3489` | feat(uat): assemble GCSE Counting draft for isolated UAT (disabled in  |
| `b8b7c0e` | `b8b7c0e` | fix(a11y): primary-button contrast and isolated GCSE UAT acceptance |
| `53c9653` | `a57359c` | docs(qa): GCSE-C1E Pixel 6a device acceptance appendix |
| `2dfb1d4` | `0540925` | docs(qa): point the C1E acceptance report at the device appendix |
| `c9a8449` | `a18df37` | docs(qa): C1E TalkBack re-walk of Learn finds F-DEV-2 |
| `26ca317` | `b524a39` | fix(gcse-counting): correct order and equal-likelihood teaching (C1G) |
| `2196ba6` | `f972c34` | merge(gcse-counting): integrate GCSE Counting C1A-C1G lineage (gated,  |
| `8077a35` | `f825590` | feat(mi-product-01): layout repairs at 2x/landscape/keyboard, dev-only |
| `948dc71` | `1333ff9` | docs(mi-product-01): consolidation, layout acceptance and flight maths |
| `fd49408` | `a42e75d` | docs(qa): MI-PRODUCT-02 Pixel 6a product and airplane maths acceptance |
| `1961bd4` | `efc97f2` | fix(mi-product-03): repair Pixel findings O-1..O-4 and add selective m |
| `62f3a54` | `6740630` | feat(mi-curr-04): developer-only viewer for the MI-CURR-03 candidate p |
| `4b66613` | `2e486ab` | feat(mi-product-04): gated viewer in the product01 build, app-private  |
| `fe25399` | `eacb6e1` | docs(mi-product-04): integrated readiness report and device acceptance |
| `71c2cdd` | `ba24232` | docs(qa): MI-PRODUCT-05 Pixel 6a device acceptance of the MI-PRODUCT-0 |
| `53152f3` | `e2f5b74` | fix(mi-product-06): saved learner stage on Profile, Home subtitle sepa |
| `2084be5` | `7eb54cf` | docs(mi-product-06): polish acceptance and selective merge readiness |
| `113ce4a` | `16b2410` | docs(mi-product-07): Pixel 6a polish re-check and final merge gate |
| `a0ad014` | `f18f06f` | docs(mi-product-08): development-line integration report |
| `54b4ce3` | `5e9f367` | fix(mi-product-09): truthful Continue Learning progress, stage semanti |
| `c038a54` | `faf9e44` | docs(mi-product-09): PR readiness report |

The map is in topological order, oldest first. Identical pairs predate the first sanitised commit, `97e4fac`.
