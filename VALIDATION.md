# Phase 2 validation record

Validated on 2026-11-28 with Godot 4.7.2.stable.official.ed1daf0bf, Windows. The executable was found via the already running Godot process in a temporary ZIP extraction under AppData/Local/Temp. No engine installation or project renderer change was required. Compatibility/OpenGL 3.3 rendered on Intel Iris Xe Graphics.

| Check | Result |
| --- | --- |
| Baseline `--headless --path . --editor --quit` | Completed; no baseline GDScript/parser errors |
| Final `--headless --path . --editor --quit` | Exit 0; no script/parser or broken-resource errors |
| Final `--headless --path . --quit-after 120` | Exit 0; main scene loads without gameplay script errors |
| Final `--headless --path . --script tests/phase2_smoke.gd` | Exit 0; **55 PASS checks, 0 failures** |
| Static resource reference scan | 35 explicit references checked; none missing |
| `--path . --script tests/capture_views.gd` | Graphical launch, exit 0; four saved views and menu visually inspected |

The tests exercise six accessible doorways and two locked exits, safe spawn, raycast/contextual prompt and E input dispatch, out-of-range targeting, four perimeter rays, closed door collision, open door clearance, movement input and sprint stamina, battery drain, crouch/stand, pause freeze, sampled capsule routes into all six side rooms and along the corridor, door/player obstruction and resumed closing, and restart. Route sampling uses capsule overlap queries rather than claiming a human walked each route. The controller test separately drives actual movement input. Perimeter checks are representative rays plus structural inspection, not exhaustive proof against every possible collision exploit.

## Errors found and resolved

- Transitional main-scene code still attempted to add the old generator as a Node after it became an authoring RefCounted; integration now instances the saved hospital scene directly in `main.tscn`.
- Shelving and beds blocked three initial straight room approaches. Rearranged them and reran the capsule route checks successfully.
- Concurrent GUI-executable processes caused a test to read a scene mid-bake. Validation now waits for bake completion using `Start-Process -Wait`.
- Procedural materials and the door scene initially serialized inline into a large hospital text scene. Explicit resource paths now share 13 binary materials and an external door scene, reducing hospital scene text from about 10.7 MB to about 465 KB.
- Initial bump intensity was visually excessive; reduced normal strength and smoothed dark glazing, then rendered and inspected again.

## Host diagnostics and remaining limits

The restricted execution environment emits an OS root-certificate-store read error. The editor also reports it cannot save global editor settings in AppData/Roaming, and graphical runs report failed GLES shader-cache writes. These are host-access diagnostics; they did not prevent importing, running tests or saving rendered screenshots inside this workspace. No network feature is used. These messages are retained in the local validation logs rather than reported as a completely clean engine log.

This was automated runtime and graphical inspection, **not a hands-on human playthrough**. Screenshots are 1280x720, not a 1080p performance benchmark. No frame rate was measured, and no macOS export/testing was performed. See README for the human acceptance checklist. User approval of the environment checkpoint is still pending.

Local generated evidence: `validation-import.log`, `validation-runtime.log`, `validation-tests.log`, `validation-render.log`, and `validation/view_0.png` through `view_3.png` plus `menu.png`. Logs/screenshots are ignored by Git and can be regenerated with the documented commands.

# Phase 3 validation record

Godot 4.7.2 was obtained from its official matching Windows release after the former temporary extraction disappeared. Baseline editor import and 120-frame headless runtime completed with exit 0. No gameplay changes were made on main.

- `tests/phase3_progression.gd`: **74 checks, zero failures**. All 19 world interactables have a tested clear in-range ray from a capsule-sized approach. Tests cover collectible/container uniqueness, all eight records, inventory/readback, real key requirements, rejected and accepted keypad entries, battery/healing/damage recovery, fuse insertion/activation, powered lights, card-gated exit, actual movement through the exit and full reset.
- `tests/phase2_smoke.gd`: **55 checks, zero failures**. The fixture satisfies the newly intentional locks and sends a physical E key event for the interaction check. Controller/collision routes and door obstruction recovery remain tested.
- Graphical capture harness launched successfully. Reception, inventory, admission record, keypad and outcome views were captured; inventory, record and keypad images were visually inspected. This is automated rendering, not a complete human playthrough.
- Parser/type errors found during development were fixed (native method-name collision and inference from dynamically typed Node properties). A synthetic InputEventAction was replaced with a physical keyboard event in the regression fixture. Item positions were separated and furnished to give clear physical approaches.

Existing restricted-host certificate/editor-settings/shader-cache diagnostics still apply. No performance benchmark or macOS test is claimed. Full clue-driven human acceptance remains pending; no stable milestone tag was created.

# Phase 4 combined-branch validation record

Godot 4.7.2, Windows, Compatibility renderer. Phase 4 is based on the validated Phase 3 commit; main is not merged or rewritten.

| Check | Result |
| --- | --- |
| `tests/phase2_smoke.gd` on the combined branch | **55 checks, zero failures** |
| `tests/phase3_progression.gd` on the combined branch | **74 checks, zero failures** |
| `tests/phase4_stealth.gd` | **53 checks, zero failures** |
| Editor import and 120-frame headless main-scene startup | Exit 0; no parser, missing-resource or gameplay script errors |
| `tests/capture_stealth.gd` | Graphical launch/capture exit 0; Patient model, locker view and death UI inspected |

Total available automated assertions: **182**. These are focused fixtures, not a claim of exhaustive verification or a full human playthrough. The AI fixture explicitly sets up actor positions, isolated states and accelerated patrol speeds to test physical routes. It verifies navigation paths and actual movement into all six side rooms, sight occlusion, gradual/crouch detection, hearing event-origin memory, chase/loss/search/return, locker and both under-bed entry/exit, witnessed entry/exposure, damage windup/cooldowns, a nearby door blocking attack, physical blocking/recovery at a locked door, healing, death/reset and actual exit crossing with the enemy active. The progression fixture collects through the real interaction methods and samples clear in-range ray approaches, but moves the player between item scenarios; only its escape segment uses continuous controller movement.

## Phase 4 issues found and fixed

- Navigation queries ran before map registration: guard the first synchronization and wait for an actual closest-region owner before AI path queries.
- Navigation voxel/map size warnings: aligned map cell sizes and bake height/radius/climb settings.
- Ignoring swinging leaves during baking produced poor doorway corners: bake clearance around their open positions, retain real closed-door physics and wait for full opening before traversing.
- The enemy heard its own door actions and abandoned room destinations: noise events now carry a source; self-originated door sounds are ignored.
- Stale sight samples could update memory with a newer hidden position: store and use sampled visible positions, immediately suppress cached visibility on hiding.
- Closing/opening doors can be obstructed: physical actor clearance, bounded waits and route recovery avoid teleportation or permanent waiting.
- A witnessed hiding entry now remains remembered during its entry transition. The enemy waits while exposing it instead of occupying the player's exit. Failed exposure attempts yield rather than camping indefinitely.
- Under-bed transitions lower the camera before sliding inward and move out before standing to avoid crossing the mattress. Reset restores camera height and hidden/collision state.

