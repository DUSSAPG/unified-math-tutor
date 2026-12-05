# GCSE-F1E — Final Integration Acceptance Report

| | |
|---|---|
| Date | 2026-12-05 |
| Candidate branch | `integration/gcse-f1d-candidate` (local only) |
| Input | validated code `938966f`, F1D report `d5458d4` |
| F1E acceptance fix | `a46d20e` fix(lessons): restore supporting-objective external-evidence guard |
| Final validated tree | `a46d20e` |
| Device | the physical Pixel 6a (serial not recorded), Android 16 / SDK 36 |
| **Recommendation** | **Shared-branch merge: NOT YET RECOMMENDED (see §7).** Engineering acceptance only. Educational acceptance: NO-GO. Public release: NO-GO. |

Nothing was pushed, merged into a shared branch or deployed. No production lesson was enabled. No content, approval, signature, curriculum mapping or WSL-lab change was made. The protected checkout was not touched.

## Preflight

| Check | Result |
|---|---|
| Candidate | `d5458d4` on `938966f` (tree `d2b0774a…`); ancestry as in the F1D report (merges `fe21144`, `138a3d8`, `8e8b018`, `b8c72bb` on `cfa385c`) |
| 3,923-test baseline | Confirmed by F1D; re-run in F1E after the fix: 3,926 (+3 new tests) |
| Protected checkout | HEAD `5f49c50`, 24 pending changes, fingerprint `6ffe17451c970287`, unchanged before and after |
| Pixel 6a | Connected. Another session was driving it at the start (an aviation UAT issuing swipes, UI dumps and screenshots every 1–2 s). F1E stopped all device input until the owner confirmed it was free. |
| Prior F1E results | None |
| Branches and worktrees | All preserved; none reset, rebased or rewritten |

## 1. Reviewed conflict decisions

### Conflict #22 — supporting objectives and bank practice: **FAIL → fixed (`a46d20e`), now PASS**

| Question | Finding |
|---|---|
| Supporting objectives cannot become bank-practice targets | Correct. `Lesson.bind` rejects practice whose `objectiveId` is a supporting objective (LC-4.1 rule, kept in F1D). Tested by `lesson_lc41_coordinates_content_test` ("bank practice may not target a supporting objective"). |
| Legitimate primary practice remains accessible | Correct. Ratio's practice targets `ks3_ratio.share`, an assessed objective (Ratio objectives have no role, so all are assessed). On device the Ratio lesson shows **Practise** and **Worked examples**, and the Hub card says "Explanations, worked examples and practice". |
| Evidence integrity and current Ratio behaviour | Unchanged. Ratio content hash `e9c87a2b…` is identical; all Ratio tests pass (286). |
| Matches the architectural contracts | The rule matches LC-3.1 D-3 ("taught, never assessed on its own") and LC-4.1's contract ("Bank practice targeting a supporting objective fails to bind. An assessment item **or external-evidence entry** targeting a supporting objective fails to bind"). |
| **Defect found** | **The external-evidence half of that contract was lost in the merge.** LC-4.1 (`ae36c68`) rejected `externalEvidence` mapped to a supporting objective. The F1C/F1D resolution kept LC-3.1's whole `lesson_assessment.dart`, which silently dropped this check: it was outside the conflict hunks, and no test covered it. The F1D audit read only the conflict hunks. A line-level search of all 34 conflicted files for LC-4.1 additions missing from the candidate found this as the only lost behaviour. Everything else was alternative wording, LC-4.1's copy of shared code, LC-4.1-only counts, or the Swiss drafts already routed to review. |
| Fix `a46d20e` | Restores LC-4.1's check unchanged. New `test/lesson_supporting_external_evidence_test.dart` (3 tests): the mapping test fails without the check and passes with it; both controls pass. No committed lesson is affected (Ratio maps external evidence only to an assessed objective; Algebra and Coordinates have no pack). Content hashes unchanged. No educational meaning changed. |

### Conflict #25 — Learn-screen layout (LC-3.1 selected): **PASS (accessibility tree and visual); TalkBack speech NOT TESTED**

