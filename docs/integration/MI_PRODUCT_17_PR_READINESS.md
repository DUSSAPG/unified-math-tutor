# MI-PRODUCT-17 — Session-Resume PR Readiness

| Field | Value |
|---|---|
| Milestone | MI-PRODUCT-17 |
| Date | 2026-12-18 |
| PR candidate branch | `integration/mi-product-17-pr` (local only; not pushed) |
| Base | `feature/math-intelligence-v2` @ `fc4eb96` (`origin` is at the same commit, so it can fast-forward with no conflict) |
| Private source branch | `integration/mi-product-15-session-resume` @ `bc23d5f` (preserved, never to be pushed) |
| Status | **READY to open as a PR when separately authorised.** Not pushed; no PR opened |

## 1. Commit series

The series was rebuilt on a new branch from `fc4eb96`. It is not a rewrite of any existing branch: the private branch is unchanged, and nothing here was ever public.

| PR branch | Private original | Content | Difference from original |
|---|---|---|---|
| `d795187` | `8bb0180` (itself `cherry-pick -x` of `8ca9bbb`) | MI-14 Continue Learning: exact saved practice sessions | One line of `docs/qa/MI_PRODUCT_14_SESSION_RESUME_ACCEPTANCE.md`: the local worktree path is replaced with "path withheld" (P-15-2). Message notes the sanitisation |
| `2536919` | `7193470` | MI-15 parent-progress compatibility and usability tests | None (only the inherited sanitised line) |
| `e3ab25b` | `02e84cf` | MI-15 integration report and device plan | None |
| `9567c9e` | `98ac70a` | MI-16 Pixel acceptance report | None |
| `a38afc0` | `bc23d5f` | MI-17 system Back fix and tests (F-16-1) | None |
| `368e27a` | — (PR branch only) | Untranslated-inventory baseline: the 4 new English-only keys | New. See §4 |
| *(this commit)* | — | MI-17 acceptance and PR-readiness reports | New |

For each pair, `git diff <original> <pr>` lists only `docs/qa/MI_PRODUCT_14_SESSION_RESUME_ACCEPTANCE.md`.

Reports written before MI-17 cite the private commit IDs. Use the table above to map them.

## 2. Privacy (P-15-2): RESOLVED for the proposed history

- **Finding:** the MI-14 report (introduced in `8bb0180`) contained a local user-profile worktree path. It matched 2 of the 21 pre-push patterns, on one line.
- **Correction:** the commit that introduces the file was re-applied with the line sanitised, so the path never appears in the proposed history. A later fix-up commit would have left it published in `8bb0180`.
- **Verification over the complete proposed history:** `git log -p fc4eb96..integration/mi-product-17-pr`, including commit messages and author/committer identities.

| Check | Result |
|---|---|
| Pre-push pattern scan (21 patterns) | **0 hits** (195,294 bytes scanned) |
| Device serial | 0 |
| Additional checks: local user-profile paths (Windows and POSIX forms), per-user application-data folders, agent worktree folders, mail addresses, other projects' app identifiers | 0 |
| Author and committer | The repository's existing Git identity only |

- Remaining references to `qa_evidence_private/MI_PRODUCT_1x/` are relative folder names with no user path. Published history already uses that convention (for example `docs/integration/MI_CURR_04_FLUTTER_CONTENT_SPIKE.md` at `fc4eb96`).
- **Correction to MI-16:** the privacy scan reported for MI-16's commit was invoked with the wrong arguments and scanned 0 bytes, so it was not a valid scan. The full-range scan above supersedes it and covers that commit.
- Private evidence (`qa_evidence_private/MI_PRODUCT_15/` and `MI_PRODUCT_16/`) stays outside Git. The MI-16 seal (`SHA256SUMS`) re-verifies.

## 3. Content and scope checks

