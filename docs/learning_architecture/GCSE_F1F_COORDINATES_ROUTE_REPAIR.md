# GCSE-F1F — Coordinates Route Repair and Acceptance Preparation

| | |
|---|---|
| Branch | `fix/gcse-f1f-coordinates-route` (local only, not pushed, not merged) |
| Base | `e7ce034` (F1E report) on top of `a46d20e` on `integration/gcse-f1d-candidate` |
| Scope | D-1 route repair, D-2 test-helper hardening, worked-example wrapping at 200%, cold-deep-link Back analysis |
| Not in scope | GCSE question generation, new lessons, educational-policy changes, policy-v4 activation, owner-signature changes, Swiss translation approval, learner-record migration, public release |

**Engineering merge: NO-GO pending acceptance. Educational acceptance: NO-GO. Public release: NO-GO.**

## 1. Preflight

- The candidate branch HEAD was `e7ce034`, whose parent is `a46d20e`; ancestry was verified rather than assumed.
- All work was done in a separate worktree, `unified_math_tutor_gcse_f1f`, on a new branch.
- The protected checkout, the shared feature branch and the WSL lab were not touched.

## 2. D-1: Coordinates "Open activity" route

| | Route |
|---|---|
| Original (LC-4.1 `ae36c68`) | `/math-studio/applied-maths-studio/pitch-coordinates`, which matches no route: `GoException: no routes for location`, shown as "Page Not Found" on the Pixel in F1E |
| Corrected | `/math-studio/interactive-labs/applied-maths-studio/pitch-coordinates` |
| Registration | `pitchCoordinatesPath` in `lib/screens/labs/applied_maths_studio_hub_screen.dart:23` (`appliedMathsStudioPath` + `/pitch-coordinates`). It is nested in `lib/app/router.dart` under `interactive-labs` → `applied-maths-studio` (line 584), and the Applied Maths Studio hub pushes the same constant (line 139). |

**What was fixed and how:**
- The only change is the `route` string of studio link `pitch_coordinates` in `assets/lessons/lc4_ks3_coordinates_translation.json`.
- No router alias was added; the router is unchanged.
- Questions, teaching text, objectives, evidence rules and the en-GB text asset (`60c383e2…250b6f`, byte-identical) are unchanged.

### Hashes

| | Before | After |
|---|---|---|
| Structure file SHA-256 | `a2b16636…737a28` | `6e1c1dd77f2d0a22ac89cde3f9fc5dc9eee46b5e4eb4617400398e715abf4759` |
| Lesson `contentHash` (`scripts/lesson_release_gate.py identity`) | `6404b998f83cd30d…55626e4a5e0e016` | `b34334030f090ee0363c48d547a139fe100db501b2a0f147aeca9e3b1982195e` |
| Ratio `lc1_ks3_ratio_foundations` | `e9c87a2b…` | unchanged |
| Algebra `lc3_ks3_linear_equations` | `c0fe3373…` | unchanged |

### Manifest and integrity changes

- **No integrity manifest pins the Coordinates hash.**
  - `assets/lessons/approvals.json` holds no approvals.
  - The `LC2RE_MANIFEST.json` review pack covers Ratio only; its verifier still reports PASS (1,762 checks).
  - `lesson_availability.json` lists lesson IDs, not hashes.
  - No hashes needed rewriting.