| Question | Finding (Pixel 6a, isolated UAT app) |
|---|---|
| LC-3.1 layout on the device | Algebra and Coordinates Learn screens: the objectives card lists each objective as a bullet. The supporting objective has its note directly beneath, in smaller secondary-colour text. The teaching-only note is a boxed info panel inside the objectives card. Practise is absent; Worked examples is present. |
| Objective and supporting idea distinguishable | Yes, visually: different size and colour, directly under its own objective. In the accessibility tree they form **one node**, in order: "I can undo an operation, and undo two operations in the right order. / Supporting idea: taught here, not assessed on its own." (Algebra), and the same pattern for `grid_basics` in Coordinates. The note is never separated from its objective or read alone. |
| Reading order and semantic labels | Accessibility-tree order on both lessons: title → draft-review note → (Lesson completed) → summary → "You will learn to" → objectives in order (supporting one merged with its note) → no-questions note → "Before you start" → sections → studio-link text and button → Worked examples. Lesson headings use `Semantics(header: true)` (`LessonHeading`); this comes from the code and was not observed in TalkBack. |
| Optional practice works | Yes. Teaching-only lessons have no Practise button, and Worked examples ends with **Finish lesson**, which returns to Learn. A cold deep link to `/…/lc3_ks3_linear_equations/practice` shows the no-questions message with **Back to lesson** and records nothing. Ratio keeps **Finish lesson and practise**. |
| Compared with LC-4.1's intended behaviour | LC-4.1 put the note in a separate, unmerged `Text` (italic). A screen reader could then reach the note on its own, without its objective. LC-3.1's merged node meets LC-4.1's own TalkBack expectation better ("the supporting-idea line is heard after the grid-basics objective"). The no-questions note sits inside the objectives card instead of a separate card. Same text and key; this is a visual-placement difference only. |
| Large text, dark, landscape | 200% text, dark and light, portrait and landscape: wraps cleanly, no clipping, note still distinct. See §2. |

**Not proven:** the order TalkBack actually announces. F1E could not drive TalkBack; see §2.

## 2. Device and TalkBack observations

**App identity:** an isolated UAT app (§3), built with `ENV=uat` (lessons enabled for review testing), started with fresh data, and onboarded as a KS3 learner in English (UK). Screenshots are in the session scratchpad (`f1e/*.png`); they are not committed.

| Area | Result | Observation |
|---|---|---|
| Ratio Learn | PASS | Draft-review note, summary, 4 objectives, Before you start, sections, Key point, Worked examples, Practise |
| Ratio Worked examples | PASS | Problem → numbered steps with working → answer; ends with "Finish lesson and practise" |
| Algebra teaching-only lesson | PASS | Hub card "(no questions yet)"; supporting note; no-questions note; no Practise; Algebra Balance link opens the activity and Back returns; Finish lesson returns to Learn; "Lesson completed" note shown afterwards |
| Algebra spoken maths | PASS (accessibility tree) | e.g. the visible "17 + □ = 12 + 9" is exposed as "17 plus box equals 12 plus 9"; each step's working has its spoken form |
| Coordinates teaching-only lesson | **FAIL (D-1)** | Learn, objectives, supporting note, no-questions note, Worked examples (spoken "A dash at negative 5, negative 1…") and Finish lesson all PASS. **"Open activity" (Pitch Coordinates) opens a "Page Not Found" screen: `GoException: no routes for location: /math-studio/applied-maths-studio/pitch-coordinates`.** System Back recovers to the lesson. |
| Topic Hub discovery and navigation | PASS | KS3 Ratio, KS3 Algebra and KS3 Geometry & Measures each show exactly one lesson card with the correct subtitle |
| Direct-link rejection | PASS | Cold start with route `/topics/hub/lesson/gcse_counting_unknown` → "This lesson is not available right now." The teaching-only practice route → no-questions message plus Back to lesson. Neither writes a record. |
| Home and resume | PASS | Home → Topics tab returns to the open lesson. Force-stop and relaunch → Home with no onboarding (state persisted). Home has no lesson "continue" card; this is existing design, not a regression. |
| Dark and light themes | PASS | Both on Algebra and Coordinates; text and notes legible |
| Large text 200% (`font_scale 2.0`) | PASS | Portrait and landscape, dark and light; no clipping. Observations: in landscape the content area is about 540 px high but scrolls; bottom-nav labels hide (existing behaviour above 1.3×); **in landscape at 200% the equation "17 + □ = 12 + 9" wraps mid-expression** ("12 +" / "9"). Readable, but a maths-layout refinement for LC-3.1 (observation O-1). |
| Portrait and landscape | PASS | — |
| System Back and in-app Back | PASS | System Back: Worked examples → Learn (scroll kept). In-app Back: Learn → Hub. **Observation O-2:** after a *cold deep link* to a lesson, System Back from Learn lands on a generic "General Practice" Topic Hub rather than the topic list. This is existing deep-link stack behaviour; normal in-app navigation is unaffected. |
| No unintended learner-record changes | PASS | The isolated app's store holds only `lesson_viewed` (Ratio, Algebra ×2, Coordinates) and `lesson_completed` (Algebra, Coordinates). No answers, objective evidence or policy records. Rejected deep links and the activity link wrote nothing. |

