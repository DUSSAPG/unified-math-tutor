# Practice Accessibility — Pixel 6a Acceptance

| Item | Value |
|---|---|
| Date | 2026-11-28 |
| Build under test | `be3ddd5` "fix(a11y): complete practice selection and landscape accessibility" |
| Evidence parent | `ed26d34` (base `f24e9b4`) |
| Branch / worktree | `fix/practice-accessibility-closure` / `unified_math_tutor_practice_a11y_closure` (clean at test time) |
| Scope | QA only. No source, translation, curriculum, engine, Firebase, RevenueCat, OpenAI or TutorBot change. Nothing committed, pushed or merged. |
| Device | Pixel 6a, Android 17 (SDK 37), 1080×2400, density 420, TalkBack 17.1.0.1003738110 |
| Verdict | **Structural F-3 / L-1: PASS. TalkBack speech: NOT TESTED. Topic heading in Topic Drill: FAIL. Public release: NO-GO.** |

## 1. APK identity

| Field | Value |
|---|---|
| Built from | `be3ddd5`, `flutter build apk --debug` (log: `evidence/.../build.log`) |
| File | `app-debug.apk`, 198,084,083 bytes |
| SHA-256 | `89628760a4590670afd1eed973447c98becf532645dab035acb1948c89374944` |
| Package | `com.quantumlab.mathtutor.gb`, versionName 1.0.0, versionCode 1 |
| Signer | CN=Android Debug, cert SHA-256 `e9fbc28274b5f3b887cdb1784fa0f82420dd528ea9094fcacf81105a84130763` (same as the previously installed `f24e9b4` build) |
| Install | `adb install -r` → Success. The on-device base.apk hash matches the built APK. firstInstallTime 2026-10-11 is preserved, and the app preferences were byte-identical before and after install. |

## 2. Preflight

- Worktree clean at `be3ddd5`. The protected checkout and the other worktrees were checked before and after the run and are unchanged (see §9).
- **Device ownership.** At the start, the foreground app was another project's UAT build. Its activity had last been resumed and touched about 75 minutes earlier. There was no other adb client, no device-side instrumentation and no other agent session, so the device was judged free. That app was left in recents and was not used or modified.
- **Baseline settings:** font scale 1.0, display density 420, auto-rotate off (user_rotation 0), all animator scales 1.0, accessibility services off.
- **Baseline app preferences:**
  - Reading Size 1.0;
  - Reduce Motion off, Quiet Study Mode off, Sound Cues on;
  - onboarding completed;
  - no stored locale.
- The preference snapshots are kept outside Git.

## 3. Scenario results

TalkBack-off checks used uiautomator accessibility dumps: role (`Button`), `selected`, `enabled` and `content-desc`. They were taken after each injected tap, together with screenshots.

| # | Scenario | Result | Evidence |
|---|---|---|---|
| 2.1 | Stage chips: one node each, Button role, name, single selected state that moves immediately (KS3→KS5→KS4) | PASS | `set0`–`set4`, `ui_dumps/set*.xml` |
| 2.2 | Exam chips (GCSE Higher → GCSE Foundation): same contract | PASS | `set5`–`set8` |
| 2.3 | Question-count selectors ("10 QUESTIONS", "30 …"): same contract | PASS | `ui_dumps/set1`–`set3`, `set9`, `set10.xml` |
| 2.4 | Mode cards (Quick Start / Timed Challenge / Exam Simulator): same contract | PASS | `set*`, `s1` |
| 2.5 | Disabled stage (KS5 in Fractions drill) exposed as `enabled=false` | PASS | `t*.xml` |
| 2.6 | MCQ options: Button, name, `selected` = learner's choice; descriptions identical for right and wrong options before Check (no leak) | PASS | `s3`, `s4`, `ui_dumps/s*.xml` |
| 2.7 | TalkBack **speech** for 2.1–2.6 | **NOT TESTED** | §4 |
| 3.1 | Wrong answer: after Check, the chosen option's description becomes "Good try. The next one is yours!, C / -3", options disabled, explanation shown | PASS | `s5`, `ui_dumps/s5.xml` |
| 3.2 | Correct answer: "Great calculation! Fuel added., D / -8" | PASS | `s7`, `ui_dumps/s7.xml` |
| 3.3 | No feedback exposed before Check | PASS | `s3`/`s4` vs `s5` |
| 3.4 | Marking unchanged: summary 40 % for 4/10 correct | PASS | `fin` |
| 3.5 | de-CH: "Gut versucht. Die nächste schaffst du!, C / 44" | PASS (structure) | `t6_dech_wrong` |
| 3.6 | Feedback announced **once** by TalkBack (live region) | **NOT TESTED** | §4 |
| 4.1 | Exit is one Button node; confirmation "Exit session?" with Cancel / Exit | PASS | `x1`, `ui_dumps/x*.xml` |
| 4.2 | Cancel keeps the session (same question, checked state kept); Exit returns to setup | PASS | `x1`, `x2.xml` |
| 4.3 | de-CH Exit: "Beenden" Button, dialog "Übung beenden?" / "Abbrechen" | PASS | `t5_dech` |
| 4.4 | Topic heading shows no internal ID | PASS | `t4_en`, `t5_dech` |
| 4.5 | Topic heading shows the real topic title in a Topic Drill | **FAIL** | §5 |
| 5.1 | Portrait 2.0×: Q2, Q3 and Q4 each open at the top (question top y=1232 each time) | PASS | `p0`–`p5`, `ui_dumps/p*.xml` |
| 5.2 | Portrait: selecting and Check do not reset the scroll (option bounds identical before and after) | PASS | `p2`–`p4` |
| 5.3 | Next advances; Finish reachable; Session Complete shown | PASS | `fin` |
| 6.1 | Landscape 2.0×: two panes; options pane ≈441 px (≈168 dp) tall, versus ≈30 px before the fix | PASS | `l1`, `ui_dumps/l1.xml` |
| 6.2 | Long question (Q4) readable; question bounds unchanged ([463,586][1203,1016]) while answer options are scrolled | PASS | `l2`, `l4`, `ui_dumps/l3`–`l5.xml` |
| 6.3 | Check / Next pinned and reachable ([1282,854][2117,996]) | PASS | `l5` |
| 6.4 | Short question (Q5) opens at top; Q6–Q10 each have Next / Finish on screen, nothing clipped or overlapping, text not reduced | PASS | `l7`, `lq10c`, `ui_dumps/lq*.xml` |
| 6.5 | Correct badge visible and excluded from the accessibility tree | PASS | `ui_dumps/lq*c.xml` |
| 7 | Restore and data preservation | PASS | §8 |

