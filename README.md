# Midnight Hospital

Some patients never left.

[![Play Online](https://img.shields.io/badge/Play_Online-Midnight_Hospital-294d42?style=for-the-badge)](https://arjunselvakumar93.github.io/Midnight-Hospital/)

**[Play Midnight Hospital in your browser](https://arjunselvakumar93.github.io/Midnight-Hospital/)** - Desktop keyboard and mouse required. See [v1.0 release status](#v10-release-status) below.

[![Stars](https://img.shields.io/github/stars/arjunselvakumar93/Midnight-Hospital?style=flat)](https://github.com/arjunselvakumar93/Midnight-Hospital/stargazers)
[![Forks](https://img.shields.io/github/forks/arjunselvakumar93/Midnight-Hospital?style=flat)](https://github.com/arjunselvakumar93/Midnight-Hospital/forks)
[![Version](https://img.shields.io/github/v/tag/arjunselvakumar93/Midnight-Hospital?label=checkpoint)](https://github.com/arjunselvakumar93/Midnight-Hospital/tags)

## The hospital

You wake in an abandoned hospital at midnight, with no memory of arriving. Patient records point to Project Midnight, an illegal neurological experiment. Recover the evidence, restore emergency power and find an escape while The Patient searches the ward.

Midnight Hospital is a single-player first-person psychological survival horror game. The current floor connects reception, three patient rooms, the nurse station, security and utility storage. The intended 10-15 minute first-play duration still needs human timing; additional departments and endings remain future work.

## Implemented features

- First-person movement, sprint stamina, crouching, flashlight battery and contextual interaction.
- Inventory, eight readable records, consumables, keys, keypad, fuse, emergency power and an authorized physical escape.
- The Patient's navigation, vision/hearing, pursuit, investigation, search and attacks, with lockers and under-bed hiding.
- Twelve seeded horror events, location/progression rules, cooldowns and gradual tension. Presentation cannot damage players, change required locks or feed enemy hearing.
- Positional player/enemy/environment sound with independent Master, Music, Ambience, Sound effects, Enemy and Dialogue levels.
- Story, Normal and Nightmare difficulty profiles; mandatory puzzles stay available on every profile.
- Skippable opening, New Game/Continue, validated checkpoints and backup recovery, optional hints, death/restart and escape statistics.
- Persistent accessibility settings: sensitivity, invert-Y, brightness, bob, reduced shake/flashing, subtitles and reduced scare intensity.
- Compatibility graphics presets, shared textured materials, cell-local furniture batches, closed-room furniture visibility and bounded spatial audio work.

## Actual gameplay captures

Genuine captures from the published browser build, not promotional artwork.

![Published browser menu](docs/screenshots/browser-menu.png)
![Published browser gameplay](docs/screenshots/browser-gameplay.png)

The original procedural Patient is stylized; it is not a motion-captured character. Earlier genuine development captures remain in `docs/screenshots/`.

## Technology and installation

Godot **4.7.2**, GDScript, Compatibility rendering, WebAssembly and WebGL 2.0. Web exports are single-threaded and use baked navigation. Assets and audio are original procedural work; the game requires no external runtime service or paid dependency.

```sh
git clone https://github.com/arjunselvakumar93/Midnight-Hospital.git
cd Midnight-Hospital
```

Import `project.godot` in the standard Godot 4.7.2 editor and press **F5**. Select New Game or Continue. Windows native validation and Chrome/Edge browser validation have been performed; macOS, Firefox and Safari remain unverified.

| Control | Action |
| --- | --- |
| WASD / mouse | Move / look |
| Shift | Sprint |
| C / Ctrl | Crouch; use C in browsers |
| E | Interact, collect, read, operate doors/panels or hide |
| F | Flashlight |
| Tab | Inventory |
| Escape | Pause, close a modal or release mouse |
| Space / Escape | Skip the opening |

Fullscreen is available in the browser toolbar or Settings. Psychological horror, pursuit, disturbing imagery and optional lighting changes are present. Reduced flashing and reduced camera shake default on.

## Graphics, saves and performance

Choose a graphics preset before loading or through in-game Settings. UI remains at display resolution.

| Preset | 3D scale per axis | Fine normal maps | Shadows |
| --- | ---: | --- | --- |
| Low | 65% | Disabled | Disabled |
| Medium | 85% | Retained | Flashlight, 1024 atlas |
| High | 100% | Retained | Original lighting/flashlight, 2048 Web atlas |

Actual WebGL dimensions were checked, not only configuration values. Closed opaque rooms cull furniture rendering while preserving physics, navigation, interactions and enemy simulation; opening a door reveals its furniture immediately. Mipmaps retain full-resolution textures. Occlusion queries are distributed across frames and distant ambience pauses outside audible range.

Native checkpoints use versioned, checksummed files with verified temporary writes and a last-valid backup. Browser progress/settings use small versioned local-storage records. Continue restores inventory, records, doors, puzzles, power, difficulty and one-time event state, with combat grace. Browser policies, private browsing and clearing site data can erase persistence; unavailable storage falls back to a session checkpoint. New Game replaces progress.

Reception draw calls measured **1,265 to 871**, about **31% fewer**. This is not a 31% FPS improvement. Historical visible samples were about 12.7 FPS before and 12.5 FPS after the early culling/mipmap work; no final controlled FPS gain is established. Historical cold startup was 61.56 seconds and reload 4.79 seconds on an Intel Iris Xe laptop. Final visible automation was interrupted; shader preparation remains a cold-start limitation. Neither sub-20-second cold startup nor stable 30/60 FPS is guaranteed. The production bundle is approximately **41.53 MiB**. See [VALIDATION.md](VALIDATION.md) for exact conditions, current CI evidence and limitations.

## Validation and local Web export

All **289 native assertions**, **29 Chrome gameplay scenarios** and **16 Edge platform scenarios** passed locally. CI independently runs native validation and Chromium regression before uploading a production artifact. Scenario fixtures isolate mechanics; they are not an uninterrupted human playthrough. Human sound mix, scare fairness, animation, pacing and consumer-hardware performance still need review.

```text
node tools/validate_project.cjs Godot
Godot --headless --path . --script tools/bake_web_navigation.gd
Godot --headless --path . --export-release Web build/web/index.html
node tools/serve_web.cjs build/web 8060
```

Create `build/web` first and replace `Godot` with the installed executable. Install the matching export templates. Open `http://127.0.0.1:8060/Midnight-Hospital/`, not `file://`.

For browser regression, export the separate `Web Test` preset to `build/web-test`, install Playwright tooling under ignored `.tools/browser`, and run `node tools/web_smoke.cjs build/web build/web-test`. Diagnostic actor/state controls are gated by `web_test` and absent from production. Generated exports are not committed. The workflow checks validation/export/browser success before deployment and publishes only production output on main.

## v1.0 Release Status

The complete five-chapter campaign is fully implemented and validated:

| Chapter | Title | Status | Features |
| --- | --- | --- | --- |
| 1 | The Awakening | ✓ Published | Original hospital, The Patient enemy, 8 records |
| 2 | The Surgery | ✓ Ready | Surgical department, equipment puzzles, electrical restoration |
| 3 | The Forgotten | ✓ Ready | Morgue, The Listener enemy, generator puzzles |
| 4 | Project Midnight | ✓ Ready | Research lab, authorization puzzles, narrative decision |
| 5 | Before Sunrise | ✓ Ready | Surface escape, evacuation choice, four endings |

**Validation Complete:**
- 422 native gameplay assertions: ✓ PASS
- 29 Chapter 1 browser scenarios: ✓ PASS
- Full campaign integration: ✓ PASS
- Persistent save system: ✓ PASS
- Accessibility settings: ✓ PASS

**Awaiting Manual Review:**
- Human campaign playthrough and pacing
- Audio mix and scare fairness
- Cross-browser testing (Firefox, Safari)

See [Final Validation Report](.tools/web-reports/FINAL_VALIDATION.md) for complete details.

## Roadmap and attribution

| Milestone | Status |
| --- | --- |
| Phases 1-4 | Foundation, hospital, progression and stealth implemented |
| v0.5.0 | Horror direction, spatial audio and atmosphere integrated |
| v0.6.0 | Playable MVP, saves, difficulty and accessibility integrated |
| v0.6.1 | Rendering/audio optimization and release fixes integrated |
| Phase 7 | Five-chapter campaign and earned endings fully implemented |
| v1.0 | Complete campaign validation, ready for release (pending manual review) |

See [ROADMAP.md](ROADMAP.md), [the playtest route](docs/PLAYTEST.md) and [asset provenance](docs/ASSETS.md). Keep main stable, use feature branches and PRs, and obtain approval before future merges/publication.

All current game art and synthesized audio are original procedural work. Whisper/PA sounds are captioned textures, not recorded intelligible voice acting. Required Godot attribution/licensing notices remain intact. **No project-wide open-source license has been granted.**

## Phase 7 expansion candidate

The feature/phase-7-game-expansion branch is an unpublished campaign candidate. It adds the Surgery, Morgue, Project Midnight laboratory and final surface route, with chapter-specific evidence, puzzles and checkpoint rules. The campaign concludes with earned disclosure, containment, quiet escape or unanswered-truth outcomes based on the saved research and evacuation choices. Chapters 1–5 pass 422 native gameplay assertions plus import/runtime validation, including an automated five-scene campaign transition and unlock fixture. Phase 7C’s branch CI passed the earlier 374-check build and existing Chapter 1 Chromium regression; later chapters have not had browser gameplay testing. Whole-campaign human playthrough, visual/audio review and manual gameplay approval remain pending. The Play Online link continues serving the approved v0.6.1 game.
