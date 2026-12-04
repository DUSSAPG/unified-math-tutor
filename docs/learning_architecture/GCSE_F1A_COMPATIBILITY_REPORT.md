# GCSE-F1A — Answer-Format Compatibility Safeguards

Status: **defensive safeguards only.** No educational decision.
Production integration, educational acceptance and public release: **NO-GO**.

Baselines:

| Baseline | Value |
|---|---|
| Worktree base | `cfa385c` (merged LC-2 integration safety gate) |
| Protected checkout | `5f49c50`, 24 pending changes, fingerprint `6ffe17451c970287` (unchanged, re-verified after commit) |
| GCSE-F0 prototype | `2f10806` (separate branch, test-only) |
| WSL lab contract | `464dca3` (MI-P3C.3, CG-1..CG-4 defined there) |

Authorised scope: implement CG-1 and CG-2; audit CG-3 and CG-4.

What this sprint did **not** do:

- No GCSE questions or lessons.
- No new answer widgets.
- No fraction or unordered-list production validator.
- No evidence policy 4.
- No educator approvals.
- No curriculum-registry, WSL governance or owner-signature changes.

`fraction` and `unordered_list` appear only in tests, as examples of formats this build does **not** support.

---

## 1. Files changed

| File | Change |
|---|---|
| `lib/models/lesson/lesson_capabilities.dart` | **New.** `LessonBuildCapabilities.current` is derived from code (`lessonInputContractVersion`, `LessonAnswerFormat.values`, policy 1 plus `LessonAssessmentPack.supportedEvidencePolicies`). Also contains `checkLessonCapabilities` (CG-1) and `isLessonAnswerRecordSupported` (CG-2). |
| `assets/lessons/index.json` | The Ratio row declares `capabilities: {inputContractVersion: 2, answerFormats: [integer, mcq, ratio], evidencePolicyVersion: 3}`. |
| `lib/services/lesson_catalog_service.dart` | `LessonIndexEntry.capabilities` holds the raw value, so a malformed value affects one lesson and never the index. |
| `lib/services/lesson_availability_service.dart` | Four new deny reasons (listed in §2). `decideLessonAvailability` takes `capabilityProblem`. `capabilityProblemFor()` fails closed on any exception. |
| `lib/services/evidence/lesson_evidence_v3.dart` | Policy 3: a record counts only if `isLessonAnswerRecordSupported`. Its exposure is still recorded. |
| `lib/services/evidence/lesson_evidence_v1.dart` | Policy 1 (notice history) skips unsupported records. |
| `lib/services/lesson_objective_evidence.dart` | Policy 2 (notice history) skips unsupported records. |
| `scripts/lesson_release_gate.py` | Python mirror of CG-1 for production release builds (`capability_problem`, `SUPPORTED_*` constants). |
| `scripts/test_release_build_gate.py` | Adds 10 capability cases that block an approved, enabled lesson. |
| `test/lesson_capabilities_test.dart` | **New.** 22 tests covering the build/Python drift guard, `checkLessonCapabilities`, availability decisions and the CG-2 predicate. |
| `test/lesson_capability_routes_test.dart` | **New.** 7 widget tests on the real `appRouter`. |
| `test/lesson_evidence_contract_compat_test.dart` | **New.** 11 tests covering evidence isolation in policies 1, 2 and 3, legacy records, persistence and restart. |
| `docs/learning_architecture/GCSE_F1A_COMPATIBILITY_REPORT.md` | This report. |

Existing files were patched minimally and were **not** reformatted.

The capability declaration lives in the **index row**, not in the lesson or pack assets. The index is not part of the content fingerprint, so the reviewed LC-2R.E hash `e9c87a2b…` is unchanged. A test asserts this.

---

## 2. CG-1 — fail-closed availability: acceptance evidence

Rule: every lesson's index row must declare `capabilities`. The availability policy checks the declaration in every environment, after the identity check and before any pending-review or approval check:

| Declaration state | Decision |
|---|---|
| absent / `null` | `capabilityDeclarationMissing` |
| not an object, unknown key, non-int or <1 contract, non-list / empty / non-string / duplicate formats, non-int policy, pack present but no policy | `capabilityDeclarationInvalid` |
| contract > build, a format the build lacks, a policy the build does not evaluate (e.g. 4) | `capabilityUnsupported` |
| pack item format not declared, pack has no `items` or `evidencePolicy`, pack policy ≠ declared, no-pack lesson declaring policy ≠ 1 | `capabilityMismatch` |
| unknown lesson / unreadable assets / any exception | `capabilityDeclarationInvalid` (fail closed) |

The check order is:

1. Configuration.
2. `notEnabled` (cheap denial, unchanged).
3. `contentUnreadable`.
4. **Capability check.**
5. Approval.

Even a matching approval cannot override a capability problem; a test confirms this for all four problems.

| Requirement | Evidence |
|---|---|
| Unsupported answer type not advertised | `lesson_capabilities_test`: `availableLessonsFor` returns `[]` for a pack with a `fraction` item. `lesson_capability_routes_test`: on the real KS3 Ratio Hub, no `topicHubLessonCard-…` and no "LESSON" label. Topic Drill and Quick Start are still shown. |
| No working launch path / direct navigation rejected | Cold deep links to the lesson, worked-examples and practice routes all show `lessonUnavailableNotice`. Tested for both "unsupported format" and "missing declaration". This uses the existing `LessonLoader` gate; no new screen. |
| Missing / malformed declaration fails safely | 13 malformed shapes → `declarationInvalid`; absent / `null` → `declarationMissing`. Neither throws, and other lessons are unaffected. |
| Ratio and other supported lessons remain available | The committed Ratio lesson is still `enabledForReviewTesting` in development and UAT. Production is unchanged (`notEnabled`). The existing availability, route and Ratio suites pass (§6). |
| No learner evidence for rejected content | Route tests assert that the SharedPreferences snapshot is identical before and after the visit, that `recordsFor(lesson)` is empty, and that a pre-existing record is kept byte-for-byte. |
| Accessible and understandable | Uses the existing `lessonUnavailable` notice ("This lesson is not available right now."), already localised and already covered by accessibility tests. No new strings. |
| Production release builds | The Python gate blocks an enabled, approved lesson with a missing, invalid, unsupported or mismatched declaration (10 sub-cases). A Dart test fails if the Python `SUPPORTED_*` constants drift from `LessonBuildCapabilities.current`. |

---

## 3. CG-2 — evidence isolation: acceptance evidence

`isLessonAnswerRecordSupported(record)`:

| Field | Absent | Present |
|---|---|---|
| `inputContractVersion` | supported (legacy) | must be an `int` from 1 to the build's version (2) |
| `answerFormat` | supported (legacy) | must be a known wire value (`mcq`, `integer`, `ratio`) |
| `evidencePolicyVersion` | supported (legacy) | must be an `int` the build evaluates (1, 2, 3) |

**Legacy handling, confirmed against the stored shapes.** LC-1 bank answers and LC-2 answers carry neither `inputContractVersion` nor `evidencePolicyVersion`. MCQ answers never carry `inputContractVersion`, because the practice screen writes it only for typed items. Absence therefore must stay supported, and it does: these records keep exactly their previous interpretation.

