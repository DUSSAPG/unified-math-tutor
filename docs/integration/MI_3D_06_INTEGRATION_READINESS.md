# MI-3D-06 — Controlled development integration readiness

## Recommendation

**Technical PASS / GO for a separately authorised development PR publication. No merge authorisation.** All required local host checks and the actual packaged-release isolation checks pass. Fresh remote CI on the eventual PR head, an up-to-date target and separate owner publication/merge decisions remain required. Educational acceptance and public release remain **NO-GO**.

## Exact source and ancestry

| Role | Revision |
|---|---|
| Live target, `feature/math-intelligence-v2` | `473d42f841fa25ab9e15a2ca6f727e2f3639258e` |
| Validated consolidated code/CI candidate | `b9937024324ac8865942c09a576af922d73410ca` |
| Local candidate branch | `codex/mi-3d-06-integration-candidate` |
| Accepted final visual source | `acffc40faa5f0b5318c0bc96429538eb72d638d3` |
| Accepted physical report | `7b7972db083ed3774234fccbc7b713d9383e28c9` |

The target was checked through GitHub and read-only remote ref lookup. MI-3D-06/equivalent integration was absent from local branches/worktrees/history and the matching remote branch inventory. The target is the parent of the consolidated code commit. No merge occurred. The final documentation-only commit is recorded in the delivery response and private delivery seal; it changes only the two MI-3D-06 reports, not the validated runtime/CI tree.

Accepted lineage before consolidation:

```text
473d42f -> ba66b6c -> cb48de4 -> 0db7f2d -> acffc40 -> 7b7972d
```

`ba66b6c` contains the display correction; `cb48de4` adds its inspection harness. MI-3D-02 already contains MI-3D-01; MI-3D-04 contains both; MI-3D-05 changes only its acceptance report. Replaying every historical milestone would duplicate changes and publish host-local report details.

A clean isolated worktree was created at the exact target. Sixteen final accepted code/asset/test files were applied byte-for-byte from `acffc40`; obsolete inspection harnesses and historical reports were not replayed. No textual conflict or manual runtime resolution was required because the accepted visual line is based on this exact target. The original worktrees/commits remain intact. No unrelated pending product or core work was imported.

## Change boundary

The only extra source change is a seven-line step in the existing analysis/test CI job, running the accepted deterministic geometry/material tests and pinned-asset checks. Job names, trigger, SDK/shared-package pins, permissions, release filters and feature flags are unchanged.

Expected code/CI files:

- `assets/flight_path_3d/diorama.glb`
- `assets/flight_path_3d/diorama_geometry.json`
- `assets/flight_path_3d/trainer.glb`
- `lib/features/flight_path_3d/compass_annotation.dart`
- `lib/features/flight_path_3d/flight_scene_layout.dart`
- `lib/features/flight_path_3d/scene_flight_renderer.dart`
- `test/flight_path_3d/aircraft_visual_scale_test.dart`
- `test/flight_path_3d/compass_annotation_test.dart`
- `test/flight_path_3d/fixtures/mi_3d02_baseline.json`
- `test/flight_path_3d/start_marker_test.dart`
- `test/flight_path_3d/visual_refinement_test.dart`
- `tool/qa/mi_3d04_visual_capture_test.dart`
- `tools/build_flight_diorama.py`
- `tools/refine_flight_trainer_materials.py`
- `tools/test_build_flight_diorama.py`
- `tools/test_refine_flight_trainer_materials.py`
- `.github/workflows/flutter-ci.yml`

The two delivery reports are `docs/integration/MI_3D_06_INTEGRATION_READINESS.md` and `docs/qa/MI_3D_06_REGRESSION_ACCEPTANCE.md`.

The aircraft binary payload and non-material geometry metadata remain unchanged; the accepted material and display-scale/lift corrections are retained. The deterministic original diorama is real geometry, not a background image. Heading, bearing, route coordinates/distances, north/compass projections, camera equations, Challenge A/B answer keys, progress/resume storage and Parent Intelligence behaviour are preserved. No orbit, pan or zoom controls were added. No curriculum assets, question tags, answer keys, approval records, dependencies, Android configuration or production availability were changed.

## Accepted physical evidence, verified without device access

MI-3D-05's complete retained seal was checked: **196 evidence files**, plus the exact vc11 APK and report identity. APK SHA-256 remains `98994cb425fc6ffa1cd01b9c8241835b78384366125302063e26240ddefd3f8a`; runtime was `acffc40`, package product01, versionCode11. The physical report supports the bounded visual/math/preservation PASS: nine completed sessions and the saved checkpoint preserved. Its orbit/pan/zoom and quantitative device-performance limitations remain limitations; no learner, educational or blanket performance approval is inferred.

Only local sealed files were read. No Pixel/Lenovo connection, live installed-state re-query, build installation or setting change was performed. The retained vc11 artifact is untouched; this milestone does not claim a new device acceptance.

