# MI-PARENT-11 — Controlled integration candidate

**Candidate prepared; technical acceptance: BLOCKED / NO-GO. Development merge: NO-GO pending R11-1 and separate authorisation. Educational acceptance: NO-GO. Public release: NO-GO.**

All application regressions pass, but the stricter Phase 3 requirement that no unapproved curriculum assets be physically included in release artifacts is not met. The produced release APK contains ten curriculum payload files with no educator approval records and no production-enabled lessons. Off navigation is not physical asset exclusion. This is inherited from the target, not introduced by the Parent Intelligence delta. No curriculum content or approval was changed to make a check pass.

## Exact source and ancestry

| Item | Identity |
|---|---|
| Accepted parent source | `9c9c53453066f0aa5386a30d3937aed006f37c63` on integration/mi-parent-09-pixel |
| Parent 09B tested implementation | `4bce0eaa63a061c14d7d6eab103cafb72ce21d45`; source tip adds only its report |
| Live development target | `fc4eb963097d8b2a8cf01953b0d9f4db052f0f31` on feature/math-intelligence-v2; rechecked 2026-12-19T17:21:02.5662709+00:00 |
| New branch | codex/mi-parent-11-integration-candidate |
| New worktree | <workspace>/Quantumlab/apps/edex/unified_math_tutor_parent11 |
| Initial accepted-parent replay tip | `3b0f817` (tree identical to 9c9c534 before integration hardening) |
| Tested source/test/CI candidate commit | `706ab14d47af7767766b015fd41b7ebd0fb5611a` |
| Report commit / final branch HEAD | Documentation-only successor, recorded in delivery and final local `head-summary.json`; it is not self-embedded in this document |
| Merge-base with current live target | `fc4eb963097d8b2a8cf01953b0d9f4db052f0f31` |
| PR #16 | Open, unmerged; `6cf66749b4a52b562f82674f94ba9231e9c512a7`, base fc4eb96 |
| Protected local target checkout | `5f49c50d97c035bafa04aacbb13f9a81f0c1cb45`, 24 existing dirty/untracked files; not used as a base |
| Protected WIP | `4f7d9f45d103a307ce08bd050eefac409b0a973d`, retained unchanged |

The live target has not advanced and has no equivalent parent implementation. All fourteen accepted source commits were inspected and cherry-picked in order into a new clean worktree from the actual live target. No branch merge was performed; no conflicts or manual resolutions occurred. Source runtime, Android configuration, assets, Dart tests and dependency manifests match 9c9c534 exactly. No PR #16, experimental verified-tutor/security code or protected WIP was integrated. PR #16 remains a separate pending line; if it merges first, re-audit the router and checkpoint/resume contracts against the new target.

| Accepted source commit | Replayed candidate commit | Subject |
|---|---|---|
| 3e91aa1f5726652809c8251b371c51018327660a | 213c7221203b442c9c4536ed84b053b36e0b52f3 | feat(parent): add developer-only Parent Intelligence pilot |
| 95351236912e9f6744ca9a7eaeb6cb71a9f58465 | 972e60225b0964c76682772d3af0530dd8ad41b0 | Prepare isolated Parent Intelligence Android readiness lab |
| 0dbbc3b703c1661316a941fec0f5034945d09a60 | 0debac501b651e0935551ed1dc4c93c265bfaac5 | Record blocked MI-PARENT-04 Pixel preservation preflight |
| 9d60984ec5694032948d0b2a9b323c1e95bfb1b4 | 9fd170673f4118ed6710becc19321c2cfb93f031 | Add gated five-topic Parent Maths Help pilot |
| 5c9c2c1e636abd6ae10583c0b67acbf8566f69fb | 763e186f9314676f85fb248108d288a13f931efd | Record MI-PARENT-05 host acceptance and exact source pin |
| 8de792fd115db2780d67097a758eb919f41c1a4a | 0700a67c05d589142b2fa11fc12c1ee20ee75316 | Add read-only synthetic learner evidence matching to Parent Intelligence |
| 52ecc0dad94e197c24d1eb5a835405189f5b9c7b | 5482704c862baabcaa50f3b3fbfe2aa976dc4561 | Record MI-PARENT-06 host acceptance and verified source pin |
| 098e992097ed9606cdad71674ece334f8d065436 | bf8c6d2b7be133f4d80e424717240ed3ed588299 | feat(parent): connect the Parent Intelligence learning journey |
| f14e4904f255f6e42ea911ca58e87d1f501c3359 | c18d38489559d01bd14aea74078643f5862d5855 | docs(parent): record MI-PARENT-07 journey integration and host acceptance |
| 1a7e467d5e82d86e8855bd0e403743cece1fe68c | 6365e85bc917087817e17882498be4c8b089acbb | fix(parent): evidenced guide mapping and algebra content corrections |
| 23713d731d58b6d6acc92bd2e7f26db80d07e06f | 958d6c81b84d9ffffbfedf775f922c80024d7b53 | docs(parent): record MI-PARENT-08 educational mapping and host acceptance |
| ef452e1f932477749f2d049c16fccb22707138a9 | 53b3d4a9cb3ec21e1bdba17f9470e9ee1346ee49 | docs(parent): record MI-PARENT-09 isolated Pixel acceptance |
| 4bce0eaa63a061c14d7d6eab103cafb72ce21d45 | 19673728d046e561616a2bb685d44f1b79280f97 | test(parent): add MI-PARENT-09B synthetic no-guide lab fixtures |
| 9c9c53453066f0aa5386a30d3937aed006f37c63 | 3b0f81771851f367b4ed5c1ff847dc3227e686f7 | docs(parent): record MI-PARENT-09B no-guide Pixel acceptance |

