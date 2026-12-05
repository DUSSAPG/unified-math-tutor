# GCSE-F1G — Navigation and Device Acceptance

| | |
|---|---|
| Branch | `fix/gcse-f1g-navigation-acceptance` (local only; not pushed or merged) |
| Commits | `37312fb` navigation correction; this report is committed on top of it |
| Base | `c4126b9` (GCSE-F1F) → `e7ce034` → `a46d20e` on `integration/gcse-f1d-candidate` |
| Device | Pixel 6a, Android 17 (serial withheld) |
| Date | 2026-12-05 |

**Recommendation:**
- Shared-branch merge: **NOT YET.** It is engineering-ready, but a physical TalkBack pass is still outstanding (§5).
- Educational acceptance: **NO-GO.**
- Public release: **NO-GO.**

## 1. Preflight

- **Branch:** HEAD was `c4126b9`, with ancestors `e7ce034` and `a46d20e`, and the worktree was clean.
- **F1F:** already complete (commit `c4126b9`, report `GCSE_F1F_COORDINATES_ROUTE_REPAIR.md`).
- **No earlier F1G work:** no branch, commit or report existed.
- **Isolation:** work happened on the new branch `fix/gcse-f1g-navigation-acceptance` in the F1F worktree.
- **Untouched:**
  - The protected checkout stayed at `5f49c50`, with 24 pending changes and fingerprint `6ffe17451c970287`, before and after.
  - The candidate branch `integration/gcse-f1d-candidate` (`e7ce034`), the other worktrees and the WSL lab were not touched.

## 2. Navigation correction (cold-deep-link Back)

### Defect

A lesson opened by its own address (`/topics/hub/lesson/:lessonId`) had a Hub with no caller topic beneath it. Back therefore reached "General Practice" (`mixed_review`).

Two situations produce such an address:
- a direct link;
- the lesson screens' own `go()` fallbacks, used when they cannot pop.

### Root cause (found while building the fix)

- The Hub route builder only receives `lessonId` while the lesson is on the stack.
- When the lesson is popped, go_router rebuilds the Hub page without it.
- So a builder-only fix showed the right topic beneath the lesson but reverted to "General Practice" after Back. The first test run caught this.

### Correction

**New page** (`lib/screens/lessons/lesson_parent_hub.dart`):
- `/topics/hub` now builds `TopicHubRoutePage`.
- With a caller topic (`extra['topicId']`, every existing caller) it is the plain Hub, exactly as before.
- With no caller topic and a `lessonId`, it looks the lesson's `topicId` up in `assets/lessons/index.json` and keeps it in page state. The page persists across the pop, because the Navigator keeps the same page key.

**Router** (`lib/app/router.dart`): only the Hub builder changed. No new routes, aliases or redirects, and no URL changes.

**Unchanged:**
- **Normal navigation:** lessons opened from a Hub are pushed on top of it, which never rebuilds the Hub page.
- **Exit confirmation:** lesson screens have none. The only one is `PracticeScreen`'s, which this change does not touch.
- **Lesson availability:** disabled and unsupported lessons are still rejected by the lesson screen's availability check. The Hub lookup only chooses which Hub sits beneath.

**Fails safely:** each of these falls back to the previous default (`mixed_review`), and nothing throws:
- the lesson is not in the index;
- the row's topic is not in `canonicalTopicIds`;
- the index is malformed;
- the index is missing.

### Tests (`test/lesson_direct_link_back_test.dart`, 15 tests, deterministic over repeated runs)

| Case | Result |
|---|---|
| Direct link → Back, for Ratio, Algebra and Coordinates → their own Hub, with the lesson card | PASS |
| Learner data written by those journeys: only `lesson_viewed` and the device scope token | PASS |
| System Back (router delegate `popRoute`, what Android Back dispatches to) | PASS |
| Direct link to worked examples → Back → lesson → Back → topic Hub | PASS |
| Restart: two fresh cold starts give the same Hub | PASS |
| Unsupported lesson: still "not available"; Back reaches the safe fallback Hub; nothing written | PASS |
| Production: disabled lesson still denied; Back reaches its topic Hub, which has no lesson card; nothing written | PASS |
| Normal navigation (Topics → Hub → lesson → Back) uses the caller topic, no lookup | PASS |
| `lessonParentTopicId`: real index; valid row; unknown lesson; unknown topic; malformed index (bad JSON, wrong schema); missing index | PASS |

