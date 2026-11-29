# Development roadmap

- [x] Phase 1 implementation: first-person controller, collision, camera, sprint/stamina, crouch, battery spotlight, menu/settings.
- [x] Phase 1 user acceptance: user imported and launched the working project. Controller regression checked automatically during Phase 2. macOS remains untested.
- [x] Phase 2 implementation: interconnected reception and ward, three patient rooms, nurse station, security, storage, locked entrance/exit, editable saved scenes, shared textured materials, modular detailed furniture, environmental storytelling, atmospheric lighting/fog/dust and reusable interactive doors.
- [x] Phase 2 automated checks: engine import/runtime, movement regression, ray prompts and E, capsule room routes, door collision/opening/obstruction/recovery, spawn, perimeter rays and restart.
- [x] Phase 2 graphical launch and rendered-view inspection.
- [ ] Phase 2 user acceptance: full human walkthrough, door checks from both sides, preferred graphics/display settings and consumer-hardware performance. See README checklist.
- [x] Phase 3 implementation and automated validation: session inventory, eight records, containers, consumables, keys/card, keypad, fuse/power, contextual objectives and an enemy-free escape route. 74 progression checks plus 55 regression checks pass; UI renders inspected. User manual gameplay approval received; PR #1 merged with regular ancestry and tagged v0.3.0.
- [x] Phase 4 implementation: runtime navigation bake, physical room/door traversal, articulated original Patient model, FSM, vision/hearing and memory, chase/search/attacks, four lockers/two under-bed spaces, witnessed hiding, damage/death and full reset. Automated and graphical validation recorded in VALIDATION.md; user manual gameplay approval received; PR #2 retargeted to main, merged regularly and tagged v0.4.0.
- [x] Phase 5 implementation: twelve-event seeded director, bounded spatial mixer/buses, tension, original props and Patient articulation. Native/browser validation recorded in VALIDATION.md; manual approval and merge remain pending.
- [x] Phase 6 implementation candidate: opening/menu, three difficulty profiles, validated checkpoints/Continue, accessibility, HUD/outcomes, hints and cell-local instancing. Full validation and manual pacing/mix review are tracked in VALIDATION.md and docs/PLAYTEST.md; merge/publication remain pending.
- [x] Phase 6.1 implementation: closed-room furniture visibility, mipmaps, bounded audio work and quality presets. Functional/performance evidence and release review are recorded in VALIDATION.md.
- [ ] Phase 7: surgery, morgue, laboratory, expanded story, multiple endings and desktop release exports.

Phases 3 and 4 are approved and merged into main. Both historical feature branches are preserved. All 182 checks were rerun on integrated main. Phase 5 is a separate unmerged candidate; public main is preserved.

- [x] Web implementation: tracked single-threaded export presets, branded launcher, browser focus/pointer handling, C crouch alias, stream audio override, reduced shadow atlas and pre-baked navigation.
- [x] Local browser scenarios: release boot/fullscreen and diagnostic controls, UI/puzzles, enemy/hiding, audio, death/restart and escape verified in Chrome. See VALIDATION.md for scope and limits.
- [x] Deployment workflow implemented with checksum-verified engine/templates, native/browser validation, artifact upload and main-only deployment gate.
- [x] GitHub Actions validation passed; web PR #3 reviewed and merged under explicit publication authorization.
- [x] Publication approved, PR merged, Pages source set to Actions, production deployed and public URL verified.
- [x] Prominent Play Online link/badge added after public deployment verification.
- [ ] Further ordinary-browser audio-quality, cold-start and sustained-performance review; Firefox/Safari and macOS coverage.