## Integration-only hardening

After focused checks, commit `706ab14d47af7767766b015fd41b7ebd0fb5611a` changes only:

- `.github/workflows/flutter-ci.yml`: enabled pilot, isolated lab and explicit prod/UAT parent test matrices, retaining all three existing required jobs and pinned dependencies.
- `scripts/check_release_isolation.py`: six parent-specific absent markers, in addition to the eight existing markers.
- `scripts/test_check_release_isolation.py`: parent marker inventory and CI matrix regression controls. Existing negative controls inject every marker in Latin-1/UTF-16.

No parent behaviour, mapping, question content, learner progress writer, package dependency, production identity, renderer, generated localisation or educational decision changed. This source hardening closes the two Parent-specific MI-PARENT-10 coverage gaps. It does not fix the inherited broader curriculum-asset packaging gap found by the stricter inspection below.

## Access, data and compatibility

- Debug + resolved ENV=dev + explicit MI_PARENT_PILOT; lab additionally requires MI_PARENT_ANDROID_LAB. Default-off, prod/UAT and release reject the pilot. Conditional route/Profile entry and in-screen guard remain unchanged.
- Parent/Teacher role plus existing Tools/PIN gate, without the Family Studio grace bypass. Local role/PIN is not authenticated or legal parent-child ownership.
- Guide recommendations remain synthetic-profile only. Selected-profile scoped evidence, stale-reply rejection, context clearing and read-only projections are retained. No new learner attempts, answer changes, resume-count changes, progress migration, inferred mastery or real-family activation.
- Existing checkpoint/restoration service behaviour is preserved. This does not integrate the pending PR #16 Home/Continue Learning work or claim to fix its separate product issues.
- Subtopic/lesson mapping remains exact: algebra sequences and simplify/substitute, mixed unsupported checkpoints and KS3 coordinates select no guide. Geometry is KS2 browse-only. All five guides remain educator-review pending.
- Parentlab03 remains an independent debug-only Android identity, with exact target/defines, additive v2 synthetic store and refusal of unknown/interrupted stores. Existing curriculum, product01 and 3D/GPU gates remain intact.

## Validation

Fresh runs at candidate code commit `706ab14d47af7767766b015fd41b7ebd0fb5611a`:

| Suite | Outcome | Ignored evidence log |
|---|---|---|
| host-prerequisites | 47 passed | `candidate-host-prerequisites.log` |
| analyze | No issues | `candidate-analyze.log` |
| full-suite | 6067 passed / 8 existing skips | `candidate-full-suite.log` |
| parent-default | 150 passed | `candidate-parent-default.log` |
| parent-pilot | 243 passed | `candidate-parent-pilot.log` |
| parent-lab | 255 passed | `candidate-parent-lab.log` |
| parent-prod | 150 passed | `candidate-parent-prod.log` |
| parent-uat | 150 passed | `candidate-parent-uat.log` |
| progress-resume-profiles | 158 passed | `candidate-progress-resume-profiles.log` |

Additionally: 79 Windows Python release/governance unit tests pass; all 13 native Gradle guard cases pass with expected allow/refusal reasons; the CI YAML parses with three existing jobs and all three new parent steps; all 109 local shared-package files match CI's pinned revision fa43770a6f9f4525f89391e7fd18c394025fd6a4 allowing CRLF/LF normalisation. Counts overlap and must not be summed as unique tests. Host, not remote CI, was executed.

The final documentation-only branch head is rechecked using the same suites; exact final-head records are outside Git in `build/mi_parent11/head-summary.json` and `head-governance.log`. No passing result is claimed for the strict curriculum-asset audit: it remains FAIL.

## Actual release-isolation evidence

Engineering artifact: `build/app/outputs/apk/release/app-release.apk` (also copied by Flutter to outputs/flutter-apk). Built from `706ab14d47af7767766b015fd41b7ebd0fb5611a` using Flutter 3.47.7 / Dart 3.13.5, cached Gradle 8.14 and release-specific Flutter configuration, ENV=prod and a one-day throwaway signer. It was never installed or distributed; production approval was not granted.

