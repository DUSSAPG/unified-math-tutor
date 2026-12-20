# MI-PARENT-12 — Publication Privacy and CI Readiness

Date: 2026-12-20. Local only: nothing was pushed, no PR was created, and branch protection was not touched.

## 1. Publication privacy (Phase 4)

### 1.1 Findings in the unsanitised sources

The pre-push scanner (the project's pattern list; the patterns are deliberately not reproduced here) checks every commit's author and committer identity, message body and full patch.

| Range | Hits | Where |
|---|---|---|
| Accepted parent line `fc4eb96..9c9c534` | 17 | Local user-home worktree paths in the docs of the six Codex-authored MI-PARENT-02 to 06 commits |
| Codex replay `fc4eb96..9b0a157` | 20 | The same 17, plus 3 local workspace drive-root paths: two in the MI-11 and 11B docs, one in the 11B commit **message** |
| MI-PARENT-07 to 11A commits | 0 | |

There were no hits in author or committer identities, and none in source code, tests, CI or Gradle files.

### 1.2 Remedy: a new sanitised branch built by a reproducible replay

No existing branch was rewritten, force-pushed or deleted. The candidate branch `integration/mi-parent-12-candidate` was built from PR #16's head `6cf6674` by replaying the 21 source commits in order (listed in the consolidated candidate report).

For each source commit, the replay script:
1. runs `git cherry-pick --no-commit <source>`;
2. sanitises each added or modified file under `docs/` or `*.md`, and the commit message;
3. commits with the original author name, email and date, with the **committer date pinned to the author date**, and appends a `Replayed-from: <source>` trailer.

The sanitiser applies two generic rules and contains no private literal:

| Rule | Regex | Replacement |
|---|---|---|
| User-home prefix | `[A-Za-z]:[/\\]+Users[/\\]+[^/\\\s`'"\|)>\]]+` | `<user-home>` |
| Workspace drive root | `[A-Za-z]:[/\\]+[^/\\\s`'"\|)>\]]+[/\\]+(?=Quantumlab[/\\])` | `<workspace>/` |

The script and sanitiser, with their SHA-256, are kept in the private MI-PARENT-12 evidence seal, because they reference local-only source commits.

### 1.3 Verification

| Check | Result |
|---|---|
| Scan, full proposed publication range `6cf6674..<candidate head>`, including the report commit | **TOTAL = 0** (re-run after the report commit; see the QA report) |
| Scan, PR #16 range `fc4eb96..6cf6674` (already public) | 0 |
| Broader regex sweep of the candidate's messages for any drive-letter user path or placeholder | 0 |
| Docs equal to `sanitise(source blob)` | 22 of 22 parent reports; 10 actually rewritten |
| Messages equal to `sanitise(source message)` | 21 of 21 |
| Code, test, CI and Gradle files | Byte-identical to their sources: no sanitiser edits outside documentation |
| Reproducibility | An independent second replay in a throwaway worktree produced the identical tip `465a78e4590bae196c45f3da3e2efd52eacb0d32` |
| No secrets | No signing material, keystore or `key.properties` is committed or packaged; the throwaway signer was deleted after the build |

Sanitised documents:
- `docs/integration/`: `MI_PARENT_02`, `03`, `05`, `06`, `11`, `11B`;
- `docs/qa/`: `MI_PARENT_04`, `05`, `06`, `11B`.

## 2. CI changes (Phase 2)

The required contexts are unchanged:
- `Analyze and test (Flutter 3.47.7)`;
- `Release and localisation gate scripts`;
- `Release build isolation (throwaway signing)`.

No existing step was removed or weakened.

### 2.1 Inherited from MI-PARENT-11 / 11B (Codex, `706ab14` and `9b0a157`, replayed)

| Job | Step or change |
|---|---|
| Analyze and test | Parent Intelligence pilot matrix: `ENV=dev MI_PARENT_PILOT=true test/parent*_test.dart` |
| Analyze and test | Parent Intelligence isolated lab matrix: adds `MI_PARENT_ANDROID_LAB=true` |
| Analyze and test | Production and UAT refusal: the parent tests under `ENV=prod` and `ENV=uat` with every opt-in define set |
| Release gate scripts | Adds the `test_production_asset_policy` unit suite |
| Release build isolation | `check_release_isolation.py` now enforces parent markers plus the trusted curriculum asset policy on the built APK. The Gradle release copy task runs `production_asset_policy.py` before signing. |

### 2.2 Added in MI-PARENT-12 (`1e5584a`)

| Job | Step or change | Purpose |
|---|---|---|
| All three | `EXPECTED_HEAD = pull_request.head.sha \|\| github.sha`; every app checkout uses `ref: ${{ env.EXPECTED_HEAD }}`, followed by a **Verify exact candidate head** step | Exact-head verification: the tree tested is the reviewed head, not a synthetic merge ref. The strict up-to-date ruleset keeps that head current with its base. |
| Analyze and test | **Learner progress, resume and profile isolation with the pilot enabled**: 10 shared-contract files (checkpoint, service, resolver, MI-14 resume, MI-15 parent-progress compatibility and usability, MI-17 system Back, MI-18 framework Back, practice continue-learning ×2), with `ENV=dev MI_PARENT_PILOT=true` | Proves the compiled-in pilot does not disturb the progress, resume and profile contracts the parent views read |
| Release build isolation | **Isolated parentlab03 identity guard rejects invalid values**: `-PmiParent03=false` must fail, as must a base64 `MI_PARENT_PILOT=true` dart-define without the isolated identity, each with its exact guard message | Parity with the existing product01 guard |
| (regression control) | `scripts/test_check_release_isolation.py::test_ci_verifies_exact_head_and_parent_contracts` | Fails if exact-head pinning (×3), the new steps, the three job names, the default `flutter test` step or the product01 guard disappear |

### 2.3 Local verification of the CI configuration

- The workflow parses as YAML: 3 jobs with 14, 3 and 12 steps.
- Gate unit tests pass: `test_l10n_approval_gate`, `test_check_flutter_gpu_apk`, `test_check_release_isolation` and `test_production_asset_policy` (60 tests, OK).
- The new Gradle guard commands were run locally with cached offline Gradle 8.14:

| Command | Result |
|---|---|
| `miParent03=false` | Refused (exit 1, exact message) |
| `MI_PARENT_PILOT` define without the identity | Refused (exit 1, exact message) |
| Existing `miProduct01=false` | Refused |
| Plain `help` (positive control) | Exit 0 |

- Every flutter command in the new steps was run locally with the same arguments (see the QA report).
- **No remote CI run is claimed.** Remote CI must pass on the exact head once the candidate is pushed under separate authorisation.

## 3. Readiness statement

**Privacy and CI readiness: PASS.** The proposed publication history has zero private-path findings, the replay is reproducible, and CI is parent-enabled with exact-head verification.

Publication still requires, in order:
1. the PR #16 merge;
2. a re-run of the same replay onto the new target head, with the scan repeated at 0;
3. owner authorisation for the push and the PR.

Educational acceptance: **NO-GO**. Public release: **NO-GO**.