## 3. APK identity and installation

| | |
|---|---|
| Build | `flutter build apk --debug --dart-define=ENV=uat` from `37312fb`, with a **temporary, uncommitted** debug `applicationIdSuffix ".f1euat"` and `versionNameSuffix "-f1g"`. It was reverted immediately after the build; the tree is clean in git. |
| Badging (`aapt`) | `package: name='com.quantumlab.mathtutor.gb.f1euat' versionCode='1' versionName='1.0.0-f1g'`, label "Math Intelligence" |
| Signing (`apksigner`) | `CN=Android Debug, O=Android, C=US`, SHA-256 `e9fbc28274b5f3b8…a84130763`, v2 scheme. This is the same debug key as the F1E build, not a release key. |
| APK SHA-256 | `3a720858ac4be35c849f50cb72534add0576515d366d515449c163f4c08d5292` |
| Install | `adb install -r` into the isolated package only: an upgrade of the F1E app, keeping its F1E onboarding and records. |
| Device ownership | Checked first. The only foreign item was the iVCam host app's port reverse (6149/6150), a webcam utility that does not drive the UI. No foreign adb client issued commands during the session. The foreground app at the start (an aviation experiment app) was brought back at the end. |
| Normal installation | `com.quantumlab.mathtutor.gb` was untouched: version `1.0.0`, last update 2026-11-28, and its preferences hash `eec24621…` was identical before and after. |
| Device settings | Font scale 1.0, auto-rotate on with user rotation 0, night mode off, accessibility services none. All were changed only temporarily for §5 and restored and verified at the end. |

## 4. Pixel observations (navigation)

| # | Check | Result |
|---|---|---|
| 1 | Coordinates → Open activity → Pitch Coordinates | **PASS.** Pitch Coordinates opens ("Where should the grid start?"); no `GoException` in logcat (F1E D-1 is fixed on the device). |
| 2 | Back from Pitch → lesson (scroll position kept) → Back → Geometry & Measures Hub | **PASS** |
| 3 | Direct link (`--es route /topics/hub/lesson/…`, cold start) → Back | **PASS:** Coordinates → Geometry & Measures, Ratio → Ratio & Proportion, Algebra → Algebra. With an unknown lesson ID the lesson is still rejected ("This lesson is not available right now."), and Back reaches General Practice (the safe fallback). Worked examples link → Back → lesson → Back → Ratio & Proportion Hub. |
| 4 | Ratio, Algebra and Coordinates lessons open | **PASS** (from the Hub and from direct links, each with the "Draft lesson: awaiting educational review" note) |
| 5 | Teaching-only lessons expose no practice actions | **PASS.** Each Learn screen's clickable controls were collected over a full scroll: Algebra and Coordinates have Back, Open activity and Worked examples; only Ratio adds Practise. Worked examples end with "Finish lesson" (Algebra, Coordinates) and "Finish lesson and practise" (Ratio). |
| 6 | Topic Hub and progress recovery | **PASS.** Hub lesson cards appear after restarts. "Lesson completed" (recorded in F1E) survived the APK upgrade and every restart, for Algebra and Coordinates only. |
| 7 | No unintended learner records | **PASS.** The only changed preference was the lesson store. Existing records are byte-identical. New records are all `lesson_viewed`: 4 each for Ratio, Algebra and Coordinates, one per opening of the Learn screen. Nothing for the unknown lesson, the Pitch visit or Back; no completion, answer, evidence or policy records. |

## 5. Accessibility

### Visual (system text at 200%, `font_scale 2.0`)

