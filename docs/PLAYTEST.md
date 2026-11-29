# Phase 5 and Phase 6 review

The public Play Online link remains the approved Phase 4 game. Neither candidate is approved for merge or publication. No Phase 7 content or release tag is included.

## Get the combined candidate

With local work committed or safely set aside:

```text
git fetch origin
git switch feature/phase-6-playable-mvp
```

Open `project.godot` in Godot **4.7.2** and press **F5**. Phase 6 is based on `feature/phase-5-horror-audio`; its stacked PR contains the combined game. To inspect Phase 5 alone, switch to that branch instead. Return to main to inspect the published source.

For a local production browser build, install the matching export templates, create `build/web`, then run:

```text
Godot --headless --path . --script tools/bake_web_navigation.gd
Godot --headless --path . --export-release Web build/web/index.html
node tools/serve_web.cjs build/web 8060
```

Open `http://127.0.0.1:8060/Midnight-Hospital/`. Use the **Web** preset for human review. The separate **Web Test** preset is for automated fixtures; never upload it to the public game URL.

## Acceptance route

1. Choose New Game, read the content notice, select Normal and begin. Watch the short opening, then Enter hospital, or skip with Space/Esc/the button. The final click supplies the browser mouse/audio gesture. Verify Controls, Credits, Settings, fullscreen and browser return.
2. Adjust all six audio buses. Test mute, restore, headphones/directional cues, mouse sensitivity/invert-Y, brightness, all three graphics presets, bob, reduced camera shake/flashing, subtitles and reduced scare intensity. Reload and confirm preferences persist.
3. Explore without rushing. Review room identities, surface detail, monitor/door/wheelchair cues and the Patient's silhouette, hands, gait, turning/listening and attack transitions. Horror events use location, progression, exploration, movement, darkness, cooldowns and enemy proximity; not every event is guaranteed in one run. Pausing freezes the event clock. Reduced flashing replaces visual light modulation with quieter presentation; reduced scare intensity suppresses major apparitions.
4. Follow the eight records to the security key, ward keypad, classified report, card, utility fuse and emergency power. Code discovery should be understandable without consulting the source. Optional hints repeat the current direction after prolonged lack of progress, without giving the keypad code.
5. Wait for checkpoint feedback after beginning a run, releasing security, releasing ward 103 and restoring power. Pause and use Restart checkpoint. Reload the browser and Continue. Verify health/battery, location, collected/consumed items, records, objectives, doors, power and one-time events. Repeated Continue must not create duplicate items.
6. Provoke the Patient, break sight, hide in both kinds of space, leave safely and test witnessed entry. Actual enemy footsteps/breath/vocals are positional; atmospheric recordings never feed enemy hearing. Muting a presentation bus does not change the AI's hearing rules.
7. Die to the Patient. Check cause, fade, checkpoint restart, fresh restart and menu return. Escape with the enemy active; verify records, active time, presented events, damage, resources and difficulty statistics. Statistics rewind with the checkpoint snapshot; the timer counts active simulation, not time spent reading paused records.
8. Try Story and Nightmare. Story lowers senses/damage/drain and adds starting supplies. Nightmare raises senses/damage/drain and removes one optional battery and medkit. Mandatory keys, records, fuse and card remain available on all profiles.

## Storage and recovery

Native progress uses `user://checkpoint.json`, a verified temporary write and a last-valid backup; settings use `user://settings.cfg`. Web uses small versioned records in browser local storage through Godot's JavaScriptBridge. No server account or cloud save is used. Browser policies, site-data removal and private browsing can deny or erase persistence. When storage fails, a checkpoint remains usable only for the current session and the menu reports the limitation. New Game intentionally replaces the checkpoint.

Snapshots are versioned and checksummed and validated before any live state is changed. Unsupported/damaged records fall back to a valid backup or New Game. Combat restores as Search/Idle with a five-second grace period; unsafe player positions fall back to reception. Hidden/transitioning states are not checkpointed. Future incompatible save versions are rejected rather than partially applied.

## Manual sign-off still required

Automated fixtures position actors and isolate mechanics; they do not establish a natural 10–15 minute first playthrough, scare fairness, sound quality, animation quality or long-session stability. Review those at ordinary speeds. Confirm a real browser restart retains the checkpoint where storage is permitted. Firefox, Safari and macOS require their own available-device review; mobile is outside this phase. Startup can still take a minute or more on the measured Intel/ANGLE driver. Do not merge either PR or publish the candidate until manual gameplay approval is provided.

## Actual development captures

![Combined candidate menu in Chrome](screenshots/phase6-menu.png)

![Combined candidate Patient rendered in Godot](screenshots/phase6-patient.png)

These are genuine rendered development views. They illustrate the procedural style and do not substitute for animation, audio or natural gameplay review.
