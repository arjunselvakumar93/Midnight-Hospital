# v1.1.0 Integration Validation Checklist

## Pre-Flight Checks

Before running the game, verify:
- [ ] All GDScript files save without syntax errors (Godot IDE)
- [ ] No parser errors in scripts/ui/cinematic_intro.gd
- [ ] No parser errors in scripts/enemy/hollow_nurse.gd
- [ ] No parser errors in scripts/enemy/hollow_nurse_model.gd
- [ ] No import errors for new preloads in session.gd and main.gd
- [ ] Project loads without console errors

## Test 1: Opening Cinematic Integration

**Objective:** Verify the intro plays with proper subtitles and can be skipped

**Steps:**
1. Launch game → Click "New Game" → Select difficulty
2. Observe opening sequence:
   - [ ] Fade to black plays (1-2 seconds)
   - [ ] Subtitles appear in center of screen
   - [ ] First subtitle: "At midnight, the hospital's emergency signals suddenly went silent."
   - [ ] Subtitles change every 2.5-4 seconds
   - [ ] All 6 narrative subtitles display in order
   - [ ] Final subtitle: "A breath. A machine. A voice that has forgotten the time. You are still in reception."
   - [ ] Fade out after final subtitle
   - [ ] Intro completes in approximately 30-45 seconds total

3. Test skip functionality:
   - [ ] Press Space or Escape during intro
   - [ ] Intro completes immediately
   - [ ] Game resumes normally
   - [ ] Click "Skip intro" button on screen
   - [ ] Same behavior

4. Test intro caching:
   - [ ] Start new game again (without restarting app)
   - [ ] Intro plays normally (not skipped automatically)
   - [ ] This is correct behavior per design

## Test 2: Objective Guide Display

**Objective:** Verify objectives and progressive hints display correctly

**Steps:**
1. After opening cinematic, game starts in reception area
2. Check HUD display (top-left):
   - [ ] Shows "HEALTH 100 / STAMINA 100 / TORCH 100%"
   - [ ] Shows current objective on second line: "Find a way out. Investigate the main entrance."
   - [ ] No hints show immediately (hint_level = 0)

3. Test hint progression:
   - [ ] Wait ~3 minutes without making progress
   - [ ] Verify "[Hint: Look for ways to unlock the security gate]" appears in HUD
   - [ ] Wait another ~3 minutes
   - [ ] Hint upgrades: "[Hint: Check the security office for tools or keys]"
   - [ ] Wait another ~4 minutes
   - [ ] Hint reaches level 3 with specific guidance

4. Test objective updates:
   - [ ] Pick up security key
   - [ ] Objective should update when key collected
   - [ ] Hint counter resets (goes back to level 0)
   - [ ] Hints should display: "Look for ways to unlock the security gate"

5. Test Settings integration:
   - [ ] Pause game → Settings → Toggle "Optional contextual hints"
   - [ ] Resume game
   - [ ] With hints disabled: No "[Hint: ...]" lines appear in HUD even after timeout
   - [ ] Re-enable hints → Hints appear again after timeout

## Test 3: The Hollow Nurse Ghost

**Objective:** Verify ghost appears, animates, and behaves correctly

**Steps:**
1. Start Chapter 1 and play to reception area
2. Wait for ghost activation:
   - [ ] After several minutes of play, the ghost should manifest
   - [ ] Listen for console output: "[Ghost whispers: ...]" (search console)
   - [ ] Observe screen briefly for any visual indication

3. Check ghost visibility:
   - [ ] With debug visualization: Ghost should appear as pale humanoid figure
   - [ ] Semi-transparent appearance (not fully opaque)
   - [ ] Located 10-15 meters away from player in corridor
   - [ ] Approximately 1.5m tall

4. Test ghost animation:
   - [ ] Ghost should slowly float up and down
   - [ ] Head should turn side to side
   - [ ] Slight bobbing motion

5. Test manifestation:
   - [ ] Ghost appears for approximately 2 seconds
   - [ ] If player approaches within 5m, ghost fades out quickly
   - [ ] If player stays far away, ghost disappears after 2 seconds
   - [ ] 15-second cooldown before next manifestation

6. Test multiple manifestations:
   - [ ] Play for extended time (5-10 minutes)
   - [ ] Should see up to 7 total ghost manifestations
   - [ ] After 7 manifestations, ghost no longer appears (session cap)

7. Test on browser:
   - [ ] Export to WebGL and test in browser
   - [ ] Ghost renders correctly in WebGL (Compatibility mode)
   - [ ] Semi-transparency shows properly
   - [ ] No shader compilation errors

## Test 4: HUD Integration and State Management

**Objective:** Verify HUD displays all systems correctly

**Steps:**
1. Play through chapter 1
2. Verify HUD displays:
   - [ ] Health bar (changes with damage)
   - [ ] Stamina bar (changes with sprinting)
   - [ ] Torch battery (changes with use)
   - [ ] Current objective (updates with progress)
   - [ ] Hints (appear after timeout with correct content)
   - [ ] Notifications (appear when events happen)