| Requirement | Evidence |
|---|---|
| Known item ID insufficient | A known item (`share_02`) answered under contract 3, format `fraction`, policy 4, or a non-int contract is **not counted** and does not enter `history`. |
| Version checked before aggregation | The check sits inside `EvidenceLedger.build` (policy 3), `LessonEvidencePolicy1.evaluate` and `collectLessonEvidenceUnits` (policy 2), before any unit is formed. |
| Historical records preserved, never regraded | The predicate is pure, and a test asserts it does not mutate the record. In a persistence test, the newer record survives a restart byte-for-byte, and a later write does not rewrite it. |
| Unsupported records still expose their item | The item is no longer "fresh", so the learner is not re-served the same question as a fresh opportunity. This is the conservative choice. |
| Ratio policy-3 behaviour maintained | The threshold scenario still reaches `thresholdMet`; contracts 1 and 2 still count; one unsupported answer removes only itself (4 counted → 3). The existing `lesson_evidence_v3_test` suite is unchanged and passes. |
| Restart / persistence compatibility | `LessonProgressService` round trip: one current record plus one newer-contract record (simulating an Auto Backup restore), then reset and re-init. Both are kept, and only the current record counts. |
| Unknown versions fail closed | A version above the build's is excluded, as is any non-int value. |
| No policy 4 | Policy 4 remains unsupported: it is rejected both as a declaration and on records. |

Not changed (documented): `lesson_session_composer`'s open-session resume reads answered refs regardless of contract. That is session navigation, not evidence. An unsupported answer marks its ref as answered, so the learner is not re-asked inside the same session, which is conservative. `lesson_evidence_policy`'s acknowledgement logic already ignores records with `evidencePolicyVersion >=` current.

---

## 4. CG-3 audit — unknown grading outcome

No code was changed, as the brief directs.

**Deserialisation.** `question_answered.result` is a free string. Every reader requires `result is String`; a record whose `result` is missing or not a string is skipped. These readers are:

- `EvidenceLedger.build` (v3);
- `collectLessonEvidenceUnits` (v2);
- the Ratio Foundations mapping.

**Interpretation today.** Every consumer reads `result == 'correct'` as correct and **any other string as incorrect**:

- v3 `correct: result == 'correct'`;
- v1 counting;
- v2 units;
- the session composer's `answered` map.

The only values ever written are `correct` and `incorrect` (`recordQuestionAnswered(correct: bool)`).

**Risk.** MI-P3C.3 D-1 defines six outcomes, including `unitMismatch`. If a future build wrote an outcome string such as `unit_mismatch`, or a partial-credit outcome, **without** also raising `inputContractVersion`, an older build would:

- count it as an *incorrect, counted* answer;
- apply spacing penalties to it (v3 3.3);
- possibly lower the learner's recent-correct window.

That is silent regrading, which CG-2 exists to prevent.

**Persistence.** Records are stored as JSON strings in SharedPreferences (`lesson_evidence_v1_<scope>`). Unknown fields and values round-trip unchanged, and nothing rewrites stored records.

**Fail-closed expectation and required migration:**

1. **Rule for any future build** (no code needed now): a build that writes an outcome other than `correct` / `incorrect` must write it under a **new `inputContractVersion`** (3 or above). CG-2 then excludes those records from older builds automatically. This should be recorded in the answer contract before any GCSE answer type ships.
2. **Optional hardening** (a separate decision; not done because the brief forbids changing outcome handling): treat a `result` outside `{correct, incorrect}` as unsupported (exclude, keep exposure) instead of incorrect. Historical records contain only those two values, so this would not change historical meaning. However, it alters a grading-adjacent rule and needs explicit authorisation.
3. No version migration of stored data is needed or recommended. Existing records are never rewritten.

---

## 5. CG-4 audit — Android Auto Backup

**Configuration found:**

- `android/app/src/main/AndroidManifest.xml` `<application>` sets **no** `android:allowBackup`, `android:fullBackupContent` or `android:dataExtractionRules`.
- `android/app/src/main/res/xml/` does not exist.
- `targetSdk = 36`, `minSdk = 24`.

Consequence: **Auto Backup is ON by default.** All app data is eligible for Google Drive backup and for device-to-device transfer (Android 12+), including SharedPreferences, so the lesson evidence is included. A restore can bring records written by a **newer** app version onto a device running an **older** version: on a new phone with an older APK installed, after a downgrade, or across a staged rollout.

**Can restored newer-version records safely enter an older app?**