**TalkBack:** TalkBack was enabled through secure settings and was observed running; its first focus was on "Topics". **Injected swipe gestures did not move TalkBack focus.** This matches earlier sessions: TalkBack ignores injected input once settled, and keyboard or hover injection does not work. The "Display speech output" captions were not active. The TalkBack items therefore are:

| TalkBack item | Status |
|---|---|
| Objective and supporting-idea reading order | **NOT TESTED** in TalkBack. The accessibility tree shows one merged node in the correct order. |
| Heading navigation | **NOT TESTED.** `header: true` is present in code. |
| Button announcements | **NOT TESTED.** Buttons are clickable nodes with visible labels in the tree. |
| Worked-example reading sequence | **NOT TESTED.** Tree order: problem (spoken form) → steps (spoken working) → answer. |
| Screen transitions | **NOT TESTED** |
| Focus order after Back and resume | **NOT TESTED** |
| No inaccessible controls or clipped content | Visual and tree: none found. TalkBack: **NOT TESTED.** |

A person holding the device needs to do a short manual TalkBack pass (about 10 minutes) on the three Learn screens and two Worked-examples screens. The isolated app is left installed for this.

## 3. APK package identity and signing evidence

| Item | Value |
|---|---|
| Normal app on the device | `com.quantumlab.mathtutor.gb` 1.0.0, debug-signed, installed 2026-10-11, updated 2026-11-28 23:05, holding real data |
| Project configuration | no product flavours; `applicationId` `com.quantumlab.mathtutor.gb`; release signing from `key.properties` (not used) |
| F1E build | `flutter build apk --debug --dart-define=ENV=uat` from `a46d20e`, with a **temporary, uncommitted** debug `applicationIdSuffix ".f1euat"` and `versionNameSuffix "-f1e"`. Reverted right after the build (`android/app/build.gradle.kts` is clean in git). |
| APK badging (`aapt`) | `package: name='com.quantumlab.mathtutor.gb.f1euat' versionCode='1' versionName='1.0.0-f1e'`, label "Math Intelligence" |
| Signing (`apksigner`) | `CN=Android Debug, O=Android, C=US`; SHA-256 `e9fbc282…a84130763`; APK Signature Scheme v2. Debug key, not a release key. |
| Install | `adb install` of a **new** package (no `-r`, no replacement): "Success" |

## 4. Test results (final tree `a46d20e`, after every change)

| Check | Result |
|---|---|
| `flutter analyze` | No issues found |
| Full Flutter suite | **3,926 pass / 0 fail**, exit 0 (3,923 + 3 new) |
| Focused after the fix: all `test/lesson_*`, `ratio_foundations*` and the new test | 609 / 0 |
| Python | release gate 43 OK; l10n approval 22 OK (566/544/468); capabilities integration 3 OK; legacy policy 4 OK; other scripts 13 OK |
| Production gate | PASS: **0 lessons enabled**, 0 approvals |
| Content hashes | Ratio `e9c87a2b…`, Algebra `c0fe3373…`, Coordinates `6404b998…`, all unchanged |
| Capability gating and evidence versions | Included in the full suite (capability, routes, evidence-contract, policy-seen and legacy-policy tests) |

**Test-harness gap (D-2):** `pumpUntil` in `test/support/topic_learning_hub_test_utils.dart` returns silently after 600 iterations; it never fails. This is why `lesson_lc41_coordinates_journey_test` passes even though Pitch Coordinates never opens: it then taps the error page's Back button and finds the Learn screen again. Other tests that use `pumpUntilFound` without a later assertion may be vacuous in the same way. Not changed in F1E.

