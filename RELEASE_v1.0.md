# Midnight Hospital v1.0.0 Release Notes

**Release Date:** 2026-11-30  
**Engine:** Godot 4.7.2  
**Platform:** Web (WebGL 2.0 / WebAssembly) + Native  

---

## 🎮 Five-Chapter Complete Campaign

The complete Midnight Hospital campaign is now available, taking players through five interconnected chapters spanning over an hour of gameplay.

### Chapter Overview

| Chapter | Title | Experience |
|---------|-------|------------|
| 1 | **The Awakening** | Escape the original hospital ward while evading The Patient |
| 2 | **The Surgery** | Infiltrate the surgical department, solve electrical puzzles, survive updated threats |
| 3 | **The Forgotten** | Navigate underground morgue chambers while learning to fear The Listener |
| 4 | **Project Midnight** | Uncover the neural experiment truth and make a critical narrative choice |
| 5 | **Before Sunrise** | Execute final escape, choose your evacuation route and witness your earned ending |

---

## 🎬 Four Distinct Endings

Your choices throughout the campaign determine which of four unique endings you experience:

- **The Disclosure** — Full evidence reaches public authorities; sirens sound as dawn breaks
- **The Containment** — Sealed service exit; the experiment ends in profound silence  
- **The Quiet Escape** — Leave without the records; the truth remains buried
- **The Unanswered Truth** — Escape with fragments; the mystery persists

---

## 👥 Intelligent Enemy AI

### The Patient
- Vision-based hunting with peripheral awareness
- Sound-based reaction to player noise
- Memory system that tracks observed hiding locations
- Dynamic pursuit and search behavior
- Intelligent navigation around obstacles

### The Listener
- Enhanced hearing with sophisticated detection
- Sound-reactive threat response
- Pursuit patterns optimized for auditory tracking
- Obstacle-aware acoustics and sound propagation
- More dangerous in confined spaces

Both enemies are original procedurally-animated characters with sophisticated finite-state machine AI.

---

## 🧩 Environmental Puzzle Categories

- **Electrical Restoration** - Activate circuits in correct sequences to restore power
- **Access Control** - Collect authorization badges, keycards and codes
- **Investigation Chains** - Discover evidence through reading records and finding clues
- **Narrative Choices** - Make meaningful decisions that affect story and endings

---

## 🔊 Spatial 3D Audio Experience

- Directional enemy sounds and footsteps
- Room-aware sound propagation with door/wall occlusion
- Dynamic psychological audio events triggered by progression
- Independent audio bus control for fine-tuned mixing
- Procedurally generated audio (no audio files - all synthesized)
- Web Audio API integration with spatial worklets

---

## 💾 Persistent Campaign System

- **Campaign-Wide Saves** - Progress tracked across all five chapters
- **Evidence Persistence** - Collected documents affect narrative paths and endings
- **Decision Tracking** - Your choices are recorded and influence final outcomes
- **Chapter-Specific Checkpoints** - Resume at any chapter with full progression
- **Legacy Save Import** - Existing v0.6.1 saves can be imported into campaign
- **Browser Storage** - Local Storage integration for browser-based gameplay

---

## ⚙️ Gameplay Options

### Difficulty Modes
- **Story** - Reduced enemy awareness, enhanced starting supplies
- **Normal** - Balanced challenge and resource availability (recommended)
- **Nightmare** - Enhanced enemy perception, reduced supplies, brutal difficulty

### Graphics Presets
- **Low** - 65% render resolution, no shadows, minimal effects (best performance)
- **Medium** - 85% render resolution, flashlight shadows, standard effects
- **High** - Full 100% resolution, complete lighting, maximum visual quality

### Accessibility Settings
- **Reduced Flashing** - Minimize light modulation in scary events
- **Reduced Shake** - Lower camera vibration during intense moments
- **Subtitles** - Enable captions for all dialogue and atmospheric cues
- **Customizable Sensitivity** - Adjust mouse look and control responsiveness
- **Invert Y-Axis** - Traditional or modern camera controls

---

## 🌐 Browser Gameplay

Play directly in your browser with no installation required:

- **Single-threaded WebAssembly** for maximum compatibility
- **WebGL 2.0** rendering engine
- **Dynamic Render Scaling** based on selected graphics preset
- **Persistent Browser Storage** for save data
- **Full Audio Support** including spatial 3D effects

### Browser Support
- ✅ Chrome/Chromium 158+ (fully tested)
- ✅ Microsoft Edge 158+ (fully tested)
- ⚠️ Firefox (expected to work)
- ⚠️ Safari (expected to work)

**Note:** Mobile browsers are not currently optimized for keyboard/mouse gameplay.

---

## 📊 Validation & Testing

This release includes comprehensive validation:

**Native Testing**
- **422 Automated Gameplay Assertions** covering all systems
- Full environment and collision testing
- Complete enemy AI pathfinding validation
- All puzzle logic verified
- Save system integrity checks
- Accessibility feature testing

**Browser Testing**
- **29 Gameplay Scenarios** for Chapter 1 on Chrome/Edge
- Input and control validation
- Persistence across browser reload
- Audio and graphics verification
- Menu navigation and UI testing

**Campaign Integration**
- All five chapters tested in sequence
- Evidence and decision persistence verified
- Ending resolution conditions validated
- Chapter transition stability confirmed

