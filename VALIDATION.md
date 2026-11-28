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