The Patient is an original articulated procedural development model, not a production skeletal character. Lighting-based detection is a distance/energy heuristic. Navigation is baked at startup and may add startup cost. Dynamic door handling is designed for one enemy, not crowds. Full hands-on clue discovery, stealth fairness at default speeds, all hiding viewpoints/transition motion, keyboard/pointer UI operation, prolonged stability, exported builds and macOS still need manual acceptance. No FPS or completed 10-15 minute timing measurement is claimed.

The existing restricted-host certificate-store, global editor-settings and GLES cache-write diagnostics can still appear; they do not prevent the verified tests or renders. No network calls or external services are used by gameplay. Phase 5 ambience/direction and later campaign features remain pending. No stable version tag or automatic PR merge is authorized by these checks.

Local evidence: `validation-phase2-combined.log`, `validation-phase3-combined.log`, `validation-phase4-tests.log`, `validation-phase4-final-import.log`, `validation-phase4-final-runtime.log`, `validation-phase4-render.log`, and the ignored `validation/phase3-*.png` / `phase4-*.png` captures.

# Approved merges and browser deployment review

The user reported manual gameplay review and explicitly approved Phase 3 and Phase 4 merges. PR #1 was merged regularly at `3a66825a2b148e40eed314fdeaedd9b89b9e3e42`. A synthetic-key headless fixture needed an input-buffer flush and process-frame yield before asserting the E action; its key release is now explicit. The validated Phase 3 checkpoint is `f2f2f58c05a7fc4c78ebf83aeaa9334beb9e5465`, tagged `v0.3.0` after 55+74 checks passed. PR #2 was retargeted to main before merging at `03f3fa0e4b8294c14f6f541e96275f89fcf1777f`, tagged `v0.4.0` after all **182 checks** passed again. No feature branch was deleted and no history was rewritten.

On the web branch, `tools/validate_project.cjs` also completed import, runtime and the 55+74+53 native assertions successfully. It checks both exit status and parser/gameplay error text, rather than treating any exit-0 log as clean.

## Local browser evidence

Official Godot 4.7.2 matching Web templates were installed and checksum-verified. Production and opt-in diagnostic exports completed. A real HTTP server served the project at a GitHub Pages-style subpath, without COOP/COEP headers. Headless Chrome **158.0.8127.37** used WebGL 2 / ANGLE Intel Iris Xe Direct3D11. The production release booted with no diagnostic callback exposed; fullscreen entered/exited through user input.

The completed local browser run passed **21 scenario checks**, with **zero critical JavaScript/engine console errors and zero failed resource responses**. Real browser keyboard/mouse input exercised pointer capture, camera movement, WASD/sprint, C crouch, F flashlight, Tab inventory and Escape. It collected eight records, opened containers, unlocked security with the key, used healing/batteries and reopened records. Numeric keypad buttons rejected an incorrect code; keyboard input accepted the clued code. Baked navigation reached all nine patrol destinations. The enemy pursued/searched, hiding worked in a locker and under bed 103, attacks observed cooldown, death/restart worked, and the fuse/power/card/door sequence ended in a physical exit crossing. A real Web Audio context was running after interaction.

These scenarios use the `Web Test` preset's actor-positioning/state reader to isolate mechanics; they are not an uninterrupted human escape playthrough. The production preset has no `web_test` feature and exposes none of those callbacks. Only its output directory is eligible for Pages upload. The final harness also verifies a return-to-launcher round trip and captures the flashlight on/off states; completed CI results are recorded below.

Rendered launcher, production menu/environment and outcome views were inspected. This does not establish a pixel-level desktop/web graphics equivalence or human verification of audio quality. The first cold local release startup was about 75.7 seconds, another was 60.6 seconds; the subsequent diagnostic boot in the same Chrome process took 4.4 seconds. The uncompressed release bundle was about 41 MiB. No FPS measurement, mobile claim, public-network measurement, Safari/Firefox or macOS browser test is claimed.

Fixed during preparation: UTF-8 BOM prevented export preset discovery; the preset is now BOM-free. The diagnostic reader attempted `bool(null)` when looking at a non-container; it now reads container-only fields only from the correct component. Browser-reserved Ctrl+W is avoided with the additional C alias. Existing regular fog/lighting remains; web shadows use a 2048 atlas and stream playback preserves procedural PCM/spatial audio. Unsupported browsers get an explicit launcher warning, and losing pointer lock/focus pauses active play.

## Deployment gate

Workflow YAML was parsed locally and official action revisions verified. Publication was explicitly authorized conditional on successful checks. PR and main validation passed before Pages deployed the production artifact. Feature/PR events cannot deploy; the main-only deployment job depends on the successful build and alone receives Pages/OIDC write permissions. See the verified release results below.

Local evidence is in ignored `validation-merged-*.log`, `validation-web-*.log`, `.tools/validation/`, and `.tools/web-reports/`. CI retains summaries and browser captures as workflow artifacts. Cold-start latency, browser audio quality, default-speed stealth feel, user-gesture/fullscreen edge cases and sustained hardware performance remain manual review items. Phase 5 is not part of this change.

## Resumed publication and startup profiling

Publication was explicitly authorized after successful validation. Existing PR #3 and all local work were preserved. Linux CI exposed a headless pointer-motion limitation. The harness records DOM movement deltas and first attempts normal browser automation. Linux headless Chromium 159 emitted equal and opposite pointer-warp events, leaving zero net motion. Only if the recorded net deltas cancel, the harness explicitly injects a relative DOM mouse event and still requires the actual WebAssembly camera angle to change. Reports identify that weaker injection method; it is not a claim of real hardware mouse testing on Linux. Nonzero net browser motion that fails to turn the camera remains a test failure. Local Windows Chrome previously passed ordinary browser mouse automation. Sprint movement is checked in the facing direction rather than assuming world -Z, and waits for both displacement and stamina use.

Fresh-process Chrome 158 / Intel Iris Xe measurements with HTTP cache disabled and identical profiling hooks:

| Stage | Before web light cap | After web light cap |
| --- | ---: | ---: |
| Wasm download | 441 ms | 378 ms |
| Pack download | 87 ms | 101 ms |
| Engine/Wasm init including streamed download | 500 ms | 450 ms |
| Engine start to scene-tree entry (bootstrap/resource decode/graphics work) | 6.61 s | 7.47 s |
| Main ready to scene ready | 176 ms | 174 ms |
| Procedural session construction | 62 ms | 55 ms |
| Cached navigation initialization | 4.8 ms | 3.6 ms |
| Shader compile/link/status API CPU waits | 44.8 s | 36.4 s |
| Click to first rendered frame | **47.46 s** | **38.70 s** |

Phase timings overlap and are not additive. The profiler measures CPU blocking in WebGL shader-status calls, not a GPU timer. Resource decoding is not isolated from engine/bootstrap graphics work in the scene-entry interval. Earlier 60-76 second cold-start observations are retained above; the paired instrumented samples show a measured 18% reduction on this machine, not a universal speed guarantee. Runtime procedural generation and cached navigation were not the bottleneck, so no large scene rewrite was attempted.