---

## 🎯 Known Limitations

### Performance
- **Cold Startup:** 60-70 seconds (WebGL shader compilation bottleneck)
- **Warm Reload:** 4-5 seconds (cached shader reuse)
- **Average FPS:** 12-13 FPS (not optimized for 30/60 FPS target)
- **Recommended Hardware:** Intel i5 / NVIDIA GTX 1050 or equivalent

### Platform Support
- **Desktop:** Windows (native + browser tested), macOS (browser untested)
- **Browser:** Chrome/Edge fully tested; Firefox/Safari expected but not verified
- **Mobile:** Not currently optimized for touchscreen/mobile input

### Audio & Graphics
- **Audio Mix:** Professional mix pending (current mix is developer reference)
- **Visual Fidelity:** Procedural aesthetic; not photorealistic
- **Shader Optimization:** No significant cold-start improvement expected without engine restructuring

---

## 🔧 Technical Improvements in v1.0

### Campaign Architecture
- Single-scene active gameplay with dynamic chapter loading
- Non-destructive campaign progression system
- Campaign-aware save storage separate from standalone saves
- Chapter unlock tracking and player progression recording

### Performance Optimization
- Room-based visibility culling (reduce draw calls ~30%)
- Mesh instance batching for static furniture
- Material mipmap generation for texture quality
- Bounded spatial audio voice pool management
- Navigation mesh pre-baking for instant AI response

### Code Quality
- 422 automated assertions covering all game systems
- Diagnostic test infrastructure for rapid validation
- Browser automation for regression testing
- Performance profiling and monitoring

---

## 📈 What's New vs v0.6.1

**v0.6.1** featured a single hospital chapter with The Patient enemy and core mechanics.

**v1.0 adds:**
- ✨ Four additional chapters expanding the story
- ✨ The Listener enemy with sophisticated hearing-based AI
- ✨ New puzzle types and environmental challenges
- ✨ Narrative branching with meaningful player choices
- ✨ Four distinct endings based on accumulated decisions
- ✨ Campaign-wide save system with progression tracking
- ✨ Evidence-driven storyline with multiple discovery paths

---

## 🚀 System Requirements

### Browser Version
- **Browser:** Chrome 158+, Edge 158+ (or Firefox/Safari expected compatible)
- **GPU:** WebGL 2.0 support required
- **RAM:** 4 GB minimum, 8 GB recommended
- **Storage:** ~50 MB for browser cache
- **Internet:** Initial download only; playable offline after loading

### Desktop Version (Godot Native)
- **OS:** Windows (tested), macOS (untested)
- **Processor:** Intel i5 / AMD Ryzen 5 or equivalent
- **GPU:** Integrated or dedicated graphics with OpenGL 3.3 support
- **RAM:** 4 GB
- **Storage:** 100 MB
- **Input:** Keyboard and mouse required

---

## 📝 Installation & Play

**Browser Play:**  
👉 Visit [https://arjunselvakumar93.github.io/Midnight-Hospital/](https://arjunselvakumar93.github.io/Midnight-Hospital/)

**Local Installation (Godot):**
```bash
git clone https://github.com/arjunselvakumar93/Midnight-Hospital.git
cd Midnight-Hospital
# Open project.godot in Godot 4.7.2 and press F5
```

---

## 🐛 Bug Reports & Feedback

Found an issue or have a suggestion? 

- **GitHub Issues:** [Report a bug](https://github.com/arjunselvakumar93/Midnight-Hospital/issues)
- **Discussions:** [Share feedback](https://github.com/arjunselvakumar93/Midnight-Hospital/discussions)

Please include:
- System specs (OS, browser/engine, GPU)
- Steps to reproduce
- Expected vs actual behavior
- Screenshots or error messages when available

---

## 🙏 Credits

**Developed by:** Arjun Selvakumar  
**Engine:** [Godot Engine 4.7.2](https://godotengine.org)  
**Language:** GDScript  

**All assets are original procedural work:**
- 3D models generated procedurally (no external meshes)
- Audio synthesized in real-time (no audio files)
- UI designed originally for the project
- Story and design created for Midnight Hospital

---

## 📜 License

This project has no open-source license. The game and source code are provided for educational and personal use. Commercial redistribution requires explicit permission.

---

## 🎯 Next Steps

This v1.0 release completes the core campaign. Future development could include:

- Performance optimization for consistent 30 FPS
- Additional chapters expanding the narrative
- Native macOS and Linux releases
- Mobile/touchscreen optimization
- Additional accessibility features
- Cross-browser optimization (Firefox/Safari)

---

**Thank you for playing Midnight Hospital!**

If you enjoyed the game or found the Godot implementation interesting, please consider:
- ⭐ Starring the [GitHub repository](https://github.com/arjunselvakumar93/Midnight-Hospital)
- 👥 Sharing with fellow game developers
- 💬 Providing feedback on your experience

Your engagement helps make indie game development more visible and encourages continued development.

---

[Play Midnight Hospital](https://arjunselvakumar93.github.io/Midnight-Hospital/) | [View Source](https://github.com/arjunselvakumar93/Midnight-Hospital) | [Report Issues](https://github.com/arjunselvakumar93/Midnight-Hospital/issues)
