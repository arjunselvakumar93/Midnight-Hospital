# Midnight Hospital

Some patients never left.

[![Play Online](https://img.shields.io/badge/Play_Online-Midnight_Hospital-294d42?style=for-the-badge)](https://arjunselvakumar93.github.io/Midnight-Hospital/)

**[Play Midnight Hospital in your browser](https://arjunselvakumar93.github.io/Midnight-Hospital/)** — Desktop keyboard and mouse required. Cold launch can take a minute or more while graphics compile.

[![Stars](https://img.shields.io/github/stars/arjunselvakumar93/Midnight-Hospital?style=flat)](https://github.com/arjunselvakumar93/Midnight-Hospital/stargazers)
[![Forks](https://img.shields.io/github/forks/arjunselvakumar93/Midnight-Hospital?style=flat)](https://github.com/arjunselvakumar93/Midnight-Hospital/forks)
[![Version](https://img.shields.io/github/v/tag/arjunselvakumar93/Midnight-Hospital?label=checkpoint)](https://github.com/arjunselvakumar93/Midnight-Hospital/tags)

Phases 3 and 4 are approved and merged into main: exploration, inventory, records, puzzles and escape are connected with a roaming enemy and stealth. Milestones v0.3.0 and v0.4.0 preserve their validated commits. The playable browser version is deployed through GitHub Actions and verified on GitHub Pages.

## Overview and story

Midnight Hospital is a single-player, offline, first-person psychological survival horror project. You wake in an abandoned hospital at midnight with no memory of arriving. The planned story follows patient records and evidence of Project Midnight, an illegal neurological experiment, while the player seeks an escape from a creature known as The Patient.

**Current status:** Phases 1-4 are implemented and merged after the user approved manual gameplay review. Inventory, eight readable records, puzzles, consumables, escape/death, The Patient and hiding are connected. Browser manual review, macOS and performance benchmarking remain pending. The initial gameplay target is 10-15 minutes; the eventual 45-60 minute game is a roadmap goal, not current playable content.

**Technology:** Godot 4.7.2, GDScript, Compatibility/OpenGL rendering, original procedural geometry and PBR materials. Desktop source targets Windows and macOS. Native validation has been performed on Windows; the web branch also has real headless Chrome testing. macOS remains untested. No paid services or runtime network dependencies are required.

## Implemented features

- Responsive first-person movement, sprint stamina, crouching and configurable camera/head bob.
- Battery-powered flashlight with dynamic shadows.
- An interconnected hospital floor: reception, three patient rooms, nurse station, security office and utility storage.
- Hinged doors with contextual prompts, locked entrances and obstruction-safe motion.
- Procedural hospital furniture and textured materials, environmental clues, fog, dust and emergency lighting.
- Pause/restart, fullscreen and persistent comfort/control settings.
- Session inventory, eight original readable records, animated containers, consumables and logical keypad/fuse/card progression.
- A navigation-driven humanoid enemy with gradual vision, noise investigation, bounded searching, attacks and six hiding opportunities.

## Screenshots

Actual production browser gameplay captured from the verified public release.

![Browser gameplay on GitHub Pages](docs/screenshots/browser-gameplay.png)

Actual in-engine captures from the Phase 2 graphical validation harness; these are development views, not a completed gameplay campaign.

![Reception and ward entrance](docs/screenshots/reception.png)
![Patient ward corridor](docs/screenshots/corridor.png)
![Patient room](docs/screenshots/patient-room.png)

## Development roadmap and workflow

| Phase | Scope | Status |
| --- | --- | --- |
| 1 | First-person movement, flashlight and foundation | Implemented |
| 2 | Hospital environment, props, lighting and doors | Implemented; manual acceptance pending |
| 3 | Inventory, documents and puzzles | Approved and merged; v0.3.0 |
| 4 | The Patient enemy AI and hiding | Approved and merged; v0.4.0 |
| 5 | Horror direction and spatial audio | Implemented; release review |
| 6 | Complete playable MVP, saves and escape/death flow | Implemented; release review |
| 6.1 | Rendering and spatial-audio optimization | Validating for publication |
| 7 | Additional departments, story and endings | Planned |

See [ROADMAP.md](ROADMAP.md) for detailed progress and [VALIDATION.md](VALIDATION.md) for evidence. Keep `main` stable; develop later phases in dedicated feature branches, open pull requests and wait for manual gameplay approval before merging. Use conventional commits and run relevant validation. `v0.2.0` identifies a development checkpoint, not a production release.

## Launch and controls

1. Install the standard edition of **Godot 4.7.2**, the version used for validation; .NET is not required.
2. Clone this repository and open the project folder:

   ```sh
   git clone https://github.com/arjunselvakumar93/Midnight-Hospital.git
   cd Midnight-Hospital
   git switch main
   ```

3. Import `project.godot` in Godot and press **F5**. Click **Enter / Resume**.

| Control | Action |
| --- | --- |
| WASD / mouse | Move / look |
| Shift | Sprint |
| Ctrl | Crouch |
| F | Toggle flashlight |
| E | Interact, collect, read, operate panels/doors, enter or leave hiding |
| Escape | Pause and release mouse |
| Tab | Open/close inventory; select items to use or read |
 Restart exploration restores spawn, stamina, battery and door positions. Restart also resets collected items, locks, power and health.

The pause menu includes mouse sensitivity, head bob, reduced flashing and fullscreen. Sensitivity, head bob and reduced flashing persist in `user://settings.cfg`. Reduced flashing defaults ON. Turning it off enables one slowly fading fluorescent fault every 19 seconds and the pre-existing low-battery flashlight effect. Fullscreen is session-only. Pausing freezes the controller, doors, dust and fluorescent modulation.

## Floor layout

The 18 x 38 metre enclosed floor has an 8 metre deep reception to the south and a 4 metre wide corridor running north to the locked emergency exit. Each exploration doorway is 1.5 metres wide. The main entrance stays sealed. Security requires the reception spare key; room 103 requires a clued keypad code. The north exit requires restored power and a director card.

| Along the corridor, south to north | West | East |
| --- | --- | --- |
| Front rooms | Security office | Nurse station |
| Middle rooms | Patient 101 | Utility and storage |
| Rear rooms | Patient 102 | Patient 103 |

Reception contains a computer, admissions counter, waiting chairs, directory, scattered records and a stopped midnight clock. The corridor contains protective wall rails, numbered signs, wheelchair, trolley, damaged ceiling panels, damp patches and illuminated exit signage. Patient rooms contain beds, mattresses, pillows, cabinets, IV stands, curtains, monitors and dark window panels; 102 has disturbed seating and 103 has two beds. Security contains CCTV monitors, filing cabinet, key rack, notice board and equipment rack. Nursing has counters, records, medical cabinets and supplies. Utility includes stocked shelving, mop/bucket, trolley and a future emergency-power panel. Project Midnight notices suggest an abrupt evacuation.

## Authoring and files

- `scenes/main.tscn` instances the hospital, visible directly in the editor.
- `scenes/hospital.tscn` is the saved, editable floor with Architecture, Furniture, InteractiveDoors, Lighting, WorldEnvironment, dust and PlayerSpawn nodes.
- `scenes/door.tscn` is the reusable hinge/slab/collision component. Exported fields include display name, lock state/reason, width metadata and swing angle. Door geometry is authored at 1.5 metres; rebuild geometry if changing width. `set_locked()` provides future key/card integration.
- `scripts/main.gd` owns UI/composition, settings and pause. `scripts/player.gd` remains the Phase 1 controller.
- `scripts/interaction.gd` performs an occluded 2.6 metre physics ray and contextual prompts. `scripts/door.gd` rotates on physics frames, testing the proposed slab against the player capsule so it stops rather than closing into the player.
- `scripts/environment.gd` is the authoring layout builder; `scripts/props.gd` contains reusable furniture/geometry helpers; `scripts/materials.gd` creates shared deterministic albedo, roughness and subtle normal textures. Saved binary materials are in `materials/`.
- `scripts/atmosphere.gd` controls the isolated fluorescent fault.

All geometry, textures and signage are original procedural project content. There are no downloaded assets, third-party asset licenses, external dependencies or paid services. Glass is opaque reflective dark glazing for this indoor checkpoint; there is no exterior environment.

To regenerate the floor, run the following command **before** editing the baked scene. Regeneration overwrites `scenes/hospital.tscn`, `scenes/door.tscn` and `materials/*.res`, including manual changes there. Edit the baked scene directly for ordinary level work; change the builders only when regeneration is intended.

```text
Godot --headless --path . --script tools/bake_hospital.gd
```

Use the actual Godot executable path in place of `Godot` if it is not on PATH. Windows PowerShell launching the GUI executable must use `Start-Process -Wait` when chaining validation commands, otherwise a later process can read a scene while the bake is still writing it.

## Validation

```text
Godot --headless --path . --editor --quit
Godot --headless --path . --quit-after 120
Godot --headless --path . --script tests/phase2_smoke.gd
Godot --path . --script tests/capture_views.gd
```

Godot **4.7.2.stable.official.ed1daf0bf** was located through its running process in the user's temporary extracted installation. Baseline import succeeded. Final validation results and environmental diagnostics are recorded in `VALIDATION.md`. The automated test covers actual movement input, sprint/stamina, crouch/stand, battery/pause, E input/raycast prompts, spawn clearance, room capsule routes, closed/open doors, locked exits, boundaries, obstruction-safe closing and restart. The graphical capture harness launches the renderer and records views in `validation/`; those views were visually inspected. This is automated gameplay/visual validation, not a full hands-on human playthrough.

## Manual acceptance checklist

1. Launch F5 and confirm the menu fits. Enter, look around, walk/sprint, crouch, toggle the flashlight, pause/resume and restart.
2. Enter security, nurse station, 101, storage, 102 and 103. Open/close each door from both sides. Stand in a closing doorway, move away and confirm closing resumes. Rapidly reverse a moving door.
3. Confirm main entrance and emergency exit show locked messages. Look away and walk beyond interaction range; prompts should disappear. Confirm a wall blocks interaction.
4. Circle beds, chairs, desks and shelving. Walk the perimeter and test corners without escaping the floor. Crouch beside furniture; verify standing is blocked only when overhead clearance requires it.
5. Inspect the directory, midnight clock, Project Midnight notice, windows, ceiling damage and exit lighting. Test flashlight illumination/shadows in every room.
6. Toggle reduced flashing and head bob. Restart the app to confirm persistence. Check fullscreen and your preferred resolution/display scaling.

## Limitations and next phase

The approved public deployment stops at Phase 4. The separate Phase 5/6 candidates add horror direction, spatial audio and checkpoints; campaign expansion remains outside this work. The original modular character uses articulated procedural parts rather than a production skeletal rig. Item icons are original typographic inventory glyphs. The public Phase 4 build resets session state on restart. The Phase 6 candidate adds validated checkpoints and persistent preferences; browser storage policies can still erase or deny saves. Doors use simple collision volumes. Original procedural art remains a development art pass. macOS and sustained performance testing remain pending. Measured candidate rendering observations are recorded in VALIDATION.md; they are not consumer-hardware guarantees.

## Puzzle route and acceptance testing

- Inspect the sealed main entrance. Read the reception evacuation notice and open the admissions drawer; interact again to take the security key.
- Unlock security and read the incident/restricted records. Patient 101 holds the transfer-time clue; room 103's keypad is beside its corridor doorway.
- Read the confidential report to release the director card in 103. On the combined branch this also introduces The Patient; break sight lines and hide before continuing. Eight records can be collected and reopened through Tab. Battery replacement and medical kits are used from inventory only when needed; quest items cannot be discarded.
- Open the utility spare-fuse cabinet, take the fuse and operate the panel to install it. Operate again to energize the emergency bus, then use the card switch beside the north exit. Open the door and walk into the vestibule to finish.

<details>
<summary>Puzzle solution for acceptance testing (spoilers)</summary>

Admission record transfer time **03:17** supplies keypad **0317**. The director card is on a small table in 103. Utility's spare-fuse cabinet is near the room's southern end; the emergency panel is on the north wall. Neither keys nor the director card are consumed. Installing the fuse consumes it once, while preserving the installed-state flag.

</details>

Additional validation: `Godot --headless --path . --script tests/phase3_progression.gd` exercises 74 checks. `tests/phase2_smoke.gd` retains 55 controller/geometry checks, with prerequisite locks explicitly satisfied by its setup. `tests/capture_gameplay.gd` records real rendered UI views in the ignored validation directory. It is a capture harness, not a recorded human playthrough.

The new `scripts/gameplay/` modules separate catalog, inventory, world interactables, session/puzzles, modal UI and short original procedural feedback tones. Session-owned props extend the saved hospital without rebaking its art. Drawers/cabinets open smoothly before their contents can be taken. Modals pause simulation and release the mouse; Tab/Esc returns to play. The eight records, supplies, keypad and power/exit panels have visible world geometry.

Manual acceptance still requires a complete clue-driven walkthrough, inventory/keypad keyboard and pointer operation, restart/menu transitions, comfort settings and battery/healing balance. Phase 4 adds navigation and stealth on a branch based on the validated Phase 3 checkpoint.

## The Patient and stealth

The enemy starts dormant. Recovering the classified room 103 report introduces its silhouette and a distant original sound, with a brief grace period. Reading the report is required before taking the sealed director card, so the escape route cannot skip the introduction.

- `scripts/enemy/patient.gd` uses Dormant, Idle, Patrol, Suspicious, Investigate, Chase, Search, Attack and Return states. Patrol destinations vary, and bounded searches eventually yield to patrol rather than camping a puzzle indefinitely.
- `hospital_navigation.gd` bakes static collision once at startup, including clearance around open door leaves. It waits for actual map registration. The agent requests unlocked doors, waits for full opening and abandons persistently blocked routes. Locked doors and walls still block its CharacterBody3D; recovery never teleports it.
- Vision samples at roughly 8 Hz, with field of view, range, occlusion, posture, movement, flashlight and a light-distance estimate from active hospital lamps. This is a gameplay illumination approximation, not pixel-level visibility. Detection builds over time; memory only stores observed positions and noise origins.
- `noise.gd` carries positions, loudness and source. Footsteps, doors, hiding doors and electrical controls emit events. Walls muffle hearing. The enemy ignores sounds from its own door actions.
- `patient_model.gd` coordinates gait with actual movement and adds turning, idle/search head movement and an attack reach. All model geometry and PCM feedback are original procedural content; the character remains development art.
- `hiding.gd` and `hiding_spot.gd` provide four lockers plus under-bed spaces in 101 and 103. E enters/exits with a short transition, disables movement, restricts looking and turns off the torch. Inventory requires leaving hiding. A directly witnessed entry can be investigated and exposed; unseen hidden players are not automatically located. Exits are checked for capsule clearance.

| Parameter | Default |
| --- | --- |
| Patrol / chase speed | 1.35 / 4.2 m/s; player sprint is 5.6 m/s |
| Vision / field of view | 13 m (+3 m when flashlight is on) / 110 degrees |
| Footstep hearing intensity | Crouch 1.8, walk 5.5, sprint 12; obstruction multiplies range by 0.45 |
| Search / introduction grace | 9 s / 3.5 s |
| Attack distance / damage / cooldown | 1.35 m / 32 health / 2.6 s |
| Player damage recovery / medical kit | 1.1 s / 45 health, capped at 100 |

Enemy properties are exported for tuning. Use `Godot --path . -- --enemy-debug` for optional state, detection and memory HUD information. It is off during ordinary play. No external AI or network service is used by the enemy.

## Combined branch checks

```text
Godot --headless --path . --editor --quit
Godot --headless --path . --quit-after 120
Godot --headless --path . --script tests/phase2_smoke.gd
Godot --headless --path . --script tests/phase3_progression.gd
Godot --headless --path . --script tests/phase4_stealth.gd
Godot --path . --script tests/capture_gameplay.gd
Godot --path . --script tests/capture_stealth.gd
```

The stealth fixture tests sight/hearing, physical navigation into every accessible room, pursuit/search, crouch detection, witnessed hiding, attacks/cooldowns, blocked doors, healing, death/reset and exit completion with an active enemy. It accelerates patrol speed for route testing and sets up isolated scenarios; it is not a full natural playthrough. See VALIDATION.md for final counts.

Human acceptance must still cover: follow clues without a walkthrough; use actual Tab/Esc and mouse/keyboard keypad input; open doors from both sides under pursuit; hide in every locker and both beds unseen and while witnessed; restore power during patrol; survive a full escape; die and restart; test return-to-menu and comfort settings. Confirm readability, animation feel, audio levels and fairness at normal speeds. macOS, prolonged stability and 1080p hardware benchmarking remain unverified. Automated exported browser scenarios are recorded below. Runtime navigation baking can add startup cost, and single-enemy dynamic door navigation is heuristic rather than a general crowds system.

PR #1 and PR #2 were merged into main with regular merge commits after explicit manual gameplay approval. Future feature work still requires separate branches and review. Phase 5 and Phase 6 are separate unmerged candidates; the public deployment remains unchanged.

## Browser build and deployment

The browser release includes the real Godot WebAssembly/WebGL 2.0 export, a branded loading/controls page, mouse/focus pause handling, fullscreen and a browser-safe **C crouch** alias. Ctrl remains available, but Ctrl+W is a browser-reserved shortcut; use C on the web. Audio starts after interaction. Quit returns to the launcher instead of terminating the browser engine.

**Published:** [Play Online](https://arjunselvakumar93.github.io/Midnight-Hospital/). PR #3 was merged after explicit publication approval and successful validation. GitHub Pages uses the GitHub Actions deployment source.

The production `Web` preset uses the existing Compatibility renderer, single-threaded templates, no GDExtension or service worker, and no cross-origin-isolation requirement. Regular environment fog and atmospheric lamps are retained; the flashlight keeps shadows with a 2048-pixel web atlas. There is no volumetric fog/SSAO dependency. Navigation is baked once from actual collision geometry before export and loaded as a resource in the browser. Screenshots, test sources and local tools are excluded from the game pack. Desktop navigation and graphics remain unchanged.

Use the standard Godot **4.7.2** editor and install its matching export templates (Editor > Manage Export Templates). The workflow downloads official release assets and verifies their SHA-256 digests. `export_presets.cfg` contains no credentials; generated builds remain ignored under `build/`.

From the branch you want to test, create `build/web` and `build/web-test` directories, then run (replace `Godot` with the installed executable):

```text
node tools/validate_project.cjs Godot
Godot --headless --path . --script tools/bake_web_navigation.gd
Godot --headless --path . --export-release Web build/web/index.html
Godot --headless --path . --export-debug "Web Test" build/web-test/index.html
node tools/serve_web.cjs build/web 8060
```

Open `http://127.0.0.1:8060/Midnight-Hospital/` over HTTP, not `file://`. Click to Play, then New Game / Continue (or Resume for a paused run) in the candidate game. Escape releases the mouse; leaving the tab pauses active gameplay. Fullscreen is available from the launcher or the in-game browser toolbar. A keyboard and mouse are required; touch-only play is not supported.

For reproducible Chromium scenarios:

```text
npm install --prefix .tools/browser --no-audit --no-fund playwright-core@1.65.1
node .tools/browser/node_modules/playwright-core/cli.js install chromium
node tools/web_smoke.cjs build/web build/web-test
```

Windows uses installed Chrome by default; set `CHROME_PATH` to choose another Chromium executable. Linux/macOS use full Playwright Chromium rather than the reduced headless shell. Linux CI installs browser dependencies with `install --with-deps chromium`. The diagnostic `Web Test` preset adds opt-in state inspection and actor positioning so the harness can exercise real keyboard/mouse input, physics, UI, puzzles and AI. The production preset never exposes those controls, and only `build/web` is uploaded as the Pages game. This is automated scenario testing, not a natural human walkthrough or an FPS benchmark. Reports/captures are stored under ignored `.tools/web-reports/`.

`.github/workflows/web-deploy.yml` validates native gameplay, exports both presets, runs browser scenarios, retains test reports and uploads the production Pages artifact. It runs on main/web-branch pushes and PRs, and supports manual dispatch. Deployment needs the successful build and is restricted to main push/manual events; feature branches and PRs cannot deploy. The deployment job alone receives `pages: write` and `id-token: write`. GitHub Pages is configured with **GitHub Actions** as its source. Future publication still requires successful validation and approval.

Single-threaded audio uses Godot stream playback to preserve the original generated PCM/spatial cues, with potential extra latency. Browser storage/fullscreen policies can vary. The first local release startup took about 60-76 seconds; a later diagnostic startup in the same Chrome process took about 4 seconds. The uncompressed game bundle is roughly 41 MiB. These are specific local observations, not network/CDN or consumer hardware guarantees. A measured public cold start took 69.83 seconds; these timings vary. Manual sound quality, sustained performance and Firefox/Safari still need review. The public production build was verified in Chrome 158.0.8127.37 with launcher, resources, startup, keyboard inventory/pause, mouse capture and audio running; no critical console errors or missing resources were observed.

Startup profiling isolated shader compilation/link-status waits, not procedural construction or navigation, as the cold-start bottleneck on the tested Intel/ANGLE driver. A web-only four-light-per-object limit reduced a paired fresh-process click-to-first-frame sample from 47.46 s to 38.70 s; desktop lighting remains unchanged. This is a single-machine comparison, not an FPS/CDN guarantee. Some overlapping light contributions differ on web. See VALIDATION.md and `node tools/profile_startup.cjs --label profile` for reproducible timing stages; `--url` profiles an HTTP deployment and `--software` selects a software-rendered test.

References: [Godot Web export](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html), [custom HTML shell](https://docs.godotengine.org/en/stable/tutorials/platform/web/customizing_html5_shell.html), [GitHub Pages workflows](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages).

## Licensing

No open-source license has been granted. No third-party attribution notices have been removed. See the asset provenance above.

## Phase 5 development candidate

`feature/phase-5-horror-audio` adds a seeded twelve-event horror director, independently mixed spatial ambience/player/enemy/UI audio, gradual tension, restrained lighting events, original procedural props and a more articulated Patient. One-time state and major-event cooldowns reset on a new run. Scare presentation cannot damage the player, change puzzle flags or feed enemy hearing. Audio settings are available from the menu and persist with the existing settings.

This candidate is **not the published game**. The Play Online link remains the approved Phase 4 deployment until manual review and merge. Phase 6 follows on a separate stacked branch. See [asset provenance](docs/ASSETS.md); whispers/PA are synthesized textures with captions, not recorded speech. A human mix, animation and scare-pacing review is still required.

## Phase 6 combined development candidate

`feature/phase-6-playable-mvp` is stacked on validated Phase 5. It adds a responsive menu (New Game, Continue, Settings, Controls, Credits and platform-appropriate Quit), a concise skippable opening, Story/Normal/Nightmare profiles, checkpoint recovery, minimal HUD, contextual hints and statistical death/escape screens. The Player retains movement/flashlight ownership; session progression and enemy hearing rules remain separate from presentation.

Checkpoints record health, battery, location, inventory/consumed world items, records, doors, puzzle flags, power, difficulty, enemy memory and one-time horror state. Native snapshots use verified temporary files and backups; Web uses versioned local-storage records. Invalid data cannot partially alter a session. Continue restores combat into Search/Idle with a short grace period. Settings include six audio buses, sensitivity/invert-Y, brightness, quality, bob, reduced shake/flashing, subtitles and reduced scares.

| Preset | 3D resolution scale | Shadows |
| --- | ---: | --- |
| Low | 65% | Disabled for performance |
| Medium | 85% | Flashlight |
| High | 100% | Original room lights and flashlight |

Web defaults to Medium and desktop to High unless a preference is saved. All retain Compatibility rendering, regular fog, textures/material detail and the original Web light limit. Static furniture batches retain original meshes, texture coordinates and collision bodies; moving/interactive pieces remain independent.

The 10-15 minute first-play target requires human timing; no playthrough length or universal FPS/startup promise is made. **[Test the combined candidate](docs/PLAYTEST.md)** locally before approving either PR. The live badge above still opens the approved Phase 4 release. Neither candidate is merged, tagged or published.

![Phase 6 candidate menu, rendered in Chrome at 960x540](docs/screenshots/phase6-menu.png)

Candidate screenshot from the actual browser build; the public Play Online link still opens Phase 4.

## Phase 6.1 performance checkpoint

Closed opaque room doors now cull furniture presentation while leaving physics, navigation and interactions active. Opening a door reveals its furniture immediately. Shared authored textures carry mipmaps (alpha-tested stain albedo retains its original mask). Spatial audio spreads occlusion queries across frames and pauses inaudible ambience. Low removes fine normal-map detail and shadows; Medium retains surface detail; High retains full resolution and the larger shadow atlas. HUD and menus remain at display resolution. The launcher supports selecting a preset before loading and retains it where browser storage permits.

Reception submissions measured 1,265 to 871 draw calls, about 31% fewer. This is **not a 31% FPS gain**. Cold shader preparation and steady gameplay performance are separate limitations. See VALIDATION.md for actual visible-browser timings and test conditions. The 30 FPS and sub-20-second cold-start targets are not guarantees.
