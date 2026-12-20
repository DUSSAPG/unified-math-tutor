# MI-PARENT-07 — Parent Intelligence learning journey integration

Host engineering candidate only. **Educational acceptance: NO-GO. Public release: NO-GO.** This milestone joins up the existing developer-only Parent Intelligence workspace. It adds no new dashboard, route, guide, recommendation rule or data source.

## Branch and baseline

| Item | Value |
|---|---|
| Worktree | `unified_math_tutor_parent07` (isolated, sibling of the protected checkout) |
| Branch | `integration/mi-parent-07-journey` (local only) |
| Base | `52ecc0d` — MI-PARENT-06 report commit (implementation `8de792f`), itself on `fc4eb96` (PR #15 merge) |
| Commits | Source and tests, then reports; exact hashes in the host acceptance report |
| PR #16 | Separate product line (head `6cf6674`). Not a base, not cherry-picked, not modified |

### Duplication audit

- The MI-PARENT-02, -03, -05 and -06 branches and reports were read from their Codex worktrees, read-only. Those worktrees were left untouched.
- History, branch names and documents were searched. No MI-PARENT-07 branch, commit or report existed, and no equivalent parent-journey work had been done.
- The MI-PARENT-06 branch has every earlier parent milestone as an ancestor, so it is the accepted parent baseline.
- Re-running the parent suite on the new worktree before any change gave **188 passed**, matching the MI-PARENT-06 report.

### Actual contracts found

- **Navigation.** One root-level `GoRoute` at `/dev/parent-intelligence`, registered only when `BuildFlags.parentIntelligencePilot` is true. It is pushed from the Profile developer card.
  - The workspace is a single screen with four areas: My Child's Progress, Coach My Child, Maths at Home and Maths Help.
  - Before this milestone, AppBar Back, system Back and Close all left the workspace from any area.
- **Progress.** `ParentProgressSource` reads one explicitly selected profile's scoped records. `recommendParentSupport` (MI-PARENT-06) produces the immutable `mi-parent-support/v1` projection.
  - It never starts the resume service and never writes answers, completions or resume counts.

## Journey as implemented

Parent Intelligence → choose learner → **recorded topic evidence** (support card) → **Open Parent Maths Guide** → **Understand This Topic** (expanded) → **Worked Example** → **Questions to Ask** (coaching) → **Try It Together** (home activity) → **Back to ⟨learner⟩'s progress**.

The journey reuses the MI-PARENT-05 `ParentMathsHelpView` and the five catalogue guides, plus the MI-PARENT-06 `ParentSupportView` and its matcher. Nothing is duplicated.

## Changes

Five developer Dart files change. No production screen, router, build gate, dependency or learner-data writer is touched.

| Area | Change |
|---|---|
| Predictable Back | The overview is the workspace home.<br>From any other area, **system Back and AppBar Back return to the overview**. From the overview they leave the workspace.<br>**Close always leaves.**<br>Two Backs within one frame land safely on the overview. |
| Explicit return path | Every non-overview area ends with **Back to ⟨learner⟩'s progress** (or *Back to My Child's Progress* when no learner is chosen). |
| Journey context | A guide opened from evidence starts with a header card:<br>• *Guide opened from ⟨learner⟩'s recorded practice*, saying it is not a diagnosis and records nothing<br>• the suggested route through the guide sections<br>• a top return button.<br>A refresher link gets *Optional refresher … does not mean ⟨learner⟩ needs help*.<br>Manual browsing, or choosing another topic, shows no journey card. |
| Arrival position | Opening a guide scrolls the journey card into view. At 200% text it may lie beyond the lazily built list, so the list is stepped down until it exists.<br>Returning restores the overview's own scroll position. |
| Area selector | The current area is highlighted and exposed as *selected* to screen readers (merged with the button node). |
| Learner progress vs parent guidance | A **Recorded learner progress (read-only)** heading, plus a sentence that Parent Intelligence never changes these records, separates the counts from the guidance card above. |
| Evidence states | The support card keeps the existing `Evidence state: <state>` line. It adds a plain-language meaning for `active`, `completed`, `stale`, `ambiguous`, `unavailable`, `missing` and `unsupported`.<br>When there is no guide but a valid topic and stage were recorded (stale or unsupported), it shows *Recorded topic: ⟨topic⟩ · ⟨stage⟩*, with no substitution. |
| Stage and topic labels | `KS2`/`KS3` are shown as *Key Stage 2 (KS2)* and so on on the support card, guide audience line and refresher links. Unknown topics read *an unrecognised topic* and are never guessed. |
| Tablet layout | Content is capped at 840 px wide and centred on wide viewports. |

