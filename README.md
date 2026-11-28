# Midnight Hospital

Some patients never left.

[![Stars](https://img.shields.io/github/stars/arjunselvakumar93/Midnight-Hospital?style=flat)](https://github.com/arjunselvakumar93/Midnight-Hospital/stargazers)
[![Forks](https://img.shields.io/github/forks/arjunselvakumar93/Midnight-Hospital?style=flat)](https://github.com/arjunselvakumar93/Midnight-Hospital/forks)
[![Version](https://img.shields.io/github/v/tag/arjunselvakumar93/Midnight-Hospital?label=checkpoint)](https://github.com/arjunselvakumar93/Midnight-Hospital/tags)

Phase 2 replaces the collision test room with an explorable abandoned hospital floor. The Phase 1 controller is preserved. This is an environment checkpoint, not yet the complete horror gameplay loop.

## Overview and story

Midnight Hospital is a single-player, offline, first-person psychological survival horror project. You wake in an abandoned hospital at midnight with no memory of arriving. The planned story follows patient records and evidence of Project Midnight, an illegal neurological experiment, while the player seeks an escape from a creature known as The Patient.

**Current status:** Phases 1 and 2 are implemented. The explorable floor and doors work; inventory, puzzles, enemies and the story-driven escape loop are planned. Phase 3 has not started. Full manual playtesting and performance benchmarking remain pending. The initial gameplay target is 10-15 minutes; the eventual 45-60 minute game is a roadmap goal, not current playable content.

**Technology:** Godot 4.7.2, GDScript, Compatibility/OpenGL rendering, original procedural geometry and PBR materials. Source targets Windows and macOS; only Windows validation has been performed. No paid services or runtime network dependencies are required.

## Implemented features

- Responsive first-person movement, sprint stamina, crouching and configurable camera/head bob.
- Battery-powered flashlight with dynamic shadows.
- An interconnected hospital floor: reception, three patient rooms, nurse station, security office and utility storage.
- Hinged doors with contextual prompts, locked entrances and obstruction-safe motion.
- Procedural hospital furniture and textured materials, environmental clues, fog, dust and emergency lighting.
- Pause/restart, fullscreen and persistent comfort/control settings.

## Screenshots

Actual in-engine captures from the Phase 2 graphical validation harness; these are development views, not a completed gameplay campaign.

![Reception and ward entrance](docs/screenshots/reception.png)
![Patient ward corridor](docs/screenshots/corridor.png)
![Patient room](docs/screenshots/patient-room.png)

## Development roadmap and workflow

| Phase | Scope | Status |
| --- | --- | --- |
| 1 | First-person movement, flashlight and foundation | Implemented |
| 2 | Hospital environment, props, lighting and doors | Implemented; manual acceptance pending |
| 3 | Inventory, documents and puzzles | Planned |
| 4 | The Patient enemy AI and hiding | Planned |
| 5 | Horror direction and spatial audio | Planned |
| 6 | Complete playable MVP, saves and escape/death flow | Planned |
| 7 | Additional departments, story and endings | Planned |

See [ROADMAP.md](ROADMAP.md) for detailed progress and [VALIDATION.md](VALIDATION.md) for evidence. Keep `main` stable; develop later phases in dedicated feature branches, open pull requests and wait for manual gameplay approval before merging. Use conventional commits and run relevant validation. `v0.2.0` identifies a development checkpoint, not a production release.

## Launch and controls

1. Install the standard edition of **Godot 4.7.2**, the version used for validation; .NET is not required.
2. Clone this repository and open the project folder:

   ```sh
   git clone https://github.com/arjunselvakumar93/Midnight-Hospital.git
   cd Midnight-Hospital
   ```

3. Import `project.godot` in Godot and press **F5**. Click **Enter / Resume**.
| Control | Action |
| --- | --- |
| WASD / mouse | Move / look |
| Shift | Sprint |
| Ctrl | Crouch |
| F | Toggle flashlight |
| E | Open/close a nearby door |
| Escape | Pause and release mouse |
| Tab | Reserved for planned inventory |
 Restart exploration restores spawn, stamina, battery and door positions. Tab remains reserved for the future inventory.

The pause menu includes mouse sensitivity, head bob, reduced flashing and fullscreen. Sensitivity, head bob and reduced flashing persist in `user://settings.cfg`. Reduced flashing defaults ON. Turning it off enables one slowly fading fluorescent fault every 19 seconds and the pre-existing low-battery flashlight effect. Fullscreen is session-only. Pausing freezes the controller, doors, dust and fluorescent modulation.

## Floor layout

The 18 x 38 metre enclosed floor has an 8 metre deep reception to the south and a 4 metre wide corridor running north to the locked emergency exit. Each exploration doorway is 1.5 metres wide. Main entrance and emergency exit remain locked; all six side rooms can be explored without keys.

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

No enemies, combat, jumpscares, inventory, pickups, reading UI, audio, puzzles or escape completion are added. Computers, records, supplies, key rack and fuse panel are environmental props. No navmesh is baked yet; the wide corridor and tested room approaches leave space for future navigation. Collisions are simple boxes; small decorative rods, curtains and papers do not collide. Room lights are unshadowed for cost control; the flashlight casts dynamic shadows. Art is original procedural modular geometry and textures, not a final photoreal asset pass. The Compatibility renderer uses regular fog, with no volumetric fog/SSAO dependency. No 1080p frame-rate or macOS performance claim is made; hardware benchmarking and a longer human playthrough remain pending.

Recommended next phase, after user acceptance: Phase 3 inventory, readable records, keys and environmental progression puzzles. Do not start it automatically.


## Licensing

No open-source license has been granted. No third-party attribution notices have been removed. See the asset provenance above.
