# MI-INT-02G: Final 3D orientation retest (Pixel 6a)

**Result: functional rendering acceptance PASS for the developer-only 3D Flight Path Lab prototype.**
- **D-3 is closed on the device.** All 8 headings appear clockwise on screen, within ±1.5° of the camera projection.
- The aircraft nose, path, pins and north tick agree, and all four missions land on target.
- O-1 and O-2 are confirmed fixed.
- Memory is retained after first use, plateauing at about 89 MB above the pre-entry level with no growth across 6 entries. This is retention, not a proven leak, and remains an owner decision.
- The device was restored to R1 vc3 with all learner data and apps preserved.
- **Educational acceptance: NO-GO. Public release: NO-GO.**

| Field | Value |
|---|---|
| Date | 2026-12-11 |
| Device | Pixel 6a, Impeller **Vulkan** (serial not recorded) |
| Builds tested | vc6 debug `1.0.0-uat.mi02f.94c1390.3d` (`ee60b0e4…`); vc6 profile `…3d-perf` (`2232ca25…`). Source `94c1390`, signer `e9fbc282…` (same as R1). |
| Baseline / restored | MI-INT-02B R1 `1.0.0-uat.mi02.daae342`, vc3, `bbdea951…` |
| Cockpit defect notice | `docs/integration/COCKPIT_MATH_COORDINATE_DEFECT_NOTICE.md` (`1edf3af`) |
| Private evidence | `qa_evidence_private/MI_INT_02G_2026-12-11/`: `pre/`, `mid/`, `post/`, `install/`, `shots/`, `perf/`, `expected_projection.txt`, `orientation_measurements.txt`, `missions.txt` |
| Human TalkBack | Out of scope (NOT TESTED) |

## 1. Preflight

| Check | Result |
|---|---|
| Exclusive Pixel availability | **PASS**, with a note. At 08:18:58 a USB reconnect triggered a host tool to run `getprop` and re-apply reverse ports 6149 and 6150; those two mappings are identical to the R2 baseline. There was a 1 s USB drop at 08:22:49 with the same re-apply. Nothing else touched the device and no app was installed, launched or cleared by another client. The adb server (started 08:08) was unchanged; one transient adb timeout was retried. |
| APK identity and signer | **PASS.** vc6 debug and profile checksums OK (02F `SHA256SUMS`). Package `com.quantumlab.mathtutor.gb`. Signer `e9fbc282…` for R1, vc6 debug and vc6 profile. |
| R1 installed, rollback APK integrity | **PASS.** Device on vc3 `bbdea951…`. The R1 APK in `MI_INT_02B_2026-12-10/apk` passes its checksum. |
| Learner data and settings snapshot | **PASS.** Identical to the R2 end state: 20 app identities, settings, package list, preferences `46903f3e…` and every learner file. |
| Unrelated apps (Dino Polo, GCSE UAT apps `.c1duat` and `.f1euat`, others) | **PASS.** Recorded. All unchanged at the end (§6). |

## 2. Orientation and rendering (vc6 debug)

Expected screen angles come from the real flutter_scene camera and the 02F world root, projected for this device's scene viewport: 1080×925 px, 411.4×352.4 logical px. Measured angles come from screenshot pixels: the centroid of the yellow dashed path relative to the start, excluding the target pin.

| Heading | 000 | 045 | 090 | 135 | 180 | 225 | 270 | 315 |
|---|---|---|---|---|---|---|---|---|
| Expected | 45.4° | 83.3° | 116.7° | 166.6° | 225.4° | 263.3° | 296.7° | 346.6° |
| **Measured on Pixel** | **44.4°** | **82.3°** | **115.6°** | **166.6°** | **226.9°** | **264.4°** | **297.4°** | **346.4°** |
| Difference | −1.0 | −1.0 | −1.1 | 0.0 | +1.5 | +1.1 | +0.7 | −0.2 |

The vc5 R2 build had shown the mirror image: 000 at upper-left, running counter-clockwise.

