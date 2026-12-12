# MI-INT-02I — Pixel 6a post-rotation memory acceptance

| Item | Value |
|---|---|
| Date | 2026-12-12 |
| Plan | `docs/integration/MI_INT_02I_ROTATION_MEMORY_PLAN.md` (`169600a`) |
| Build | vc7 profile APK `951e7a5d…` (source `6809c82`), reused, not rebuilt |
| Rollback | R1 vc3 `bbdea951…` (`daae342`), restored |
| Device | Pixel 6a, shared test device; serial not recorded |
| Private evidence | `qa_evidence_private/MI_INT_02I_DEVICE_2026-12-12/` (148 files, `SHA256SUMS` verified) |
| Limits (unchanged) | Active scene ≤ 150 MB, retained at 15 s ≤ 120 MB, safety stop > 250 MB above baseline |
| **L-1 outcome** | **ESCALATED**: the plan's growth test for arm C was crossed by a small margin, and session 2 stopped. See §7. |
| Educational acceptance | NO-GO |
| Public release | NO-GO |
| Human TalkBack | NOT TESTED (not required) |

## 1. Summary

- **Session 1 completed** (arms A, B, E, C, D and B2):
  - 0 errors, no stop condition;
  - one process and one Dart isolate throughout, so the engine was reused.
- **Session 2 stopped** before any arm ran (S2B and S2A not measured):
  - cause: the display was in landscape at cold start, so portrait-coordinate hub navigation failed;
  - no memory or safety cause;
  - it was not retried, per the owner's instruction.
- **Retained memory at 15 s exceeded 120 MB** in B (+137.0) and in D visits 2–5 (+120.3 to +122.6).
  - Within the limit: A, E, C, B2 and D visit 1.
- **Active scene exceeded 150 MB** at B_port (+152.5), C_rt3 and C_rt5 (+150.3).
- **Growth:**
  - C's GL mtrack rose 2.03 MB per round trip from round trip 1 to 5, against the plan's 2 MB criterion. The rise was one step between round trips 1 and 3, then flat from 3 to 5.
  - D's retained values were bounded.
- **Responsiveness** met the plan's criteria.
- **Preservation passed.** R1 vc3 was restored in place. App identities, packages, settings and reverse ports are identical, and the learner data was preserved.

## 2. Preflight

| Check | Result |
|---|---|
| adb | One authorised device, one host adb server |
| Exclusive use | At first connection the screen was locked, and another session's app (a separate Quantum Lab UAT package, installed 2026-12-11) was in the foreground. Its adb commands had ended 48 min before this run. I paused and asked; the owner confirmed the device was free before I continued. |
| Foreign adb activity during the run | **None.** The streamed logcat (07:15:23–07:58:33) and the device buffer (07:51:46–07:59:59) were reviewed. Every request was this run's own; the only package install in the window was the R1 restore at 07:58:49. |
| Battery / thermal | 100%, status 0 |
| APK hashes | vc7 profile `951e7a5d…`, R1 `bbdea951…`: both match |
| Pre-snapshot | Matches the 02H end state, plus the other session's app (21 identities) |
| Settings | Font scale 1.0, accelerometer_rotation 1, user_rotation 0, night mode off, animations 1.0, accessibility off |
| vc7 install | `install -r`, versionCode 7, `1.0.0-uat.mi02h.6809c82.3d-perf`; learner preferences unchanged |
| Prep scripts | `mi02i_rotation_protocol.sh`, `mi02i_summarise.py`, `present.py`: `SHA256SUMS` OK |

## 3. Session 1 results

**Baseline:**
- hub at 60 s (B0_hub_t60): PSS 222.9 MB, GL mtrack 21.2 MB;
- the earlier B0_hub_t0 reading was 26.5 MB higher, so the baseline was still settling between the two readings;
- all values below are relative to B0_hub_t60.

### 3.1 Retained memory after exit (MB above baseline)

