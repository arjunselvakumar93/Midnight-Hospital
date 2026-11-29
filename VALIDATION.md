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