| Record difference | Old app with CG-1/CG-2 (this build onward) | Old app before this build |
|---|---|---|
| Higher `inputContractVersion`, unknown `answerFormat`, `evidencePolicyVersion` ≥ 4 | Kept, never counted, item exposed. **Safe.** | Counted if the item ID is known. **Unsafe.** |
| Unknown `result` string under a *current* contract | Counted as incorrect (CG-3). **Unsafe** unless the CG-3 rule 1 holds. | Same |
| Unknown record `type` | Ignored by every reader. Safe. | Same |
| Higher record `schemaVersion` | Not read anywhere, so not enforced. Safe only while the fields above are honoured. | Same |
| Lesson content newer than the app | Not served by the old app. If the lesson ID is unknown, records are inert. | Same |
| Corrupt entry | Skipped individually (`_load` try/catch). Safe. | Same |
| `evidence_policy_seen` with `policyVersion` ≥ 4 | `pendingPolicyAcknowledgement` returns null because `previous >= current`. The recalculation notice is suppressed; there is no crash and no evidence change. Acceptable. | Same |
| `evidence_policy_seen` with an int `policyVersion` ≤ 0 (never written by any build; reachable only from corrupt or hand-edited data) | `objectiveStateUnder(0)` throws `ArgumentError`. **Residual**: recorded only; not fixed here because it is outside CG-1/CG-2. | Same |

**Safeguards needed** (recorded, not implemented; backups were not disabled and no learner record was touched):

1. This build is the **minimum safe floor**. Builds before CG-2 cannot be protected retroactively, so any device that may receive restored GCSE-era records should run this build or later. GCSE answer types should not ship until this build is the oldest supported version in circulation.
2. CG-3 rule 1 (new outcomes require a new contract version) is required for backup safety.
3. Recommended, needing separate authorisation: add explicit `dataExtractionRules` / `fullBackupContent` XML, so that backup scope is a reviewed decision rather than a platform default.
4. Recommended: start enforcing record `schemaVersion` the same way (unknown version → keep, do not count) before any record-shape change.
5. Owner decision: whether learner evidence for children should be in cloud backup at all. This is a privacy and safeguarding question, not an engineering one.

---

## 6. Test results

| Run | Result |
|---|---|
| `flutter analyze` (whole project) | **No issues found** |
| New CG-1/CG-2 tests: `lesson_capabilities_test`, `lesson_capability_routes_test`, `lesson_evidence_contract_compat_test` | **22 + 7 + 11 = 40 pass** |
| Targeted regression (28 files): every `lesson_*`, every `ratio_foundations_*` (Ratio policy 3 included), and `algebra_balance_widget_test` (the Algebra behaviour available on this baseline) | **412 / 0 pass** |
| Python `scripts/test_release_build_gate.py` (includes the new capability case with 10 sub-cases) | **43 / 0 OK** |
| Python gate on the committed repository (`lesson_release_gate.py --env prod`) | PASS: 0 lessons enabled for production, so production behaviour is unchanged |
| Full Flutter suite (`flutter test --timeout 90s`, 289 files) | **3,722 pass / 3 fail.** Baseline 3,682 plus 40 new. All 3 failures are in `practice_screen_continue_learning_resume_test.dart`, investigated below. No other failure. |

### The three resume-test failures: investigated, pre-existing, unrelated

The failures are **one real hang plus two cascades.**

- **Hang.** Test 1 ("resumes into the same activity…") never completes. The 10-minute wall-clock timeout comes from the test binding, not from `--timeout`.
- **Cascades.** Tests 2 and 3 then fail immediately at their first `tester.runAsync(...)` with *"Reentrant call to runAsync() denied"*, because test 1's `runAsync` is still outstanding. The runner process also never exits while that isolate is alive, so it had to be stopped by hand.

**Locating the hang.** I instrumented a temporary copy of the test (deleted afterwards). The hang is inside:

```dart
await tester.runAsync(() => ContinueLearningDestinationResolver.resolvePracticeSession(reloadedCheckpoint));
```