| Arm | PSS 15 s | 60 s | 120 s | 300 s | GL 15 s | GL 300 s | 120 MB limit at 15 s |
|---|---|---|---|---|---|---|---|
| A (control) | +99.5 | +99.3 | +99.2 | +99.2 | +68.0 | +68.0 | within |
| B (rotation) | **+137.0** | +137.0 | +137.0 | +134.4 | +95.2 | +95.2 | **OVER** |
| E (background, no rotation) | +95.9 | +95.8 | +95.8 | +95.5 | +60.1 | +60.1 | within |
| C (5 round trips) | +93.6 | +93.5 | +91.3 | +91.3 | +61.5 | +61.5 | within |
| D (after the 5th visit) | **+120.7** | +120.2 | +120.2 | +120.2 | +89.5 | +89.4 | **OVER** |
| B2 (repeat of B) | +96.3 | +96.2 | +96.2 | +85.9 | +65.3 | +65.2 | within |

D's 15 s values per visit (PSS / GL):

| Visit | PSS | GL | 120 MB limit |
|---|---|---|---|
| 1 | +119.4 | +89.9 | within |
| 2 | **+122.4** | +91.5 | **OVER** |
| 3 | **+120.3** | +89.4 | **OVER** |
| 4 | **+122.6** | +91.7 | **OVER** |
| 5 | **+120.7** | +89.5 | **OVER** |

### 3.2 Excess over control A at 15 s

| Arm | PSS | GL mtrack |
|---|---|---|
| B | +37.5 | +27.2 |
| D | +21.2 | +21.4 |
| B2 | −3.2 | −2.8 |
| E | −3.6 | −7.9 |
| C | −6.0 | −6.5 |

### 3.3 Active scene (MB above baseline, 150 MB limit)

| Checkpoint | PSS | Result |
|---|---|---|
| B_port | **+152.5** | **OVER** |
| C_rt3, C_rt5 | **+150.3** | **OVER** |
| D_e5_scene | +145.9 | within |
| B2_port | +141.1 | within |
| E_scene | +140.7 | within |

The arms run in sequence in one process, so each arm starts from the level the previous arm left:
- B_hub0 +99.3;
- E_hub0 +134.4;
- B2_hub0 +120.2.

The active peaks therefore include carry-over.

### 3.4 Plan §6 questions

| Question | Result |
|---|---|
| Does the excess reproduce? (B, B2 and S2B > A + 5 MB GL) | **Mixed.** B yes (+27.2); B2 no (−2.8); S2B not measured. D, which also rotates, showed +21.4. |
| Rotation or background? | E shows no excess (−7.9 GL). The background step does not explain B's excess. |
| Growth across rotations (C) | **Criterion crossed.** GL mtrack: rt1 +118.3, rt3 +126.4, rt5 +126.4. That is 8.1 MB over 4 round trips, 2.03 MB each, against a criterion of more than 2 MB. The rise is a single step from rt1 to rt3; rt3 to rt5 changed by 4 KB. C's own retained 15 s value (+93.6) was within the limit and below A. |
| Growth across entries (D) | **Bounded.** The 15 s values move between +119.4 and +122.6, with no steady rise (+1.3 MB from visit 1 to 5). |
| Does it fall over time? | **Not while idle.** From 15 s to 300 s, B fell by 2.6 MB of PSS and D by 0.4 MB; GL stayed flat. The excess was released by the **next scene visit**: after B, E's 15 s was +95.9 (from E_hub0 +134.4); after D, B2's 15 s was +96.3 (from B2_hub0 +120.2). B and D did not reach A's level while idle. |
| Memory category (≥ 80% of the excess in every rotation arm) | **Not met.** GL mtrack is the largest share: about 72% of B's excess over A, and about 100% of D's. B falls short of 80%; native heap and private other make up the rest. |
| Responsiveness | **Within criteria.** See §4. |

