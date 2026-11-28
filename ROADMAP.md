# Development roadmap

- [x] Phase 1 implementation: first-person controller, collision, camera, sprint/stamina, crouch, battery spotlight, menu/settings.
- [x] Phase 1 user acceptance: user imported and launched the working project. Controller regression checked automatically during Phase 2. macOS remains untested.
- [x] Phase 2 implementation: interconnected reception and ward, three patient rooms, nurse station, security, storage, locked entrance/exit, editable saved scenes, shared textured materials, modular detailed furniture, environmental storytelling, atmospheric lighting/fog/dust and reusable interactive doors.
- [x] Phase 2 automated checks: engine import/runtime, movement regression, ray prompts and E, capsule room routes, door collision/opening/obstruction/recovery, spawn, perimeter rays and restart.
- [x] Phase 2 graphical launch and rendered-view inspection.
- [ ] Phase 2 user acceptance: full human walkthrough, door checks from both sides, preferred graphics/display settings and consumer-hardware performance. See README checklist.
- [x] Phase 3 implementation and automated validation: session inventory, eight records, containers, consumables, keys/card, keypad, fuse/power, contextual objectives and an enemy-free escape route. 74 progression checks plus 55 regression checks pass; UI renders inspected. Human gameplay approval pending.
- [x] Phase 4 implementation: runtime navigation bake, physical room/door traversal, articulated original Patient model, FSM, vision/hearing and memory, chase/search/attacks, four lockers/two under-bed spaces, witnessed hiding, damage/death and full reset. Automated and graphical validation recorded in VALIDATION.md; full human gameplay approval pending.
- [ ] Phase 5: spatial audio/buses and restrained horror event director.
- [ ] Phase 6: complete 10-15 minute loop, expanded menus/settings, checkpoints, death/escape, performance and regression testing.
- [ ] Phase 7: surgery, morgue, laboratory, expanded story, multiple endings and desktop release exports.

Phase 3 is on feature/phase-3-inventory-puzzles (PR targets main). Phase 4 is based on it at feature/phase-4-enemy-ai (stacked PR targets Phase 3). Neither branch may be merged or tagged stable without manual gameplay approval. Phase 5 has not started.