3. Test pause menu integration:
   - [ ] Press Escape
   - [ ] HUD and game freeze
   - [ ] Press Escape again
   - [ ] HUD and game resume
   - [ ] Hint timer should NOT advance during pause

4. Test save/load:
   - [ ] Play with hints enabled
   - [ ] Get a hint (wait for it to appear in HUD)
   - [ ] Save game checkpoint
   - [ ] Load checkpoint
   - [ ] Objective and hint state preserved correctly

## Test 5: Audio Integration

**Objective:** Verify audio systems work with new features

**Steps:**
1. Settings → Audio settings
2. Verify volume controls exist for:
   - [ ] Dialogue bus (for intro narration)
   - [ ] Enemy bus (for ghost whispers)
   - [ ] Ambience bus
   - [ ] Sound effects bus

3. Test intro audio:
   - [ ] During opening cinematic, verify audio mixer setup
   - [ ] Voice narration bus set to "Dialogue"
   - [ ] No audio errors in console

4. Test ghost audio:
   - [ ] Ghost whisper prints should appear in console
   - [ ] Audio system ready for whisper playback

## Test 6: Accessibility & Comfort Settings

**Objective:** Verify new features respect existing accessibility settings

**Steps:**
1. Enable "Reduced scare intensity" in settings
2. Play chapter 1
3. Verify:
   - [ ] Ghost still appears (not disabled by reduced scares)
   - [ ] Ghost may appear less frequently (optional based on director)
   - [ ] Intro still plays normally

4. Enable "Reduced flashing" (should already be on by default)
5. Verify:
   - [ ] No rapid flashing during ghost manifestation
   - [ ] Fade effects are smooth, not jarring
   - [ ] No flashing in hint notifications

6. Enable "Reduced camera shake"
7. Verify:
   - [ ] No excessive camera motion during ghost events
   - [ ] Game remains playable without motion sickness

## Test 7: Performance Profiling

**Objective:** Verify new systems don't cause performance issues

**Steps:**
1. Enable Godot profiler (Debug → Monitor)
2. Play chapter 1 normally
3. Observe metrics:
   - [ ] FPS remains stable (60+) on target platform
   - [ ] Ghost instantiation doesn't cause FPS drops
   - [ ] Hint system uses minimal CPU
   - [ ] Memory usage reasonable (<512MB increase)

4. Test with low quality settings:
   - [ ] Settings → Graphics → Low
   - [ ] Game still runs smoothly
   - [ ] Ghost renders correctly (possible fewer shadows)

## Test 8: Chapter Progression

**Objective:** Verify objectives work across all 5 chapters

**Steps:**
1. Chapter 1 "The Awakening":
   - [ ] Objectives: Find way out → Security office → Key → etc.
   - [ ] Hints available for each objective
   - [ ] Ghost manifestations possible

2. Progress to Chapter 2 (if save files transfer):
   - [ ] Chapter ID changes to 2
   - [ ] Objective guide switches to Chapter 2 hints
   - [ ] New objectives display correctly

3. Verify each chapter has specific hint content:
   - [ ] Chapter 1: Hints about reception area
   - [ ] Chapter 2: Hints about surgical department
   - [ ] etc.

## Known Limitations & Expected Behavior

- **Ghost visual:** Currently using procedural capsule/sphere meshes (not full character model)
  - Expected: Recognizable humanoid silhouette, not photorealistic
  - Fix: Create detailed character model in future iteration

- **Whispers:** Console output only (no audio playback yet)
  - Expected: `[Ghost whispers: ...]` in console
  - Fix: Audio generation in future iteration

- **Intro narration:** Text display only (no voice acting)
  - Expected: Subtitles display, no audio
  - Fix: Voice generation in future iteration

- **Manifestations:** Max 7 per session
  - Expected: Ghost stops appearing after 7 encounters
  - Fix: Tie to story progression in future iteration

## Regression Testing

After validation, ensure v1.0.0 features still work:
- [ ] Chapter 1 original objectives still display
- [ ] Existing enemies still spawn and behave
- [ ] Save/load functionality works
- [ ] Doors open/close correctly
- [ ] Items still collectable
- [ ] Puzzles still solvable
- [ ] No new console errors or warnings
- [ ] Browser export still works
- [ ] Performance comparable to v1.0.0

## Sign-Off Checklist

When all tests pass:
- [ ] Code review approved
- [ ] All accessibility tests pass
- [ ] No performance regressions
- [ ] No new bugs identified
- [ ] Documentation updated
- [ ] Ready for PR creation
- [ ] Ready for v1.1.0 release

---

**Test Date:** ___________
**Tester Name:** ___________
**Browser/Platform:** ___________
**Result:** ☐ PASS ☐ FAIL ☐ PARTIAL

**Notes:**