## 4. TalkBack speech — NOT TESTED

Over adb, TalkBack ignores injected taps once it has settled, and keyboard or hover focus injection does not move its focus. Speech therefore needs a person operating the phone, with "Display speech output" captions turned on, while frames are captured.

Two capture windows were run while a human pass was requested:

| Window (device time) | Frames | Distinct frames | Observation |
|---|---|---|---|
| Attempt 1, 23:18:03–23:18:42 | 69 | 1 | Every frame is identical. Focus stays on "Practice". No speech captions. |
| Attempt 2, 23:19:24–23:20:19 | 97 | 2 | The only difference is the status-bar clock changing. No focus movement, no captions. |

Frame-hash histograms, indexes and the first and last frames are in `evidence/.../talkback_capture/`. The frames show no recorded interaction, so **no TalkBack utterance is reported here**. Every speech item (2.7, 3.6 and the spoken parts of 4.1/4.3) stays NOT TESTED. A manual TalkBack pass is still required.

Expected from the structure (not verified by ear):

- chips, cards and options read as "<name>, Button" with "Selected" or "Not selected";
- after Check, the chosen option's live region contributes the feedback phrase.

## 5. Failure F-5b — topic heading in Topic Drill

- **Observed:**
  - Fractions → Topic Drill (KS2) shows the heading **"Mixed Review"**, or "Gemischte Wiederholung" in de-CH. This is misleading inside a single-topic drill.
  - Quick Start KS4 also shows "Mixed Review" (raw skill "Rearrange formulae"). That is acceptable there.
- **Cause:**
  - The question mapper sets the topic from `json['topic'] ?? json['skill'] ?? json['strand']`.
  - The drill's records have skill `fractions_of_amount` and `topicId: "fractions"`.
  - `_TopicPill` looks up the raw skill, finds no catalog match and falls back as designed. The record's `topicId` and the session's selected topic are never consulted.
- **Proposed fix (not implemented, needs approval):**
  - Before falling back to "Mixed Review", resolve the title from the record's `topicId`, then from the session's selected topic ID.
  - No curriculum mapping change is needed.
- The refinement's safety goal is met: no raw ID and no hard-coded English.

## 6. Feedback-wording limitations

- The only feedback strings available are the existing `mascotSuccess` and `mascotEncouragement`. "Good try. The next one is yours!" implies the answer was wrong but never says so, and nothing tells the learner which option was correct.
- The keys `practiceAnswerCorrect`, `practiceAnswerIncorrect` and `practiceCorrectAnswerIs` are still missing. They are documented in `PRACTICE_ACCESSIBILITY_CLOSURE.md` §9, and no new strings were added (per scope).
- The mascot card repeats the same sentence as a separate text node, so linear TalkBack reading meets it twice. That is a duplicate in reading order, not a second live announcement; it needs confirming by ear.

## 7. Other findings (outside this build's scope)

