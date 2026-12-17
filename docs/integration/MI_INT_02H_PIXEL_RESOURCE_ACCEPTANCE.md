# MI-INT-02H: Pixel 6a rendering and resource acceptance

**Result.**
- **The O-4 and O-5 repairs pass on the device.** All four compass ticks and the full ring are visible at all eight headings. The blue start marker shows on the start tile, and the waiting aircraft still covers it by depth.
- **Orientation, the four missions and Vulkan rendering pass**, matching 02G.
- **Twenty entry/exit cycles show bounded retention with no growth.** Values at cycle 20 are below those at cycle 5.
- **The O-3 retention is now partly attributed by measurement.** A forced Dart garbage collection released 21.0 MB of GPU memory (GL mtrack). Recreating the Flutter engine inside the same process released 70.4 MB. The retention therefore lives in Dart-owned objects for the life of the engine, not in the process or the driver. This report does not claim a leak.
- **Actual presentation timing was measured for the first time.** In the 3D scene, 99.8% of frames were presented one refresh apart, and the longest interval was 33.4 ms.
- **Against the proposed (unapproved) budget, two memory items are over:**
  - scene PSS peaks at 141.9 MB against a 140 MB limit;
  - retained PSS 15 s after exit is 102–111 MB against a 100 MB limit.
- The device was restored to R1 vc3 with learner data, apps and settings preserved.
- **Educational acceptance: NO-GO. Public release: NO-GO.**

| Field | Value |
|---|---|
| Date | 2026-12-11, 18:03–18:48 |
| Device | Pixel 6a, Impeller **Vulkan**, 60 Hz (serial not recorded) |
| Source | `6809c82` (O-5) on `b0e6831` (O-4), branch `integration/mi-int-02-flutter-flight` |
| Builds tested | vc7 debug `1.0.0-uat.mi02h.6809c82.3d` (`661fff98…`); vc7 profile `…3d-perf` (`951e7a5d…`) |
| Baseline / restored | MI-INT-02B R1 `1.0.0-uat.mi02.daae342`, vc3, `bbdea951…` |
| Host report | `MI_INT_02H_RESOURCE_LIFECYCLE_AND_RENDERING_CLOSURE.md` (O-4, O-3 analysis, protocol, budget, O-5 §11) |
| Private evidence | `qa_evidence_private/MI_INT_02H_APK/` (APKs, controls, verification; `SEAL_SHA256SUMS`) and `qa_evidence_private/MI_INT_02H_DEVICE_2026-12-11/` (`pre/`, `post/`, `install/`, `shots/`, `resource_run2/`, `present_pass/`, scripts; `SHA256SUMS`, 173 files) |
| Not authorised, not done | Simulated Android low-memory signal; uninstall or data clear; production configuration changes; parent PIN changes; human TalkBack |

## 1. Build artifacts

| Check | Result |
|---|---|
| Source | **PASS.** Both APKs are built from committed `6809c82` with a clean tree, Flutter 3.47.7, `ENV=prod`, `FLIGHT_PATH_3D_PROTOTYPE=true` (profile also `FLIGHT_PATH_3D_PERF_LOG=true`), build number 7. |
| Package, version | **PASS.** `com.quantumlab.mathtutor.gb`, versionCode 7. Both are debuggable, as UAT and profile builds are. |
| Signer | **PASS.** `e9fbc282…` (Android Debug), the same as R1, vc6 debug and vc6 profile. |
| Hashes | **PASS.** Debug `661fff9886af308f…`, profile `951e7a5d2b9b1fcf…` (`apk/SHA256SUMS`). R1 rollback APK `bbdea951…` verified. |
| Flutter GPU configuration | **PASS.** `EnableFlutterGPU` is present in both vc7 APKs and their merged manifests. |
| Production isolation | **PASS.** Two fresh release controls were built from `6809c82`, flag on and flag off, signed with a one-day throwaway keystore that was then deleted. Neither has `EnableFlutterGPU` and neither is debuggable. All four manifests have 5 intent filters and 0 URL schemes, so there are no deep links. vc7 differs from the release manifest only in the debug INTERNET permission, `debuggable` and the GPU key. Nothing in `android/`, `pubspec.*` or `lib/core/config` has changed since the 02E controls (`dbb9c0f`). The developer entry is compile-time gated by `!kReleaseMode` (host tests). Controls were never installed. |

