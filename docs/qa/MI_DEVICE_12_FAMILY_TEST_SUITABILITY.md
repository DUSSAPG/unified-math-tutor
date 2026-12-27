# MI-DEVICE-12 — Family-test suitability assessment

26 December 2026. Candidate: `integration/mi-device-12-candidate`, built as the isolated `com.quantumlab.mathtutor.gb.family01` identity (`ENV=prod`, debug signing, no developer defines). Host evidence only; not installed anywhere. Passing Flutter tests is not treated as suitability.

## Decision: **REQUIRES FIXES**

Do not install the family build on the child's device yet. One blocking item remains (F-1), plus one owner decision (F-2). Everything else in the checklist passes, or passes with a disclosed limitation.

If the owner explicitly accepts the supervised KS2/KS3-only protocol in F-1 (in writing, for this build), the build can be treated as **SAFE FOR CONTROLLED TEST under that protocol only**. Without that acceptance, or MI-CURR-20B, it stays REQUIRES FIXES.

## Blocking items

| ID | Finding | Why it matters for a child | Required fix |
|---|---|---|---|
| **F-1** | **Known-defect question holds are not in the app.** MI-CURR-20A (lab `30e8b8a`) is a research hold manifest only: 68 flagged forms (36 wrong-key, 19 multiple-valid-answer, 13 precision), all in **KS4 (36) and KS5 (32)**; KS2/KS3: 0. MI-CURR-20B (app integration) **does not exist**, and 20A states that consumer integration is not authorised | A correct answer can be marked wrong in KS4/KS5 practice and in the GCSE simulator (shared KS4 pool) | Either (a) a separately authorised MI-CURR-20B integration of the exact hold manifest, with saved-session handling decided, or (b) owner-accepted protocol: parent sets the learner to KS2 or KS3, supervises, and does not use KS4/KS5 or the GCSE simulator. The app does not enforce (b) |
| **F-2** | **Upgraded aircraft/terrain is a developer preview.** The 3D lab entry reads "Developer preview: Flight Path Lab 3D — Prototype for device testing only. Not learner content." Unmeasured memory/frame pacing (MI-3D-05: ~641 MiB PSS, 7.9% janky frames, not a performance PASS) | Exposes a developer control and an unprofiled renderer to a child | Excluded from the family build (Gradle refuses the 3D define for `family01`). Including it needs an owner decision plus a learner-facing entry and performance acceptance. It remains available in product01 |

## Checklist

| Check | Result | Evidence |
|---|---|---|
| Age-appropriate content and language | PASS (KS2/KS3) | UK English. Screen of 40,030 KS2 and 40,042 KS3 rows (English and gated Swiss copies) for violence/alcohol/gambling/weapon/death themes: 0 hits. Content is arithmetic and stage maths. KS4/KS5 are GCSE/A-level difficulty |
| No unapproved instructional material activated | PASS | `ENV=prod`: lessons pending review disabled (no approved lessons). Curriculum-candidate viewer refused by Gradle for this identity. No MI-CURR-21 KS2 explanations or MI-EDU-01 material is in the source (lab-only). No asset or pack changes versus `08aa19d` |
| No developer-only Parent Intelligence access | PASS | Needs `kDebugMode` + `MI_PARENT_PILOT` + `ENV=dev`; `MI_PARENT_*` defines refused outside `parentlab03` (guard verified). Refusal suites pass in prod and UAT |
| No exposed diagnostic, admin or developer controls | PASS | `BuildFlags.enableDevUi` is false under `ENV=prod` (Profile dev section, dev routes). 3D developer entry excluded (F-2). No debug banner |
| No external conversational AI | PASS | MI-PRODUCT-22: the Tutor route is availability-only ("AI Tutor - not yet available"), with no text input, inference or credit use. The app contains no HTTP, AI-client, analytics or purchase code; the production manifest requests no INTERNET permission (debug builds add it only for Flutter tooling) |
| Accurate scoring and known-defect exclusions | **FAIL → F-1** | KS4/KS5 holds not applied. KS2/KS3: no MI-CURR-18/19 integrity findings. Most KS2/KS3 items have no explanation, so wrong answers get no worked feedback |
| No misleading GCSE, readiness or curriculum claims | PASS after fixes | MI-PRODUCT-22 corrected the false "AI Tutor / Oxford / GCSE live" banner, removed the adaptive badge, static Recommended/progress and tier claims (shared KS4 pool disclosed). MI-DEVICE-12 replaced the remaining "Adaptive question sessions…", "Personalised learning. Measurable progress." and "Topic Mastery" copy. ALI copy says "Based only on your recent practice answers in this app" |
| No inappropriate commercial prompts or purchases | PASS | No purchase plugin or flow. Upgrade/Tutor Credits/Oxford show availability only ("No subscription unlocks…"). A "Subscription" row in Profile opens that availability page |
| Learner-profile separation | PASS | MI-PRODUCT-22 owner-scoped history (Home totals, Journey, Family, Parent cheat sheet, Continue Learning) plus MI-23/23A per-learner ALI; legacy unowned records withheld, not deleted. Streak and mascot fuel remain device-wide counters (shared across learners on one device) |
| Clear privacy and data handling | PASS with disclosure | All data stays in app-private storage on the device; no network code. **Disclose:** Android auto-backup is not disabled (`allowBackup` default), so learner names and practice history may be included in the device owner's Google backup. The PIN-gated parent cheat sheet can export or share a PDF. In-app sign-out and reset delete local history |
| Feedback tone | PASS | 0% sessions get "Not quite this time…" (MI-23A), not "Great work!" |
| Isolation from other installs | PASS | Distinct application ID, label "MI Family Test" and storage; cannot replace or read production/product01 |

## Supervised protocol (only if the owner accepts F-1(b))

1. A parent completes onboarding, creates the child's learner profile, sets **KS2 or KS3**, and sets a Parent PIN.
2. Use Practice (Quick Start / Topic Drill), Interactive Labs, Recall Cards and the ALI "Suggested next step". **Do not** use KS4/KS5 stages, the Exam Simulator or Entrance Exam modes.
3. Sessions are supervised. A suspected wrong answer key is noted (question text and option) rather than argued with the child.
4. Do not use sign-out or reset. Back up nothing off-device.

Educational approval: **NO-GO**. Public release: **NO-GO**.
