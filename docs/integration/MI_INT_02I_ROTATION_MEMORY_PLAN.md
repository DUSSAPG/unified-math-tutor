# MI-INT-02I: Post-rotation retained memory, measurement plan

**Preparation only.**
- No device was accessed, no APK was built or installed, no test was run on hardware, and no source, renderer, budget or setting was changed.
- The Pixel session described here needs separate owner authorisation.
- **Educational acceptance: NO-GO. Public release: NO-GO.**

| Field | Value |
|---|---|
| Date | 2026-12-12 |
| Worktree / branch | `unified_math_tutor_int02` / `integration/mi-int-02-flutter-flight`, HEAD `4640f01`, clean |
| Open limitation | **L-1**: retained memory 15 s after the post-rotation exit, +126.6 MB against the 120 MB development limit (02H §9) |
| Current 3D status | Conditional GO, developer-only |
| Limits (unchanged, not to be raised) | Active scene ≤ 150 MB; retained at 15 s ≤ 120 MB; both above the pre-entry baseline |
| Prepared scripts (private) | `qa_evidence_private/MI_INT_02I_PREP/`: `mi02i_rotation_protocol.sh` (`1c6878ca…`), `mi02i_summarise.py` (`f24795a4…`), `present.py` (`bef55cce…`); `SHA256SUMS` |

## 1. Preflight (host)

| Check | Result |
|---|---|
| Git | HEAD `4640f01`, worktree clean |
| MI-INT-02I already done? | **No.** No 02I document, commit, evidence folder or script existed. |
| 02H evidence | Device seal (173 files) and APK seal (16 files) verify. vc7 debug `661fff98…` and profile `951e7a5d…` checksums OK. |
| Accepted R1 APK | `MI_INT_02B_2026-12-10/apk/MI_INT_02_uat_daae342_debug.apk`, `bbdea951…` |
| Protected checkouts | Math Intelligence 5f49c50 / 24 / 6ffe17451c970287; Cockpit Math 5d3a134 / 159. Both unchanged. |
| Source since the vc7 build | `6809c82..4640f01` changes only `MI_INT_02H_PIXEL_RESOURCE_ACCEPTANCE.md` |

## 2. Exact previous evidence (02H, vc7 profile, 2026-12-11)

Pre-entry hub baseline: PSS 243.1 MB, GL mtrack 21.6 MB. Values are above that baseline, from `resource_run2/memory_table.txt`, as re-read by `mi02i_summarise.py`.

| Checkpoint | PSS | GL mtrack | Graphics | Java heap | Dart heap |
|---|---|---|---|---|---|
| Ordinary exits, hub at 15 s (first; cycles 5/10/15/20) | +94.9; +104.6 / +110.7 / +110.9 / +102.0 | +68.5; +68.4 / +71.7 / +72.0 / +64.5 | | 10.4–10.9 MB (flat) | 37–42 MB |
| Scene before rotation (R4 warm / R5 resumed) | +134.5 / +135.5 | +96.0 / +97.1 | | | |
| Scene in landscape (R6) | +118.6 | +91.8 | EGL mtrack 50.6 (from 60.7) | | |
| Scene back in portrait (R6) | **+141.9** | **+114.5** | | | |
| **Hub 15 s after that exit (R6)** | **+126.6** | **+87.9** | 170.3 MB | 10.5 MB | 40.8 MB |
| Topics, about 12 s later (R7) | +126.1 | +87.9 | | | |

What 02H does and does not show:
1. **The excess is in GPU memory.** After the rotation exit, GL mtrack was 16–23 MB above the ordinary exits. In the scene, portrait after rotation was about 18 MB above the usual portrait scene. Java heap, native heap and Dart heap did not differ.
2. **The engine was reused.** The rotation did not recreate the activity: there was no `START`/`Displayed` between 18:32:35 and 18:33:49.
3. **Frame timing was normal.** In the scene session that included background and rotation, build p99 was 12.09 ms (max 23.0) and raster p99 10.78 ms (max 26.5). Presentation was not sampled during the rotation.
4. **The cause is confounded.** The same scene session (18:31:20–18:33:09) also included 60 s in the background and a resume (R5), during which the surface was released: EGL mtrack was absent while backgrounded. The excess cannot be put down to rotation alone.
5. **The decay is unknown.** The next step (R8) recreated the engine, which released 70.4 MB of GL mtrack, so the post-rotation state was never observed beyond about 27 s. A single rotation round trip was tested.