## 2. Preflight

| Check | Result |
|---|---|
| Exclusive device | **PASS.** Before the session, the adb log from 17:31 shows only the known host-tool `getprop` and reverse-port re-application (6149/6150) on USB reconnect, as in 02G. The adbd log was reviewed for 17:31–18:03 (device buffer), 18:10:59–18:49 (streamed logcat) and 18:40:54–18:47 (device buffer after restore). In those windows every request was this session's own, and the only install request was the R1 restore at 18:46:18. The window 18:03–18:10, covering the vc7 debug install and the visual checks, is not covered by a log because the device buffer had rolled over. The before/after state comparison (§7) covers it. A leftover host `adb logcat` stream from the protocol ran until 18:49 and was then stopped; it only read the log. |
| Device state | **PASS.** The state equals the 02G end-of-session snapshot: 20 app identities, package list, settings, reverse ports, and 39 learner preference keys byte-identical (`7896c3b6…`). R1 vc3 `bbdea951…` was installed and in the foreground. |

## 3. Compass, start marker and rendering (vc7 debug)

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | O-4: all four ticks and the full ring | **PASS** | The S tick (lower-left) and the south-west arc, missing in 02G, are visible at every heading. N is red at upper-right, E lower-right, W upper-left. The N tick sits at about (579, 701) px against 02G's projection of (587, 694). (`v01_zoom`, `v02_headings_strip`) |
| 2 | O-5: start marker visible | **PASS** | The blue pad shows on the start tile at every heading and after every mission (209 blue pixels at entry, x 525–554, y 726–748). (`v01_zoom`, `v03_*`) |
| 3 | O-5: natural aircraft occlusion | **PASS** | Before a flight the aircraft is drawn over the pad by depth. After a flight the whole pad is visible, with the path dashes passing over it. |
| 4 | Projection alignment, 8 headings | **PASS** | The path angle is within ±1.4° of the camera projection at every heading, and the path runs through its cardinal tick. See the table below. |
| 5 | Missions M1–M4 | **PASS** | 090°/100, 045°/150, 180°/125 and 270°/90 km/h each give "You landed 0 km from it. On target." Displacements are identical to 02G (`missions.txt`). Pins are east, north-east, south and west. (`v03_missions_strip`) |
| 6 | Vulkan surfaces | **PASS** | Trainer, terrain, pins, path and start pad render solid and shaded, with no missing or inside-out faces and no Z-fighting stipple on the pad. |
| 7 | Annotation over the aircraft in mid-flight (R-2) | **NOT TESTED** | The capture 1.3 s into the M3 flight came after the aircraft had already crossed the ring. The overlay ticks are seen painting over the path dashes where they cross (M3 S tick), which is the expected annotation behaviour. |

| Heading | 000 | 045 | 090 | 135 | 180 | 225 | 270 | 315 |
|---|---|---|---|---|---|---|---|---|
| Expected (projection) | 45.4° | 83.3° | 116.7° | 166.6° | 225.4° | 263.3° | 296.7° | 346.6° |
| **Measured, vc7** | **44.5°** | **82.3°** | **115.6°** | **166.6°** | **226.8°** | **264.4°** | **297.4°** | **346.4°** |
| 02G, vc6 | 44.4° | 82.3° | 115.6° | 166.6° | 226.9° | 264.4° | 297.4° | 346.4° |

## 4. Resource protocol (vc7 profile)

Run 2 of `mi02h_resource_protocol.sh` (18:12–18:42). Run 1 was stopped by me at 18:12, after its first two memory checkpoints. Its cached Dart isolate id went stale when the hub navigation recreated the activity, so the Dart heap read "Collected". The helper was fixed to look up the main isolate at each checkpoint, and the full protocol was rerun. Run 1's partial files are kept in `resource/` with `ABORTED_README.txt`.