| Condition | Screens | Result |
|---|---|---|
| Light, portrait | Algebra worked examples | PASS: "17 + □ = 12 + 9" on one line; steps intact; nothing clipped |
| Dark, landscape | Algebra worked examples | PASS: breaks only after "=" ("17 + □ =" / "12 + 9"); "12 + 9 = 21" whole |
| Dark, landscape | Coordinates Learn (whole screen) | PASS: "(0, 0)", "(2, 5)", "(5, 2)", "(−4, 1)" and "(x, y)" never split; no clipping or overflow |
| Light, landscape | Coordinates worked examples | PASS: "x = −6", "y = 3", "R(−6, 3)" and "(3, −6)" whole |
| Dark, portrait | Coordinates worked examples | PASS: "Q(7, −2)" and "(0, −8)" whole; wraps only at word boundaries |

- **Observation (not a defect):** at 200% in landscape, the persistent "Topics" header, the lesson app bar and the bottom navigation leave about four lines of reading area. Content scrolls correctly, and none is clipped.
- **Learn screen:** Learn-screen maths still uses plain `Text`, which F1F deferred. No bad break was seen in the Coordinates Learn screen, but it is not protected the way worked examples are.

### Screen-reader semantics, from the device accessibility tree (not TalkBack)

- Worked-example steps are merged into one node, with spoken maths, for example: "Step 2 / … / 17 plus box equals 21".
- The Coordinates supporting objective and its note form one node: "Use the axes and origin … / Supporting idea: taught here, not assessed on its own."
- The Learn screen exposes coordinate pairs as written, for example "(−4, 1)". It has no spoken form, so how TalkBack voices them is unverified.

### TalkBack: **NOT TESTED**

- A genuine TalkBack pass needs physical touch and swipe navigation, which this session cannot perform.
- Injected adb input does not move TalkBack focus (confirmed in F1E), so no TalkBack result is claimed.
- **Outstanding, for a person with the device:**
  - spoken mathematics in Learn and worked examples;
  - headings;
  - objectives and supporting ideas;
  - activity controls (Open activity, Worked examples, Finish lesson);
  - focus order;
  - focus after Back, including after a direct link.
- The isolated `.f1euat` app (F1G build) is left installed for this. Remove it with `adb uninstall com.quantumlab.mathtutor.gb.f1euat`.

## 6. Regression results (at `37312fb`)

| Check | Result |
|---|---|
| Full Flutter suite | **3,952 passed, 0 failed** (F1F's 3,937 plus the 15 new tests). It includes the Coordinates, Ratio and Algebra journeys, the real Pitch route test, the studio-link route test, the `pumpUntil` failure behaviour, capability and evidence-version tests, and text-scaling sweeps. |
| `flutter analyze` | No issues found |
| Python, `scripts/`: | |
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
| Content hashes | Ratio `e9c87a2b…fd16e8` and Algebra `c0fe3373…49f6b` unchanged; Coordinates `b3433403…1982195e` (as in F1F) |
| Educator and owner records | Unchanged. No files changed under `assets/`, `docs/content/review/` or `scripts/` since `c4126b9`. |

## 7. Remaining blockers

1. **Physical TalkBack pass** (§5): the blocker for the shared-branch merge.
2. **Educator review** of all three lessons. Coordinates must be reviewed against hash `b3433403…`.
3. **Learn-screen maths wrapping** and spoken forms for Learn-screen coordinate pairs (follow-up from F1F).
4. **Release-level items unchanged:** Swiss translation approval and owner signatures. Policy v4 and production validators stay inactive.

## 8. Shared-branch merge recommendation

**Not yet.** The engineering work is complete and verified:
- F1E D-1 and D-2 are fixed;
- the direct-link Back defect is corrected and tested;
- the suite is fully green;
- the Pixel navigation checks pass.

Recommend merging `fix/gcse-f1g-navigation-acceptance` (`c4126b9` + `37312fb` + this report) into the shared branch only after the physical TalkBack pass in §5 records PASS. If that pass finds defects, fix them on a new branch first.

Educational acceptance and public release remain **NO-GO**.
