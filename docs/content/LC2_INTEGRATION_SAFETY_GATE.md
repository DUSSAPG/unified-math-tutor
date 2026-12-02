# LC-2 integration safety gate: KS3 Ratio lesson

**Status:** engineering integration work only. The KS3 Ratio lesson, its 62 assessment questions and its 15 reasoning structures stay `pending_educational_review`. No educational or linguistic approval was created. Educational acceptance and public release remain **NO-GO**.

Baseline: `feat/lc2rb-ratio-content` at `f1e7922`, integrating into `origin/feature/math-intelligence-v2` at `82bb687` (unchanged; the source is 8 commits ahead and 0 behind).

## 1. The integration blockers

The integration-readiness preflight found two pre-merge blockers:

1. **A stale translation-completeness test.** On the target, the Swiss production locales lack 26/27/27 template keys, and the release-gate test pinned that. The lesson adds 40 interface keys with no Swiss translation, making it 66/67/67, so merging would have turned the target's passing test red. The gate itself still blocked correctly; only the expected inventory was stale.
2. **Unrestricted visibility of unapproved content.** The lesson card appeared for every KS3 Ratio learner in every build, and the lesson routes opened for any lesson ID, with only a "pending review" note. The release gate checked translations but never educational approval, so once the Swiss translations were approved nothing would have stopped pending lesson content from shipping.

A third, smaller finding surfaced while fixing the first (section 6): a second pin in the same test (pending drafts 555/533/457) had been stale since LC-2R.C but was masked, because the count assertion before it failed first.

## 2. Changed files

| File | Change |
|---|---|
| `lib/services/lesson_availability_service.dart` | **New.** The central lesson-availability policy, its configuration and approval parsing, the content fingerprint, and the service the app uses. |
| `assets/config/lesson_availability.json` | **New.** Per-environment enablement: development and UAT enable the KS3 Ratio lesson with `allowPendingReview: true`; production enables nothing. |
| `assets/lessons/approvals.json` | **New.** The educational approval register. Empty: no lesson is approved. |
| `lib/screens/lessons/lesson_widgets.dart` | `LessonLoader` asks the policy before loading; a denied lesson shows the existing "not available" state (new key `lessonUnavailableNotice` on its text, for tests). |
| `lib/screens/topics/topic_learning_hub_screen.dart` | The Hub lists only lessons the policy allows. |
| `scripts/lesson_release_gate.py` | **New.** The production release check for lesson approval. |
| `scripts/release_build_gate.py` | Runs `lesson_release_gate.py --env prod` as a new step, `lesson-approval`, after the translation checks and before the pack validation; records its counts in the provenance record. |
| `scripts/test_release_build_gate.py` | 16 new tests (lesson gate, inventory, current state); expected step list; current-state pins corrected (section 6). |
| `docs/l10n_approvals/untranslated_inventory.json` | **New.** Versioned inventory of the untranslated keys (section 6). |
| `docs/l10n_approvals/README.md` | Lists the inventory; corrects the required-key counts to 556/534/458. |
| `RELEASE_CHECKLIST.md` | The wrapper's step list includes the lesson step. |
| `test/lesson_availability_policy_test.dart` | **New.** 49 policy tests. |
| `test/lesson_availability_routes_test.dart` | **New.** 7 route, deep-link and Hub tests on the real `appRouter`. |
| `test/support/lesson_test_utils.dart` | `preloadLesson()` also preloads the availability decision, outside the fake-async zone. |
| `test/lesson_practice_flow_widget_test.dart`, `test/lesson_recalculation_notice_widget_test.dart` | Harness only: they preload the lesson themselves, so their `setUpAll` now also preloads the availability decision (section 8). No assertion changed. |
| `docs/content/LC2_INTEGRATION_SAFETY_GATE.md` | This document. |

Not changed: lesson content, the question bank, the assessment pack, the structure registry, the evidence policy, learner records, ARB files and generated localisations, the router, `pubspec.yaml`, and the LC-2R.E review package. The content fingerprint is still `e9c87a2bdbd9d10a484c03b33c89b87ee1e4ae8960bc5ee2eac5a4cd63fd16e8`.

## 3. Environment and feature-flag semantics

**Build environment.** The lesson environment comes from the existing `--dart-define=ENV` (`lib/core/config/env.dart`):

| Build | Lesson environment |
|---|---|
| `ENV=prod` (the release wrapper always passes it) | production |
| `ENV=uat` | UAT |
| `ENV=dev` or no `ENV`, debug or profile | development |
| `ENV=dev` or no `ENV`, **release mode** | **production** |

The last row is deliberate: a release artefact built with plain `flutter build`, without the wrapper and without `ENV`, still cannot show pending lessons.

**Enablement** (`assets/config/lesson_availability.json`, schema `lesson-availability/v1`). Each environment has exactly two fields: `enabledLessons` (lesson IDs) and `allowPendingReview` (true or false, required).

