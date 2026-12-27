# MI-PRODUCT-22 — Host acceptance

20 December 2026. Baseline `473d42f841fa25ab9e15a2ca6f727e2f3639258e`; isolated branch `codex/mi-product-22-integrity-availability`. Accepted defect evidence: MI-PRODUCT-21 commit `0625d777174476d717028eafb6e39a1b8b6c541a`. This document does not claim device acceptance.

**Host technical acceptance: PASS.** Final structured full-suite audit confirms 6,197 passed, 9 existing skips, 0 failed, including the new ownership/corruption/Family/Parent regressions.

Educational acceptance: **NO-GO**. Public release: **NO-GO**.

## Required evidence

| Requirement | Result and evidence |
|---|---|
| Correct owner/cross-profile reads | Exact registered learner scope only; same-name A/B profiles, invalid selection, guest and opaque local account tested |
| Legacy/unknown ownership | Withheld, never reassigned; raw preference unchanged on read and preserved through append |
| Corrupt history | Invalid containers/records/stages/indices withheld; append refuses corrupt container instead of replacing it |
| Retention/idempotency | Concurrent writes serialize; same session/owner deduplicated; old records and another learner survive more than 20 new additions |
| Cold restart | Saved selected profile and history reload to the same owner |
| Stale async/cache | New owner never receives pending old-owner result or cached FutureBuilder snapshot |
| Summary/Home/Journey | Owner-filtered totals; canonical counts clear immediately on switch and refresh on completion; existing summary scope guard retained |
| Family/Parent views | Actual Family topics and PIN-gated Parent Cheat Sheet tested across A/B switch; reads leave history byte-identical |
| Developer Parent read-only boundary | Existing explicitly scoped projection retained; synthetic Parent journey/progress regressions pass |
| Practice/Resume/Back | Existing exact-position/order/answer, idempotency, profile switching and keyboard/large-text regressions exercised by full suite |
| Availability | Explicit missing AI/Oxford/tier-specific content; shared KS4 pool disclosed; no old ALI slogan/static Recommendations/progress |
| Paid Tutor | Route has no input/credit spending and no purchase flow; preference snapshot unchanged during availability rendering |
| Layout/localisation | New availability screens in light/dark, portrait/landscape, 100%/200%; source-language fallback present across supported locales |
| Curriculum/release isolation | No new assets, lesson enablement or evidence policy; existing governance/negative ZIP and native guard tests retained |

## Executed verification

Installed Flutter 3.47.7 / Dart 3.13.5 was used explicitly; dependency resolution was offline. Git Bash was added only to the test process PATH for the existing sha256sum build-guard tests. No system PATH changes or downloads.

| Check | Outcome | Private evidence |
|---|---|---|
| Full Flutter suite, final implementation | 6,197 passed /9 existing skips /0 failed | full-suite-verified.log; final JSON audit recorded separately |
| New integrity, canonical and availability focused tests | 48 passed | focused-verified.log |
| Analyzer | No issues | analyze-acceptance.log |
| Parent pilot opted in | 270 passed | parent-pilot.log |
| Parent isolated lab opted in | 282 passed | parent-lab.log |
| Parent production refusal | 177 passed | parent-prod.log |
| Parent UAT refusal | 177 passed | parent-uat.log |
| Python localisation/release-build/asset-isolation/GPU governance | 103 passed | governance-final.log |
| Real development linguistic-approval gate | Exit0; pending reviews reported | l10n-dev.log |
| Real production linguistic-approval gate | Expected exit1, production refused | l10n-prod.log |

Counts overlap and must not be summed. The added integrity suite covers the defensive history checks; the broad Parent variants were also exercised during implementation. Final test identities/results and source/evidence hashes are sealed in ignored build/mi_product22. Temporary negative-control APK/ZIP fixtures in governance tests are not a built application or release acceptance. Expected FAIL text from negative controls does not mean the 103-test suite failed.

Initial runs caught legacy test expectations for the removed ALI slogan, old GCSE labels and an absent Git Bash path. Tests now assert the corrected copy and preserved selection semantics; build guards were not weakened. Defensive index/stage validation was then added and the full suite repeated. No test was skipped to hide a failure.

## Release and localisation status

25 availability source keys have explicitly unapproved English fallbacks in de_CH/fr_CH/it_CH and are added to the existing required-review list. No reviewer, date, approval or translated text was invented. Marker removal alone still cannot approve them. Production has 1,659 pending entries (593/571/495), zero approvals and the inherited untranslated-key gaps. Existing approval/gate algorithms, production feature flags, Android build guards and lesson approval configuration are unchanged. Host engineering PASS does not authorise release.

## Preservation and device boundary

Protected checkout HEAD/status/dirty-file hashes, paused MI-CORE-01 files and WIP object are compared with the before seal. The vc9 APK must remain SHA-256 `616fc3929aa31970bd2693d20577aef67c4741179d160d5f1381ad98751cec22`. The target branch, question packs, lesson assets, approvals, dependencies and native configuration are unchanged. Only the isolated branch receives the implementation and these reports.

No Pixel/Lenovo/ADB access, APK build or installation, source-book processing, PR, push, merge, public activation or educator approval. Existing production learner data was never read or written by this milestone. Tests use mocked/synthetic storage only. Generated untranslated diagnostics are restored and excluded from the commit.

Remaining limits: ambiguous historical records remain inaccessible in learner-specific views; no automatic attribution; local profiles/PIN are not parental authentication; retained storage has no new eviction policy. New physical acceptance requires separate authorisation and a safely increasing product01 version. The accepted vc9 physical evidence is not acceptance of MI-PRODUCT-22.

The local source/report commit is recorded in delivery and the private verification seal; no self-referential commit hash is embedded here.