- SHA-256: `e114644c7d2a526ed960308a4ca4d76175cc55a4e0f469cf9d1201a0c6e94d1f`.
- Package com.quantumlab.mathtutor.gb, versionCode 1, versionName 1.0.0 (unchanged pubspec; not a production update).
- Signer CN=MI-PARENT-11 CI isolation only, O=Not for distribution; SHA-256 `3f2153c95dd68c86ca692feba155595faa8993fc6162ccd6ab4f77fa01c49d43`.
- Temporary key.properties and private keystores removed; no production signing credentials used.
- AOT marker/entry check: PASS, all 14 developer-only markers absent, all 3 search controls present; no private research/candidate-archive entry leakage found by that check.
- All six parent markers are present in the sealed accepted lab APK, proving the parent search positive control.
- Flutter GPU manifest flag: absent, PASS.
- **Strict curriculum-payload exclusion: FAIL, R11-1.** The existing marker/entry scanner has no general approved-lesson payload policy and passing it does not prove all Phase 3 conditions.

### R11-1 — Physical draft curriculum payloads remain bundled

Trusted source `assets/lessons/approvals.json` has zero approval records; existing lesson policy evaluation has production enabled=[] and no configuration problems. Actual APK membership includes these ten unapproved or not established-as-production-approved payloads:

- `assets/flutter_assets/assets/lessons/ks3_algebra_structures.json`
- `assets/flutter_assets/assets/lessons/ks3_ratio_structures.json`
- `assets/flutter_assets/assets/lessons/lc1_ks3_ratio_foundations.en-GB.json`
- `assets/flutter_assets/assets/lessons/lc1_ks3_ratio_foundations.json`
- `assets/flutter_assets/assets/lessons/lc2_ks3_ratio_assessment.en-GB.json`
- `assets/flutter_assets/assets/lessons/lc2_ks3_ratio_assessment.json`
- `assets/flutter_assets/assets/lessons/lc3_ks3_linear_equations.en-GB.json`
- `assets/flutter_assets/assets/lessons/lc3_ks3_linear_equations.json`
- `assets/flutter_assets/assets/lessons/lc4_ks3_coordinates_translation.en-GB.json`
- `assets/flutter_assets/assets/lessons/lc4_ks3_coordinates_translation.json`

The index and approvals JSON metadata are two additional members, counted separately. Eight files are lesson/assessment payload variants and two are structures files. Runtime availability being off does not remove their bytes from the artifact. No private source-book prose was added by this branch; the failed requirement concerns inherited curriculum payload inclusion.

**Smallest follow-up proposal, not implemented:** use the existing trusted lesson availability/approval evaluation to drive deterministic release-bundle staging/omission before signing; preserve source JSON and debug/lab assets; keep asset manifests/index references consistent; extend the existing artifact scanner and negative controls to reject bundled unapproved payloads. Rebuild and verify the actual release ZIP. This is build-policy/content-distribution work, not permission to approve lessons or silently delete curriculum source files. Ad-hoc post-signing ZIP editing is not a solution. Recheck historical progress when approved/unavailable content changes; never erase records.

This blocker can be closed by correct omission without obtaining educator approvals. It is a technical packaging contract failure, not a general rule that every educational-release limitation blocks a default-off development integration.

## Preservation and historical device evidence

The protected 24 file hashes, protected HEAD/WIP ref, accepted 09B APK and all 109 shared dependency files are unchanged. Source parent worktree remains clean at 9c9c534. Pubspec/lockfile, checked-in localisation/approvals, lesson/question assets and renderer Git blobs are unchanged. Tool-generated inventory/plugin/EOL differences are discarded or normalised only when matching committed blob bytes; nothing is approved or committed from them. Logs and private seals remain ignored.

MI-PARENT-09 and 09B seals reverified 152/152 and 131/131, zero missing/mismatched files. The accepted lab APK hash remains `2d747a90773af958dfdff960d9c1809fcb6a80e425f78b670698e31d91c76fbb`. Together these reports document all twelve journey steps, including the no-guide case. No device was accessed this milestone. Human TalkBack, Lenovo/tablet hardware, device dark theme and new-profile 200% physical checks remain as previously deferred/not repeated. No real ownership or learner validation is established.

## Remaining gates and rollback

Do not seek a development merge until R11-1 is closed and revalidated. Even then a separate merge authorisation, current target check, fresh required remote CI and independent approving review remain mandatory. No push, PR creation or protection override occurred here. The three required contexts remain Analyze and test (Flutter 3.47.7), Release and localisation gate scripts, and Release build isolation (throwaway signing).

Five educator decisions, real-family identity design, developer-copy localisation, deferred physical accessibility and minor F-09B-1 wording remain separate release/product limitations. The production linguistic gate still refuses 1,584 pending drafts; no approval was fabricated. Educational/public release stay NO-GO even after a future packaging fix.

The isolated candidate may be retained for review; do not reset or stash the protected checkout. If a later authorised merge is performed, rollback is a reviewed PR with `git revert -m 1 <merge-commit>` plus the same CI/review, not a protected-branch reset, APK downgrade, uninstall or preference reset.