**Interpretation (inference, not measured):**
- The extra memory sits in driver-level GL mtrack.
- It stays flat while the hub is idle and is released by later scene activity.
- This is consistent with disposed GPU objects waiting for Dart garbage collection, which runs on its own schedule. flutter_scene's `releaseTexture` is a no-op, so GPU release depends on that collection.
- Forced collection was not authorised, so uncollected objects cannot be separated from a live cache.
- Per plan §7, this is not called a Dart leak.

## 4. Responsiveness

**SurfaceFlinger presentation, Flutter BLAST layer** (about 2 s per capture, 60–62 intervals, 16.67 ms period):

| Capture | Missed vsync | Max interval |
|---|---|---|
| Scene / resume / exit (A, E, B, B2, C) | 0–1.7% | 33.4 ms, except C_exit 66.7 ms |
| During rotation (B, B2, C round trips) | 0–3.2% | 33.4 ms |

- Steady state is at least 98.3% on time, with no interval over 100 ms: **within the criterion**.
- The rotation intervals are reported only; no threshold is approved for them.

**Per-visit FrameTiming (FLIGHT3D_PERF), 10 visits, diagnostic:**
- build p99: 11.61–13.77 ms (limit ≤ 14); max 55.38 ms;
- raster p99: 9.66–11.72 ms (limit ≤ 12); max 37.08 ms;
- renderer initialisation: 403.3 ms cold, 38.7–75.0 ms warm;
- no asset failures; no renderer fallback.

## 5. Engine continuity

- **Session 1:**
  - one process id and one Dart main isolate at every checkpoint (engine reused);
  - one cold `START` with `Displayed` at 07:15:26;
  - E's foreground return at 07:30:25 resumed the existing activity (no `Displayed` line).
- **Session 2:** cold start at 07:58:05, then stopped (§6).
- No crashes, ANRs, `E/flutter` lines, low-memory kills or thermal events.

## 6. Session 2: not completed

| Item | Value |
|---|---|
| Time | 07:58:02 start; 07:58:20 `STOP: hub navigation` |
| Cause | After cold start, the UI was laid out in landscape (bounds up to x = 2400). Auto-rotate was on (the recorded setting) and the display followed the phone's physical position. The protocol's taps assume portrait, so navigation to the Interactive Labs hub failed. |
| Memory / safety | No cause. No arm had started. |
| Action | Stopped and restored, with no retry, per the owner's instruction. The rotation lock was restored by the exit trap (1/0). |
| Consequence | The order check (S2B before S2A in a fresh process) is **missing**. Whether B's excess depends on what ran before remains unanswered. |
| Protocol note for any rerun | Lock portrait (`user_rotation 0`, auto-rotate off) before the cold start and restore it afterwards. This changes the protocol and needs owner authorisation. |

## 7. L-1 outcome

**ESCALATED**, on the plan's §6 wording:
- **The growth criterion was crossed.**
  - C's GL mtrack rose 2.03 MB per round trip against "more than 2 MB".
  - The margin is 0.03 MB. The rise is one step that then plateaus (rt3 = rt5).
  - The measurement is active-scene memory; C's retained 15 s value was within the limit.
- **The run stopped.**
  - The session 2 stop (navigation) is not one of the §4 stop conditions, but it ended the protocol early. The order check is missing.

**Evidence that would otherwise support "open, characterised"**, for the owner's consideration:
- the retained excess exceeds 120 MB in B and D but is bounded across D's entries and C's later round trips;
- it was released by the next scene visit, although not while the hub was idle;
- E rules out the background step;
- responsiveness is within the criteria.

**Not supported:**
- **Close.** The retained limit was exceeded in B and D, and the active limit at three checkpoints.

**Unchanged:**
- The limits (150 / 120 / 250 MB) and earlier results, including 02H's 140/100 MB figures and the §9 provisional budgets.
- L-1 is **not closed**.

**Per the plan, the result goes to the owner before any further 3D use.** Decisions for the owner:
1. Accept the escalation as recorded, or reclassify it as open-characterised given the 0.03 MB margin and the plateau.
2. Rerun session 2 with a portrait lock at session start (protocol change).
3. Separately authorise instrumentation, for example wiring flutter_scene `takeMemoryReport()`. This would need code and a rebuild.