**Working hypothesis, to test, not a finding.** flutter_scene's per-surface transient render-target pool has no eviction while its surface lives (02H host report §4). A size change may leave render targets for both orientations pooled until the scene is disposed. After disposal, release waits for Dart collection, because `releaseTexture` is a no-op. If this is right:
- the excess appears in GL mtrack only;
- it does not grow with further round trips at the same two sizes;
- it falls back to the ordinary-exit level when natural collection runs.

The protocol tests all three without forcing collection.

## 3. Proposed measurement sequence

**Build.** Reuse the vc7 profile APK (`951e7a5d…`, source `6809c82`). See §8.

**Session order.**
1. Preflight as 02H: exclusive device, foreground app, snapshot of apps, settings, preferences and learner files.
2. Install vc7 profile with `install -r` (version code 7 over 3). The signer is the same as R1.
3. Session 1.
4. Session 2.
5. Restore R1 with `install -r -d`.
6. Post-snapshot and compare with the pre-snapshot.

**Each session.**
- Force-stop, then cold start. This restarts the process; no data is cleared.
- Navigate once to the Interactive Labs hub.
- **Never leave the app with BACK.** The 3D screen's own Back returns to the hub, so the engine is reused unless something unexpected happens.
- Hub baseline at 30 s and 90 s. The 90 s value is the pre-entry baseline. Two readings confirm the baseline is stable.

| Arm | Session | Steps | Purpose |
|---|---|---|---|
| **A** | 1 | Enter, Test Flight, exit | Control: ordinary exit |
| **B** | 1 | Enter, flight, landscape (6 s), portrait (6 s), exit | Does the excess reproduce? |
| **E** | 1 | Enter, background 60 s, foreground, flight, exit; no rotation | Separates the 02H background confound |
| **C** | 1 | Enter, 5 landscape/portrait round trips (memory after 1, 3, 5), flight, exit | Growth across rotations in one visit |
| **D** | 1 | 5 × (enter, one round trip, exit, hub at 15 s) | Growth across repeated rotated entries |
| **B2** | 1 | Repeat of B | Reproducibility within the process |
| **S2B, S2A** | 2 | B, then A, in a fresh process | Order check: does B's excess depend on what ran before? |

After every exit, the hub is measured at **15, 60, 120 and 300 s**. Arm D is measured at 15 s after each of its 5 exits, then at 60, 120 and 300 s after the last.

**Estimated time:**
- session 1: about 45 min;
- session 2: about 14 min;
- preflight, installs, restore and snapshots: about 15 min.

Total about 75 min.

**Recorded at every checkpoint** (`mem LABEL`):
- `dumpsys meminfo`, whole file kept: TOTAL PSS and RSS, Java heap, native heap, Graphics, GL mtrack, EGL mtrack, private other, code and stack;
- Dart heap from VM-service `getMemoryUsage` (read-only, never triggers collection);
- process id;
- Dart main isolate id.

**Also recorded:**
- **Frame timing during rotation and exit:**
  - SurfaceFlinger `--latency` on the Flutter BLAST layer immediately after each rotation and 15 s after each exit, about 2 s of history per read;
  - per-visit `FLIGHT3D_PERF` FrameTiming (build/raster p50/p90/p99/max);
  - Flutter FrameTiming is reported as diagnostic, not as presentation.
- **Engine reuse versus recreation:**
  - isolate id per checkpoint;
  - `ActivityTaskManager START`/`Displayed` lines in the streamed logcat;
  - the summariser reports "engine reused" or "ENGINE RECREATED".

