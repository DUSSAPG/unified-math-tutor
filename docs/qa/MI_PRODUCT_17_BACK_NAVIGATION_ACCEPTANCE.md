# MI-PRODUCT-17 — Practice System Back Repair: Host Acceptance

| Field | Value |
|---|---|
| Milestone | MI-PRODUCT-17 |
| Date | 2026-12-18 |
| Defect | F-16-1: Android system Back during an active practice question exits the app (MI-PRODUCT-16, Pixel 6a) |
| Fix commit | `a38afc0` on `integration/mi-product-17-pr` (same change as `bc23d5f` on the private `integration/mi-product-15-session-resume`) |
| Toolchain | Flutter 3.47.7 (stable); go_router 14.8.1 (lockfile unchanged) |
| Scope | Host only. No device, no APK build or install, no push, PR, merge or deployment |

## 1. Verdict

| Item | Result |
|---|---|
| F-16-1 corrected in host tests | **PASS**. System Back during an active session opens the Exit Session confirmation; the app never exits without it |
| Continue Learning intact | **PASS**. MI-14, MI-15 and the new MI-17 tests all pass; resume, cold restart and completion-once are unchanged |
| Full suite / analyzer | **PASS**: 6,036 passed, 9 skipped, 0 failed; `flutter analyze` reports no issues |
| Device validation of the fix | **NOT TESTED**. Needs separate authorisation |
| Educational acceptance | **NO-GO** |
| Public release | **NO-GO** |

## 2. Root cause (verified, not inferred)

Android system Back reaches Flutter as `WidgetsBinding.handlePopRoute()`. That goes through the Router's back-button dispatcher to `GoRouterDelegate.popRoute()`.

In go_router 14.8.1, `popRoute()` (`delegate.dart`) works like this:
- It calls `_findCurrentNavigator()`.
- That method starts from the root Navigator. It switches to a shell-branch Navigator **only if that branch Navigator `canPop()`**.
- It then calls `maybePop()` on the chosen Navigator.
- If that returns false and the route has no `onExit`, it returns false, and the binding calls `SystemNavigator.pop` (the app exits).

`/practice` is the only page of the Practice branch Navigator (`lib/app/router.dart`, `StatefulShellBranch(navigatorKey: _practiceNavKey)`), so that Navigator never `canPop()`. The root Navigator is asked instead. Its only page is the shell, so it cannot pop either, and the app exits.

`PracticeScreen`'s `PopScope(canPop: false)` is registered on the branch page route. It is **never consulted**.

The new test `root cause: go_router does not consult a PopScope on a shell-branch root page` shows this on a minimal shell (no app code):

| Measure | Value |
|---|---|
| `handlePopRoute()` | false |
| PopScope invocations | 0 |
| `SystemNavigator.pop` requests | 1 |

**Why host tests missed it.** The existing Hub/Practice Back tests call `Navigator.of(element).maybePop()` directly on the branch Navigator. That honours PopScope, but it is not the path a device takes.

**Elsewhere.**
- No commit on any local branch, and no uncommitted change in the other worktrees, touches this behaviour.
- `PracticeScreen` holds the only PopScopes in `lib/`.
- No `BackButtonListener` or back dispatcher exists elsewhere in `lib/`.

## 3. Change

The change is in `lib/screens/practice/practice_screen.dart` only. The router, shell and navigation structure are unchanged.

### 3.1 `_RouterBackGuard`

- It is a private widget that registers a child `BackButtonDispatcher` with the enclosing Router: the mechanism `BackButtonListener` uses, so it answers before go_router's `popRoute()`.
- It is inert when there is no Router. Screens pumped under a plain `MaterialApp` keep using their PopScopes, which are unchanged.
- It unregisters on dispose.

### 3.2 `_handleRouterBack()`

It returns **false**, so the request continues exactly as before the fix, unless all of these hold:
- Practice is the visible shell branch (`TickerMode` enabled; go_router disables tickers on offstage branches);
- the Practice page is current in its Navigator;
- nothing is open above the shell on the root Navigator: no dialog, sheet or pushed page;
- no Exit dialog is already open.

When it does handle Back, it maps it to the screen's own on-screen control:

| Practice state | System Back |
|---|---|
| Active question (answer selected or not) | Exit Session dialog |
| Checked-answer feedback | Exit Session dialog |
| Session summary (completed) | Same as "Back to Practice" (returns to setup). Recording happens once at Finish and is not repeated |
| Unavailable | Same as its Back control |
| Setup reached from the Topic Hub | Re-opens that Hub. This is the documented intent of the existing setup PopScope, which was also never reached on device (F-17-1) |
| Setup from any other entry, including while a start is loading | Unchanged: falls through to the tab-root behaviour. No session or checkpoint exists before the first checked answer |

### 3.3 `_confirmExitSession()`

It is single-instance. A second request while the dialog is open is ignored, and system Back with the dialog open dismisses it (the same as Cancel).

## 4. Regression tests

New file: `test/mi_product17_system_back_test.dart`.
- It drives Back as Android does, through `handlePopRoute()` on the real `appRouter`.
- It records every `SystemNavigator.pop` request as an app exit.
- It uses synthetic learners `mi17_a` and `mi17_b`.

**Before the fix, 9 of the 12 tests fail.** The 3 that pass check behaviour that must not change: the go_router characterisation, shell navigation, and profile isolation.