| Check | Result |
|---|---|
| Files changed vs `fc4eb96` | 39: 22 under `lib/` (Continue Learning models and services, Home card, Practice, router, l10n), 9 tests (4 new, 5 updated), 6 reports (MI-14 to MI-17), and 2 l10n test-baseline files (`368e27a`) |
| Experimental verified-tutor or tutor-security code | **None.** No tutor, security, keystore, crypto or research files. No `mi_verified_tutor`, `flutter_secure_storage` or `sqlcipher` |
| Private research or learner data | **None.** Tests use synthetic learners (`mi14_*`, `mi15_*`, `mi17_*`) and in-memory preferences |
| `android/`, `ios/`, `pubspec.yaml`, `pubspec.lock`, `assets/`, `.github/` | **Unchanged** |
| Feature gates | Unchanged: `FLIGHT_PATH_3D_PROTOTYPE` and `MI_CURR_CANDIDATE_VIEWER` default `false`; `ENV` defaults `dev`. Gating and viewer tests: 111 passed, 6 skipped |
| Curriculum candidates | Archive `dev_content/mi_curr_03/candidate-package.zip` unchanged; SHA-256 `e9788bdf…0e17fe` matches its pin. All 60 are educator-pending (see below) |
| Flutter 3.47.7 compatibility | Analyzer clean; full suite passes on 3.47.7; `flutter pub get --enforce-lockfile` succeeds; lockfile unchanged |
| Release isolation | Source gates unchanged. Control strings still in live code (`ContinueLearningProgress` 2 files, `Curriculum Settings` 18, `Tailor content to your learning level` 1). `test_check_release_isolation` OK. The CI job "Release build isolation (throwaway signing)" checks the built release when the PR runs |
| Production signing | **No new requirement.** Signing configuration and `android/` are untouched. CI keeps using throwaway signing |
| Production l10n gate | `--env prod` still exits 1 (blocked: 1,584 pending, 0 approved). `--env dev` exits 0 |

The 60 curriculum candidates break down as follows:
- 40 questions, each `educator_review: pending`;
- 20 worked examples in 2 lessons, each lesson `educator_review: pending`.

The package manifest reads:
- `approved_for_learner_distribution: false`;
- `educational_acceptance` and `public_release`: `NO-GO`;
- `explanation_review: pending`;
- `isolated_development_only: true`.

## 4. Gate-baseline update (new in MI-17)

- **What failed:** `scripts/test_release_build_gate.py` (43 tests, covering the production release-build gate; not in the CI gate set) **failed on the MI-14/15 branch and passes on `fc4eb96`**. MI-15 ran only the CI gate set and missed it.
- **Cause:** its versioned untranslated-inventory baseline did not include the 4 English-only keys MI-14 added (L-15-1): `homeResumeAction`, `homeResumeUnavailable`, `practiceSaveExit` and `practiceSaveExitBody`.
- **Change (`368e27a`):** add those 4 keys to de_CH, fr_CH and it_CH in `docs/l10n_approvals/untranslated_inventory.json` (66/67/67 → 70/71/71), and update the pinned counts and docstring in the test.
- **What it doesn't change:**
  - The inventory is a review baseline, not an allowance. No gate reads it, and that is itself tested.
  - The production completeness check still blocks.
  - No translations were added.
- **Result:** all 77 gate-script tests OK.
- **Follow-up:** Swiss drafts for the 4 keys still need translation and linguistic review before production (L-15-1).

## 5. Test evidence (PR branch)

| Run | Result |
|---|---|
| `flutter analyze` | No issues found |
| `flutter test` (full) | **6,036 passed, 9 skipped, 0 failed** |
| MI-17 system Back | 12 passed (9 fail without the fix) |
| Continue Learning (MI-14 set) | 90 passed |
| MI-15 compatibility and usability | 43 passed, 1 skipped (F-15-1) |
| Back and navigation suites (32 files) | 212 passed |
| Gating and curriculum viewer | 111 passed, 6 skipped |
| Gate scripts (4 suites) | 77 OK |
| CI gate set (`test_l10n_approval_gate`, `test_check_flutter_gpu_apk`, `test_check_release_isolation`) | 34 OK |