The web-only per-object light limit is four (desktop stays eight); all lamps, materials, normal maps, fog and flashlight shadows remain. Overlapping light contributions can differ on web. Shader compilation still dominates cold startup on this Intel/ANGLE driver. Major additional gains would need shader/engine restructuring or broader graphics compromises. The launcher now shows separate download, engine-initialization and scene/graphics preparation stages. Optional `?profile=1` enables WebGL timing; `tools/profile_startup.cjs` saves timings/captures under ignored `.tools/startup/`.

The resumed working tree contained a removed project-wide audio override. It was preserved; generated PCM players now explicitly select stream playback on web instead. CI caches only the verified extracted engine/templates and Chromium/npm downloads. Diagnostic artifacts remain separate from the production Pages artifact. CI/public deployment results are recorded below after they complete.

A focused Chrome regression exposed an asynchronous pointer-lock race in outcome Return to menu: resetting briefly captured the pointer before releasing it. Reset now accepts a paused destination, so returning to menu never requests capture. Export and an actual death/menu/browser-launcher/resume regression passed after the fix. The full suite asserts pointer release before using the browser-return menu button.

Software-rendered CI exposed a test timing assumption in hiding: a wall-clock delay can expire before a game-time tween finishes. Diagnostic state now reports hiding transitions and physics frames. The scenario waits for completed entry, holds W through at least five real physics frames, asserts all-axis displacement below 2 cm, and waits for completed exit. Gameplay hiding logic is unchanged.

## Verified public browser release