One existing assertion was updated (`parent_maths_help_screen_test.dart`). It previously expected AppBar Back from Maths Help to leave the workspace, and now expects overview first, then leave.

## Ownership and data guarantees (re-verified, unchanged)

- **Read-only.** All stored preferences, including the real persisted checkpoint (`resumeCount` 4, `currentStep` 1), are byte-identical after a full journey. The journey covered guide, sections, system Back, Refresh and Close.
- **Profile separation.** Switching learner mid-guide clears the guide and journey card immediately. A non-synthetic profile gets `unavailable` and no guide. The A→B→A stale-reply protection is inherited and its tests still pass.
- **No fabricated scores.** States describe records only. No mastery, weakness, ability or readiness figure is added.
- **Legacy history.** Device-wide practice and Cheat Sheet keys are present in fixtures, never rendered and never changed.
- **Gates.** Debug + `ENV=dev` + `MI_PARENT_PILOT=true`, then Parent/Teacher role, Tools switch and local PIN. The compiled prod/UAT runs (opt-ins true) and the default-off run all refuse the workspace.

## Parent-identity limitation

The local role, Tools switch and PIN are a device convenience lock. **They do not prove that the adult is the learner's parent.** Personalised support is limited to synthetic developer profiles (`synthetic-…`, `parent03_ada`, `parent03_ben`). Real-family personalised support remains unavailable. No authentication or payment design was changed.

## Mathematics content review (for qualified educator review)

All five guides were displayed from the existing MI-PARENT-05 catalogue. None was edited, imported or activated. The 40 curriculum assessment candidates were not imported. Every guide still shows *Educator review pending*. Every worked-example answer was re-checked by hand and is correct:

- 3/4 of 12 = 9
- 25% of 80 = 20
- 30 in 2:3 gives 12 and 18
- 3x + 4 = 19 gives x = 5
- 6×4 rectangle: area 24, perimeter 20; 7×3 rectangle: area 21, perimeter 20

Items for educator review, not changed here:

| ID | Guide | Observation |
|---|---|---|
| ED-07-1 | Introductory algebra | The home activity has 3x + 4 on one side and asks to "cross out four counters from both equal totals". The materials list only the bags and four counters; **the 19 counters for the right-hand side are not listed**. |
| ED-07-2 | Introductory algebra | "3x means three times x, not the two-digit number 3x" is unclear wording. Suggest, for example, "not a two-digit number such as 35 when x = 5". "Undo the outside addition" is informal. |
| ED-07-3 | Geometry and measurement | It is labelled KS3, but its content (rectangle area/perimeter by counting squares) is KS2-level. It is matched to KS3 `geometry_measures` evidence, which in the current lesson index is coordinates/translation. **A parent may see a rectangle refresher after coordinates practice.** The guide says it is a refresher, not the whole topic; it still needs broader mathematical review (existing flag). |
| ED-07-4 | Ratio and proportion | Labelled KS3. Ratio sharing is also introduced in Year 6 (upper KS2); stage suitability needs confirming. |
| ED-07-5 | All | Topic/stage matching is coarse (topic + key stage). It is not objective-level alignment; no guide claims objective coverage. |

## Outstanding issues

- ED-07-1..5 above (educator review).
- The evidence-state enum name is still shown verbatim (`Evidence state: stale`) next to the new plain-language meaning. It is kept for continuity with existing tests and reports; a later copy pass could drop it.
- The workspace text is English-only developer copy (not in ARB/localisation), as in MI-PARENT-02..06.
- A guide at 320 px wide and 200% text is long when its sections are expanded. It stays reachable by scrolling, with the top return button, AppBar Back and system Back available throughout.
- Host-only: no device, TalkBack or physical keyboard acceptance.

## Device-readiness recommendation

**Ready for a targeted isolated-lab device check, but not for any learner-facing build.** A future device run should use the existing MI-PARENT-03 isolated lab package, never the production app. It should check:
- predictive/system Back from each area;
- the arrival scroll at 200% text;
- TalkBack announcement of the selected area and journey header.

This milestone performs no device access and builds or installs no APK.

## Verdict

Host engineering: see `docs/qa/MI_PARENT_07_HOST_ACCEPTANCE.md`. **Educational acceptance: NO-GO. Public release: NO-GO.** No push, merge, PR #16 change, device access or curriculum activation.
