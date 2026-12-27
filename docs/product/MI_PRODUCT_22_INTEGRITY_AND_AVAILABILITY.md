# MI-PRODUCT-22 — History integrity and truthful availability

20 December 2026. Branch `codex/mi-product-22-integrity-availability`; isolated worktree `unified_math_tutor_product22` (local path redacted).

Live remote development baseline: `473d42f841fa25ab9e15a2ca6f727e2f3639258e`. Accepted review: `0625d777174476d717028eafb6e39a1b8b6c541a`, read from its separate clean worktree. No equivalent MI-PRODUCT-22 implementation existed before this branch was created. The older protected checkout was not the source or modified.

Educational acceptance: **NO-GO**. Public release: **NO-GO**. Engineering corrections do not imply educational approval.

## Ownership contract

`SessionHistoryService.load()` returns only records explicitly owned by the current learner scope. Existing managed-profile IDs, the existing opaque local-account token and explicit device-guest ownership are reused. Names, email, stage, dates and the selected profile never establish ownership of older records.

- Parent/Teacher reads require a valid selected registered learner; missing/invalid selection fails closed rather than falling back to guest.
- A signed-in local account without its scope token sees no history; reading does not generate a token or assign records.
- Guest sees only explicitly device-guest records. Null/blank/unknown owners remain stored but withheld.
- Malformed containers/records, unsupported stages and invalid answer indices are withheld. Reads never repair, delete or rewrite records. A write refuses a corrupt container instead of replacing it.
- Appends retain every existing JSON record and unknown field. The former global 20-record eviction is removed so one learner cannot evict another or discard ambiguous legacy evidence. Retention/storage growth remains a separate design limitation.
- Concurrent additions serialize; duplicate `(sessionId, learnerScopeId)` submissions do not create extra records. Storage key/format and the practice writer's explicit owner remain unchanged.

There is no migration, reassignment or recovery guess. Unowned records may stop contributing to displayed totals, but stay stored. Attribution requires genuine ownership evidence and a separate reviewed process. A local account slot or Parent PIN is not authenticated parental ownership.

## Every completed-history read path

| Consumer | Protection |
|---|---|
| Canonical/Home completed totals | Scoped load; owner switch synchronously clears cached counts, reloads and rejects older async results |
| Journey | Scoped load and keyed SessionHistoryScope reset |
| Family Progress Snapshot | Scoped load; keyed reset discards pending projections |
| What Your Child Is Learning | Scoped load and keyed reset |
| Parent Cheat Sheet, PDF input, drill suggestions | Scoped load and keyed reset, retaining existing PIN boundary |
| Continue Learning completion detection | Existing load now scoped; existing checkpoint ID/scope checks retained |
| Developer Parent Intelligence | Existing explicit learner-scoped committed-ID/progress projection was already strict; unchanged and regression-tested |
| Practice summary | Existing session-scope guard retained; question order, answers and checkpoint writer unchanged |

SessionHistoryScope disposes previous FutureBuilder snapshots/callbacks on identity change. History writes refresh canonical counts. Tests use same-name profiles to demonstrate IDs determine ownership. Parent views are read-only. Existing explicit sign-out/full-reset deletion contracts remain unchanged; neither was invoked on any installed app.

## Availability corrections

| Surface | Final behaviour |
|---|---|
| Home banner | Practice, labs and saved resume available; AI Tutor/Oxford not yet available |
| Onboarding/Profile footer | Local practice and saved progress; no adaptive-planning claim |
| Topics | Fabricated progress bars, static Recommended filter and hard-coded Next up removed |
| Tutor route | Availability-only screen; previous preset-response screen is not a verified AI tutor. No text input, inference, tip/credit consumption or upsell |
| Upgrade route | Availability information and existing pack link, with no subscription unlocking missing features |
| Oxford cards/catalog | Not yet available; no subscription unlock |
| GCSE selector | Existing Foundation/Higher options explicitly disclose the same shared KS4 pool; visible notice refuses separate tier-paper/exam-board calibration claims |
| Separate GCSE pack cards | Not yet available as independent tiers; shared KS4 practice remains available |
| Pack intro, Tutor Credits, Home pack CTA | Available stage practice distinguished from unavailable features |
| Explore/Release Notes | Current AI/premium/Oxford availability claims corrected |

No learning engine, lesson, assessment mode, paid feature, prerequisite router, mastery score, new curriculum activation or evidence policy is introduced. Question selection, answer keys, exact-topic eligibility, profile IDs, checkpoint keys, Android identity and native guards are unchanged.

## Localisation and compatibility

25 new source-language availability keys replace active misleading getters. Old getters remain for compatibility but are not used by these surfaces. Generated Dart localisation output is reproducible with the installed Flutter generator.

Swiss locales use explicitly marked English fallbacks, **PENDING LINGUISTIC REVIEW**, not approved translations. The existing required-review list adds those 25 keys per locale, so deleting markers cannot bypass review. No release-rule algorithm or approval record changes. Pending totals: de_CH 593 / fr_CH 571 / it_CH 495 = 1,659, with zero approvals. The existing 70/71/71 untranslated-key inventory remains unchanged and is still a release blocker.

No pubspec/lockfile, lesson payload, curriculum mapping/approval, Android configuration or private research changes. Generated untranslated diagnostics are excluded from the commit.

## Remaining limitations and device readiness

Host results are in `docs/qa/MI_PRODUCT_22_HOST_ACCEPTANCE.md`. No APK build, installation or Pixel/Lenovo access occurred. The accepted vc9 APK is preserved at SHA-256 `616fc3929aa31970bd2693d20577aef67c4741179d160d5f1381ad98751cec22`; its physical acceptance applies to the older source, not these fixes.

Future separately authorised device checks should cover two synthetic learners, same-name profiles, legacy withholding, cached Family/Parent views, new completion, Save & Exit/cold Resume, unavailable Tutor with unchanged credits, shared-pool labels, Back and 200% layouts. Compare stored records before/after: withholding an unowned record from a view is expected; erasing it is not. Never install an older version over product01 vc9.

Unowned records cannot be safely attributed. Local separation is not authenticated identity. App-wide streak/fuel counters retain their existing scope; they are not proof of learner-owned completed-session history. Storage retention can grow. Missing explanations and tier-specific content remain separate work. Rolling back to the old reader restores its unsafe global view despite storage-format compatibility.