- **Updated:** `docs/content/LC41_COORDINATES_LEARNING_FOUNDATION.md` now gives the corrected route, plus an F1F correction note recording both hashes.
- **Kept as historical provenance (deliberately not edited):**
  - `LC40_COORDINATES_FOOTBALL_PITCH_BLUEPRINT.md` (lines 28 and 412: the blueprint's original wrong route);
  - `GCSE_F1D_INTEGRATION_HARDENING_REPORT.md` (old hash);
  - `GCSE_F1E_FINAL_ACCEPTANCE_REPORT.md` (old hash, D-1 finding).
- **Consequence:** LC-4.1 has no educator sign-off, so no approval is invalidated. Any future educator review of the Coordinates lesson must be done against `b3433403…`.

### Regression tests

- **`test/lesson_studio_link_routes_test.dart` (new):** for every lesson in `assets/lessons/index.json`, each studio link is resolved by the real `appRouter.configuration.findMatch`, the same resolution `context.push(link.route)` performs.
  - It must not be an error, and the matched path must equal the link.
  - It also asserts that at least 4 links are checked.
  - A control asserts that the old LC-4.1 route still fails to match.
- **Negative control:** with the original asset restored, the test fails with `pitch_coordinates → /math-studio/applied-maths-studio/pitch-coordinates: GoException: no routes for location`. With the fix it passes.
- **`test/lesson_lc41_coordinates_content_test.dart`:** now imports `pitchCoordinatesPath` from the app instead of copying the string.
  - The copied string is what let LC-4.1's wrong route pass its own test.
- **`lesson_lc41_coordinates_journey_test` "Hub → Learn → Pitch → Worked examples → Finish → back":** opens the link by tapping "Open activity" and waits for `PitchCoordinatesScreen`. It passes after D-1 and fails without it (see §3).

## 3. D-2: `pumpUntil` never failed

- **Defect:** `pumpUntil` in `test/support/topic_learning_hub_test_utils.dart` polled up to 600 times and then returned silently. A screen that never appeared therefore let the test go on, and later `findsNothing`-style expectations could still pass.
- **Fix:** after the last poll, if the condition still does not hold, it calls `fail('pumpUntil timed out after N polls (~S s) waiting for <reason>.')`.
  - `pumpUntilFound` and `pumpUntilGone` (`test/support/lesson_test_utils.dart`) pass a reason built from `finder.describeMatch`, so the failure names the missing widget.
  - `pumpUntilLoaded` names the loading spinner.
- **Unchanged:** no sleeps added, poll interval and limit unchanged, no global timeout change, no expectation weakened.

| Run | Result |
|---|---|
| F1E (old helper, broken route) | Full suite all green; the LC-4.1 Pitch journey "passed" although the Pitch screen never opened |
| F1F helper, broken route (before D-1) | Full suite 3,925 pass / **1 fail**: only the LC-4.1 journey above, `pumpUntil timed out … waiting for a match for … PitchCoordinatesScreen`. No other test had been hiding a timeout. |
| F1F helper + D-1 | That journey passes; full suite 3,937 / 0 |

## 4. Accessibility: worked examples at 200% text in landscape

- **Finding (F1E):** at 2.0× text in landscape, worked-example maths could wrap inside an expression, for example `17 + □ = 12 +` / `9`.
- **Fix:** a new display-only helper, `lib/screens/lessons/lesson_math_text.dart`.
  - `keepMathTogether` replaces ordinary spaces with no-break spaces so that:
    - a binary operator (`+ − × ÷`) stays joined to both operands;
    - `=` stays joined to its left side;
    - a coordinate pair `(−4, 3)` stays whole.
  - A line may still break after `=`, the conventional break point, and prose wraps as before.
  - Only spaces change. Content assets are not modified, and mathematical content is unchanged.
- **Semantics:** `LessonMathText` shows the display form but sets `semanticsLabel` to the original string.
  - Screen readers hear exactly what they heard before.
  - The existing `problemSpoken`, `workingSpoken` and `answerSpoken` wrappers still take precedence.
  - Reading order is unchanged.
- **Applied to:** problem, step explanation, step working and answer in `lesson_worked_examples_screen.dart`. Styles and keys are unchanged.
- **Tests (`test/lesson_math_text_test.dart`):**
  - string cases;
  - every committed worked-example string in Ratio, Algebra and Coordinates differs only in spaces;
  - TextPainter layout at 2.0× for widths 240–700 px never starts or ends a line on an operator;
  - a control showing the raw text does break badly;
  - the semantics label equals the original.
  - The existing 2.0× portrait and landscape layout tests for Coordinates, and the spoken-maths tests for Algebra and Coordinates, still pass.
- **Follow-up, not done:** Learn-screen section bodies still use plain `Text`. They contain less inline maths, and several tests find them by literal text. Recommended as a separate, small change.
- **Not yet confirmed on device:** the wrapping must be checked on the Pixel at 200% landscape, with TalkBack, during acceptance.

## 5. Cold-deep-link Back stack (documented, not changed)

| | Stack after a cold link to `/topics/hub/lesson/lc4_ks3_coordinates_translation` | Back from the lesson |
|---|---|---|
| Expected | Topics → Geometry & Measures Hub → lesson | Geometry & Measures Hub |
| Actual | Topics → Hub with no `extra` → lesson | A Hub titled **"General Practice"** |

- **Cause:** the `hub` route builder (`lib/app/router.dart:683–690`) takes `topicId` from `state.extra` and falls back to `'mixed_review'`. A cold link carries no `extra`.
- **Normal flow is unaffected:** in normal use the lesson is pushed from a Hub that already has its topic.
- **Impact: low.**
  - Production Android declares no deep-link intent filter.
  - Production denies cold lesson routes (journey tests "production: cold deep link … is denied").
  - So this arises only from development or UAT `route` launches.
- **Proposed narrow repair (needs approval, not implemented):** when the Hub is built as the parent of `lesson/:lessonId` without `extra`, take `topicId` from the lesson index row (`assets/lessons/index.json`), or from an explicit `?topic=` query parameter on the Hub.
  - This changes no navigation policy; it only gives the fallback the right topic.
  - Per the brief, no new navigation policy was introduced.

## 6. Verification (worktree, after all changes)

| Check | Result |
|---|---|
| Studio-link route test (all lessons) + negative control | PASS; control FAILS as designed against the original asset |
| Coordinates content + journey (incl. real Pitch route, 2.0× portrait and landscape, production denials) | PASS |
| Ratio and Algebra journeys, lesson navigation, worked examples | PASS |
| `lesson_math_text_test` | PASS |
| Helper failure case (broken route + new helper) | FAILS with a named diagnostic (see §3) |
| Full Flutter suite | **3,937 passed, 0 failed** |
| `flutter analyze` | No issues found |
| Python, `scripts/`: |
| — `test_release_build_gate` | 43 OK |
| — `test_l10n_approval_gate` | 22 OK |
| — `test_lesson_capabilities_integration` | 3 OK |
| — `test_lesson_capabilities_legacy_policy` | 4 OK |
| — `test_autofill_ch_translation_csv` | 3 OK |
| — `test_generate_ks5_premium` | 3 OK |
| — `test_split_ch_translation_template` | 3 OK |
| — `test_translate_ch_packs` | 4 OK |
| `py -3 scripts/lesson_release_gate.py --env prod` | PASS: **0 lessons enabled for production**, 0 approvals |
| `docs/content/review/verify_lc2re_pack.py` | PASS (1,762 checks) |
| Content hashes | Ratio `e9c87a2b…` and Algebra `c0fe3373…` unchanged; Coordinates `b3433403…` (intended) |

Capability and evidence-version tests run as part of the full suite.

## 7. Remaining acceptance requirements

1. **Rebuild the isolated UAT app from this branch before the device pass.** The `.f1euat` build on the Pixel was made from `a46d20e` and still has the broken route.
2. **Physical TalkBack pass on the Pixel 6a,** which adb cannot drive:
   - Coordinates "Open activity" opens Pitch Coordinates, and Back returns to the lesson;
   - worked examples at 200% in portrait and landscape: no break inside an expression, nothing clipped;
   - spoken maths is announced unchanged.
3. Owner decision on the §5 Hub-topic fallback.
4. Educator review of the Coordinates lesson against content hash `b3433403…`.
5. Learn-screen maths wrapping follow-up (§4).
6. The engineering merge stays NO-GO until items 1 and 2 pass. Educational acceptance and public release stay NO-GO.