| ID | Finding | Evidence |
|---|---|---|
| N-1 | The Topic Hub Explore card reads "fractionBuilder is mapped to this topic and stage." and exposes an internal ID | `hub_fractions` |
| N-2 | In de-CH, the Topic Hub card subtitles are still English ("Real questions are available…") | `hub_fractions_dech` |
| N-3 | de-CH practice setup shows the topic as "Brueche" (ASCII fallback) and the notice that questions are English-only. This is expected under PENDING LINGUISTIC REVIEW and nothing was approved. | `t5_dech` |
| N-4 | Landscape: after a wrong answer, the revealed correct option can sit scrolled out of view in the options pane | `lq*c` |
| N-5 | Landscape: the correct badge pushes the question text down in the left pane | `lq*c` |

## 8. Restore and data preservation

- **Device settings restored and verified:**
  - TalkBack off (accessibility_enabled 0, no enabled services, touch exploration 0);
  - font scale 1.0, density 420;
  - auto-rotate off, user_rotation 0;
  - animator scales 1.0.
- **Changes made during testing, recorded before the restore:**
  - fuel 12→33, mission 1→5;
  - a streak entry was added;
  - the Continue Learning checkpoint was cleared;
  - `locale=en_GB` was added by the language round-trip;
  - `practice_session_history` was added.
- **Restore:**
  - The app was force-stopped and the preference file was written back from the pre-test snapshot.
  - The restored file is byte-identical to the snapshot, and still identical after a relaunch.
  - Home again shows fuel 12/100, mission 1/5 and the original streak.
  - Reading Size, Reduce Motion, Quiet Study Mode and Sound Cues are back at their baseline values.
- The app's first-install date is unchanged, and no app data was cleared. `flutter test` was never run on the device.

## 9. Worktree safety

- The protected checkout is unchanged: `5f49c50`, 24 changes, fingerprint `6ffe17451c970287`.
- These worktrees are unchanged:

  | Worktree | Commit | Untracked items |
  |---|---|---|
  | a11y_release_closure_a | `14ac830` | none |
  | a11y_release_gate_a | `c97b696` | none |
  | a11y_release_gate_b | `9ec5da4` | 2 (pre-existing) |
  | a11y_release_gate_c | `582c1f7` | none |
  | integration_v1 | `922ce3d` | none |
  | math_intelligence_reconciled_v1 | `9f2f5c4` | none |
  | as1_swiss_l10n | `f67cecb` | none |
  | swiss_l10n_phase2 | `07ce063` | none |
  | production_release_gate | `bd471fa` | none |
  | swiss_l10n_phase3 | `0ee59e5` | none |
  | final_a11y_acceptance | `f24e9b4` | 2 (pre-existing) |

- This report and `docs/qa/evidence/PRACTICE_A11Y_PIXEL_2026-11-28/` are untracked and **not committed, pending review**.

## 10. Evidence

`docs/qa/evidence/PRACTICE_A11Y_PIXEL_2026-11-28/` contains:

- `screens/` (29 PNG);
- `ui_dumps/` (uiautomator XML);
- `talkback_capture/` (indexes, hash histograms, first and last frames);
- `build.log`;
- `SHA256SUMS.txt`, which covers every file.

The logs contain no device serial and no personal identifiers. The preference snapshots and the installed-APK copy are sensitive or large, so they are kept outside Git.

## 11. Blockers and GO / NO-GO

| Item | Status |
|---|---|
| F-3 selection semantics (structure) | GO |
| L-1 landscape 2.0× | GO |
| Portrait per-question scroll reset | GO |
| Exit control | GO |
| TalkBack speech verification | **BLOCKER**: manual pass required |
| F-5b Topic Drill heading shows "Mixed Review" | **BLOCKER** for the heading refinement: fix proposed in §5 |
| Explicit Correct/Incorrect and correct-answer reveal keys | Open (needs a translation decision) |
| **Public release** | **NO-GO** |

## 12. Addendum (2026-11-29): subsequent host fix for F-5b

This section was added after the device session. **Nothing above was changed.** The F-5b FAIL in §3 (4.5), §5 and §11 is the result of the 2026-11-28 Pixel 6a session and stands.

- **Fix:** the heading defect was reproduced on the host and then fixed as proposed in §5. The fix is the local commit `fix(practice): resolve topic drill heading from topic catalogue` on `fix/practice-accessibility-closure`. Details and tests are in `docs/qa/PRACTICE_ACCESSIBILITY_CLOSURE.md` §13.
- **Host result:** the real KS2 Fractions Topic Drill now shows "Fractions" ("Brueche" in de-CH).
- **Not on the device yet:** this is host verification only. The fix has not been installed or checked on the Pixel 6a, which needs a new device pass.
- **Evidence:** the evidence folder for 2026-11-28 is unchanged.