| # | Requirement | Result | Evidence |
|---|---|---|---|
| 1 | North, East, South, West | **PASS** | N upper-right, E lower-right, S lower-left, W upper-left, as projected (shots `02_heading_*`) |
| 2 | 045 / 135 / 225 / 315 | **PASS** | Each lies between its cardinals, within ±1.1° |
| 3 | Clockwise progression from north | **PASS** | Angles increase monotonically through one turn |
| 4 | Aircraft nose alignment | **PASS** | At 000, 090, 180 and 270 the nose points along the path, with the orange tailplane opposite (`03_nose_zoom`) |
| 5 | Compass tick and heading alignment | **PASS** | The 000 path runs through the red north tick (projected (587, 694), observed about (578, 700)). E and W ticks are in place. The 2D compass overlay agrees with the 3D path (for example, 270 left and west, `05_dark`). **O-4:** the south tick is hidden by the raised hill tile at the start. It is cosmetic and its position matches the projection. |
| 6 | Trajectory and target pins | **PASS** | Pins: M1 east, M2 north-east, M3 south, M4 west of the start (`04_missions_strip`) |
| 7 | Surfaces | **PASS** | Trainer, terrain cuboids, ring and ticks render solid and shaded, with no missing or inside-out faces. The mirrored world root's winding flip works on Vulkan. |
| 8 | All four missions reach their targets | **PASS** | Solved inputs M1 090°/100, M2 045°/150, M3 180°/125, M4 270°/90 km/h. Each gives "You landed 0 km from it. On target." with the aircraft on the pin. The east/north displacements match each bearing (`missions.txt`). |

## 3. UI and lifecycle

| Requirement | Result | Evidence |
|---|---|---|
| O-1 dark-mode selected chip | **PASS** | Measured on the device: label `#0B1120` on fill `#8A9DC0` = **6.87:1** (vc5: white, 2.74:1) (`05_dark`) |
| O-2 formula card at 200% text | **PASS** | The card is absent in portrait and landscape, and the scene is unobstructed. After settling, the panel wraps cleanly (`06b`, `07`). A frame captured 3 s after the font change showed text mid-relayout (`06`); the settled frames were identical 4 s apart. |
| Restart, Exit, re-entry | **PASS** | Restart returns 090° / 100 km/h. Back returns to the Interactive Labs hub. Re-entry renders with no fallback and the same orientation (090 measured 115.6°, `08_reentry`). |
| Existing 2D Flight Path Lab | **PASS** | Opens and renders: Mission 1 of 5, bearing diagram and radar (`09_2d_flight_lab`) |
| No unapproved lessons | **PASS** | KS3 hubs exactly as R1 and R2. Ratio: Drill, Quick Start, Recall Cards, "Ratio scaling foundations". Algebra: Drill, Quick Start, Formula Library, Recall Cards, Algebra Balance. Geometry: "No activities…". |
| No production 3D access | **PASS (host and controls)** | The developer entry is present only in this flag-on R2 build by design. The default and release builds have no route and no Flutter GPU key (02E control APKs; default-build route tests at `2ceb0f7`). |
| Errors | **PASS** | 0 `E/flutter`, FATAL or ANR in the session windows |

## 4. Performance (vc6 profile, R2 protocol)

These are Flutter `FrameTiming` figures (UI build and raster thread). **They are not GPU execution time.** No FPS acceptance is claimed.

| Measure | R2 (vc5, 2026-12-10) | **02G (vc6)** |
|---|---|---|
| Cold app launch (`am start -W`) | 712 ms | **588 / 677 ms** |
| Cold scene `total_initialization` | 441.4 ms (warm_up 368.9) | **290.1 ms** (static 63.4, asset 26.1, construction 1.9, warm_up 198.7) |
| Warm re-entry initialisation | 55.1, 56.5 ms | **71.7, 57.1, 56.1, 57.3 ms**. Warm 1's init line was lost to the 256 KiB logcat ring buffer, so the cold session was repeated with streamed logcat. |
| Cold session frames | 5,904 in about 99 s | **5,999** in about 100 s (about 60 Hz, continuous) |
| Build p50 / p90 / p99 / max, cold | 9.08 / 10.39 / 11.92 / 27.82 | **9.37 / 10.76 / 12.64 / 26.27 ms** |
| Raster p50 / p90 / p99 / max, cold | 5.30 / 7.35 / 8.68 / 11.89 | **5.59 / 7.80 / 9.17 / 18.10 ms** |
| Build p99 / raster p99, warm (5 sessions, about 1,470 frames each) | 11.66–11.74 / 8.67–9.13 | **11.80–12.21 / 8.46–8.83 ms** |
| Asset failures | none | **none** |

Frame times are equivalent to R2 within run-to-run variation. At p99 both build and raster stay under the 16.7 ms frame budget. The cold scene start is faster in this run.

## 5. Memory (`dumpsys meminfo`, KB)