**Lifecycle steps**

| Step | Result |
|---|---|
| R1 cold app start | **PASS.** `am start -W` 618 ms |
| R2 first 3D entry, 3 flights, exit | **PASS** |
| R3 20 entry/exit cycles, one flight each | **PASS.** 20/20 completed. |
| R4 warm re-entry | **PASS** |
| R5 background 10 s / 60 s, foreground | **PASS.** The scene rendered after resume and a flight completed (`R5_resumed_scene`). |
| R6 rotation to landscape and back | **PASS.** The compass layer re-projected for the landscape aspect (`R6_landscape`, `R6_portrait`). Auto-rotate restored. |
| R7 3D → Topics | **PASS** |
| R8 3D → existing 2D Flight Path Lab → 3D | **PASS** (`R8_2d_flight_lab`) |
| R9 stabilisation 60 / 120 / 300 s after exit | **PASS.** Stable (below). |
| R10 extended-use responsiveness | **PASS** |
| H1 controlled Dart GC (diagnostic) | **Run.** See §5. |
| H2 simulated low-memory signal | **NOT AUTHORISED, not run** |
| Errors | **PASS.** 0 `E/flutter`, FATAL or ANR. No asset failures. |

**Memory, MB** (`dumpsys meminfo`; Dart heap = VM service `heapUsage`; `resource_run2/memory_table.txt`)

| Checkpoint | PSS | Native heap | Graphics | GL mtrack | Dart heap |
|---|---|---|---|---|---|
| Hub before first entry | 243.1 | 30.9 | 82.4 | 21.6 | 34.1 |
| First scene (cold) | 366.4 | 44.8 | 178.7 | 118.0 | 51.5 |
| Hub 15 s / 60 s after first exit | 338.0 / 337.8 | 44.2 / 44.4 | 150.9 / 150.9 | 90.1 / 90.1 | 39.1 / 39.1 |
| Scene, cycle 5 / 10 / 15 / 20 | 379.3 / 382.6 / 384.3 / 365.3 | 46.5–49.0 | 182.8 / 184.1 / 184.8 / 167.4 | 122.1 / 123.3 / 124.1 / 106.7 | 37.7 / 39.3 / 39.8 / 39.6 |
| Hub 15 s after exit, cycle 5 / 10 / 15 / 20 | 347.7 / 353.8 / 353.9 / 345.1 | 47.0–49.1 | 150.8 / 154.1 / 154.4 / 146.9 | 90.0 / 93.4 / 93.6 / 86.1 | 41.0 / 37.4 / 41.7 / 40.1 |
| Warm re-entry (R4) | 377.6 | 49.3 | 178.4 | 117.7 | 39.4 |
| Backgrounded 10 s / 60 s (R5) | 288.8 / 287.5 | 49.1 / 48.8 | 90.1 / 89.5 | 90.1 / 89.5 | 42.6 |
| Portrait after rotation (R6) | 385.0 | 49.6 | 186.8 | 136.2 | 41.4 |
| 2D lab after the engine was recreated (R8) | 276.6 | 39.8 | 100.0 | 39.2 | 36.3 |
| Hub 60 / 120 / 300 s after exit (R9) | 351.7 / 351.5 / 351.6 | 49.5–49.7 | 158.2 ×3 | 97.5 ×3 | 37.6 ×3 |
| Hub before / after forced GC (H1) | 345.6 / 331.7 | 50.1 / 57.4 | 151.1 / 130.1 | 90.4 / 69.4 | 42.4 / 35.0 |

EGL mtrack stays at 60.7 MB throughout. It is absent while backgrounded, when the surface is released, and reads 50.6 MB in the rotation snapshots.

**Scene start-up and frame timing** (`FLIGHT3D_PERF`; `resource_run2/perf_summary.txt`)