| # | Test | Verifies |
|---|---|---|
| 1 | Root cause characterisation | go_router 14.8.1 bypasses a branch-root PopScope. This canary fails if an upgrade changes that |
| 2 | Active question | Back opens exactly one dialog, with title and Save & Exit. Back again dismisses it with the selection kept. Four repeated Backs alternate between one dialog and none. In-app Exit then Back gives one dialog, then none. No exit. Unchecked selection not saved. History empty |
| 3 | Feedback, Cancel, Save & Exit, cold restart, completion | Back → Cancel keeps the feedback and saved answers `[0, c]`. Back → Save & Exit keeps checkpoint `mi17.session` (step 2, checked), with no history. Home shows "2 of 3". After a cold restart (fresh services and app, real router), Resume reaches the same feedback with fuel unchanged, and Back → dialog → Cancel works. Completing with a double-tapped Finish leaves one history record with answers `[0, c, 0]`. Back on the summary returns to setup. Back on setup keeps the tab-root behaviour |
| 4 | Shell and nested navigation | A page pushed on the root Navigator above the shell pops first, with the session intact. With a live session offstage, Back on Home, Profile and Journey is unchanged and shows no Practice dialog. A root-Navigator Profile sub-page (`/profile/settings`) still pops. Checkpoint and history untouched |
| 5 | Hub-launched setup | Back opens `TopicHubRoutePage`, with no exit |
| 6 | Timed Challenge | Back shows the non-resumable "Exit" dialog. Cancel keeps the question and selection. The timer is preserved (not reset) and keeps running. Exit leaves no checkpoint |
| 7 | Profile isolation | After switching learner from A to B mid-session, the session closes, Back shows no stale dialog, and B has no checkpoint. Switching back to A restores A's session with answers intact |
| 8–12 | Large text and keyboard | Pixel portrait and landscape at 200%, Lenovo landscape at 200%, Pixel portrait with a 40% keyboard inset, and Pixel landscape at 200% with the inset. Back → dialog → Cancel → Back → Save & Exit, with no layout exception and no exit |

### Test results

**Private branch** (`bc23d5f`):

| Run | Result |
|---|---|
| Full suite | 6,036 passed, 9 skipped, 0 failed |
| Analyzer | No issues |

**PR branch** (`368e27a`, tree identical apart from the sanitised line and the inventory commit):

| Group | Result |
|---|---|
| Full suite | 6,036 passed, 9 skipped, 0 failed (3m29s) |
| Analyzer | No issues |
| MI-17 system Back | 12 passed |
| Continue Learning (MI-14 set: resume, practice, resolver, MI-06/09 polish, drill heading) | 90 passed |
| MI-15 (parent-progress compatibility and usability) | 43 passed, 1 skipped (F-15-1, unchanged) |
| Back and navigation (32 files: hub/practice back, navigator keys, navigation suites) | 212 passed |
| Gating and curriculum viewer (`mi_product01_gating`, `test/dev`) | 111 passed, 6 skipped |
| Gate scripts (`test_release_build_gate`, `test_l10n_approval_gate`, `test_check_flutter_gpu_apk`, `test_check_release_isolation`) | 77 OK |

## 5. Findings

| ID | Status | Summary |
|---|---|---|
| **F-16-1** | **FIXED (host)**; device NOT TESTED | System Back on an active practice question exits the app. Root cause in §2; fix in §3 |
| **F-17-1** | **FIXED (host)**; device NOT TESTED | Same root cause: Back on Practice setup launched from the Topic Hub was documented to re-open the Hub but exited the app. It is now handled by the same guard |
| **F-17-2** | OPEN, pre-existing, not changed | The Home hero learner chip ("Learning as … · Switch learner", `home_shell.dart` ~L1086) is a `Row` without wrapping. In host tests with two learner profiles it overflows horizontally: 12 px on Pixel portrait at 1.0 and 112–372 px at 200%. The line was last changed in the RC1 freeze (`088304f`). It is not on the Back path, and the MI-16 device had a single profile, so it was not observed there. The MI-17 large-text tests reach the session on a wide window and then resize. A reviewed fix should be separate |
| **F-15-1** | OPEN, unchanged | Portrait practice column overflows by 24 px at 200% with a 40% keyboard inset (host-only; practice has no text input). The MI-15 test remains skipped with its reason |
| **Timer note** | Behaviour unchanged | Timed Challenge time keeps running while the Exit dialog is open, as it already did with the in-app Exit control. Pausing it would be a product decision |
| **PC-1** | OPEN, unchanged | Parent report services remain device-wide |
| **L-1** | OPEN WITH CHARACTERISATION | Not investigated (no 3D renderer change) |

## 6. Preservation

| Item | State |
|---|---|
| Protected checkout | `5f49c50` with 24 dirty entries; fingerprint `6ffe17451c970287` unchanged |
| WIP backup | `4f7d9f4`, 24/24 |
| Private branch | `integration/mi-product-15-session-resume` kept (now `bc23d5f`: original history plus the fix commit). Nothing on it was rewritten |
| Accepted Pixel evidence | `qa_evidence_private/MI_PRODUCT_16/` untouched (outside Git) |
| Pixel and Lenovo | Not accessed |
| APKs | None built or installed |
| Scope exclusions | No 3D renderer, router or navigation redesign; no verified-tutor change |
