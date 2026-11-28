# Midnight Hospital project conventions

- Engine: Godot 4, GDScript, metres, Y up. Compatibility renderer is the baseline.
- Keep the project offline and dependency free. Use original procedural assets or document verified licenses.
- Main scene owns composition; player owns movement and flashlight; environment owns modular construction. Split future inventory, interaction, AI, audio and save systems into separate scripts/scenes.
- Input actions belong in the centralized binding setup. Use physical keys for movement.
- Do not progress beyond the requested phase without user direction. Keep the project runnable at each checkpoint.
- Validate scripts with the installed Godot editor/headless executable. Distinguish parser checks, automated runtime tests and actual manual playtests.
- Never claim visual or gameplay verification from static inspection alone.
- Preserve comfort settings and avoid mandatory flashing or excessive camera motion.

## Git and GitHub workflow

- Keep `main` as the stable development branch. Never implement major features directly on `main`.
- Create dedicated feature branches for each subsequent phase:
  - `feature/phase-3-inventory-puzzles`
  - `feature/phase-4-enemy-ai`
  - `feature/phase-5-horror-audio`
  - `feature/phase-6-playable-mvp`
  - `feature/phase-7-game-expansion`
- Use conventional commit messages and run relevant validation before committing.
- Push completed feature branches to GitHub and create pull requests for completed phases.
- Wait for the user's manual gameplay approval before merging.
- Create version tags after accepted milestones. The explicitly requested `v0.2.0` tag records the Phase 2 development checkpoint with full manual playtesting still pending; it is not production-ready.
- Never commit secrets, credentials or generated caches.
- Never force-push or rewrite existing history.
- Do not introduce unrelated code changes or unnecessary files.
- When a prerequisite phase is unmerged, base the next authorized phase branch on that completed branch and target its stacked pull request at the prerequisite branch. Retarget only after the prerequisite is approved and merged; never merge automatically.
- Web exports must stay single-threaded and use the Compatibility renderer for Pages. Bake navigation before export. Keep diagnostic actor/state controls gated by the separate web_test feature; upload only the production build. Do not publish or merge the web deployment PR before explicit publication approval.