## 8. Restore and preservation

| Check | Result |
|---|---|
| R1 restore | `install -r -d`: versionCode 3, `1.0.0-uat.mi02.daae342`, in the foreground |
| App identities | 21 / 21 identical |
| Package list, settings, reverse ports | Identical. Rotation 1/0, font 1.0, night off, animations 1.0, accessibility off. |
| Learner preferences | 39 → 39 keys. Only `flutter.captain_number_mission_date` changed (2026-12-11 → 2026-12-12, the app's daily rollover). |
| Learner files | Unchanged, except app-managed artefacts (`res_timestamp`, ART `profileInstalled` marker), as in 02G and 02H |
| Prohibited operations | None used: no forced collection, no trim-memory, no uninstall, no `pm clear`, no PIN change, no data clearing |
| Host logcat streams | Both stopped by process id; none remain |
| Evidence path incident | One host-side file (`adbd_requests_post.txt`) was first written into the 02E_R2 folder, because a helper reset the evidence variable. It was moved into the 02I `post/` folder. It was never in the 02E_R2 seal, which still verifies. |

## 9. Host verification

| Check | Result |
|---|---|
| 02I evidence `SHA256SUMS` | OK, 148 files |
| Device serial in the evidence, prep scripts and this report | None |
| 02I prep, 02H device and 02E_R2 seals | OK |
| APKs | vc7 profile `951e7a5d…`, vc7 debug `661fff98…`, R1 `bbdea951…`: preserved |
| Protected checkout | HEAD 5f49c50, 24 entries, fingerprint `6ffe17451c970287`: unchanged |
| Cockpit checkout | 5d3a134, 159 entries: unchanged |
| Integration worktree | Clean at `169600a` before this report; no code changed |

## 10. Limitations

- One device, one session completed. GC timing is nondeterministic, and B and B2 differed (+27.2 vs −2.8 GL over A) within the same process.
- Sequential carry-over affects the active peaks and the hub levels between arms.
- The baseline was still settling between t0 and t60 (26.5 MB).
- The session 2 order check is missing.
- GL mtrack is driver-level: no per-object GPU attribution.
- No memory-pressure signal, so what the system would reclaim under pressure is unknown.

---

# Addendum A — Owner disposition and Session 2 retest (2026-12-12)

*Added after report `8e674f3`. Sections 1–10 above are preserved unchanged, as are all historical measurements and their evidence.*

## A.1 Owner disposition

| Item | Record |
|---|---|
| Protocol verdict | **ESCALATED** (§7), preserved unchanged |
| Owner management disposition | **OPEN WITH CHARACTERISATION** |
| L-1 | **OPEN.** Not a PASS. |
| Thresholds | Not waived and unchanged: active ≤ 150 MB, retained at 15 s ≤ 120 MB, growth ≤ 2 MB per round trip, safety stop > 250 MB |
| Authorised next step | Session 2 only (B, then A, in one fresh process). The only protocol adjustment is to lock and verify portrait before the cold start. Session 1 is not repeated. |

## A.2 Retest execution

| Item | Value |
|---|---|
| Private evidence | `qa_evidence_private/MI_INT_02I_S2_RETEST_2026-12-12/` (32 files, `SHA256SUMS` verified, no device serial) |
| Protocol | Sealed `MI_INT_02I_PREP` scripts, unchanged; integrity verified before the run |
| Portrait adjustment | `mi02i_s2_portrait_wrapper.sh` (`b13b0705…`, kept with the evidence). It records the rotation state, locks portrait, and **verifies** it (accelerometer_rotation 0, user_rotation 0, display 1080×2400, ROTATION_0). Only then does it call the protocol with `session2`, and it restores the recorded state on exit. |
| Preflight | One authorised device, one host adb server, no foreign adbd activity, R1 vc3 in the foreground, battery 100%, thermal 0. The pre-snapshot is identical to the 02I post-restore state. |
| vc7 install | `install -r`, versionCode 7. The first attempt failed on the host path format before reaching the device; the retry succeeded. |
| Wrapper attempt 1 (10:09:46) | **Aborted by the wrapper's own pre-check** before any device change. The script-integrity check was run outside the prep folder, so its relative paths did not resolve. No portrait lock and no cold start. The rotation state was re-verified at 1/0. Log kept as `wrapper_progress_attempt1_aborted_precheck.txt`. Fixed (check now runs inside the prep folder) and rerun. |
| Attempt 2: portrait | **VERIFIED** at 10:10:21, before the cold start |
| Attempt 2: hub navigation | **PASS.** This resolves the cause of the earlier Session 2 stop. |
| Baseline | B0_hub_t0 PSS 256.0 MB, GL 21.4 MB. B0_hub_t60 PSS 239.1 MB, GL 21.4 MB. |

## A.3 Stop: protocol detector false positive

| Item | Value |
|---|---|
| Time | 10:12:29, at the first `health` check after the baseline, before arm S2B entered the scene |
| Reported condition | `STOP: low-memory kill` |
| Matched line | `10:10:24.659 ActivityManager: Killing 27048:com.quantumlab.mathtutor.gb … stop com.quantumlab.mathtutor.gb due to from pid …`, immediately after `Force stopping com.quantumlab.mathtutor.gb` |
| Actual cause | **The protocol's own `am force-stop`**, which starts the fresh process. It killed the pre-existing process 27048. The detector's pattern `Kill.*com.quantumlab.mathtutor.gb` also matches Android's force-stop log line. |
| Evidence that no low-memory kill occurred | No `lowmemorykiller` or `lmkd` line in the stream. The measured process (27372, started 10:10:27) was still alive after the stop. 0 `E/flutter`, `FATAL EXCEPTION` or ANR lines. Thermal 0. |
| Why Session 1 did not trip it | In Session 1 the app was not running when the force-stop was issued: vc7 had just been installed, so no `Killing` line was logged. The earlier Session 2 attempt stopped at navigation, before the first `health` check. |
| Action | Testing stopped, with **no retry**, per the owner's stop rule. Rotation restored (protocol trap 0/0, then wrapper 1/0, verified). R1 restored. |

**Result:** S2B and S2A were **not measured**. No 15/60/120/300 s values, no graphics-memory changes beyond the baseline, no frame timing (0 `FLIGHT3D_PERF` lines; the scene was never entered). The order-effect question remains **unanswered**.

**Fix required before another retest (needs owner authorisation, because it changes a stop detector):**
- either restrict the kill pattern to `lowmemorykiller`, `lmkd` or a kill line that names the measured process id;
- or start the logcat stream after the force-stop.

## A.4 Restore and preservation (retest)

| Check | Result |
|---|---|
| R1 restore | `install -r -d`: versionCode 3, `1.0.0-uat.mi02.daae342`, in the foreground |
| App identities | 21 / 21. The only difference is the app's own `lastUpdateTime` from the reinstall. |
| Packages, settings, reverse ports | Identical (accelerometer_rotation 1, user_rotation 0, font 1.0, night off, animations 1.0, accessibility off) |
| Learner preferences | **Byte-identical** to the pre-snapshot |
| Learner files | Unchanged, except the app-managed `res_timestamp` and ART `profileInstalled` marker |
| Prohibited operations | None: no forced collection, no trim-memory, no uninstall, no data clearing, no PIN change, no renderer or budget change |
| Foreign adb activity | None; only this run's requests |
| Host logcat stream | Stopped by process id; none remain |

## A.5 Status after the addendum

- Protocol verdict: **ESCALATED** (unchanged).
- Owner disposition: **OPEN WITH CHARACTERISATION**.
- L-1 **OPEN**. Thresholds unchanged.
- The Session 2 order check is **still missing**: the retest stopped on a detector false positive before any arm ran.
- Educational acceptance: NO-GO.
- Public release: NO-GO.
- Human TalkBack: outside this task.

---

# Addendum B — Session 2 retest 2 with protocol v2 (2026-12-12)

*Added after the detector correction `c5942b1`. Sections 1–10 and Addendum A are preserved unchanged.*

## B.1 Execution

| Item | Value |
|---|---|
| Authorisation | Owner approval of the detector correction and a Session 2-only retest (portrait lock before cold start; B, then A). Session 1 not repeated. |
| Protocol | v2 (`MI_INT_02I_PREP_V2`, `SHA256SUMS` verified before the run). The only changes are the PID-aware low-memory detector and the pidof check in `health()`. |
| Portrait | Locked and **verified** at 11:20:23, before the cold start (accelerometer_rotation 0, user_rotation 0, display 1080×2400, ROTATION_0) |
| Private evidence | `qa_evidence_private/MI_INT_02I_S2_RETEST2_2026-12-12/` (66 files, `SHA256SUMS` verified, no device serial) |
| Preflight | One authorised device, one host adb server. No adbd requests between the previous restore (last command 10:14:54) and this preflight (11:18:25). R1 vc3 in the foreground, battery 100%, thermal 0. APK hashes match (vc7 `951e7a5d…`, R1 `bbdea951…`). The pre-snapshot is identical to the Addendum A post-restore state. |
| vc7 install | `install -r` at 11:19:57, versionCode 7 |
| Run | 11:20:23–11:34:41. **Completed** (`DONE`, protocol exit 0), no stop |
| Detector | 3 health checks. Each found the window start at `Start proc 30198` (11:20:29.095) and ignored 1 stale line: the protocol's own force-stop of the previous process 29994 at 11:20:26.640, the same pattern that stopped Addendum A. No lmkd or lowmemorykiller lines at all; no other-app kills. |
| Engine continuity | One process (30198) and one Dart main isolate at all 16 checkpoints (engine reused). 0 `E/flutter`, `FATAL EXCEPTION`, ANR or renderer-fallback lines. Thermal 0. |
| Missing measurements | None. Every checkpoint, presentation capture and per-visit FrameTiming was recorded. |

## B.2 Memory (MB above baseline)

**Baseline:**
- B0_hub_t60: PSS 235.6 MB, GL mtrack 21.5 MB;
- t0 was 8.8 MB higher, still settling, as in session 1;
- S2B_hub0: −0.1 PSS, +0.0 GL. S2B therefore started from a clean, fresh-process level.

| Checkpoint | PSS | GL mtrack | Limit | Result |
|---|---|---|---|---|
| S2B_scene | +126.0 | +97.8 | 150 | within |
| S2B_land | +125.8 | +109.6 | 150 | within |
| S2B_port | **+147.4** | +130.3 | 150 | within (2.6 MB margin) |
| **S2B_x015** | **+125.5** | +99.5 | 120 | **OVER** |
| S2B 60 / 120 / 300 s | +125.4 / +125.5 / +116.3 | +99.5 / +99.5 / +99.4 | n/a | n/a |
| S2A_hub0 | +114.5 | +99.4 | n/a | n/a |
| S2A_scene | +144.3 | +126.6 | 150 | within |
| **S2A_x015** | **+89.5** | +73.4 | 120 | within |
| S2A 60 / 120 / 300 s | +83.6 / +83.7 / +83.7 | +73.4 / +73.4 / +73.4 | n/a | n/a |

**Excess of S2B over S2A at 15 s:** +36.0 PSS / +26.0 GL mtrack. Session 1's B over A was +37.5 / +27.2.

## B.3 Responsiveness

| Capture | Missed vsync | Max interval |
|---|---|---|
| S2B rotation to landscape / back to portrait | 0.0% / 0.0% | 16.81 / 16.78 ms |
| S2B exit | 3.2% | 33.35 ms |
| S2A scene / exit | 0.0% / 0.0% | 16.86 / 16.91 ms |

Per-visit FrameTiming:

| Visit | Initialisation | Frames | Build p99 / max | Raster p99 / max | Asset failures |
|---|---|---|---|---|---|
| S2B | 480.4 ms (cold) | 2,814 | 12.43 / 24.89 ms | 9.91 / 27.93 ms | none |
| S2A | 72.8 ms (warm) | 1,553 | 11.95 / 18.73 ms | 10.28 / 17.62 ms | none |

**Within the plan's criteria:** steady state ≥ 96.8% on time, no interval > 100 ms, build p99 ≤ 14 ms, raster p99 ≤ 12 ms.

## B.4 Order-effect finding

| Question | Result |
|---|---|
| Does B's excess depend on what ran before? | **No.** Run first in a fresh process, from a clean hub level (−0.1 MB), S2B again retained **+125.5 MB at 15 s, over 120**. Its excess over A (+36.0 PSS / +26.0 GL) matches session 1's B (+37.5 / +27.2) closely. The excess after a rotation exit is not an artefact of sequential carry-over. |
| Reproduction criterion (§6: B, B2 and S2B each > A + 5 MB GL) | **Mixed, 2 of 3.** B +27.2, S2B +26.0, B2 −2.8. B2 remains the exception. |
| Does it fall over time? | **Graphics memory does not fall while idle.** S2B's GL mtrack was flat from 15 to 300 s (+99.5 → +99.4). PSS fell 9.2 MB (native heap) to +116.3 at 300 s. The next scene visit released it: S2A at 15 s had GL +73.4, about 26 MB less. |
| Active limit | **Met in session 2:** peak +147.4 at S2B_port. Session 1's overruns (+152.5, +150.3) followed carry-over from earlier arms. |
| Memory category (≥ 80% rule) | **Not met.** GL mtrack is 72% of S2B's excess over S2A, the same share as session 1's B. |
| Caveat | Control S2A runs after S2B in the same process and starts from S2B's level (+114.5). The fresh-process comparison with session 1's A (+99.5 at 15 s, run first in its own process) uses a different process and baseline (222.9 vs 235.6 MB). It is consistent (+26 MB), but only indicative. |

## B.5 Restore and preservation

| Check | Result |
|---|---|
| Rotation | Protocol trap 0/0, then wrapper restore to **1/0** (verified, 11:34:47) |
| Host logcat stream | Stopped by process id; one adb server remains |
| R1 restore | `install -r -d` at 11:35:09: versionCode 3, `1.0.0-uat.mi02.daae342`, in the foreground |
| App identities | 21 / 21. The only difference is the app's own `lastUpdateTime` from the reinstall. |
| Packages, settings, reverse ports | Identical (font 1.0, rotation 1/0, night off, animations 1.0, accessibility off) |
| Learner preferences | **Byte-identical** to the pre-snapshot |
| Learner files | Unchanged, except the app-managed `res_timestamp` and ART `profileInstalled` marker |
| Foreign adb activity | None in the streamed log (from 11:20:26) or the device buffer (from 11:24:39); only this run's protocol, snapshot and restore requests. The preflight log covered up to 11:18:25. The window from 11:18:25 to 11:20:26 (this operator's vc7 install and wrapper start) is not in any capture; the protocol verified the foreground after launch. |
| Prohibited operations | None: no forced collection, no trim-memory, no uninstall, no data clearing, no PIN change, no Flutter source change, no rebuild, no renderer or budget change |

## B.6 Status after Addendum B

- Protocol verdict: **ESCALATED** (§7), unchanged.
- Owner disposition: **OPEN WITH CHARACTERISATION** (A.1), unchanged.
- **L-1 OPEN.** The retained limit was exceeded again (S2B +125.5) in a fresh process. The order question is now answered: the excess is not an order artefact.
- Thresholds unchanged: 150 MB active, 120 MB retained, 2 MB growth, 250 MB safety.
- Any fix or instrumentation (for example flutter_scene `takeMemoryReport()`) needs separate authorisation.
- Educational acceptance: NO-GO.
- Public release: NO-GO.
- Human TalkBack: outside this task.