PR [#3](https://github.com/arjunselvakumar93/Midnight-Hospital/pull/3) was merged with regular ancestry after successful validation. Main deployment commit: `a94cbdb6aea7f61d8ee3ed0f4dae062300da4300`. [Successful validation and deployment](https://github.com/arjunselvakumar93/Midnight-Hospital/actions/runs/46200376229). All **182 native assertions** and **22 browser scenarios** passed on main. Browser: Chromium 159.0.8154.6 / software ANGLE. Camera input method: browser automation. No critical console errors or missing resources occurred. Scenario fixtures position actors and inspect state; this is not an uninterrupted human playthrough.

[Public production game](https://arjunselvakumar93.github.io/Midnight-Hospital/) was separately opened in Chrome 158.0.8127.37. The launcher loaded, production engine started, mouse capture worked, keyboard movement/inventory/pause were exercised, and Web Audio was running after interaction. Inventory and gameplay captures were inspected. Diagnostic callbacks were absent. Critical console errors: 0; failed resource responses: 0. Observed click-to-ready: 69.83 s on this machine/network, not a general performance guarantee.

The validated CI production output contains 42,525,645 bytes (40.56 MiB), excluding archive padding. Only production HTML/JS/Wasm/pack/worklet assets were deployed; generated builds were not committed and diagnostic builds were not deployed. Cold shader compilation remains the principal measured limitation. No FPS, human audio-quality, mobile, Firefox/Safari or macOS verification is claimed. Phases 5-7 remain outside this work.

The separate focused Chrome locker/under-bed transition regression also passed. Public downloads took 2.12 seconds for Wasm (10,249,249 transferred bytes; 39,514,754 decoded) and 0.33 seconds for the game pack. Startup samples remain variable: a separate local diagnostic run took 110.18 seconds. These timings do not establish a universal improvement or an FPS result. The successful workflow emitted a non-blocking Node.js 20 deprecation warning from the upstream Pages artifact action; GitHub ran it under Node.js 24 successfully.

## Phase 5 candidate validation

Baseline main passed the existing 182 checks before changes. Phase 5 native regression passed **216 checks** (55 environment + 74 progression + 53 stealth + 34 focused horror/audio), plus editor import and headless runtime. Focused tests exercise all twelve events, one-time/cooldown/progression rules, seeded weights, safe tension decay, independent buses/muting, bounded voices, unchanged door locks/hearing signals, reset and detailed model construction.

The extended local Chrome 158 / Intel Iris Xe HTTP harness passed **24 scenarios**, including new one-time event and real mixer mute/restore checks, alongside the complete enemy-active escape route. Production exposed no diagnostic callbacks; critical errors and missing resources were zero. Final branch CI repeats these checks against the pushed source, including the final ambience mix. Native graphical Patient/hospital captures were rendered and inspected; face/finger proportions were corrected after inspection. This does not establish human sound quality, stealth fairness or a natural first-play completion time.

Twelve events: corridor dip/buzz, distant decorative door, recorded empty footsteps, broken PA, doorway silhouette, patient light dip, monitor activation, wheelchair roll, locked-door knocking, utility whisper, emergency-light dip and report echo. Reduced flashing avoids light modulation; major apparitions can be suppressed. Scares never damage the player, alter required locks, or emit enemy-hearing signals. The model remains procedural and stylized, not a production character rig. Original asset provenance is in docs/ASSETS.md. Public Pages remains unchanged pending manual approval; no release tag is created.


## Phase 6 combined candidate

This section describes the unmerged combined Phase 5/6 candidate, not the public Phase 4 build above. Godot 4.7.2 Windows validation passes **277 gameplay assertions** (55 + 74 + 53 + 34 + 61), plus editor import and headless runtime. Focused MVP checks cover all difficulty profiles and required supplies, version/checksum/type validation, inventory/objective/door/power/location restoration, consumed fuse integrity, combat grace, one-time horror memory, repeated Continue, disk/backup recovery, unavailable storage, preferences, quality scales and outcomes. Headless parser/runtime checks do not establish visual or sound quality.

Web checkpoints/settings use small synchronous versioned local-storage records through JavaScriptBridge. A real browser reload exposed stale asynchronous filesystem writes during development; the browser storage adapter replaces those paths. Native files retain verified temporary writes and last-valid backups. Browser denial/quota is handled with a session checkpoint; automated unavailability is simulated, not a claim that every browser policy was reproduced.

### Startup and size measurements

Fresh Chrome 158 / Intel Iris Xe ANGLE D3D11 local production profiles: Phase 5 baseline **66.25 s**, Phase 6 original budgets **69.01 s** click-to-first-rendered-frame. Phase 6 spent about **66.31 s** blocked in shader/program-status calls, versus about 254 ms procedural session construction and 4 ms cached navigation. Timings overlap; they are not additive. Reducing global light budgets measured 69.13 s and a two-light overlap limit measured 69.04 s. Neither helped, so both experiments were reverted; the existing four-light Web limit remains. An earlier pilot was 63.05 s, illustrating variability rather than proving a gain. The sub-20-second aspiration is **not met** and no new startup improvement is demonstrated. The historical Phase 4 paired 47.46/38.70 s and public 69.83 s observations remain historical, not a directly controlled Phase 6 comparison.

Current production output is **42,750,070 bytes / 40.77 MiB**, versus published Phase 4 **42,525,645 bytes / 40.56 MiB** (about 0.53% larger). This includes original authored skin/material detail, audio generation code and MVP systems; no downloaded audio dependency. Generated outputs remain ignored. Navigation stays baked at 307 polygons with all nine patrol destinations checked. Static furniture retains original meshes/UVs/collision while grouping 442 repeated boxes into 60 spatial batches. This count alone is not a measured FPS gain.

### Review boundaries

Original procedural Patient anatomy, elbow/knee articulation, fingers, cloth/skin, gait/listen/turn/attack and room details have rendered captures; this is a stylized procedural character, not a production motion-captured rig. Whisper and PA cues are synthesized textures with optional captions, not recorded intelligible voice acting. Compatibility uses ordinary fog and restrained particles, not volumetric fog or unsupported desktop effects. Low/Medium/High change render scale, shadows and particle count; shared materials and geometry detail remain.

Human headphones/mix review, scare fairness, long-session stability and the 10-15 minute first-play pacing target remain pending. Firefox is not installed on this machine; Safari/macOS are unavailable and are not certified. Mobile is outside scope. Follow [the combined review route](docs/PLAYTEST.md). No candidate merge, publication or milestone tag is authorized by these automated results.

Local full Chrome 158.0.8127.37 HTTP regression passes **29 scenarios** on the combined candidate. It exercises production boot without diagnostic callbacks, fullscreen, responsive 960x540 menus, captured mouse/WASD/sprint/C, one-time events and buses, an actual reload restoring inventory/accessibility/audio volume, New Game reset, simulated storage failure, presets, flashlight, documents/supplies/keypad, all eight records, active Patient chase/search/hiding/attack, death/restart, emergency-power/card/physical escape and browser return. Critical engine/JavaScript errors: **0**; missing resource responses: **0**. The harness uses actor-position fixtures and real UI/input/physics; this is not an uninterrupted human playthrough. Menu, flashlight and escape renders were inspected. Release boot in this run was 70.58 s including the harness readiness wait; use the instrumented first-frame profiles above for detailed startup stages.

### Measured runtime sample

Headless Chrome 158.0.8127.37, Intel Iris Xe ANGLE D3D11, 1280x720 stationary reception, 20 one-second readings per configuration after warm-up; engine rendered-frame counters divided by actual wall time. No second GPU test ran concurrently. This is a diagnostic build with instrumentation, not a sustained natural-play benchmark.

| Configuration | Mean rendered FPS | Mean draw calls |
| --- | ---: | ---: |
| Medium / original furniture | 10.04 | 1709 |
| Medium / local batches | 10.17 | 1265 |
| Low / local batches | 13.33 | 917 |
| High / local batches | 13.19 | 1265 |

Batching reduced draw calls by about 26% in this view, but Medium frame rate was effectively unchanged. Low and High samples both reached about 13 FPS in this ordered run, so these timings do not establish a reliable quality-preset speed ranking. The measured browser frame rate is low; stable 30/60 FPS is **not established**. Driver, headless mode, temperature and warm-up can affect these sequential samples. Ordinary-browser human/hardware profiling remains required. Reproduce with `node tools/profile_runtime.cjs`; ignored JSON includes each interval, renderer and final scene state. Low disables shadows, reduces pixels/particles and preserves gameplay; it is an option, not a performance guarantee.

Phase 5 final branch CI passed: [run 46279305933](https://github.com/arjunselvakumar93/Midnight-Hospital/actions/runs/46279305933), head `39229f6`. It passed 216 native assertions and 24 browser scenarios; deployment was skipped. A preceding software-rendered chase timeout was fixed by allowing more wall time while retaining the actual Chase/movement assertion. The combined candidate includes the same correction.

Microsoft Edge 158.0.4370.45 passed **16 platform scenarios**: production/diagnostic boot, fullscreen, pointer/keyboard, responsive menu/opening, Web Audio/mixer, one-time event, real reload with checkpoint/settings, New Game, simulated storage denial and presets. Critical errors and missing resources: **0**. Edge did not run the later full puzzle/enemy/escape route; that complete route passed in Chrome. Windows native graphical Patient/hospital captures also completed and were inspected; sound quality is not inferred from captures.


## Phase 6.1 recovery and release validation

The recovered optimization head was a67637d. Native import/runtime and all **289 assertions** were rerun: 55 environment, 74 progression, 53 stealth, 34 horror/audio, 61 MVP and 12 performance. The latter check portal visibility during opening/closing/inside-room transitions, retained collision bodies, restored presentation, mipmaps/filtering, navigation/sense invariance and pre-game Low comfort settings. Original navigation, puzzle state and checkpoint schema remain unchanged.

Verified changes: room-aware batches hide furniture only behind closed opaque room doors; all current window materials are opaque. Opening targets reveal the room before the leaf moves, and occupied rooms stay visible. Physics bodies, navigation, interactables and enemy simulation remain active. Mipmaps retain full-resolution texture data; only stain albedo is excluded to preserve its alpha-test mask. Audio previously checked all sources every 0.4 seconds, not every frame: it now checks at most four at 0.1-second intervals, pausing ambience outside its audible range. These are architectural/work-submission improvements, not measured FPS guarantees.

### Renderer and launcher corrections

The installed 4.7.2 Compatibility renderer **does** implement bilinear 3D scaling. An instrumented WebGL call trace observed a **1088x612** 3D viewport at Medium with a 1280x720 output canvas; UI retains output resolution. Regression tooling now observes actual WebGL dimensions rather than merely reading the requested property. Low requests 65%, Medium 85%, High 100%; Low disables fine normal maps/shadows, Medium uses a 1024 shadow atlas, High uses 2048 on Web (4096 native).

The launcher selector was displayed but did not pass its value to the engine. This was fixed, including preference persistence and disabling the pre-load selector once the engine is running (in-game Settings remains available). Native data compatibility is unchanged.

### Performance evidence and limits

Historical visible Chrome 158 / Intel Iris Xe observations at 1280x720: Phase 6 first interaction flag 61.56 s, reload 4.79 s, reception 12.70 FPS / 78.73 ms mean / 83.5 ms p99 / 1265 draw calls, patient view 21.44 FPS. An early mipmap/culling sample was 65.76 s cold / 4.88 s reload, reception 12.48 FPS / 80.12 ms mean / 100 ms p99 / 871 draw calls. The draw-call reduction is about **31%**, not an FPS improvement. No positive runtime FPS change is demonstrated by these samples.

A later fixed-view baseline retained 65.96 s cold / 5.12 s reload and a completed 15-second reception sample (10.86 FPS, 92.11 ms mean, 116.7 ms p99, 1265 draw calls), then lost its browser context. Repeated final visible runs also closed during startup. The benchmark now retries capture through real Resume gestures, closes modals through their own buttons, freezes diagnostic camera poses, asserts PA acceptance and writes every completed stage immediately. The final controlled before/after suite could not be completed in this environment; no final visible FPS, 1%-low improvement, peak memory improvement or GPU-bandwidth bottleneck is claimed. Early startup timings end at the active flag, not the strengthened real-movement endpoint in the final harness. Results from different views/durations are not treated as controlled gains. Shader-status waits explain earlier cold-start samples; they do not by themselves explain steady-state FPS.

The cold-start-under-20-second and sustained-30-FPS targets remain unmet/unverified. A future rendering architecture pass could evaluate fewer shader feature combinations and baked static lighting, with visual/fairness review; none of the ineffective global/per-object light-budget trials was repeated. No speculative bandwidth or percentage-FPS claim from temporary recovery notes is promoted to a finding.

Current local production export: **43,551,753 bytes / 41.53 MiB**, compared with Phase 6 **42,750,070 bytes / 40.77 MiB** (about 1.88% larger, principally authored mip levels). Generated builds and machine settings are excluded from Git.

### Toolchain integrity

The official [Godot 4.7.2 release](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable) asset SHA-256 digests match local archives: Windows ZIP 731980f9608d61333e5baf54a2ef17210acc7a538446c0cb9969f002aca1e953; template archive f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011. The installed executable and both Web template ZIPs were separately hashed against the corresponding entries inside those verified archives and matched. CI retains the existing checksum-verified engine/template installation.

Firefox/Safari/macOS remain unavailable for validation. Human audio mix, scare/animation quality, first-play pacing and representative consumer-hardware performance remain review limitations. Publication is authorized as a development checkpoint after functional validation, not a claim of production performance targets.

Final local Chrome 158 HTTP regression passed **29 scenarios** after the launcher correction, with **0 critical errors and 0 missing resources**. Low and Medium assertions now inspect WebGL viewport calls at the canvas-relative 65%/85% dimensions, including the responsive canvas. Existing checks cover production callback isolation, reload persistence, movement/mouse/fullscreen/audio, twelve-event infrastructure, puzzles, pursuit/hiding, death/restart and physical escape. Automated fixtures isolate mechanics; uninterrupted human playtesting is not claimed.


## Accepted Phase 5/6/6.1 public development checkpoint

Publication and regular merges were explicitly authorized after validation. PR #4 merged as 068f920d24c158f35d556c4c4e8d2df1216718b9, PR #5 was retargeted to main and merged as cb5092c8e4936ce9e2e7cd26cd49453944800179, and PR #6 was retargeted to main and merged as **c0a39d462a4fbe36f46fc7efe62f63791ab3c3e2**. Retargeted changed-file sets matched the intended Phase 6 (36 files) and Phase 6.1 (35 files) diffs. Every merge has two parents, retains its feature ancestry and has a tree identical to the corresponding validated candidate. Source branches remain available.

Final performance PR [CI 46299071510](https://github.com/arjunselvakumar93/Midnight-Hospital/actions/runs/46299071510) passed **289 native assertions and 29 Chromium scenarios**. Integrated local main separately passed all 289 checks. Integrated main [CI/deployment 46300065429](https://github.com/arjunselvakumar93/Midnight-Hospital/actions/runs/46300065429) independently passed **289 native assertions and 29 Chromium 159.0.8154.6 scenarios**, then deployed production successfully. Critical browser errors and missing resources: **0**. The two intermediate main builds were cancelled by the existing concurrency policy; only the final combined replacement was deployed. The workflow remained enabled and unchanged during integration. Upstream pinned Pages actions emitted non-blocking Node 20 deprecation notices while running under Node 24.

Final local Edge 158.0.4370.45 passed **16 platform scenarios**, including persistence, input, audio and actual Low/Medium render dimensions, with zero critical errors or missing resources. Edge full progression was not independently rerun; the complete scenario suite passed in local Chrome and CI Chromium.

The [public game](https://arjunselvakumar93.github.io/Midnight-Hospital/) was separately opened in Windows headless Chrome using production UI input. Verified: new menu/content notice, Story selection (confirmed by its normal versioned checkpoint), opening skip, mouse capture, W movement, fullscreen entry/exit, Web Audio running, checkpoint/Story persistence through actual reload and Continue, retained Low preference, changing to High before loading and High persistence. Low produced an **832x467** 3D viewport on a 1280x720 canvas (floating-point truncation); Medium was separately observed at 1088x612; High used full 1280x720. No diagnostic actor callback, critical console error or missing resource response was present. Public menu/gameplay captures were inspected and saved to docs/screenshots. The horror director is included in the verified production pack; twelve-event presentation/eligibility was exercised by native tests, and the browser event scenario passed. This is not a claim that every natural scare or a complete uninterrupted public human run was observed.

All **8 public files** were downloaded and SHA-256 compared byte-for-byte with the production artifact from the successful main run; every file matched. Exact deployed output is **43,551,642 bytes / 41.534 MiB**, excluding tar padding (local export was 43,551,753 bytes). No generated build is committed. The public menu opened in 5.14 seconds in an already warm browser process after local review; that is not a fresh-process cold-start or click-to-control benchmark. Historical visible results and final automation limitations above remain the performance evidence; no new cold-start or FPS gain is asserted.

Reference hardware for the historical/local work: Intel Core i5-1135G7 (4 cores / 8 threads), Iris Xe / ANGLE D3D11, approximately 16 GB RAM, Windows, 1280x720, desktop keyboard/mouse. Local server benchmarking bypassed HTTP cache; warm figures refer to reload/engine-driver reuse rather than a guaranteed public cache hit. A final controlled visible benchmark was unavailable because the headed browser context repeatedly closed during startup; functional headless tests and production verification succeeded.

Accepted milestone tags identify the Phase 5, Phase 6 and Phase 6.1 validated merge commits as v0.5.0, v0.6.0 and v0.6.1. Documentation/capture follow-up does not change the deployed game. The checkpoint is functionally validated for an explicitly authorized development publication; stable 30/60 FPS, sub-20-second cold startup, natural first-play timing and unavailable-platform compatibility are not certified.

## Phase 7A candidate

The untouched 289-check baseline passed before implementation. The initial campaign integration also passed the original 289 checks. Focused campaign validation passed 27 assertions, including malformed/future data, skipped/locked chapter rejection, checksum roundtrip, backup recovery, separate original save, explicit v1 import, unchanged original bytes, actual independent Chapter 1 loading, freeing the old gameplay scene/player, campaign-specific exit/statistics/unlock and returning to the original standalone escape. Tests use isolated campaign/demo paths and remove only their own test records. An initial missing deferred scene binding was detected and fixed before this checkpoint. Browser campaign testing and whole-campaign validation remain pending; no new FPS or human-play claim is made.

The complete 7A native suite passed **316 assertions** (the original 289 plus 27 campaign checks), editor import and headless runtime. Save-type hardening and a final isolated 27-check rerun also passed. Concurrent test runs initially shared temporary filenames; fixtures now use per-process paths and wait for actual navigation readiness. No campaign benchmark, browser campaign success or human playthrough is claimed at this checkpoint.

## Phase 7B Surgery candidate

The Surgery chapter is a separate scene built from the shared procedural material and prop helpers. It provides ten named department spaces along a compact two-wing corridor, surgical reception/preparation, two operating theatres, sterilization, recovery, restricted storage, electrical control and the stairwell. Chapter-specific ambience positions, four lockers, a bounded dust emitter, medical furniture/equipment, signs, a restricted storage badge, three research records and a dedicated baked navigation resource are authored for this floor. The 13,979-byte navigation resource is shared on the browser and native paths; no separate-download or startup-size saving is claimed.

Progression requires reading the preparation order before collecting the sterile badge, activating Theatre A ventilation before Theatre B perfusion, restoring circuits B-A-C, recovering the isolation key and surgical trial evidence, then releasing the stairwell. A wrong circuit sequence resets the relay with a clue. Starting the theatre equipment introduces the existing Patient with a short grace period and updated patrol points. Four surgery-specific horror event definitions reuse the existing event director, audio and accessibility rules. Completion records chapter statistics, unlocks the next campaign slot and displays the inward-route revelation; the standalone Chapter 1 ending is unchanged.

Chapter 2 has its own allowed-save flags and rejects invalid item/flag combinations. The storage door records chapter-owned authorization instead of mutating Chapter 1's security objective. A focused fixture verified loading/unloading, the separate room/evidence registry, event and hiding configuration, badge and puzzle gates, correct and incorrect circuit order, isolated save writing/validation/disk restore, corrupted progression rejection, exit requirements and campaign completion. **24 focused assertions passed.** The full native validator then passed **340 gameplay assertions** (55 + 74 + 53 + 34 + 61 + 12 + 27 + 24), plus editor import and headless runtime.

The Phase 7 PR workflow [run 46315891833](https://github.com/arjunselvakumar93/Midnight-Hospital/actions/runs/46315891833) passed the same 340 native assertions, exported both production and diagnostic Web builds, and passed all 29 existing Chromium scenarios on Godot 4.7.2 / Chromium 159.0.8154.6. Browser boot used SwiftShader; the measured 5.66-second release boot is not a GPU or campaign performance benchmark. Those browser fixtures cover the existing Chapter 1 game and did not launch or play Chapter 2. Production diagnostics remained absent and the workflow deployment job was correctly skipped for this feature branch.

No browser gameplay test specifically targeting Chapter 2, rendered Chapter 2 capture, campaign performance measurement, standalone Windows/macOS package or human playtest has been completed. Chapters 3-5 and the three endings remain unimplemented. The approved Play Online build remains v0.6.1.

## Phase 7C Morgue candidate

Chapter 3 has its own eight-space morgue floor, materials, cold-room props, signs, ambience/hiding metadata, event definitions, Listener character and 278-polygon baked navigation resource. The Listener reuses the shared pursuit FSM while using short vision, stronger difficulty-scaled hearing, obstacle attenuation, a distinct silhouette, footsteps and spatial breath cues. The campaign puzzle chain checks subject 013 against the intake register, obtains a service key, restores cooling/fuel/output in order, reads the acoustic log, uses a powered vibration lure and releases the maintenance tunnel. Save validation rejects impossible chapter progression and permits the morgue's horror zones.

The focused test suite passed **34 assertions**: independent scene transition/loading, navigation path, short-range vision, crouched/noisy sound responses, partition attenuation, audio bus, access gates, correct/incorrect identity and generator steps, records, lure, tunnel, isolated checkpoint write/read/schema corruption and campaign unlock/completion. The full suite passed **374 native gameplay assertions** (original 289 + 27 Phase 7A + 24 Phase 7B + 34 Phase 7C), editor import and headless runtime with Godot 4.7.2. The headless renderer emits non-fatal resource-leak diagnostics on test teardown; the validator result is exit 0 and 374 assertions. This is engine-level automated validation, not a manual playthrough.

No browser-specific Chapter 3 playtest, rendered visual capture, sound-quality review, campaign performance benchmark, human playthrough or standalone desktop package test has been completed. Chapter 3 is not part of the public build; the Play Online link remains the approved v0.6.1 checkpoint. Phase 7 remains unmerged and unpublished.

## Phase 7D Project Midnight laboratory candidate

Chapter 4 adds an eight-space neural-observation wing with original modular lab props, patient cradle/containment rooms, a clearance-gated signal lab, research records, chapter-specific ambience/events, hiding metadata and a separate baked navigation resource. The progression requires the isolation protocol, neural clearance, an ordered ground/signal/containment sequence, the subject transcript and a sealed ethics audit. The player then chooses to preserve/disclose the record or erase it; this decision is stored independently in the campaign record and unlocks the containment lift. Chapter-specific save validation checks impossible signal and decision states.

The focused suite passed **18 assertions**, including independent load/unload, distinct chapter content, baked navigation, Listener reuse, clearance and protocol gates, invalid sequence recovery, signal containment, evidence-gated review, both decision prerequisites, persistent campaign choice and Chapter 5 unlock on exit. Full native validation now passes **392 gameplay assertions** (289 baseline + 27 Phase 7A + 24 Phase 7B + 34 Phase 7C + 18 Phase 7D), plus editor import and headless runtime. The separately pushed Phase 7C candidate passed [GitHub Actions run 46382599860](https://github.com/arjunselvakumar93/Midnight-Hospital/actions/runs/46382599860): native validation, production and diagnostic exports, and 29 existing Chromium scenarios for Chapter 1. That CI run predates Chapter 4.

Chapter 4 has not yet run through branch CI or browser gameplay testing. No rendered Chapter 4 capture, human decision-path playthrough, sound-quality review, campaign performance benchmark or standalone desktop package test is claimed. The public Play Online build remains v0.6.1; Phase 7 is unmerged and unpublished.

## Phase 7E Before Sunrise finale candidate

Chapter 5 adds the final surface service wing, its own 203-polygon baked navigation, containment/records/evacuation spaces, final horror events and a returning Listener. Progress requires the evacuation protocol, a physical lift key, local power restoration, the master research record and original consent ledger. The final route respects the research choice from Chapter 4: the public relay is unavailable after erasure. The player chooses disclosure, quiet escape, or containment, then operates the surface release and crosses the actual exit threshold. Campaign completion stores the outcome and presents its epilogue. The four possible earned outcomes are Disclosure, Containment, Quiet escape and Unanswered truth.

The focused test suite passed **17 assertions**, including independent load/unload, navigation path to the surface, evidence placement, route prerequisites, preserved-record disclosure, distinct outcome resolution, a separate surface release and physical-exit completion that records the Disclosure ending. The full project validator passed **409 native gameplay assertions** (289 baseline + 27 Phase 7A + 24 Phase 7B + 34 Phase 7C + 18 Phase 7D + 17 Phase 7E), plus editor import and headless runtime.

Only the Disclosure outcome has been executed through the complete ending fixture; the other outcomes have resolver-level coverage but not separate campaign playthroughs. Chapter 5 browser playtesting, visual/manual review, human sound/pacing review, sustained performance measurement and standalone desktop packaging are not verified. Main and the public v0.6.1 game remain unchanged; no merge or publication is approved.

## Phase 7F whole-campaign integration candidate

A focused integration fixture loaded and replaced the gameplay scene through all five campaign chapters in order. Each transition waited for the destination's baked navigation, released the preceding scene, completed the chapter, retained a chapter record and unlocked the next chapter. It carried the saved research choice into Chapter 5, retained the evacuation route, and verified the earned Disclosure ending in the campaign archive. **13 integration assertions passed.** The final full native validator passed **422 gameplay assertions** (289 baseline + 27 Phase 7A + 24 Phase 7B + 34 Phase 7C + 18 Phase 7D + 17 Phase 7E + 13 Phase 7F), plus editor import and runtime. Multi-scene headless test teardown emits non-fatal RID/ObjectDB leak diagnostics; process exit is 0 and all assertions pass.

This integration fixture completes chapters through direct state fixtures; it is not a natural player walkthrough. Browser regression currently covers Chapter 1 only. Chapters 2â€“5 have not been played in a browser, the final three non-Disclosure outcomes have not had separate end-to-end campaign runs, and no human full-campaign, visual/audio, sustained performance or standalone desktop validation has been completed. Phase 7 remains unmerged/unpublished; public main and v0.6.1 are unchanged.

## v1.1.0 The Haunting initial recovery checkpoint (historical)

The statements in this subsection describe the earlier recovery checkpoint and are superseded by **v1.1.0 recovery candidate â€” final local verification** below.

**Candidate branch:** `feature/v1.1-the-haunting` at recovery start (`266e794`). Engine: Godot 4.7.2 stable on Windows. Public main, the Play Online build and release tags were not changed during recovery.

The final local runs passed **484 gameplay assertions**: all 422 existing Phase 2â€“7 assertions plus 62 focused v1.1 assertions. Editor import and the 120-frame headless runtime check also exited successfully. The 62 focused checks cover Story/Normal/Nightmare hint timing, all 20 actual campaign document summaries, journal insertion/evidence and Story So Far open/close integration, both available narration WAV resources, safe missing-clip handling, Hollow Nurse owner/player binding and model alpha, a Chapter 1 physics-loop encounter within a two-second fixture window, and all ten authored encounter handlers invoked through short manifest fixtures. Encounter fixture invocations are automated scene tests; they are not ten naturally played encounters or visual review. Godot emitted the environment's root certificate-store diagnostic, but the checks passed and no project parser/runtime script errors were reported.

Fixes found during recovery:

- The cinematic initialized by treating the first root child as the game; that node is the Campaign autoload. The session now injects its owning game and initializes the intro after the run controller exists.
- The Hollow Nurse used the same incorrect root lookup and therefore had no active player. It now receives its scene owner and player from the session.
- The ghost fade animated `Node3D.modulate`, which does not exist. It now animates the ghost material alpha.
- Two files named `.ogg` were RIFF/WAV data and failed Godot import. The invalid duplicate files were removed; the two actual `.wav` resources remain.
- Narration always tried to play `intro_1.wav` for every line and generated procedural noise when a clip was missing. Playback now resolves explicit clip IDs, skips absent clips without substituting noise, stops playback when the intro is skipped, and connects subtitle signals to the run UI. The currently missing clips therefore remain silent with text captions.
- Story So Far had no assigned active journal and opened without refreshing content. Document collection now adds the record summary and evidence automatically; the journal menu is bound to the session journal, displays scrollable content and closes without changing the existing pause state.

Audio and release limits: the repository contains **two** nonempty WAV streams (`intro_1.wav`, `intro_2.wav`). Godot imported and loaded them as audio resources; audible intelligibility and in-game sound were not manually verified. Their synthesis source and redistribution rights remain unverified, so the two legacy clips are not release-cleared. No additional narration was generated. Chapter 2â€“5 intros, document/ghost/ending voice lines, and in-game spatial whisper playback with cleared speech assets remain incomplete.

The first Chapter 1 manifestation was observed in a bounded normal physics-loop fixture with the player positioned within the authored trigger distance; this does not establish that an ordinary new player will encounter it reliably in normal play. The ten chapter encounter handlers were explicitly invoked by test fixtures to verify the manifest path and model visibility flags, not traversed naturally. No human gameplay pass, rendered ghost visual review, ending presentation review or save migration from a separately preserved v1.0.0 save file has been completed.

No v1.1 browser build was exported or tested locally because matching Web export templates were not installed in the workspace. The earlier workflow run recorded in the Phase 7 section tested the previous Phase 7 candidate and Chapter 1 only; it is not evidence for this v1.1 branch. Current-candidate browser testing for Chapters 1â€“5, actual audio playback, transitions and all endings remains pending a new PR CI run and dedicated expanded browser scenarios. Startup time, current-candidate FPS, production size and current-candidate screenshots are not yet measured or captured. The public game has since advanced to v1.0.0 as verified below; no v1.1 build is public.

## Public v1.0.0 deployment status (2026-11-30)


## v1.1.0 recovery candidate â€” final local verification

**Branch:** `feature/v1.1-the-haunting` (starting checkpoint `209a3bd9fbe0071e7741459dea438e9179ad65c7`). Godot 4.7.2 stable, Windows, Compatibility renderer. These checks cover uncommitted candidate changes and local artifacts; they do not represent a PR, CI run, merge, or publication. Public main and the v1.0.0 Pages build remain unchanged.

The final native validator completed editor import and headless runtime startup and passed **502/502 gameplay assertions**: the existing Phase 2â€“7 suites plus 79 focused v1.1 regression assertions. It covers campaign summaries, journal and reset lifecycle, chapter intros, settings/save compatibility, ghost reset/manifest behavior and ending logic. A deterministic v1.0.0 campaign-save fixture generated using the serializer at the v1.0.0 tag passes the current schema/checksum decoder and retains its expected progression, evidence, checkpoint and supplies. It is a test fixture, not a separately backed-up player save; because the serialized schema is identical, this candidate does not require a format migration. Godot emitted the host's root certificate-store warning. An initial run also hit the sandbox's non-writable default Godot user-data location; the complete successful rerun redirected Godot user data into the writable ignored `.tools/appdata` directory.

Godot's checksum-verified 4.7.2 Web templates were installed locally. Both single-threaded WebGL 2 Compatibility exports were generated; navigation was baked before export. The production artifact excludes the diagnostic `web_test` feature and did not expose a diagnostic callback. The separate test artifact includes diagnostic actor/state controls and is never the Pages artifact. Production files total approximately **42.0 MiB** (WASM about 39.5 MB, PCK about 4.2 MB, plus shell/runtime files); generated builds remain ignored and are not committed. A Win64 release-candidate executable was also exported with the matching template from the same checksum-verified archive, smoke-started headlessly for 120 frames (exit 0), and packaged locally as `.tools/release/Midnight-Hospital-v1.1.0-rc-win64.zip` (39,801,490 bytes; SHA-256 `3499d26dc4f150dcd595471c6cae8778b3d66b05a09f6d60c1aea6959f38ea92`). The extracted executable checksum matches the source; no native visual/manual playtest is claimed.

Local HTTP/Chromium 158.0.8127.37 validation passed **39 browser scenarios**, with zero critical JavaScript/engine console errors and zero failed resource responses. The renderer reported WebGL 2 via ANGLE/Intel Iris Xe/Direct3D 11. Production started from a Pages-style path without cross-origin isolation; the full screen option worked. A fresh browser defaults to Low graphics quality; existing saved preferences still apply. Diagnostic scenarios covered Chapter 1 input, pointer capture, inventory, documents/journal, keypad, healing, flashlight, audio after input, enemy pursuit/search, hiding, death/restart and escape completion; they also loaded Chapters 2â€“5, checked their skippable titles and keyboard movement, and presented all four distinct ending screens. All nine baked patrol destinations were reachable. The Story So Far panel was visually checked at 960Ã—540 and resized to remain within the viewport. Fixtures position some actors or set campaign state, so this is not a continuous human full-campaign playthrough. Genuine browser captures include the opening, guided objective HUD, naturally triggered early ghost, fitted Story So Far panel and diagnostic ghost fixture: `docs/screenshots/v11-candidate-opening.png`, `docs/screenshots/v11-candidate-objective-hud.png`, `docs/screenshots/v11-candidate-early-ghost.png`, `docs/screenshots/v11-candidate-journal.png`, and `docs/screenshots/v11-candidate-ghost-fixture.png`. The ghost is a basic pale procedural silhouette, not a finished character asset.

Visible foreground Chrome benchmark at 1280Ã—720 on the Intel Iris Xe/ANGLE system recorded a fresh-context interaction time of **57.2 s** and a same-browser warm interaction time of **5.5 s**. The production smoke run separately recorded 68.0 s cold and 5.7 s warm. Short-window averages: 12.3 FPS in the Medium reception view (median 12, 871 draw calls); 18.4 in a patient room; 10.1 during Medium corridor pursuit (2.6 FPS one-percent low, 975 draw calls); 19.4 in the Low static corridor view (286 draw calls); 20.2 in the High static corridor view (315 draw calls); and 14.5 during a Low Hollow Nurse manifestation (702 draw calls). The Medium/Low/High corridor cases differ in actor state and are not a controlled quality comparison. Against the previous approximate 12â€“13 FPS reference, this run does not demonstrate a controlled improvement; the Low corridor result is a different scenario. The target of 30 FPS is not met. The cold startup profile was dominated by WebGL program-status waits; no broad visual-quality cut was made. These results are short, machine-specific measurements, not a general hardware guarantee.

Narration remains **subtitle-only; 0 narration clips were generated**. The legacy voice files were removed because their provenance and redistribution rights were not established; no replacement voice assets were cleared. Startup time, performance on other machines, audio quality/accessibility and natural full-campaign pacing still need review. The candidate has not been merged, tagged, published, or approved for release. PR creation remains blocked by the connected GitHub integration returning HTTP 403 for pull-request creation; the local `gh` CLI is unavailable and the authenticated browser-control pipe failed to initialize. No CI run exists for this candidate.

## v1.1.0 player navigation usability candidate â€” local verification (2026-12-01)

The current unmerged candidate adds objective metadata and player-controlled navigation guidance without changing the existing campaign puzzle, enemy, or ending rules. The feature branch includes optional H floor routing from each chapter's navigation map, an M schematic showing authored room/door metadata, explored-room persistence, progressive J hints, and saved Story/Normal/Nightmare guidance settings. The map is explicitly schematic rather than a surveyed layout. All five chapters use their current session objective and campaign state as the guide source. A targeted native test checks the objective destination and metadata, valid paths in all five chapters, locked storage prerequisites, the Chapter 1 hint disclosure threshold, preference persistence and ending eligibility.

Godot 4.7.2 validation passed **538 gameplay assertions** across all existing project suites and the new 36-assertion navigation suite. Editor import and a 120-frame headless runtime startup also exited successfully. The multi-chapter guidance test emits non-fatal Godot RID/ObjectDB teardown leak diagnostics after its 36 assertions pass. The local host also emitted a root-certificate-store warning, and its ignored `.tools/appdata` directory triggered a Windows case-mismatch warning during exports; these are environment diagnostics, not project script errors. The test did not simulate a human campaign playthrough.

Checksum-verified matching 4.7.2 Web templates produced production and diagnostic Web exports. Both use the single-threaded WebAssembly export, WebGL 2 and Compatibility renderer; navigation was baked first. The production artifact does not expose diagnostic controls. Generated artifacts are ignored and are not committed. The production output contains a 39,514,754-byte WASM file and a 4,187,068-byte PCK, plus loader/runtime files.

Local HTTP testing with Chromium **158.0.8127.37** passed **42 browser scenarios**. The browser reported WebGL 2 through ANGLE on Intel Iris Xe/Direct3D 11. Production and diagnostic builds started from a project subpath without cross-origin-isolation headers; production had no diagnostic callback. Tests exercised fullscreen, pointer capture, relative mouse input, WASD/sprint/crouch, H route toggle, M map open/close/resume, the objective marker, inventory and documents, keypad, flashlight and fog settings, enemy navigation/search and hiding, audio after user input, death/restart, physical exit, Chapters 2â€“5 loading and all four ending presentations. No critical JavaScript/engine console errors or failed resource responses were observed. Automation uses diagnostic controls for some actor positions and campaign states, so these checks do not replace natural human playtesting.

The harness recorded **20.8 FPS with the route visible and 21.7 FPS with it hidden** over short 1.2-second headless Chromium samples. These uncontrolled readings are affected by scene state and headless scheduling; they do not establish an optimization or meet a sustained performance target. Production boot interaction was 47.2 seconds in this test context, versus 5.6 seconds for the diagnostic build in the already warmed process. This single run is not a reliable cold-start benchmark. Candidate screenshots are `docs/screenshots/navigation-objective.png`, `navigation-route.png`, and `navigation-map.png`; they show the current candidate only.

The branch has not been merged, tagged, published, or approved for release. Human review of destination clarity, map legibility, accessibility behavior and target-hardware performance remains outstanding. The public Play Online link still serves v1.0.0.

## Final v1.1.0 release candidate verification (2026-12-01)

The full Godot 4.7.2 validation suite was rerun on the candidate and passed **538 gameplay assertions**, plus editor import and headless runtime validation. All five chapters loaded in the native integration fixtures; objective state, route metadata, locked-door prerequisites, settings persistence and ending eligibility passed their focused checks. Multi-scene headless fixtures report non-fatal Godot RID/ObjectDB teardown warnings after successful assertions. The Windows host continues to log a root certificate-store warning.

Fresh single-threaded WebAssembly/WebGL 2 Compatibility production and diagnostic exports were generated after baking 307 navigation polygons. Local HTTP/Chromium **158.0.8127.37** passed **44 scenarios**. This run explicitly checked J progressive hint disclosure, H route visibility, M map open/close/resume, production diagnostic-hook absence, keyboard and mouse controls, inventory, documents, keypad, saves/reload, enemy navigation, hiding, ghost manifestation, audio after input, death/restart, physical exit, all five chapter intros and four ending presentations. No critical browser/engine console errors or failed resource responses occurred. Automation fixtures set some actor or campaign states; this is not a continuous human full-campaign playthrough.

The short, uncontrolled headless route comparison measured **20.8 FPS with the route visible and 20.8 FPS hidden** over 1.2-second samples. Stable 30 FPS has not been demonstrated. Boot timing is not a cold-start benchmark. The map remains a schematic based on authored room and door metadata.

A Windows Desktop x86_64 export preset was added and used with the matching Godot 4.7.2 release template. The release executable was smoke-started for 120 frames with exit 0. The ZIP package is **39,826,480 bytes**, SHA-256 `36A7EAACCCBA834CB6413A6DB897E1D1CB8F8CB5A00280EE2DCB61A8531C2DCB`; the extracted executable SHA-256 matched the source export and also started for 120 frames. The package is local at `.tools/release/Midnight-Hospital-v1.1.0-win64.zip` and is not committed to the source repository. This smoke check is not a manual desktop playtest.

Narration remains subtitle-only. No cleared narration clips are included. A human full-campaign acceptance test, including route/map clarity and natural encounter pacing, is still required. This candidate remains unmerged and unpublished; CI checks will run after the latest candidate commit is pushed and its pull request is created.