| Point | R2 PSS / Graphics | **02G PSS / Graphics** |
|---|---|---|
| Labs hub before first entry | 275,553 / 94,136 | **241,444 / 83,828** |
| Scene after load | 398,213 / 184,552 (+122.7 MB) | **357,951 / 173,832 (+116.5 MB)** |
| Scene after 3 flights and 60 s idle | 396,469 / 186,592 | **348,435 / 173,824** (stable) |
| Hub 10 s / 30 s after exit | 365,842 / 365,586 | **330,631 / 330,499** (Graphics 156,500) |
| Warm entries 1–5: hub 15 s after exit | 362,796; 363,768 (2 entries) | **331,216; 331,607; 316,929; 317,095; 326,519** |
| Retained above pre-entry hub | about 88–90 MB | **about 75–90 MB, flat across 6 entries** |

**Retained GPU resources.** `GL mtrack` (GPU allocations attributed to the process) goes 21.6 MB at the hub → 111.6 MB in the scene → **94.3 MB after exit**. It stays at exactly 94.3 MB after 5 further entry/exit cycles. `EGL mtrack` is constant at 62.2 MB. About 72.7 MB of GPU memory is kept after the first use and does not grow.

**Classification.** This is retained memory, not a proven leak. The pattern fits flutter_scene's process-lifetime caches (GPU context, BRDF/LTC texture, studio environment map, pipeline cache; see MI-INT-02F O-3). The per-scene allocation is released on every exit. Swap PSS rose during the warm cycles (to 65.7 MB at its peak), reflecting system memory pressure rather than app growth. **O-3 remains an owner decision before any learner exposure.** No optimisation was applied.

## 6. Restore and preservation

| Check | Result |
|---|---|
| R1 restored | **PASS.** `install -r -d` of the R1 APK: vc3 `1.0.0-uat.mi02.daae342`, `bbdea951…`. Launches. Same signer. No uninstall, no data clear. |
| Learner data | **PASS.** 39 → 39 preference keys, none added or removed. Only `captain_number_mission_date` changed (2026-12-10 → 2026-12-11), the app's daily rollover on first open of a new day. Other file differences are app-managed build artefacts (kernel blob, resource timestamp, ART profile marker). |
| Other apps | **PASS.** All 20 app identities equal the pre-run snapshot (Dino Polo, `.c1duat`, `.f1euat`, Cockpit, Illicit Whispers, LedgerMind, HumanPattern and others). Package list identical. |
| Device settings | **PASS.** Identical to the pre-run snapshot: font scale 1.0, rotation auto (user rotation 0), night mode no, animation scales 1.0, accessibility off. Reverse ports are as in the baseline. |
| Repositories | int02 clean at `1edf3af` before this report. The Cockpit checkout (5d3a134 / 159) and the protected checkout (5f49c50 / 24 / 6ffe17451c970287) are unchanged. |

## 7. Cockpit Math defect notice

The shared coordinate-convention defect is recorded separately in `COCKPIT_MATH_COORDINATE_DEFECT_NOTICE.md` (`1edf3af`). It covers:
- Cockpit's own scenario B and C Pixel screenshots;
- the host projection (N 334°, E 255°, S 154°, W 75°; the B arrow at +171 px, matching the device);
- the incorrect "right-handed flutter_scene" assumption (`mission_scene_transform.dart:12`) and the unconverted `world()` mapping;
- the 02F correction;
- six regression cases.

Today's device result supports the notice: the same correction rendered correctly on the Pixel. Cockpit was not modified, built or installed.

## 8. Summary

| Area | Result |
|---|---|
| 3D orientation (8 headings, clockwise, projection match) | **PASS** |
| Rendering surfaces (Vulkan) | **PASS** |
| Nose, tick, pins, trajectory consistency | **PASS** (O-4 cosmetic: hidden south tick) |
| Mission maths M1–M4 | **PASS** |
| O-1 contrast, O-2 overlay | **PASS** |
| Restart, Exit, re-entry; 2D lab; lesson gate | **PASS** |
| Performance | **Measured.** Equivalent to R2; faster cold scene start. No FPS acceptance claimed. |
| Memory | **Measured.** Retention plateau, no growth. O-3 owner decision open. |
| Restore and preservation | **PASS** |
| Human TalkBack | **NOT TESTED** (out of scope) |
| Functional rendering acceptance (developer-only prototype) | **PASS** |
| Educational acceptance / public release | **NO-GO / NO-GO** |

Nothing was pushed, merged or deployed.