## 5. Preservation of device and learner data

| Item | Before | After |
|---|---|---|
| `com.quantumlab.mathtutor.gb` | 1.0.0, updated 2026-11-28 23:05; prefs written 2026-11-28 23:21 | identical. Never launched, installed over or cleared; its process (running 6 days) untouched. |
| Other installed apps | — | none installed, removed or updated |
| `font_scale` / auto-rotate / `user_rotation` / night mode | 1.0 / 1 / 0 / no | 1.0 / 1 / 0 / no |
| Accessibility services | none, `accessibility_enabled` 0 | none, 0 (TalkBack enabled temporarily, then removed) |
| Foreground app | the other session's aviation app | brought back to the foreground |
| Temporary files | — | `/sdcard/f1e_ui.xml` deleted |
| `flutter test integration_test -d <device>` | — | never run (it wipes app data) |
| Left on the device | — | `com.quantumlab.mathtutor.gb.f1euat` (isolated F1E app) for the manual TalkBack pass. Remove with `adb uninstall com.quantumlab.mathtutor.gb.f1euat`. |

## 6. Remaining defects and educational decisions

| ID | Severity | Item | Origin | Proposed handling (not done) |
|---|---|---|---|---|
| **D-1** | **High (broken link)** | Coordinates "Open activity" link uses `/math-studio/applied-maths-studio/pitch-coordinates`; the real route is `/math-studio/interactive-labs/applied-maths-studio/pitch-coordinates` (`pitchCoordinatesPath`). | Already in LC-4.1 `ae36c68`, not caused by the merge | Correct the route in `lc4_ks3_coordinates_translation.json`. **This changes the Coordinates content hash `6404b998…`**, so it needs the owner's agreement and a recorded new hash (LC-4.1 has no educator sign-off yet). The alternative, a router alias, keeps the hash but leaves wrong content. A decision is needed. |
| **D-2** | Medium (test reliability) | `pumpUntil` never fails on timeout, so `pumpUntilFound` assertions can pass vacuously | Existing test harness | Make it fail on timeout (or add explicit `expect`s), then re-run the suite to find hidden failures. A route-validity test for every lesson `studioLinks.route` would also catch D-1. |
| O-1 | Low | At 200% in landscape, inline maths wraps mid-expression | LC-3.1 layout | Consider no-break maths runs; educator and design decision |
| O-2 | Low | After a cold deep link, System Back from Learn reaches a generic "General Practice" Hub | Existing deep-link stack | Optional |
| TB | — | TalkBack items in §2 | — | Manual pass by a person |
| L10N | — | The 6 Swiss alternatives (F1D §6) | — | Still **PENDING LINGUISTIC REVIEW**: all 12 Swiss lesson strings are still marked pending, no approval records exist, and no l10n file changed in F1E. Swiss screens were not checked on the device in F1E, so no truncation observation either way. |
| EDU | — | Educator reviews for Ratio (LC-2R.E), Algebra (LC-3.1/3.2 D-3/D-4/D-12) and Coordinates (LC-4.1); owner sign-offs | — | Unchanged, all blank |

## 7. Shared-branch merge recommendation

| Gate | Decision |
|---|---|
| Conflict #22 | PASS after `a46d20e` |
| Conflict #25 | PASS (visual and accessibility tree); TalkBack NOT TESTED |
| Host validation | PASS (3,926/0, analyze clean, gates green, hashes unchanged, 0 production lessons) |
| Device acceptance | PASS except **D-1** (Coordinates activity link broken) and TalkBack NOT TESTED |
| **Shared-branch merge** | **NOT YET RECOMMENDED.** Merge once (1) D-1 is fixed under an owner-approved decision on the Coordinates content hash; (2) a manual TalkBack pass is recorded; and preferably (3) D-2 is hardened so this class of defect is caught on the host. D-1 exists only in dev/UAT builds (production enables no lesson), so the owner may instead choose to merge with D-1 tracked. That is the owner's call, not an engineering acceptance. |
| Educational acceptance | NO-GO |
| Public release | NO-GO |
