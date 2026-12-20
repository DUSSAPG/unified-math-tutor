# MI-PARENT-08 — Host acceptance

**Host engineering only. Educational acceptance: NO-GO. Public release: NO-GO.**

| Item | Value |
|---|---|
| Worktree | `unified_math_tutor_parent08` (isolated) |
| Branch | `integration/mi-parent-08-mapping` (local, not pushed) |
| Base | `f14e490` (MI-PARENT-07 reports; source `098e992`), verified clean |
| Verified source commit | **`1a7e467d5e82d86e8855bd0e403743cece1fe68c`** |
| Reports | Committed separately after the source pin |
| Toolchain | Flutter 3.47.7; dependencies resolved offline; none added or updated |

## Findings: acceptance status

| Finding | Resolution | Evidence |
|---|---|---|
| ED-07-1 algebra materials | **Corrected** | Materials list 23 counters (4 left, 19 right); every count tied to a = 3, b = 4, c = 19 by regression; worked-example check unchanged |
| ED-07-2 algebra wording | **Corrected** | "3x means 3 × x … 3x = 15; not … 35"; explicit subtract-4-then-divide-by-3 method; old phrases asserted absent |
| ED-07-3 geometry vs coordinates | **Relabelled KS2 + safety restriction (browse-only)** | Coordinates lesson → `unsupported`, recorded topic shown, no guide, no refresher link. Baseline probe on `f14e490` returned `completed MI.PARENT05.GEOMETRY_MEASURES.V1`; now none |
| ED-07-4 ratio stage | **KS3 retained, mapping narrowed** | KS3 DfE statements; lesson objectives; all 1,748 KS3 ratio items are ratio sharing; KS2 and KS4 evidence do not transfer |
| Additional: algebra subtopics | **Unsupported association removed** | KS3 `sequences_linear` and `algebra_simplify_substitute` → no guide. Baseline probe returned `active MI.PARENT05.ALGEBRA.V1` for sequences |

The rationale and DfE citations are in `docs/MI_PARENT_08_EDUCATIONAL_MAPPING.md`. **No unsupported personalised association remains among the current lessons and pack subtopics.** Guard tests enforce this for future content.

## Changes

- **New:** `lib/dev/parent_intelligence/parent_guide_mapping.dart` (`mi-parent-guide-mapping/v1`, review pending).
- **Matcher:** `parent_support.dart` requires the mapped subtopics or lesson after the existing topic/stage match.
- **Workspace:** `parent_intelligence_screen.dart` hides record-derived links for browse-only guides.
- **Catalogue and stage map:** `parent_maths_help_catalog.dart` and `parent_maths_help.dart` carry the algebra corrections and the geometry KS2 label.
- **No new guide, route or data source.** The parent journey, gates and learner-data access are unchanged.

### Test changes

| File | Change |
|---|---|
| `test/parent_guide_mapping_test.dart` (new) | 23 enabled checks: 7 contract/guard/content checks (also in gate-off builds), 11 real-content matcher cases, 5 workspace checks |
| `test/parent_support_test.dart` | Fixture lessons now use the real IDs (`lc3_ks3_linear_equations`, `lc1_ks3_ratio_foundations`). Fixture pack rows carry the guide-covered `subtopicId`. The geometry "active pair" expectation becomes a browse-only check (intended behaviour change) |
| `test/parent_support_screen_test.dart` | The real-persistence fixture picks `linear_equations_basic` questions, not just the algebra tag |
| `test/parent_journey_test.dart` | Per-guide personalised journeys run for the four mapped guides; geometry is covered as browse-only |

## Required verification (task 8)

| Requirement | Evidence |
|---|---|
| Normal Back | MI-PARENT-07 journey suite unchanged and passing. New workspace tests end with system Back to the overview or out of the workspace |
| Profile isolation | Inherited switching, A→B→A, non-synthetic and cross-profile tests pass |
| Read-only progress | Coordinates-evidence workspace test and the inherited real-persistence journey compare every stored preference before and after: byte-identical |
| 200% text | Geometry browse at 412×915 at 1× and 2×; corrected algebra journey at 320×640 at 1× and 2× (dark); inherited 200%, phone and tablet layout suites pass |

## Results (all on the source sealed before commit)

| Check | Result |
|---|---|
| `flutter analyze --no-pub` | **No issues found** |
| All `test/parent*_test.dart` (dev + pilot) | **235 passed**, 0 failed (213 − 2 replaced geometry personalised cases + 1 browse-only case + 23 new) |
| Compiled prod gates, opt-ins true | **15 passed**, feature refused; contract checks pass |
| Compiled UAT gates, opt-ins true | **15 passed** |
| Default-off build (journey + mapping files) | **9 passed** |
| Isolated lab compatibility (lab flag on) + journey + mapping | **69 passed**; seeded lab evidence (`lc1` ratio, KS3 ratio practice) still matches |
| Practice / Continue Learning / lesson-evidence regressions | **154 passed** |
| Full Flutter suite (`--concurrency=4`) | **6,060 passed, 8 existing skips, 0 failed** (MI-PARENT-07 6,053 + 7 gate-independent checks), 7 min 46 s |
| Source seal | All parent library and test hashes identical before and after the full run, and to the committed tree |

Commands are as in MI-PARENT-07, with `test/parent_guide_mapping_test.dart` added to the gate, default-off and lab runs. Logs are under the ignored `build/mi_parent08/`, with SHA-256 prefixes:

| Log | Prefix |
|---|---|
| full suite | `0c021bc4` |
| parent suite | `da7e4269` |
| prod gates | `b70aae64` |
| UAT gates | `643c4955` |
| default-off | `4c66e611` |
| lab | `18b7a55e` |
| practice | `62f2a2ef` |
| analyze | `6acd9ff8` |

Supporting audits: `pack_subtopics.txt`, `ratio_templates.txt`, `ks2_percent_items.txt` and `red_probe_baseline.txt`.

**Red evidence.** The baseline probe ran in the MI-PARENT-07 worktree through a temporary, deleted test file; that worktree was left clean. It showed both unsupported associations before the fix. During development, the corrected algebra activity at 320×640/200% exceeded the shared test helper's 14,400 px scroll budget. The test uses a longer ordinary-drag budget; the app was unchanged.

## Preservation

| Item | Result |
|---|---|
| Protected checkout | HEAD `5f49c50`, 24 dirty files, fingerprint `6ffe17451c970287`, unchanged |
| WIP backup `4f7d9f4` | Clean; blob parity **24/24** |
| MI-PARENT-07 worktree | `f14e490`, clean |
| MI-PARENT-06 Codex worktree | `52ecc0d`, clean, read only |
| PR #16 | Remote still `6cf6674`; product17 worktree untouched |

## Limitations

- **Educational.** Mappings and corrected wording are proposed engineering changes, pending educator review. Five review items are listed in the mapping document. Matching is at subtopic or lesson level, not objective level.
- **Content.** The KS2 percentage stems' `£` encoding defect is recorded for the content pipeline, not fixed. The pack is untouched.
- **Identity.** Local role and PIN still do not prove parental identity. Personalised support stays synthetic-profile only.
- **Host only.** No Pixel or Lenovo access, APK, installation, push, merge, PR #16 change, curriculum import, educator approval or production family activation.

## Verdict

**Host engineering acceptance: PASS.** All four findings have an evidenced resolution. ED-07-3 also has an explicit safety restriction. No unsupported personalised guide association remains. **Educational acceptance: NO-GO. Public release: NO-GO.**
