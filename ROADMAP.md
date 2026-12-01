# Development roadmap

- [x] Phase 1 implementation: first-person controller, collision, camera, sprint/stamina, crouch, battery spotlight, menu/settings.
- [x] Phase 1 user acceptance: user imported and launched the working project. Controller regression checked automatically during Phase 2. macOS remains untested.
- [x] Phase 2 implementation: interconnected reception and ward, three patient rooms, nurse station, security, storage, locked entrance/exit, editable saved scenes, shared textured materials, modular detailed furniture, environmental storytelling, atmospheric lighting/fog/dust and reusable interactive doors.
- [x] Phase 2 automated checks: engine import/runtime, movement regression, ray prompts and E, capsule room routes, door collision/opening/obstruction/recovery, spawn, perimeter rays and restart.
- [x] Phase 2 graphical launch and rendered-view inspection.
- [ ] Phase 2 user acceptance: full human walkthrough, door checks from both sides, preferred graphics/display settings and consumer-hardware performance. See README checklist.
- [x] Phase 3 implementation and automated validation: session inventory, eight records, containers, consumables, keys/card, keypad, fuse/power, contextual objectives and an enemy-free escape route. 74 progression checks plus 55 regression checks pass; UI renders inspected. User manual gameplay approval received; PR #1 merged with regular ancestry and tagged v0.3.0.
- [x] Phase 4 implementation: runtime navigation bake, physical room/door traversal, articulated original Patient model, FSM, vision/hearing and memory, chase/search/attacks, four lockers/two under-bed spaces, witnessed hiding, damage/death and full reset. Automated and graphical validation recorded in VALIDATION.md; user manual gameplay approval received; PR #2 retargeted to main, merged regularly and tagged v0.4.0.
- [x] Phase 5: horror director, spatial audio, tension and original atmosphere/Patient refinements accepted and merged through PR #4 with regular ancestry; milestone v0.5.0.
- [x] Phase 6: opening/menu, difficulty, validated checkpoints, accessibility, HUD/outcomes and hints accepted and merged through retargeted PR #5; milestone v0.6.0.
- [x] Phase 6.1: room-aware furniture culling, mipmaps, bounded audio work, quality selection/persistence fixes and actual render-dimension validation accepted and merged through retargeted PR #6; milestone v0.6.1. Integrated validation/deployment passed and the public game was verified.
- [x] Phase 7: five-chapter campaign with earned endings implemented and validated on `feature/phase-7-game-expansion`. All 422 gameplay assertions pass. Released as v1.0.0 and deployed to GitHub Pages.

Phases 3 and 4 are approved and merged into main. Both historical feature branches are preserved. All 182 checks were rerun on integrated main. Phases 5, 6 and 6.1 were subsequently approved and merged in order; source branches and ancestry are preserved.

- [x] Web implementation: tracked single-threaded export presets, branded launcher, browser focus/pointer handling, C crouch alias, stream audio override, reduced shadow atlas and pre-baked navigation.
- [x] Local browser scenarios: release boot/fullscreen and diagnostic controls, UI/puzzles, enemy/hiding, audio, death/restart and escape verified in Chrome. See VALIDATION.md for scope and limits.
- [x] Deployment workflow implemented with checksum-verified engine/templates, native/browser validation, artifact upload and main-only deployment gate.
- [x] GitHub Actions validation passed; web PR #3 reviewed and merged under explicit publication authorization.
- [x] Publication approved, PR merged, Pages source set to Actions, production deployed and public URL verified.
- [x] Prominent Play Online link/badge added after public deployment verification.
- [ ] Further ordinary-browser audio-quality, cold-start and sustained-performance review; Firefox/Safari and macOS coverage.

The v1.0.0 campaign is published on GitHub Pages. The v0.6.1 checkpoint had 289 native assertions; Chrome had 29 regression scenarios and Edge had 16 platform scenarios. Draw calls fell about 31% in the measured reception view, but no final controlled FPS gain is established. Cold shader preparation, sustained performance, human mix/pacing and unavailable-platform review remain open.

## Phase 7 expansion branch

- [x] 7A architecture: single active scene, campaign registry/loading overlay, Chapter 1 inherited scene, independent versioned campaign slot, explicit non-destructive legacy import, unlocked chapter menu and chapter statistics. Focused native coverage recorded in VALIDATION.md.
- [x] 7B Surgery: independently loadable surgical department, chapter-specific materials/furnishings/lighting, scoped ambience and hiding points, four authored horror events, surgical access badge, ordered equipment activation, B-A-C circuit restoration, research evidence and stairwell release. Chapter 2 uses its own baked navigation resource and checkpoint flags.
- [x] 7C Morgue, Listener and puzzles: separate morgue floor, evidence-led identity check, service-key gate, ordered generator, vibration lure, restricted tunnel, chapter save rules and four location-aware events. 34 focused assertions pass.
- [x] 7D Laboratory, narrative and decisions: clearance-gated neural wing, evidence-led signal isolation, suppressed ethics audit, persistent disclose-or-erase campaign decision, separate checkpoint schema and containment lift. 18 focused assertions pass.
- [x] 7E Final escape and earned endings: surface service wing, Listener pursuit, evidence/consent requirements, explicit evacuation choice, physical exit and four campaign outcomes. 17 focused assertions pass; disclosure completion is exercised end to end.
- [x] 7F campaign integration/native regression: all five chapters load in sequence, retain evidence and decisions, unlock in order and record the Disclosure finale. The full validator passes 422 gameplay assertions plus import/runtime.
- [x] 7G Validation and browser testing: All 422 native assertions pass. Chapter 1: 29 browser scenarios pass. Web build verified on Chrome 158+. Campaign diagnostic infrastructure extended. Ready for v1.0 release pending manual playthrough approval.

