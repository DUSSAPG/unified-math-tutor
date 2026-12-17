# MI-INT-02J — Flutter Scene GPU resource lifecycle audit

| Item | Value |
|---|---|
| Date | 2026-12-13 |
| Scope | Source and host-only audit of rotation-associated graphics-memory retention (L-1). No Pixel access, no APK, no app or renderer change. |
| Worktree / branch | `unified_math_tutor_int02`, `integration/mi-int-02-flutter-flight` |
| HEAD at start | `b33f03e` (verified), clean. `c5942b1` is its parent. |
| Prior work reused | 02H O-3 ownership table and findings (`MI_INT_02H_RESOURCE_LIFECYCLE_AND_RENDERING_CLOSURE.md` §4); 02H device diagnostics (`MI_INT_02H_PIXEL_RESOURCE_ACCEPTANCE.md` §5); 02I measurements (`MI_INT_02I_PIXEL_ROTATION_MEMORY_ACCEPTANCE.md`, Addenda A and B). This audit adds the rotation and resize path, which 02H did not cover. |
| Outcome | Source-level mechanism **confirmed** for rotation allocating a second render-target set, and for GPU memory release depending on Dart finalisation. Causal attribution of the device excess is **plausible, not demonstrated**. |
| Implementation task | **NO-GO** (§7) |
| L-1 | **OPEN WITH CHARACTERISATION** (unchanged) |
| Developer-only 3D | CONDITIONAL GO (unchanged) |
| Educational acceptance | NO-GO |
| Public release | NO-GO |

## 1. Phase 1: baseline

| Check | Result |
|---|---|
| HEAD, branch, tree | `b33f03e` on `integration/mi-int-02-flutter-flight`, 0 changes |
| Existing 02J or equivalent | None. 02H covers entry and exit only, not rotation or resize; reused, not repeated. |
| 02I reports | `8e674f3`, `fc3538b`, `c5942b1`, `b33f03e` present |
| Evidence seals (`sha256sum -c`) | `MI_INT_02I_DEVICE_2026-12-12`, `MI_INT_02I_PREP`, `MI_INT_02I_PREP_V2`, `MI_INT_02I_S2_RETEST_2026-12-12`, `MI_INT_02I_S2_RETEST2_2026-12-12`, `MI_INT_02H_DEVICE_2026-12-11`: **all OK** |
| APKs | vc7 profile `951e7a5d…`, vc7 debug `661fff98…`, R1 vc3 `bbdea951…`: match |
| Protected checkout | `5f49c50`, 24 entries, fingerprint `6ffe17451c970287`: unchanged |
| Cockpit Math checkout | `5d3a134`, 159 entries: unchanged |

## 2. Dependency versions (exact)

| Component | Identifier |
|---|---|
| flutter_scene | git `https://github.com/bdero/flutter_scene.git`, ref and resolved-ref `855a0d530be3599c1c1ad09e019701999a0e683f`, path `packages/flutter_scene`, version 0.24.3 (`pubspec.lock`) |
| flutter_scene source read | Pub cache `flutter_scene-855a0d5…/packages/flutter_scene`, checkout HEAD `855a0d5…`. Five generated `flutter_scene_generated/**/.gitignore` files show as modified there; these predate this audit and were not touched. |
| Flutter SDK | 3.47.7 stable, framework `abaf9c523780a608bd46686fd5e53740a07077f8` |
| Engine | `deb287481e3ce9468f3434937ced4240a70539ca` (`bin/internal/engine.version`). Engine source read from the SDK checkout's `engine/src/flutter`, last changed at the same commit. |
| flutter_gpu | SDK package (`bin/cache/pkg/flutter_gpu`) |

All flutter_scene paths below are relative to `packages/flutter_scene/lib/src/`, and engine paths to `engine/src/flutter/`.

## 3. Resource-ownership map

This extends the 02H table with the resize and rotation path. "Freed" means the native GPU memory returns. On Impeller that happens only when the Dart wrapper is finalised (§4, F-2).