| Rule | Effect |
|---|---|
| File missing | Every lesson disabled (`configMissing`). |
| Malformed: invalid JSON, wrong schema, no entry for the environment, unknown field, non-list or duplicate lesson IDs, missing or non-boolean `allowPendingReview` | Every lesson disabled (`configInvalid`). |
| Production with `allowPendingReview: true` | Every lesson disabled in the app; the release gate blocks. |
| Lesson not listed for the environment | Disabled (`notEnabled`). |
| Development or UAT, listed, `allowPendingReview: true` | Shown, still marked "pending review" (`enabledForReviewTesting`). |
| Listed, otherwise (always the case in production) | Shown only with a valid recorded approval (section 5). |

Current configuration: development and UAT show the KS3 Ratio lesson for review testing; **production shows no lesson**. Enabling a lesson for production is a configuration change, not an approval, and is blocked by the release gate until a valid approval exists.

The policy never throws: an unreadable configuration, approvals file or lesson asset denies.

## 4. Route protection

The policy (`decideLessonAvailability` in `lesson_availability_service.dart`) is applied at the two points every learner path goes through:

- **Topic Hub lesson cards:** the Hub asks `LessonAvailabilityService.availableLessonsFor`, so a disabled lesson has no card.
- **Lesson routes:** `/topics/hub/lesson/:lessonId`, `…/examples` and `…/practice` build `LessonScreen`, `LessonWorkedExamplesScreen` and `LessonPracticeScreen`. Each of those builds through `LessonLoader`, which asks the policy **before loading any lesson content**. A denied lesson shows the existing "This lesson is not available right now." state with a Back button. No content loads, no practice session starts, and no learner record is read or written.

Deep links go through the same go_router routes (the app has no separate link handler, and today declares no Android intent filter or iOS URL type for incoming links; if one is added later, it still lands on these routes), so a cold deep link, an in-app `go()` and a Back-stack restore are all checked. The test file also guards the structure: the three routes must build those three screens, each screen must build through `LessonLoader`, nothing else in `lib/` loads lesson content directly, and only the Hub opens a lesson route.

**Topic Drill and the other Hub activities are unaffected.** They do not use the lesson policy, and the production Hub test confirms Topic Drill, Quick Start and Ratio Foundations still appear.

**Learner data.** Disabling a lesson hides it and changes no data. Existing lesson evidence (`lesson_evidence_v1_<scope>`) is neither read nor deleted, so it reappears unchanged if the lesson is enabled again. The route tests check that every stored preference is identical before and after a denied visit.

## 5. Educational approval requirements

A lesson that requires approval (always in production) is shown only if `assets/lessons/approvals.json` (schema `lesson-educational-approvals/v1`) holds a valid, **active** record for **exactly** its current content:

| Field | Requirement |
|---|---|
| `recordId`, `lessonId` | Non-empty; `lessonId` names the lesson. |
| `assessmentPackId`, `lessonContentVersion`, `packContentVersion`, `registryVersion` | Equal to the current lesson, pack and structure-registry versions. |
| `contentHash` | Equal to the current content fingerprint: SHA-256 of the canonical JSON of the lesson, pack and registry structure and en-GB text, the same definition as the LC-2R.E manifest `contentHash`. **Any content edit after review invalidates the approval.** |
| `textLocale` | The lesson's only text locale (`en-GB`). A lesson that gains another text locale needs a new approval scheme. |
| `scope` | Includes every learner-facing scope: `lesson`, `worked_examples`, `assessment` and (while the lesson uses the legacy practice questions) `legacy_practice`. |
| `outcome` | `approved`. "Revise", "reject" or "pending" do not approve. |
| `status` | `active`. A `withdrawn` record for the same content hash overrides any active one. |
| `reviewer.name`, `reviewer.role`, `reviewDate`, `acknowledgement`, `reviewRecord` | Present. `reviewDate` is a valid ISO date. The release gate also requires the date not to be in the future, and `reviewRecord` to be a file inside the repository (the completed review form). |

Any malformed record for the lesson blocks, even beside a valid one. **The content's own `reviewStatus` field is never accepted as proof:** setting it to `approved` without a record still denies (tested in the app and in the release gate).

A record may be added only from a real review by an authorised educator: a completed copy of `docs/content/review/LC2RE_REVIEW_FORM.md` signed against the content hash. Approving the legacy practice scope also needs the C-6 rights question resolved, which an educational review does not cover.

## 6. Translation inventory reconciliation

`docs/l10n_approvals/untranslated_inventory.json` (schema `l10n-untranslated-inventory/v1`, `inventoryVersion` 1) lists exactly which template keys each Swiss production locale lacks:

| Locale | Missing | Of which: already missing on the target | LC-1/LC-2 lesson interface keys |
|---|---|---|---|
| de_CH | 66 | 26 | 40 |
| fr_CH | 67 | 27 | 40 |
| it_CH | 67 | 27 | 40 |

The current-state release-gate test now:
- checks the inventory key-for-key against the ARB files, using the completeness check's own logic, so any added or removed key is noticed;
- checks that a production build is still blocked at the completeness step, with exactly the inventory's counts;
- checks that no gate script reads the inventory. It is a test baseline, **not an allowance**: the completeness check and release gate still block while any key is missing, and nothing treats the English fallback as complete.