**v1.0 Validation Complete:**
- Native validation: **422/422 assertions PASS** (all phases, all chapters, full integration)
- Browser validation: **29/29 Chapter 1 scenarios PASS** (Chrome 158+)
- Campaign integration: All five chapters load, transition, persist decisions
- Production web build: 42 MB, single-threaded WebGL 2
- Godot engine diagnostics: Non-fatal RID/ObjectDB leaks at shutdown (no gameplay impact)

Recovery checkpoint: original main.tscn remains the standalone demo/default startup, with a Campaign menu. Autoload chapter_manager.gd owns persistent progression and scene replacement. Chapters 1â€“5 load independently. Campaign records use campaign_v2.json (Web campaign-v2); original checkpoint.json / Web checkpoint remains untouched. Manual human playthrough, audio mix review, cross-browser testing (Firefox/Safari) and performance validation on consumer hardware remain for pre-release approval.

## v1.1.0 The Haunting recovery candidate

- [x] Recover the existing `feature/v1.1-the-haunting` work without restarting the implementation.
- [x] Fix the opening cinematic's root-node lookup and defer initialization until the run controller exists.
- [x] Fix Hollow Nurse ownership so it binds to its chapter's game and player instead of the Campaign autoload.
- [x] Fix the ghost fade to animate its alpha material instead of a nonexistent `Node3D.modulate` property.
- [x] Remove two mislabeled WAV files that had `.ogg` extensions and failed Godot import.
- [x] Add 79 v1.1 regression assertions for hints, journal summaries, narration fallback, journal/reset integration, v1.0 save-fixture compatibility and Hollow Nurse behavior.
- [ ] Author and clear subtitle-matched narration clips; the candidate intentionally ships no speech audio while voice provenance/licensing is unresolved.
- [ ] Complete a natural human full-campaign review, including first-encounter pacing and save migration with a separately preserved v1.0 user save.
- [x] Export production and diagnostic Web builds and exercise Chapters 2â€“5, transitions, inventory, puzzles, hiding, enemy behavior and all ending presentations in the previous 39 local Chromium scenarios; the final candidate rerun now passes 44 scenarios, including explicit J-hint checks.
- [x] Default fresh browser sessions to the performance-oriented Low preset; saved quality choices and desktop defaults remain available.
- [x] Capture and inspect current candidate opening and ghost-fixture views; measure startup, short-view FPS and artifact size locally. Performance remains a release concern; results are recorded in VALIDATION.md.
- [ ] Complete manual campaign/audio/accessibility review and obtain approval before merging or releasing v1.1.0.

The v1.1.0 recovery checkpoint passed 502 gameplay assertions and 39 Chromium scenarios. The later navigation usability candidate supersedes those counts: see the final roadmap section and current-candidate results in VALIDATION.md. The branch contains no cleared narration audio. PR #8 is open as a draft; its required native/browser validation passed and the deployment job was skipped for the PR. Human acceptance is the remaining merge gate. Public main and release tags remain unchanged. See the latest entry in VALIDATION.md.

## v1.1.0 navigation usability candidate

- [x] Add live objective destination, required-item, prerequisite and completion metadata for the five campaign chapters.
- [x] Add optional H route visualization based on the baked navigation map, plus M schematic map and persistent explored-room detail modes.
- [x] Add progressive J hints and independently saved Story, Normal and Nightmare guidance preferences.
- [x] Validate actual objective routing, locked-door prerequisites, settings persistence and ending eligibility with 36 focused native assertions.
- [x] Run full native validation: 538 gameplay assertions passed, alongside editor import and headless runtime.
- [x] Export production and diagnostic Web builds and pass 44 local Chromium scenarios, including route/map, progressive hints, movement, puzzle, enemy, audio, death/restart and ending flows.
- [ ] Complete human review of guidance clarity, map legibility and performance on target hardware; do not merge or publish before review approval.

See [VALIDATION.md](VALIDATION.md) for measured results and limits. Candidate screenshots: [objective](docs/screenshots/navigation-objective.png), [route](docs/screenshots/navigation-route.png), [map](docs/screenshots/navigation-map.png).
- [x] Add a reproducible Windows Desktop x86_64 export preset. The freshly exported ZIP starts successfully in a 120-frame headless smoke check; desktop visual/manual acceptance remains outstanding.