| Resource | Allocated at | Owner | Shared? | Released by | Rotation allocates another? | Referenced after exit? |
|---|---|---|---|---|---|---|
| GPU context, shader library, BRDF/LTC atlas, default environment map, pipeline cache, memory-pressure observer | `Scene.initializeStaticResources` (memoised, `scene.dart:208–231`); `scene_encoder.dart:394` | Process / engine | Yes, every scene | Never (engine lifetime) | No. Size-independent. | Yes, by design. 02H: engine recreation freed 70.4 MB. |
| `fs.Scene` (with its `Surface`) | `SceneFlightRenderer.scene` field (`scene_flight_renderer.dart:37`) | Renderer (one per screen attempt) | No | `renderer.dispose()` → post-frame `scene.dispose()` (`:294–303`) → `surface.dispose()` (`scene.dart:811–818`) | No (host test G1) | Not by app code. Unreachable after the screen and renderer go. |
| Per-size swapchain ring (2 × RGBA8 at the view's pixel size) | `_ViewSurface.nextSwapchainColor` (`surface.dart:238–276`) | `Surface` → `_SizedTargets` | No | Eviction (more than 2 sizes, `:249–251`), idle for 240 rendered frames (`:254–258`), `Surface.dispose` (`:164–169`, `:287–293`), all via `_SizedTargets.release` → `releaseTexture` (`:189–194`) | **Yes: one ring per output size** | No |
| Per-size transient pool (render-graph attachments × 2 frames in flight) | `TransientTexturePool.acquire` (`render/render_graph.dart:275–295`) | `_SizedTargets.pool` | No | `pool.clear()` → `releaseTexture` (`render_graph.dart:303–310`) on the same triggers as the ring, plus `releaseTransientRenderTargets()` on platform memory pressure (`memory_pressure.dart:27`, `:60–63`) | **Yes: one pool per output size** | No |
| Warm-up render's size set | `SceneFlightRenderer._warmUp` (`:171–182`), the first size seen by view 0 | `Surface` | No | Evicted by the first rotation, or idle after 240 frames | n/a (entry only) | No |
| Presented `ui.Image`s (≤ 3 per view, wrapping swapchain textures) | `Scene._presentImage` (`scene.dart:707–717`) | `Scene._presentedImages` | Also by the layer tree while on screen | Oldest disposed beyond 3. `Scene.dispose` **clears without disposing** ("the last pictures may still be on screen", `scene.dart:815–817`). | New images per frame, at the new size | No, once the route's layers are gone. Then they wait for collection. |
| Node graph, meshes, materials, GLB geometry and textures (≤ 1024 px) | `initialize` (`scene_flight_renderer.dart:87–141`), `Node.fromGlbBytes` (`:146`) | Renderer / scene graph | No | Unreachable after dispose (02H) | No. The app reuses one node pool; rotation only rebuilds widgets. | No |
| Camera and projection | `camera(aspect)` (`scene_flight_renderer.dart:208–212`), a new `PerspectiveCamera` per build | `SceneView.cameraBuilder` | No | Ordinary Dart object | Yes (CPU only, no GPU) | No |
| `SceneView` state and ticker | `viewport()` (`:271–272`) | Widget tree | No | Widget unmount (`widgets/scene_view.dart:697–714`). On rotation the same `SceneView` state is updated (`:444–470`), with the same app-owned scene. | No | No |

**Viewport sizes.** The pixel size is the logical view size × device pixel ratio × render scale (`scene.dart:2897–2904`). Pixel 6a at 2.625, without system insets, as measured by the host test:
- **portrait:** Column layout, view 1080 × 1014 px;
- **landscape:** width 914 dp is at least 840, so the Row layout is used, view 1440 × 933 px (`flight_path_lab_3d_screen.dart:239–258`).

The two orientations therefore always have different output sizes, so each gets its own set.

## 4. Phase 2: findings from source

**F-1. Rotation creates a second size-specific render-target set; the previous set stays referenced until evicted.** *Documented behaviour.*
- `Surface` docs (`surface.dart:21–24`): "a view keeps the ring and transient pool of its two most recent sizes … a size left unused for a while is released".
- `_keptSizes = 2`, `_idleFrames = 240` (`:201–204`).
- A new size creates `_SizedTargets` (`:241–252`).
- The idle release counts *rendered* frames (`_frame++` in `nextSwapchainColor`), not wall time.

**F-2. On native Impeller, "release" does not free GPU memory; collection does, and the collector is not told the GPU size.** *Documented behaviour.*
- `ImpellerGpuHost.releaseTexture` and `releaseBuffer` are empty, with `TODO(gpu-release): flutter_gpu has no explicit release, so native memory still waits for the collector` (`gpu/impeller/host.dart:50–61`).
- `TransientTexturePool.clear`, `_SizedTargets.release` and `Surface.dispose` all end in that no-op. They only drop references.
- The engine allocates the texture (`lib/gpu/texture.cc:249–258`) and associates the wrapper through tonic. That registers a weak persistent handle with `external_allocation_size = sizeof(*this)` (`third_party/tonic/dart_wrappable.cc:62`, `dart_weak_persistent_value.h:29–33`): the size of the small C++ wrapper, **not the texture's GPU bytes**. The same applies to the `ui.Image` from `Texture.AsImage` (`texture.cc:181–194`; `CanvasImage` is also a `DartWrappable`).
- So unreachable render targets add almost no pressure to the Dart collector. Their memory returns only when a collection happens for other reasons (Dart allocation) and finalises the wrappers.

**F-3. The app's ownership is single and complete.**
- One renderer per attempt.
- Rotation rebuilds the `LayoutBuilder` and `SceneView` widget with a new aspect, but keeps the screen state, renderer and scene.
- Exit disposes the renderer once and the scene after the next frame.
- Re-entry builds a new renderer and scene and reuses only the process caches.

This confirms 02H for the entry and exit path and extends it to rotation.

**F-4. `Scene.dispose` leaves up to 3 presented images per view to the collector** (`scene.dart:815–817`). This is deliberate upstream. It is small: at most 3 × one swapchain texture, about 12.5 MiB in portrait by host sizes. It is not rotation-specific, apart from images presented at the landscape size.

## 5. Phase 4: host verification

`test/flight_path_3d/gpu_resource_lifecycle_test.dart` (new, test-only, `3433a941…`). No app code changed.

| Test | Mode | What it checks |
|---|---|---|
| App: rotating a working 3D view keeps its renderer; exit disposes once; re-entry creates a new one | Always runs (fake renderer) | Rotation creates no renderer, does not dispose, makes no new attempt; the view is rebuilt with each aspect; exit gives exactly 1 dispose; re-entry gives a new renderer. **The existing suite only covered rotation in the failure path** (`flight_path_lab_3d_fallback_test.dart:212–224`). |
| Real flutter_scene: rotation, idle release, exit, re-entry | Needs `--enable-impeller --enable-flutter-gpu` (host tester with a real Flutter GPU context); skipped otherwise | The real screen and `SceneFlightRenderer` at Pixel 6a sizes, read through flutter_scene's own `Surface` accounting (G1–G5 below) |

G1–G5 are the numbered checks inside the GPU test:
- **G1:** same scene and surface after rotation;
- **G2:** second size set allocated, first kept and reused on return;
- **G3:** idle size dropped after 240 frames;
- **G4:** exit disposes and empties the surface;
- **G5:** re-entry builds a new scene and surface.

**Test-only setting.** The GPU test sets the scene's public `maxGpuFramesInFlight = 0`, so every pumped frame renders. On the host, GPU completion callbacks lag the fake clock, so most frames would otherwise be paced: an exploratory run rendered 9 of 280. The app keeps flutter_scene's default.

**Host results** (flutter_scene's accounting of host-backend textures):

| Step | Output | Transient pool (all sizes) | Held textures |
|---|---|---|---|
| Entry, 6 frames (portrait plus warm-up size) | 1080×1014 | 45.34 MiB | 16 |
| Portrait settled (245 frames) | 1080×1014 | 43.86 MiB | 8 |
| Landscape, 6 frames | 1440×933 | 97.68 MiB (landscape pool 53.81 MiB; 6 new textures) | 16 |
| Back to portrait, 6 frames | 1080×1014 | 97.68 MiB (same portrait pool object; **0 new textures**) | 16 |
| 245 more portrait frames | 1080×1014 | 43.86 MiB (landscape set dropped) | 8 |
| Exit, then 1 frame | n/a | 0, scene disposed | 0 |
| Re-entry | n/a | New scene and surface; old surface 0 | 0 (old) |

Adding the swapchain rings (2 × RGBA8):
- **portrait set:** about 43.9 + 8.4 = **52.2 MiB**;
- **landscape set:** about 53.8 + 10.3 = **64.1 MiB**.

Host formats and alignment may differ from Mali/Vulkan memtrack, so these are indicative sizes, not device figures.

| Question (brief Phase 4) | Answer | Evidence |
|---|---|---|
| 1. Does rotation rebuild or replace scene resources? | **Allocates a second size set; does not replace the scene, surface, nodes, meshes or textures** | G1, G2: same scene and surface, 6 new attachments at the new size, 0 on return |
| 2. Do obsolete objects remain reachable? | **From the surface: the previous size until 240 rendered frames or exit, then no. From the app: no.** Native memory waits for collection (F-2). | G3: pool falls to the portrait value after 245 frames; exit: 0 held |
| 3. Does disposal occur on scene exit? | **Yes, after the next frame** | G4: `isDisposed`, 0 held, 0 bytes |
| 4. Does re-entry change resource ownership? | **New scene and surface; the old surface stays empty; process caches reused** | G5 |
| 5. Do existing lifecycle tests overlook a disposal path? | **Partly.** No test covered a working 3D view through rotation, or real surface release on exit. Both are now covered. No app disposal defect found. | New tests |

**Verification:**
- GPU mode: **5 consecutive runs, 2/2 passed each time**.
- Default mode (no flags): 1 passed, 1 skipped.
- `test/flight_path_3d/`: **158 passed, 2 skipped** (previously 157 / 1).
- `dart analyze` on the new file: no issues.
- **Mutation check:** commenting out `scene.dispose()` in `SceneFlightRenderer.dispose` fails the GPU test. The file was restored; `git diff lib` is empty.

**Harness limits found (not app behaviour):**
- A second full renderer initialisation in the same test process can stall in warm-up under the fake clock: 2 of 5 earlier runs. Re-entry is therefore checked structurally, without a second warm-up.
- The abandoned start's 20 s timeout is drained after exit.
- The automatic `pub get` of `flutter test` rewrote 7 generated plugin-registrant files with line-ending changes only. They were restored to their committed state.

## 6. Phase 3: what the 02I evidence does and does not show

| Observation (02I) | Can infer | Cannot infer |
|---|---|---|
| S2B retained **+125.5 MB** at 15 s (fresh process, first arm) | A single rotation visit can leave the process over the 120 MB retained limit 15 s after exit. It is not caused by running order (Addendum B). | Which objects hold it: no per-object GPU accounting on the device. |
| S2B active peak **+147.4 MB** (portrait, after the round trip) | In portrait after rotation the surface holds two size sets (F-1), or one live set plus a released one still awaiting collection (F-2). Either way more than in the scene before rotation (+126.0). | How the 21.4 MB rise splits between live and uncollected targets. Device frame counts were not recorded. |
| S2A retained **+89.5 MB** | Exit without rotation leaves less. Its level includes whatever collection happened during S2A's visit. | A clean A-only control in the same process. S2A followed S2B. |
| B exceeds A by **26.0 MB GL** (session 1: 27.2) | The excess is graphics memory. It is smaller than one host-sized landscape set (about 64 MiB), so if it is the uncollected rotation set, part of it was collected or the device sizes are smaller. | That it *is* the landscape set. The size match is necessary, not sufficient. |
| **2 of 3** B-type runs elevated (B2 −2.8 GL) | The excess is not deterministic. A leak or a fixed cache would reproduce every time. Collection timing, which is nondeterministic, is consistent with B2. | Why B2 differed. Collection events were not logged. |
| PSS fell to **+116.3 MB** by 300 s | The PSS drop came from native heap (51.2 → 44.2 MB). **GL mtrack stayed flat** (+99.5 → +99.4), and the Dart heap was flat (42.3 MB at 15–300 s). This is consistent with no collection reclaiming GPU memory while idle (F-2: no GPU-size pressure). | That no collection ran. Flat heap figures do not prove it. |
| The next visit released GL (S2A at 15 s: +73.4, 26 MB below S2B's level) | Scene construction allocates Dart memory, which can trigger collection. Releasing graphics memory at the next visit fits finalisation of earlier wrappers. | That a collection ran at that moment (not logged). |
| 02H: forced GC on the hub freed **21.0 MB GL**; engine recreation freed **70.4 MB** | **Direct device evidence** that part of the retained graphics memory is collectable garbage, and the rest is engine-lifetime. | That the rotation excess specifically is collectable. The 02H forced GC was after an ordinary exit, not a rotation exit. |

The behaviour is **not attributed to Dart garbage collection as fact.** The source shows that GPU release *depends on* finalisation, and 02H shows that a collection *can* free retained graphics memory. Whether the rotation excess is that memory has not been measured.

## 7. Findings ranked, classification and recommendation

| # | Candidate explanation | Classification | Basis |
|---|---|---|---|
| 1 | Rotation allocates a second render-target set (pool plus ring) for the new output size, kept by the surface until 240 rendered frames at another size or exit | **CONFIRMED** | Source F-1; host G1–G3 (43.9 → 97.7 MiB; dropped after 245 frames) |
| 2 | Released or disposed render targets free GPU memory only when their Dart wrappers are finalised, and the collector is not told their GPU size | **CONFIRMED** (as code behaviour) | Source F-2: `host.dart:50–61`, `texture.cc:249–258`, `dart_wrappable.cc:62`. Not observable on the host without forcing collection, which this audit did not do. |
| 3 | The device's post-rotation excess (B − A ≈ +26 MB GL) is the rotation's extra size set (and/or the evicted warm-up set) awaiting finalisation | **PLAUSIBLE** | Mechanism from 1 and 2; magnitude at most one set; GL flat while idle; released at the next visit; B2 variability; 02H forced GC freed 21 MB. No causal device test. |
| 4 | App-side retention: renderer or scene kept after exit, renderer recreated on rotation, missing dispose | **RULED OUT** | Host: app test and G4/G5; mutation check; 02I: one pid and one isolate, no activity restart |
| 5 | Unbounded growth with repeated rotations or entries | **RULED OUT** | Host: at most 2 sizes kept, 0 new textures on return; 02I: C round trips 3–5 flat, D entries bounded |
| 6 | Process or engine static caches cause the rotation-specific part | **RULED OUT** (rotation delta) | Size-independent caches (§3). 02H: they are the engine-lifetime part, present in A too. |
| 7 | Presented images left to the collector at dispose | **PLAUSIBLE** (minor contributor) | `scene.dart:815–817`; at most 3 swapchain-sized images |
| 8 | Graphics-driver or allocator retention (Mali/Vulkan block caching, memtrack accounting) | **UNSUPPORTED** | No driver-level evidence. 02H: engine recreation in the same process freed 70.4 MB, which argues against process-lifetime driver retention, but cannot exclude partial caching. |
| 9 | Session 1 C's step from round trip 1 to 3 (+8.1 MB GL, then flat) | **UNSUPPORTED** (unexplained) | Consistent with the second set filling its second frames-in-flight slot (host: pools double once both slots render), but not demonstrated on the device |

**Is a bounded repair justified? No, not yet.**
- The only confirmed mechanisms are upstream behaviour (1, 2). The app's ownership is correct (4).
- Possible directions, **none proposed for implementation**:
  - **(a)** Keep the 3D view's pixel size constant across orientations, so one size set serves both. This is a layout and UX change, supported by 1, but its device benefit is unproven: the excess is collection-timing dependent (B2).
  - **(b)** Upstream: an explicit flutter_gpu release, or reporting texture bytes to the collector. This matches flutter_scene's own `TODO(gpu-release)` and is outside this app.
  - `releaseTransientRenderTargets()` is **not** a fix on native: per 2, it only drops references.

**Recommendation:**
- **NO-GO for a separate implementation task** at this point. No specific finding yet shows that a change in this app would bring the rotation excess under 120 MB.
- **Next action, if the owner wants L-1 resolved rather than characterised:** a separately authorised device diagnostic to turn finding 3 from PLAUSIBLE into CONFIRMED or RULED OUT. For example, the 02H H1 method (VM-service collection, profile build, diagnostic only) applied immediately after a rotation exit. If B's excess disappears after collection, the remedy space is (a) or (b). This needs explicit authorisation, because forced collection is prohibited by default.

## 8. Remaining uncertainties

- Device texture sizes and formats: the host accounting may differ from Mali memtrack, and the device view sizes are reduced by system insets.
- When collections run on the device was not logged. VM-service GC events were not captured in 02I.
- How many frames actually rendered on the device in each orientation, and so whether the landscape set was still referenced or already released at S2B_port.
- Driver or allocator behaviour after the wrappers are finalised.
- B2's absence of excess.

## 9. Files

| File | Change |
|---|---|
| `docs/integration/MI_INT_02J_GPU_RESOURCE_LIFECYCLE_AUDIT.md` | New (this report) |
| `test/flight_path_3d/gpu_resource_lifecycle_test.dart` | New host-only test. No production code changed. |

Not changed:
- app code, flutter_scene pin, renderer, budgets or thresholds;
- device, APKs, learner data or settings.

No Pixel access, no forced collection, no push, merge or deployment.