Running `flutter pub get` regenerates `untranslated_messages.txt` with content that differs from the committed file. The committed file is already stale on `fc4eb96` (a pre-existing generated report; CI does not check it). It was restored and is **not** part of this PR.

## 6. Device evidence and what remains NOT TESTED

**Covered on device:**
- MI-16 (Pixel 6a, vc5 APK `761b2f94…`): Continue Learning steps 1–12 PASS, with preservation PASS.
- The vc5 APK predates the F-16-1 fix.

**NOT TESTED** (each needs separate authorisation):
- the Back fix on a device;
- human TalkBack;
- Lenovo physical acceptance;
- cross-profile isolation on a device.

## 7. Known open items carried by the PR

| Item | Summary |
|---|---|
| F-15-1 | Practice column overflow at 200% with a keyboard inset (host-only) |
| F-17-2 | Home learner chip overflow with multiple profiles at narrow width or large text (pre-existing) |
| PC-1 | Parent report services are device-wide |
| L-15-1 | 4 English-only keys pending Swiss translation |
| L-1 | OPEN WITH CHARACTERISATION |
| Open PRs #2 and #4 | Predate this line and overlap files with MI-14 (see the MI-15 integration report). Untouched |

## 8. Merge mechanics (when authorised)

- **Rulesets** `29776012` and `29776017` apply:
  - PR-only;
  - required checks:
    - "Analyze and test (Flutter 3.47.7)";
    - "Release and localisation gate scripts";
    - "Release build isolation (throwaway signing)";
  - strict (up to date with the base);
  - merge commit only;
  - 1 approval plus last-push approval.
- **Push** `integration/mi-product-17-pr` as a new remote branch. Never push `integration/mi-product-15-session-resume`, the WIP branch or any tutor-security branch.
- **Immediately before pushing**, re-run the pre-push scan on `fc4eb96..integration/mi-product-17-pr`.
- **Never force-push.**

## 9. Draft PR description

> **Title:** Continue Learning: resume exact practice sessions, and system Back confirmation in practice
>
> **Summary**
> - Continue Learning resumes the exact saved KS3 practice session: same questions, order, answers and position. It survives Save & Exit and a cold restart, records completion once per session, and keeps records scoped to the learner (MI-PRODUCT-14).
> - Fixes F-16-1: Android system Back during an active practice question exited the app. go_router 14.8.1 does not consult a PopScope on a shell-branch root page. Practice now registers a Router-level back handler that opens the existing Exit Session dialog, and the Hub-launched setup Back returns to the Hub. Behaviour elsewhere is unchanged.
> - Records the 4 new English-only strings in the Swiss untranslated-inventory test baseline. Production stays blocked.
> - Adds the MI-14 to MI-17 QA and integration reports (sanitised).
>
> **Tests**
> - `flutter analyze`: no issues.
> - `flutter test`: 6,036 passed, 9 skipped, 0 failed (Flutter 3.47.7).
> - New `test/mi_product17_system_back_test.dart` drives Back through `handlePopRoute()` on the real router. 9 of 12 tests fail without the fix.
> - Gate scripts: 77 OK.
>
> **Device**
> - Pixel 6a acceptance of the resume feature passed (MI-16).
> - The Back fix is host-verified only; device validation is pending.
> - TalkBack and Lenovo: not tested.
>
> **Not in this PR**
> - No Android, signing, dependency, asset, gate-default or curriculum-status changes.
> - No verified-tutor code.
> - Educational acceptance and public release remain NO-GO.
>
> 🤖 Generated with [Claude Code](https://claude.com/claude-code)

## 10. Decision

- **PR candidate: READY.** Push and opening the PR require separate authorisation.
- **Device validation of the Back fix:** needs separate authorisation.
- Educational acceptance: **NO-GO**. Public release: **NO-GO**.