| Measure | Result |
|---|---|
| Cold scene `total_initialization` | **291.4 ms** (static 64.2, asset 20.9, construction 0.6, warm-up 205.6). 02G: 290.1 ms. |
| Warm initialisations | 22 values, 37.5–91.2 ms, median 54.9 ms. One further value of 276.7 ms is the R8 entry just after the engine was recreated, which is a cold start (§5). |
| Frames observed | 35,304 over 24 sessions |
| Build p99 per session (FrameTiming) | 11.73–12.34 ms. Worst single frame 33.27 ms. |
| Raster p99 per session (FrameTiming) | 10.29–10.85 ms. Worst single frame 82.66 ms. |

These are Flutter `FrameTiming` figures. **They are not presentation timing and are not used as such.**

**Actual presentation timing** (`dumpsys SurfaceFlinger --latency` on the Flutter SurfaceView's BLAST layer; `present_pass/`; after the protocol, so after extended use)

| State | Intervals | Median | Late (> 1.5 refresh periods) | Max |
|---|---|---|---|---|
| 3D scene, idle | 620 | 16.66 ms | **0.2%** | 33.38 ms |
| 3D scene, during a Test Flight | 620 | 16.66 ms | **0.2%** | 33.35 ms |
| Labs hub, scrolling | 620 | 16.66 ms | 1.0% | 33.37 ms |
| Labs hub, idle (few frames submitted) | 60 | 16.66 ms | 1.7% | 33.39 ms |

The protocol's in-run presentation checkpoints (R2, R3, R5, R10) are **NOT MEASURED**. On this Android build `SurfaceFlinger --list` wraps names as `RequestedLayerState{…}`, so the protocol passed a name that matched no layer. Each sample covers only about 2 s, so 10 samples per state were pooled; entry and exit transitions were not sampled.

## 5. O-3 retention: measured and inferred

**Measured.**
1. After the first visit, about 68–72 MB of GL mtrack and 95–111 MB of PSS stay above the pre-entry hub.
2. Across 20 cycles there is no growth. Cycle 20 against cycle 5: in the scene, PSS −14.0 and GL −15.4 MB; on the hub, PSS −2.6 and GL −3.9 MB. The hub GL range over the cycles is 86.1–93.6 MB.
3. Retention is flat 60, 120 and 300 s after exit (GL 97.5 MB at all three).
4. A forced Dart GC through the profile build's VM service released **21.0 MB** of GL mtrack, 21.0 MB of Graphics and 13.9 MB of PSS. The method is the VM service protocol's `getAllocationProfile` with `gc=true`, sent over the adb-forwarded profile service port, diagnostic only.
5. Recreating the Flutter activity and engine in the **same process** (R8) released **70.4 MB** of GL mtrack (109.6 → 39.2) and 92.6 MB of PSS. The next 3D entry then took a cold-length 276.7 ms.

**Inferred.**
- The ~21 MB released by GC is disposed scene GPU objects waiting for collection. This is consistent with `releaseTexture` being a no-op (host report §4).
- The rest, about 48 MB of GL mtrack above baseline after GC, is held by objects that live as long as the Dart isolate and engine. It is consistent with flutter_scene's static caches (BRDF/LTC atlas, environment map, pipeline cache, GPU context), which are rebuilt on the next cold entry.
- Because recreating the engine frees it without killing the process, it is **not** process-lifetime or driver retention.

These inferences are not proven object by object; no heap snapshot of GPU handles was taken. **No leak is claimed: the retention is bounded and does not grow.**

## 6. Comparison with the proposed budget (not approved)

| Proposed item | Proposed limit | Measured | Against proposal |
|---|---|---|---|
| Cold scene start | ≤ 500 ms | 291.4 ms | Within |
| Warm scene start | ≤ 150 ms | max 91.2 ms | Within |
| Scene PSS above pre-entry hub | ≤ 140 MB | +123.3 (first) to **+141.9** (after rotation); +141.2 at cycle 15 | **Over, marginally** |
| Retained PSS 15 s after exit | ≤ 100 MB | +94.9 (first); **+102.0 to +110.8** (cycles 5–20) | **Over** |
| Growth across cycles | ≤ 5 MB PSS, ≤ 2 MB GL | −2.6 PSS, −3.9 GL (hub, cycle 20 − cycle 5) | Within. The protocol sampled every 5th cycle, so these are single samples, not 5-cycle means. |
| FrameTiming p99 build / raster (diagnostic) | ≤ 14 / ≤ 12 ms | 12.34 / 10.85 ms | Within |
| Presentation, steady scene | ≥ 95% on time, no interval > 100 ms | 99.8%, max 33.4 ms | Within |
| Errors | 0 | 0 | Within |

The two memory items were proposed from 6-cycle evidence. The 20-cycle run shows them too tight for the current renderer. The owner should either revise them (for example, ≤ 150 MB scene and ≤ 120 MB retained) or require a separately authorised O-3 change first. No threshold has been changed in this report to obtain a pass.

## 7. Restore and preservation

| Check | Result |
|---|---|
| R1 restored | **PASS.** `install -r -d` of the R1 APK gives vc3 `1.0.0-uat.mi02.daae342`, `bbdea951…`, which launches in the foreground. No uninstall, no data clear. |
| Learner data | **PASS.** Preferences are byte-identical before and after (`7896c3b6…`, 39 keys). The only file differences are app-managed artefacts: the Flutter resource timestamp and the ART profile marker. |
| Other apps | **PASS.** All 20 app identities and the package list are identical, including Dino Polo, `.c1duat`, `.f1euat` and Cockpit. |
| Device settings | **PASS.** Identical: font scale 1.0, auto-rotate on, user rotation 0, night mode off, animation scales 1.0, accessibility off, reverse ports. |
| Repositories | int02 clean at `6809c82` before this report. Protected checkout (5f49c50 / 24 / 6ffe17451c970287) and Cockpit (5d3a134 / 159) unchanged. |

## 8. Summary

| Area | Result |
|---|---|
| O-4 compass visibility and alignment | **PASS** |
| O-5 start marker visibility and occlusion | **PASS** |
| 8-heading orientation, missions M1–M4, Vulkan surfaces | **PASS** |
| Annotation over the aircraft in mid-flight | **NOT TESTED** |
| 20 entry/exit cycles, background/foreground, rotation, 2D navigation | **PASS** |
| Memory at 60 / 120 / 300 s after exit | **Measured.** Stable. |
| Retention growth | **None measured** over 20 cycles |
| O-3 attribution | **Partly measured:** 21 MB uncollected GPU wrappers, the rest engine-lifetime. Owner decision remains. |
| Actual presentation timing | **Measured** (steady states). In-run checkpoints NOT MEASURED. |
| Proposed budget | 6 of 8 within; scene PSS and retained PSS over. Owner to revise or require an O-3 change. |
| Dark mode, 200% text on the device | **NOT TESTED** (not in this session's authorisation; host suites pass, code paths unchanged) |
| Simulated low-memory signal | **NOT AUTHORISED** |
| Human TalkBack | **NOT TESTED** |
| Restore and preservation | **PASS** |
| Educational acceptance / public release | **NO-GO / NO-GO** |

Nothing was pushed, merged or deployed.

## 9. Owner decision (2026-12-12) and evaluation against provisional budgets

**Decision recorded.**
- The owner accepts the completed O-4 and O-5 work (`b0e6831`, `6809c82`) and the Pixel evidence in this report.
- The owner approves **provisional, development-only** memory budgets, measured above the pre-entry hub baseline:
  - active 3D scene: **≤ 150 MB**;
  - retained 15 s after exit: **≤ 120 MB**.
- These supersede the proposed 140 MB and 100 MB limits for **future development evaluation only**. The results against the original proposal in §6 stand unchanged, and they did not pass.
- Retained memory is classified neither as a confirmed leak nor as proven harmless engine-lifetime caching.
- Nothing was rebuilt, reinstalled or re-measured for this section. It re-reads the recorded run (`resource_run2/memory_table.txt`) against the new limits.

**Re-evaluation of the recorded run** (PSS above the pre-entry hub, 243.1 MB):

| Budget | Checkpoints | Result |
|---|---|---|
| Active scene ≤ 150 MB | First entry +123.3; cycles 5/10/15/20 +136.2/+139.5/+141.2/+122.2; warm re-entry +134.5; after resume +135.5; landscape +118.5; portrait after rotation **+141.9** (maximum); scene after the 2D lab +126.2 | **Within** at all 11 scene checkpoints. Smallest margin 8.1 MB. |
| Retained 15 s after exit ≤ 120 MB | First exit +94.9; cycles 5/10/15/20 +104.6/+110.7/+110.8/+102.0; **exit after the rotation test +126.6** | **5 of 6 within; 1 over by 6.6 MB** (R6, the exit after the in-scene landscape/portrait rotation) |
| Retained, later (not budgeted) | 60 s after the first exit +94.7; R9 60/120/300 s +108.6/+108.4/+108.5; Topics shortly after the R6 exit +126.1 | Stable once settled. No decay data for the post-rotation state: the next step (R8) recreated the engine. |

**Measured.**
- The scene budget is met everywhere it was measured.
- The 20-cycle run shows no growth in the scene or after exit (cycle 20 below cycle 5).
- Retention is flat 60, 120 and 300 s after exit.
- A controlled Dart GC released 21.0 MB of GL mtrack, and recreating the engine in the same process released 70.4 MB.
- After rotation, retained GL mtrack was +88.0 MB against +64.5 to +72.0 MB after ordinary exits. The rotation path holds about 16–24 MB more GPU memory.

**Unknown or not established.**
- **What makes up the retention.** The split into uncollected GPU wrappers and engine-lifetime caches (§5) is inferred. No per-object GPU accounting was taken.
- **Whether the extra post-rotation retention settles below 120 MB, and when.** It was sampled only at 15 s, plus Topics at about 27 s (+126.1). The engine was then recreated.
- **Repeated rotations.** Only one landscape/portrait round trip was tested, so it is not known whether the extra retention accumulates.
- **Within-window variation.** Memory was sampled every 5th cycle, so cycles in between are unmeasured.
- **Longer use.** No session went beyond 20 cycles or about 30 minutes.
- **Other devices.** Only the Pixel 6a (6 GB) was tested. Lower-memory devices are unknown.
- **Behaviour under real memory pressure.** Not tested; the simulated signal is not authorised.
- **Presentation during entry and exit.** Not sampled; steady states only.

**Recommendation: conditional development acceptance, with one memory limitation kept open.**
- **Accept for continued development use** of the developer-only prototype:
  - rendering (O-4, O-5, orientation, missions, Vulkan);
  - lifecycle (20 cycles, background/foreground, rotation, 2D navigation);
  - the active-scene budget;
  - no measured growth;
  - presentation in steady states.
- **Limitation L-1 (open):** retained memory after the rotation path exceeded the provisional 120 MB budget once (+126.6 MB at 15 s), and its later behaviour and accumulation are unmeasured. Ordinary exits are within budget. Closing L-1 needs a separately authorised measurement: repeated rotation cycles with retention sampled at 15/60/120/300 s. Any renderer or memory change would need separate authorisation.
- Learner exposure stays blocked by L-1, the unknowns above and the educational gate.

| Area | Status |
|---|---|
| O-4 / O-5 engineering and Pixel evidence | **Accepted** (owner, 2026-12-12) |
| Active memory ceiling (provisional 150 MB) | **PASS.** Measured peak +141.9 MB |
| Retained memory ceiling (provisional 120 MB) | **FAIL** on the post-rotation exit, measured +126.6 MB |
| L-1 | **OPEN** |
| Growth | **None observed** across the tested 20-cycle protocol |
| Retention classification | **No evidence** that the retained memory is either a confirmed leak or harmless caching |
| Original proposed 140 / 100 MB results (§6) | **Unchanged** |
| Developer-only 3D work | **Conditional GO** (owner, 2026-12-12) |
| Educational acceptance / public release | **NO-GO / NO-GO** |

The owner approved this section on 2026-12-12 as a documentation-only change. No source code, budget, Flutter GPU setting, renderer lifecycle or acceptance criterion was changed. No build, install, device access, test run, push, merge or deployment was made for this section.