## Host verification and production isolation

See [regression acceptance](../qa/MI_3D_06_REGRESSION_ACCEPTANCE.md) for exact suites, commands and limitations. Full Flutter: **6,180 passed, nine existing skips, zero failed**. Analyzer clean. Parent enabled/refused modes, progress/Back/resume, 3D component/GPU and native guards pass.

An actual release APK was built with the exact existing CI Flutter command and a disposable one-day certificate. No live release credential was accessed. Its SHA-256 is `b38111ab2d8034ba783313baa053fae0e68f3033d9f8495e4130d896945062c7`. All ten pending curriculum payloads are absent, including the trusted policy's alternate-copy checks; 14 developer-only AOT markers are absent with three positive search controls; the Flutter GPU Android manifest flag is absent. The temporary keystore/properties were removed. The validation APK uses the production identity solely for CI-equivalent inspection and is not for installation/distribution.

The original decorative GLBs may remain ordinary assets; their presence is not learner activation. The release checks prove developer code/entry and pending curriculum exclusion, not removal of every original visual asset. All existing genuine lesson/source-governance records remain unchanged. Any approvals created by unit tests are synthetic temporary fixtures only.

## Publication/privacy decision

The proposed range is **target..candidate only**, not every local branch/tag. The prior milestone reports contain workstation paths and remain local; their commits are not ancestors of the proposed consolidated history. They are not fixed by a later deletion commit or silently included in a push.

The complete proposed commits, messages, author/committer metadata and every added/modified blob version are scanned for host-absolute paths, known local-account/device identifiers, access-token/private-key patterns and private evidence/artifact filenames. GLB JSON metadata and raw binary secret signatures are checked; authored geometry floats and pinned hash fields are distinguished from credentials. Public GitHub noreply attribution is retained without changing Git configuration. No APK, video, screenshot, preference record, log, keystore, credential, private book text or raw device evidence is proposed for Git. Exact final scan totals/hashes are recorded privately and verified after the documentation commit. Source pre-scan:17 files, zero findings.

This is a bounded publication hygiene check, not a proof that arbitrary unknown secrets are mathematically impossible. No private prior history is rewritten. A future publication must name only the reviewed candidate ref; do not publish all local branches or tags.

## Live rules and expected CI

Read-only inspection on20 December2026 found the branch protected by active rulesets [29776012](https://github.com/DUSSAPG/unified-math-tutor/rules/29776012) and [29776017](https://github.com/DUSSAPG/unified-math-tutor/rules/29776017). The former blocks deletion/non-fast-forward updates and requires strict up-to-date status checks, with no bypass actors. Both specify a PR and the merge method. **The actual required approving-review count is0**, despite the approval ruleset's name. Independent review/separate owner decisions remain the handoff recommendation; they must not be described as an automatically enforced one-approval rule. No rule or Git configuration was changed.

The [Flutter CI workflow](https://github.com/DUSSAPG/unified-math-tutor/actions/workflows/flutter-ci.yml) is active. A same-repository PR targeting `feature/math-intelligence-v2` schedules all three jobs, with no path filter:

1. `Analyze and test (Flutter 3.47.7)`.
2. `Release and localisation gate scripts`.
3. `Release build isolation (throwaway signing)`.

The jobs check the exact PR head. The private shared-package revision stays `fa43770a6f9f4525f89391e7fd18c394025fd6a4`, using the established read-only CI deploy-key secret. No credential was read/copied. Direct mirror API access was unavailable to this audit connection; current deploy-key health is not independently certified here and must be exercised by the required CI job. Forks do not receive that secret and fail closed. Push alone does not trigger this workflow; PR/dispatch does. No remote run was requested or claimed for this unpublished candidate.

## Remaining gates and minimal merge plan

1. Obtain separate publication authority. Recheck the live target SHA; if it changes, prepare a fresh isolated target-based candidate and repeat compatibility/required checks. Do not update the protected WIP checkout.
2. Publish only the reviewed candidate ref and open a PR only after authorisation. Attach the public reports; keep private device evidence outside Git.
3. Require the three fresh CI checks on the exact head and strict base freshness. Resolve any CI/private-package-access failure before merge; no bypass or translation approval to make it green.
4. Obtain independent review and separate development-merge authorisation. Use the repository's allowed merge method. Do not activate the feature in release or alter genuine educational approvals.

There is no remaining demonstrated local integration blocker. Remaining device/product work is distinct: fixed-camera scenery framing, absent orbit/pan/zoom, debug memory/frame-pacing profiling, English prototype copy and owner visual judgement. They do not become implemented or educator-approved by this integration. Educational/public-release NO-GO remains in force.

Before merge, rollback means retaining/abandoning this isolated candidate. After a separately authorised future merge, rollback is a reviewed revert PR of that merge (mainline1) with the same required CI; never a protected-branch reset, forced update, app downgrade, uninstall or preference reset. There is no progress migration to undo.