**Analysis** (`mi02i_summarise.py SESSION_DIR`):
- a per-checkpoint table with changes from the baseline;
- budget checks;
- per-arm 15/60/120/300 s values and 300 s minus 15 s;
- each arm's excess over control A at 15 s;
- growth across C's round trips and D's entries.

The summariser was checked against the 02H data: it reproduces every 02H figure and verdict, including the single OVER of +126.6 MB. A synthetic session using relabelled 02H files exercised the per-arm, control, growth and engine-change paths.

## 4. Stop conditions

The run stops and the device is restored if any of the following happens. A stop is reported as such; it is never retried silently.

| Condition | Detection |
|---|---|
| Foreground is not Math Intelligence, or a foreign adb client acts | `fg` between steps; adbd log review (streamed) |
| Process changes (crash or low-memory kill) | `pidof` at every checkpoint; `lowmemorykiller` or kill line for the package |
| `E/flutter`, `FATAL EXCEPTION` or ANR | Streamed logcat |
| The 3D renderer falls back to 2D | `renderer_start_timeout` |
| PSS more than **250 MB** above baseline | Safety stop at about 2× the retained limit, so the measurement cannot drive the device into memory pressure. This is not a budget. |
| Thermal status ≥ 3 (severe) or battery < 30% | `dumpsys thermalservice`, `dumpsys battery` |
| Rotation state cannot be restored | Verified in the cleanup trap |
| Any preservation check fails before or after | Snapshot comparison |

Exceeding the 150 MB or 120 MB development limit is **a finding, not a stop condition.**

## 5. Device preservation requirements

- Install only vc7 profile, with `install -r`, and restore R1 with `install -r -d`. No uninstall, no `pm clear`, no data clearing.
- `am force-stop` is used only to start a fresh process; it does not touch data.
- The only setting changed is the rotation lock (`cmd window user-rotation`). The script's exit trap restores the recorded `accelerometer_rotation` and `user_rotation`, and the post-snapshot verifies them.
- **Prohibited:**
  - forced garbage collection (no `getAllocationProfile gc=true`);
  - simulated low memory (no `send-trim-memory`);
  - parent PIN changes;
  - production settings;
  - human TalkBack.
- Pre/post comparison covers all 20 app identities, the package list, settings, reverse ports, the 39 learner preference keys and every learner file hash. Only app-managed artefacts (resource timestamp, ART profile marker) may differ, as in 02G and 02H.
- The host `adb logcat` stream must be stopped by process id afterwards. Bash `kill` does not reach `adb.exe` on Windows (02H).
- The device serial is not written into any document or evidence file.

## 6. Resource-budget criteria (unchanged limits)

| Question | Criterion |
|---|---|
| Does the post-rotation excess reproduce? | **Yes** if B, B2 and S2B each exceed control A at 15 s by more than 5 MB of GL mtrack. **No** if all are within 5 MB of A. **Mixed** results are reported as such. |
| Is it rotation or background? | Compare B with E at 15 s. If E shows the excess and B does not, rotation is not the cause. If both do, both contribute. |
| Does it grow across rotations? | **Growth** if C's GL mtrack rises by more than 2 MB per round trip from round trip 1 to 5, or D's 15 s values rise steadily across entries 1–5 by more than 5 MB in total. Otherwise **bounded**. |
| Does it fall over time? | Per arm, 300 s minus 15 s. Report whether B, C and D reach the A level, and when (60, 120 or 300 s). |
| Responsiveness | Steady-state presentation ≥ 95% on time with no interval > 100 ms (02H proposal). Visit p99 FrameTiming build ≤ 14 ms and raster ≤ 12 ms, diagnostic. The intervals during the rotation itself are **reported without a pass threshold**, because none is approved. |
| Can a memory category be identified reliably? | Only to the `dumpsys meminfo` level. The excess is attributed to a category if that category accounts for at least 80% of the PSS excess in every rotation arm. |
| Active limit | Every scene checkpoint, including landscape, portrait and the round trips: ≤ 150 MB above baseline |
| Retained limit (L-1) | Every 15 s value after an exit, in every arm: ≤ 120 MB above baseline |