The resolver awaits `JsonlPackLoader.load` → `rootBundle.loadString(KS2 pack)`. Earlier in the same test, Quick Start loaded that pack **inside the fake-async zone**, and `CachingAssetBundle` cached the resulting `Future`. Awaiting that cached future from the real zone of `runAsync` schedules its completion callback on the fake zone's microtask queue. That queue is only flushed by `pump()`, which never runs while `runAsync` is waiting, so the test deadlocks. This is the known "rootBundle fake-async load-hang" pattern.

**Proof.**

1. Adding `rootBundle.clear()` immediately before that call (probe copy only) makes **all 3 tests pass in about 1 s**.
2. Running the **unmodified** test against the pristine `cfa385c` tree reproduces the identical hang. For this run the GCSE-F1A changes were stashed in this worktree only and restored afterwards.
3. The test touches no lesson, availability or evidence code.

**Conclusion.** This is a test-harness defect present since before LC-2. It is not caused or affected by this sprint. Not fixed here, because it is out of scope. Two suggested fixes, each a separate small change:

- call `rootBundle.evict(<KS2 pack path>)` before the `runAsync` call in the test; or
- resolve the checkpoint without `runAsync`, pumping until the future completes.

---

## 7. Limitations

- The capability declaration is author-maintained. It is cross-checked against the pack's item formats and policy, but a lesson with **no** pack can declare `answerFormats: []` and is not checked further. Today, teaching-only lessons have no answers.
- The LC-1 lesson practice bank items have no `format` field. They are MCQ by construction and are not part of the pack check.
- CG-2 trusts the metadata on a record. A record written by a pre-LC-2R.C build has no contract field and is treated as legacy, which is correct for every shape that has ever shipped.
- CG-3 and CG-4 risks are documented, not mitigated (by instruction).
- No device or TalkBack run. The denial UI is the existing, previously device-verified notice.
- Builds older than this one cannot benefit from CG-2 (see CG-4).

## 8. Remaining educator and owner decisions (unchanged; all blank)

- **E-1 to E-10:** MI-P3C.1 GCSE counting contract.
- **E-11 (S12: A / B / C1 / C2) to E-15:** MI-P3C.3 addendum. This includes E-12: whether readable-but-disallowed input is ALT-R or ALT-A.
- **C-6, C-9:** Ratio, still open.
- **D-3, D-4, D-12:** LC-3.x Algebra.
- Owner sign-off: MI-P3B.3A, 45 rows; unsigned.
- New from this audit:
  - CG-3 optional hardening (§4 item 2);
  - backup-scope rules (§5 item 3);
  - whether child evidence may be cloud-backed (§5 item 5).

## 9. LC-3.1 Algebra integration requirements

LC-3.1 (`66bba04`, local, off `cfa385c`) and LC-4.1 (`ae36c68`) are not on this branch. When either is merged on top of this work:

1. **Every new index row needs `capabilities`.** Without it the lesson is denied (`capabilityDeclarationMissing`), and this is the intended fail-closed behaviour.
2. LC-3.1 adds `signed_integer` to `LessonAnswerFormat`. `LessonBuildCapabilities.current` picks it up automatically. However, `SUPPORTED_ANSWER_FORMATS` in `scripts/lesson_release_gate.py` must be updated in the same change; the drift-guard test fails until it is.
3. Teaching-only lessons (LC-3.1 Algebra, LC-4.1 Coordinates) have no pack. They should declare `{"inputContractVersion": 2, "answerFormats": [], "evidencePolicyVersion": 1}` or omit the policy.
4. LC-3.1's "reps v2" and any signed-prefix input change (E-1/E-2): if it changes how typed answers are parsed or marked, it must raise `lessonInputContractVersion`. Records then carry the new version, and older builds exclude them.
5. LC-4.1's hand-written nullable practice/supporting role must be reconciled with LC-3.1 (already noted in LC-4.1). This is not affected by CG-1.
6. Re-run `lesson_capabilities_test`, `lesson_capability_routes_test` and the Python gate tests after the merge.
