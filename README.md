# MIDNIGHT HOSPITAL

**Some patients never left.**

[![Play in Browser](https://img.shields.io/badge/Play_Online-Midnight_Hospital-294d42?style=for-the-badge)](https://arjunselvakumar93.github.io/Midnight-Hospital/)

[![Godot 4.7.2](https://img.shields.io/badge/Godot-4.7.2-478CBF?style=flat-square&logo=godotengine)](https://godotengine.org/)
[![GDScript](https://img.shields.io/badge/Language-GDScript-5D9939?style=flat-square)](https://docs.godotengine.org/en/stable/getting_started/scripting/gdscript/index.html)
[![WebGL 2.0](https://img.shields.io/badge/WebGL-2.0-990000?style=flat-square)](https://www.khronos.org/webgl/wiki/Main_Page)
[![WebAssembly](https://img.shields.io/badge/WASM-Binary-654FF0?style=flat-square)](https://webassembly.org/)
[![GitHub Actions](https://img.shields.io/github/actions/workflow/status/arjunselvakumar93/Midnight-Hospital/.github%2Fworkflows%2Fweb-deploy.yml?branch=main&style=flat-square)](https://github.com/arjunselvakumar93/Midnight-Hospital/actions)
[![GitHub Release](https://img.shields.io/github/v/release/arjunselvakumar93/Midnight-Hospital?style=flat-square)](https://github.com/arjunselvakumar93/Midnight-Hospital/releases)
[![GitHub Stars](https://img.shields.io/github/stars/arjunselvakumar93/Midnight-Hospital?style=flat-square)](https://github.com/arjunselvakumar93/Midnight-Hospital)
[![GitHub Forks](https://img.shields.io/github/forks/arjunselvakumar93/Midnight-Hospital?style=flat-square)](https://github.com/arjunselvakumar93/Midnight-Hospital/network/members)

## About the Game

You wake in an abandoned hospital at midnight with fragmented memories and no way out. The corridors are dark, the emergency systems are offline, and something is hunting you. Patient records scattered throughout the facility hint at Project Midnightâ€”an illegal neurological experimentâ€”and the truth may be the only way to escape.

**Midnight Hospital** is a first-person psychological survival horror game built with Godot and GDScript. Navigate a hostile environment, solve environmental puzzles, evade intelligent enemies and uncover the hospital's secrets through five interconnected chapters. Your choices determine which of four distinct endings you experience.

**Currently Available:** v1.0.0 (Five-Chapter Campaign)
**In Development:** v1.1.0 â€” *The Haunting* (unpublished candidate on `feature/v1.1-the-haunting`)

The Play Online link serves the published v1.0.0 campaign. Hospital Environment screenshots are archived from v0.6.1. Screenshots labeled v1.1.0 are local candidate captures and are not part of the public build. The v1.1.0 candidate adds navigation guidance and retains release review items documented in [VALIDATION.md](VALIDATION.md).

---

## Key Features

### Campaign & Narrative
- **Five Interconnected Chapters** spanning from underground morgues to secret research laboratories
- **Four Distinct Endings** determined by your choices regarding evidence and evacuation
- **Persistent Campaign Save System** with chapter-specific checkpoints and evidence tracking
- **Non-Linear Puzzle Chains** where collected evidence can unlock alternative paths

### Gameplay Mechanics
- **Stealth & Evasion** - hide in lockers and under furniture to survive enemy encounters
- **Environmental Puzzles** - restore power, unlock restricted areas and uncover secrets
- **Resource Management** - limited battery, healing supplies and ammunition
- **Dynamic Fear System** - psychological horror events triggered by exploration, progression and enemy proximity

### Enemy AI
- **The Patient** - vision and hearing based stealth hunter with physical attacks
- **The Listener** - sound-reactive pursuer with enhanced hearing and sophisticated detection
- **Sophisticated Pathfinding** - enemies navigate complex environments and remember your hiding spots

### Audio & Atmosphere
- **Spatial 3D Audio** - directional enemy sounds, environmental ambience and positional feedback
- **Psychological Soundscape** - procedurally generated audio with dynamic tension
- **Independent Audio Buses** - fine-tune Master, Music, Ambience, Sound Effects, Enemy and Dialogue levels
- **Room-Aware Acoustics** - sound propagation considers walls and doors

### Accessibility & Customization
- **Three Difficulty Modes** - Story (easiest), Normal (balanced) and Nightmare (hardest)
- **Graphics Presets** - Low, Medium and High with dynamic render scaling
- **Accessibility Settings** - reduced flashing, reduced camera shake, subtitles and reduced scare intensity
- **Remappable Controls** - customize keyboard and mouse sensitivity
- **Persistent Preferences** - all settings saved locally

---

## Campaign Overview

| Chapter | Title | Setting | Focus |
| --- | --- | --- | --- |
| 1 | **The Awakening** | Original Hospital Ward | Stealth, evidence collection, initial escape |
| 2 | **The Surgery** | Surgical Department | Equipment puzzles, electrical restoration |
| 3 | **The Forgotten** | Underground Morgue | Generator mysteries, The Listener enemy |
| 4 | **Project Midnight** | Research Laboratory | Authorization puzzles, narrative choice |
| 5 | **Before Sunrise** | Surface Escape | Final pursuit, evacuation decision |

### Endings
Player decisions across the campaign determine which ending is earned:
- **The Disclosure** - Full evidence reaches public authorities; sirens sound as dawn breaks
- **The Containment** - Sealed service exit; the experiment ends in silence and secrecy  
- **The Quiet Escape** - Leave without carrying evidence; the truth remains in the hospital
- **The Unanswered Truth** - Escape with fragments; the mystery persists beyond the walls

---

## Gameplay Screenshots

### Hospital Environments
![Hospital Menu](docs/screenshots/browser-menu.png)
![Hospital Gameplay](docs/screenshots/browser-gameplay.png)

The game features atmospheric procedurally-generated environments with original 3D art and lighting design.

### v1.1.0 Development Preview
The following captures are from the locally tested release candidate and are **not** part of the public Play Online build. The ghost image uses a diagnostic scene fixture to inspect its rendered material and silhouette.

![v1.1 opening cinematic](docs/screenshots/v11-candidate-opening.png)
![v1.1 guided objective HUD](docs/screenshots/v11-candidate-objective-hud.png)
![v1.1 naturally triggered early ghost encounter](docs/screenshots/v11-candidate-early-ghost.png)
![v1.1 Story So Far journal](docs/screenshots/v11-candidate-journal.png)
![v1.1 diagnostic Hollow Nurse render fixture](docs/screenshots/v11-candidate-ghost-fixture.png)

---

## Controls & Input

### Keyboard & Mouse
| Input | Action |
| --- | --- |
| **WASD** | Move forward/back/strafe |
| **Mouse** | Look around and aim |
| **Shift** | Sprint (uses stamina) |
| **C** or **Ctrl** | Crouch (reduces noise, uses stamina) |
| **E** | Interact, collect items, operate doors/panels, hide |
| **F** | Toggle flashlight (uses battery) |
| **Tab** | Open inventory |
| **H** | Toggle optional floor route |
| **M** | Open/close schematic hospital map |
| **J** | Request the next objective hint |
| **Escape** | Pause game, close menus, release mouse capture |
| **Space** | Skip opening sequence |

### Browser-Specific
- Fullscreen toggle available in browser toolbar
- Mouse pointer automatically captured during gameplay
- Press Escape to release pointer and return to menu

---

## Technology Stack

### Engine & Framework
- **Godot Engine** 4.7.2 (Compatibility Renderer - OpenGL 3.3 / WebGL 2.0)
- **GDScript** (Godot's Python-like scripting language)
- **WebAssembly** (single-threaded) for browser deployment
- **GitHub Actions** for automated validation and deployment

### Technical Implementation
- **Finite-State Machine AI** for enemy behavior and decision making
- **Navigation Mesh** (NavMesh) for pathfinding and AI routing
- **Room-Based Visibility Culling** to optimize rendering performance
- **Mesh Instancing** and static batching to reduce draw calls
- **Procedural Audio Synthesis** - all audio generated in real-time (no audio files)
- **Spatial Audio Processing** with Web Audio API worklets
- **Persistent Save Architecture** with versioning and checksum validation
- **Chapter-Based Scene Management** with non-destructive campaign progression

### Original Assets
- 100% procedural 3D models (no external meshes or textures)
- Procedurally generated audio and music
- Original UI design and layouts
- Zero external dependencies or online services

---

## Architecture

```mermaid
graph TB
    subgraph Campaign["Campaign Management"]
        CM["ChapterManager<br/>Progression & Unlocking"]
        CS["CampaignStore<br/>Save/Load State"]
    end
    
    subgraph Gameplay["Active Chapter Scene"]
        PC["Player Controller<br/>Movement & Input"]
        INV["Inventory<br/>Items & Evidence"]
        AI["Enemy AI<br/>The Patient / Listener"]
        DIR["Horror Director<br/>Event Triggering"]
    end
    
    subgraph Core["Core Systems"]
        NAV["Navigation<br/>Pathfinding"]
        AUD["Audio Manager<br/>Spatial Sound"]
        UI["Game UI<br/>HUD & Menus"]
        SAV["Save System<br/>Checkpoints"]
    end
    
    subgraph Optimization["Performance"]
        VIS["Visibility Culling<br/>Room-Based"]
        BAT["Batch Instancing<br/>Mesh Groups"]
        RES["Resource Caching<br/>Navigation"]
    end
    
    CM --> Gameplay
    CS --> SAV
    PC --> INV
    PC --> AI
    INV --> DIR
    AI --> NAV
    AUD --> UI
    SAV --> SAV
    NAV --> Optimization
    BAT --> Optimization
    VIS --> Optimization
```

### Project Structure
```
Midnight-Hospital/
â”œâ”€â”€ scenes/              # Chapter scenes and UI
â”‚   â”œâ”€â”€ main.tscn       # Original standalone demo
â”‚   â”œâ”€â”€ chapters/       # ch 1-5 scenes
â”‚   â””â”€â”€ ui/             # Menu and interface
â”œâ”€â”€ scripts/
â”‚   â”œâ”€â”€ player/         # Player controller, flashlight, inventory
â”‚   â”œâ”€â”€ enemy/          # Patient and Listener AI
â”‚   â”œâ”€â”€ gameplay/       # Puzzle logic, interaction system
â”‚   â”œâ”€â”€ horror/         # Event director, atmosphere
â”‚   â”œâ”€â”€ audio/          # Spatial sound, mixing
â”‚   â”œâ”€â”€ campaign/       # Campaign manager, save system
â”‚   â”œâ”€â”€ ui/             # Menu and HUD
â”‚   â”œâ”€â”€ materials.gd    # Procedural material generation
â”‚   â””â”€â”€ props.gd        # Furniture and environment generation
â”œâ”€â”€ resources/          # Baked navigation meshes
â”œâ”€â”€ tools/              # Validation and testing scripts
â”œâ”€â”€ tests/              # Automated gameplay tests
â”œâ”€â”€ web/                # Browser launcher HTML
â”œâ”€â”€ docs/               # Documentation and screenshots
â””â”€â”€ build/              # Generated exports (not committed)
```

---

## Run Locally

### Prerequisites
- **Godot 4.7.2** (download from [godotengine.org](https://godotengine.org/download/))
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/arjunselvakumar93/Midnight-Hospital.git
cd Midnight-Hospital
```

2. Open in Godot:
```bash
# On Windows
path/to/Godot.exe project.godot

# On macOS/Linux
path/to/Godot project.godot
```

3. Launch the game:
   - Press **F5** in the Godot editor to run
   - Select **New Game** or **Continue**
   - Use keyboard/mouse controls listed above

### Browser Export (Local)

For experienced developers who want to test the web build locally:

```bash
# Build web navigation
Godot --headless --path . --script tools/bake_web_navigation.gd

# Export production build
Godot --headless --path . --export-release Web build/web/index.html

# Serve locally (requires Node.js)
npm install
node tools/serve_web.cjs build/web 8060
```

Then open `http://127.0.0.1:8060/Midnight-Hospital/`

---

## Browser Requirements

### Supported Platforms
- âœ… **Chrome/Chromium 158+** (Windows, Linux) - Fully tested
- âœ… **Microsoft Edge 158+** (Windows) - Tested
- âš ï¸ **Firefox** - Expected to work but not fully tested
- âš ï¸ **Safari** - Expected to work but not fully tested
- âŒ **Mobile Browsers** - Not currently optimized

### Hardware & Performance
- **Minimum**: Intel integrated graphics (Iris, UHD)
- **Recommended**: NVIDIA GeForce GTX 1050 / AMD Radeon RX 460 or better
- **Resolution**: 1280Ã—720 minimum recommended
- **Input**: Desktop keyboard and mouse (touchpad supported)

### Technical Requirements
- **WebGL 2.0** support
- **WebAssembly** support
- **Persistent Storage** (Local Storage for saves)
- **Web Audio API** (for spatial audio)

### Known Limitations
- **Cold Startup**: 60-70 seconds (shader compilation bottleneck on first load)
- **Warm Reload**: 4-5 seconds (using cached shaders)
- **Performance**: Average 12-13 FPS measured on Intel Iris Xe; stable 30/60 FPS not guaranteed
- **Storage**: Clearing browser cache will erase saved progress

---

## Testing & Validation

Midnight Hospital uses automated engine and browser checks. Manual acceptance testing is tracked separately in [VALIDATION.md](VALIDATION.md):

### Automated Validation
- **422 Existing Native Gameplay Assertions** covering established gameplay systems
- **29 Historical Browser Scenarios** for the public v0.6.1 Chapter 1 build on Chrome 158+
- **62 v1.1 Regression Assertions** for guidance, summaries, narration resources, journal integration and Hollow Nurse scene behavior
- **Parser & Runtime Validation** for GDScript compilation
- **Resource Integrity Checks** for missing/broken assets

### Manual Acceptance Still Required
- Full campaign playthrough across all chapters and endings
- Verify narration is audible, intelligible, properly licensed and skippable
- Verify supernatural encounters and chapter introductions in game
- Cross-browser compatibility and accessibility review
- Current-candidate performance profiling on consumer hardware

### Continuous Integration
GitHub Actions automatically validates on every commit:
- Native engine tests
- Web export generation
- Browser automation tests
- Artifact deployment

See [VALIDATION.md](VALIDATION.md) for detailed technical test results.

---

## Contributing

Midnight Hospital welcomes contributions from the game development community.

### How to Contribute

**Report Bugs**
- Open a GitHub Issue with the bug report template
- Include your system specs, browser/platform, reproduction steps and screenshots

**Suggest Features**
- Discuss your idea in GitHub Discussions before implementing
- Open a feature request issue if no discussion exists

**Submit Code**
- Create a feature branch: `git checkout -b feature/my-enhancement`
- Make meaningful commits with clear messages
- Include test evidence with pull requests
- Reference related issues in your PR description

### Areas for Contribution
- **Godot Development** - New features, optimizations, refactoring
- **GDScript** - Code improvements and performance
- **Game Design** - Level design, puzzle design, narrative
- **Audio** - Sound design, music, procedural audio improvements
- **Art & 3D** - Environment modeling, visual polish
- **Testing** - Cross-browser testing, performance profiling
- **Documentation** - Guides, tutorials, developer documentation
- **Accessibility** - Additional accessibility features
- **Browser Support** - Compatibility improvements

### Pull Request Process
1. Fork the repository
2. Create a feature branch
3. Make your changes with clear commits
4. Run validation: `node tools/validate_project.cjs Godot`
5. Submit a pull request with a descriptive summary
6. Address feedback from maintainers
7. Maintainer approval required before merging

### Code Standards
- Follow GDScript conventions from [Godot Documentation](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/style_guide.html)
- Include comments for non-obvious logic
- Maintain existing code style and structure
- Test changes locally before submitting
- Include relevant issue/PR references in commit messages

---

## Support the Project

If you enjoyed Midnight Hospital or found its Godot implementation interesting:

- â­ **Star the repository** to show your support
- ðŸ› **Report bugs** to help improve the game
- ðŸ’¬ **Share feedback** in Discussions or Issues
- ðŸ”— **Share the game** with friends and game developers
- ðŸ“ **Contribute** improvements back to the community

Your engagement helps make Midnight Hospital better for everyone!

---

## Credits & Asset Attribution

**Midnight Hospital** is built entirely with original content:

- **Game Design & Development** - Arjun Selvakumar
- **GDScript Programming** - Arjun Selvakumar  
- **3D Art & Environment** - Procedurally generated original models
- **Audio Design & Synthesis** - Original procedural audio
- **UI/UX Design** - Original layouts and interfaces

### Attribution
- **Godot Engine** - [godotengine.org](https://godotengine.org) (MIT License)
- **GitHub Actions** - Automated CI/CD workflows
- **GitHub Pages** - Web hosting for browser version

See [docs/ASSETS.md](docs/ASSETS.md) for detailed asset provenance and generation methodology.

---

## License & Usage

**No open-source license has been assigned to this project.** 

The game and its source code are provided for:
- **Educational purposes** - Learning Godot, game development, and game AI
- **Personal use** - Playing and running locally
- **Evaluation** - Reviewing the codebase and architecture

**Redistribution, modification and commercial use require explicit permission.**

---

## Roadmap

**v0.6.1** âœ… â€” Original hospital chapter checkpoint
**v1.0.0** âœ… â€” Public five-chapter campaign with multiple endings
**v1.1.0 The Haunting** â³ â€” Storytelling and supernatural polish candidate; validation and audio provenance remain open
**Future** â€” Additional chapters, expanded story, desktop releases, additional platforms

---

## Get Started

**Ready to explore?** ðŸ‘‰ [**Play Midnight Hospital in Your Browser**](https://arjunselvakumar93.github.io/Midnight-Hospital/)

**Want to explore the code?** ðŸ‘‰ Clone the repository and open it in Godot 4.7.2

**Found a bug?** ðŸ‘‰ [Open an Issue](https://github.com/arjunselvakumar93/Midnight-Hospital/issues)

---

## Technical Contact

For technical questions about Godot implementation, GDScript patterns, game AI or the development process, feel free to open an issue or start a discussion in the repository.

---

#GameDev #IndieGameDev #GodotEngine #Godot4 #GDScript #HorrorGame #SurvivalHorror #PsychologicalHorror #IndieHorror #GameAI #WebGame #GameDevelopment #FirstPerson #3DGame

## v1.1.0 Navigation Usability Candidate

This unpublished candidate adds player-controlled guidance across all five chapters:

- Live objective metadata names the destination, needed item, prerequisite and completion condition.
- Optional H route uses the chapter's baked navigation mesh and batched floor indicators.
- M opens a schematic map showing discovered rooms, player heading, objective and door states. It is not a surveyed floor plan.
- J progressively reveals hints; the strongest explicit hint can reveal the Chapter 1 keypad code.
- Story, Normal and Nightmare guidance defaults, route/marker toggles and map detail preferences are saved independently.
- Guidance reads the existing campaign state and does not change puzzle, ending or enemy rules.

These screenshots were captured in a local Chromium run of the candidate. They are genuine game captures, not part of the currently published v1.0.0 build.

![Candidate objective marker](docs/screenshots/navigation-objective.png)
![Candidate optional floor route](docs/screenshots/navigation-route.png)
![Candidate schematic map](docs/screenshots/navigation-map.png)

The local Godot validator passed **538 gameplay assertions** plus editor import and headless runtime validation. The expanded Chromium harness passed **44 scenarios** with no critical console errors or failed resource responses. Test coverage and limitations, including short uncontrolled frame samples and the uncompleted human campaign review, are recorded in [VALIDATION.md](VALIDATION.md). This branch is a development candidate; it has not been merged, tagged, published or manually approved.