**L-1 outcomes** (the limits are not changed by any outcome):
- **Close L-1:** every 15 s value in every arm is ≤ 120 MB, the excess is bounded, and responsiveness is within the criteria.
- **Keep L-1 open, characterised:** some rotation-arm value exceeds 120 MB at 15 s, but the excess is bounded and returns towards the control level later. Any fix would need separate authorisation.
- **Escalate:** retained memory grows across rotations or entries, or a stop condition fires. This is reported to the owner before any further 3D use.

## 7. Expected diagnostic limitations

- **GL mtrack is a driver-level category** (memtrack HAL). It cannot tell flutter_scene's pools, Impeller swapchain images and driver-internal allocations apart. No per-object GPU accounting is available in vc7.
- **No forced collection is authorised.** A fall over time may come from the Dart collector running on its own schedule, which is nondeterministic. Uncollected wrappers cannot be separated from live caches by measurement; this is inferred only.
- **Graphics-driver retention will not be called a Dart leak.** A Dart-side explanation needs Dart heap or GL mtrack evidence, not timing alone.
- A rotation resizes the surface, so a temporary swapchain and pool reallocation during the rotation is expected. Only memory that remains after exit is assessed against L-1.
- `uiautomator` dumps and `dumpsys` calls cost memory in system processes, not in the app, but they add small timing jitter.
- Each SurfaceFlinger read holds about 2 s. The rotation animation may be only partly captured.
- One device (Pixel 6a, 6 GB, Mali-G78, Vulkan). The arms run in sequence in one process, so cross-arm carry-over is possible. Session 2's reversed order and B2 are there to detect it.
- Without a forced collection or a memory-pressure signal, the plan cannot show what the system would reclaim under real pressure.

## 8. Can the existing vc7 profile APK be reused?

**Yes.**
- `951e7a5d…` was built from `6809c82`. Since then only a documentation file has changed (`6809c82..4640f01`).
- It has every instrument the plan needs: the VM service for Dart heap, `FLIGHT3D_PERF` for initialisation and FrameTiming, and the Flutter GPU opt-in.
- It has the same signer as R1, so it installs in place.
- **No rebuild is needed.** The only gap found is per-object GPU accounting: flutter_scene's `takeMemoryReport()` is not wired into the app. Closing that gap would need a code change and a rebuild, which would require separate approval. It is **not proposed**, because the plan's questions can be answered at the meminfo level.

## 9. Verification (host)

| Check | Result |
|---|---|
| `bash -n mi02i_rotation_protocol.sh` | **PASS** |
| No forbidden operations in the protocol | **PASS.** No `gc=true`, `getAllocationProfile`, `send-trim-memory`, uninstall or `pm clear`. |
| No device serial in the scripts or this document | **PASS** |
| `mi02i_summarise.py` on the real 02H session | **PASS.** Reproduces every 02H value and verdict. |
| `mi02i_summarise.py` on a synthetic multi-arm session | **PASS.** Per-arm table, control excess, round-trip and entry growth, engine-recreation detection. Two bugs found and fixed during the check: arm D's 15 s label, and a missing value in the excess calculation. |
| `present.py` | **PASS.** Reproduces the 02H figures (62 intervals, 1.6%; pooled scene idle 620, 0.2%). |
| `flutter test test/flight_path_3d/` | **PASS.** 157 passed, 1 skipped. No source changed. |

## 10. Recommendation

- **Ready for a bounded Pixel session, subject to separate authorisation:**
  - vc7 profile reused;
  - sessions 1 and 2 as in §3;
  - the stop conditions in §4;
  - restore to R1.
- **L-1 stays OPEN** until that evidence exists. Developer-only 3D work continues under the existing Conditional GO.
- **Learner exposure, educational acceptance and public release: NO-GO.**

Nothing was pushed, merged or deployed.