**Second stale pin.** Once the first assertion passed, the next one failed: the test pinned 555/533/457 pending Swiss drafts (1,545), but the repository has **556/534/458 (1,548)**. LC-2R.C added one key per locale (`lessonTypedUnitNotAccepted`) to `required_keys.json`, and the Swiss approval-gate test already expected 556/534/458. The release-gate pin and `docs/l10n_approvals/README.md` were never updated, which went unnoticed because the earlier assertion failed first. Both now say 556/534/458. No release threshold, review marker or required key changed, and no approval was added: 0 translations are approved.

## 7. Release-gate outcomes

The production release wrapper (`build_release.ps1` → `release_build_gate.py`) keeps every existing step, unchanged and in order, and has no new option. The new `lesson-approval` step runs after the translation steps:

| State | Outcome |
|---|---|
| **Repository today** | Blocked at `completeness-and-approval` (66/67/67 untranslated, 1,548 pending, 0 approved), before the lesson step. Run on its own, the lesson gate passes: 0 lessons enabled for production, 0 approved. |
| No lesson enabled, translations complete and approved | Lesson step passes; packs and build continue. |
| Lesson enabled, no approval (or empty register) | Blocked at `lesson-approval`. |
| Lesson enabled, approval withdrawn, pending, "revise", old versions, wrong fingerprint, content edited after approval, wrong locale, incomplete scope, missing reviewer, future date, missing or outside review record, malformed register | Blocked at `lesson-approval`. |
| `reviewStatus: approved` in the content, no record | Blocked at `lesson-approval`. |
| Lesson enabled with a valid synthetic approval (test fixture only) | Builds. |
| Lesson approved, but a translation still pending | Blocked at `completeness-and-approval`: an approved lesson never lets a translation through. |
| Lesson configuration missing or malformed, or production allowing pending review | Blocked at `lesson-approval`. |

The provenance record gains `{"enabled": n, "approved": n}` for the lesson step.

## 8. Test results

| Check | Result |
|---|---|
| Lesson-availability policy tests (`test/lesson_availability_policy_test.dart`) | 49 passed |
| Route, deep-link and Hub tests on the real `appRouter` (`test/lesson_availability_routes_test.dart`) | 7 passed |
| Mutation check: Hub filter and `LessonLoader` check removed temporarily | All 6 production tests in the route file failed as they should; the development test still passed. Code restored and re-verified. |
| Release-gate tests (`scripts/test_release_build_gate.py`) | **42 passed** (26 before, 16 new); the previously failing current-state pin now passes |
| Swiss approval-gate tests (`scripts/test_l10n_approval_gate.py`) | 22 passed (pending 556/534/458, unchanged) |
| `py scripts\lesson_release_gate.py --env prod` on the repository | PASS: 0 lessons enabled for production, 0 approved |
| `flutter analyze` | No issues found |
| Full selected Flutter suite (285 files; the documented hanging `practice_screen_continue_learning_resume_test.dart` excluded) | **3,682 passed, 0 failed** (4 batches: 888 + 895 + 1,061 + 838). That is 3,626 at LC-2R.D plus the 56 new tests. Lesson and assessment suites are included. |
| Educator package (`py -3 docs/content/review/verify_lc2re_pack.py`) | PASS, 1,762 checks; content hash unchanged |

The first full run had 7 failures, all in `lesson_practice_flow_widget_test.dart` and `lesson_recalculation_notice_widget_test.dart`. Cause: these two files preload the lesson themselves rather than through `preloadLesson()`, so the new availability lookup first ran inside a widget test's fake-async zone, where a first `rootBundle` asset load never completes (the known harness hazard). Their `setUpAll` now also preloads the decision. No assertion was changed, and the batch then passed in full.

## 9. Remaining educational-review requirements

Unchanged by this work:
- an authorised educator's review on the LC-2R.E form, signed against content hash `e9c87a2b…16e8`, followed by an approval record as in section 5;
- the open educator decisions in the review form, including the proposed fourth simplify structure and the explanation-only version rule;
- the rights to the 10 legacy practice questions (C-6), needed for the `legacy_practice` scope;
- only then enabling the lesson for production, which is a separate, reviewed configuration change.

## 10. Remaining Pixel, TalkBack and localisation gates

- **Pixel:** the lesson journey (Hub → Learn → Worked examples → Practice → Results → Back) on a development or UAT build, a production-environment build showing no lesson card and the "not available" state on a direct route, cold start, and the Swiss locales falling back to English. Use `flutter run` with adb input, never `flutter test -d`, which wipes the app's data on the device.
- **TalkBack:** speech acceptance of the lesson screens and of the "not available" state.
- **Localisation:** 66/67/67 template keys untranslated (including the 40 lesson interface keys), and 1,548 Swiss drafts pending linguistic review with 0 approved. Production release stays blocked at the completeness and approval step until a linguist reviews them.
