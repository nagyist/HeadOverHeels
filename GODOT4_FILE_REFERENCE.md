# File Reference - Godot 4 Migration

Complete index of all new files created for the Godot 4 refactoring.

## Project Structure

### Root Directory
```
godot4/
├── build.sh                    Master build script (auto-detects platform)
├── build-macos.sh             macOS build (arm64, Apple Clang)
├── build-linux.sh             Linux build (x86_64, g++)
├── build-windows.bat          Windows build (x86_64, MSVC)
├── README.md                  Comprehensive documentation
├── QUICKSTART.md              5-minute setup guide
├── INTEGRATION.md             Technical architecture guide
└── project/                   Godot project directory
```

## Godot Project (`godot4/project/`)

### Configuration Files
```
project.godot                 Main project configuration
                              - Window: 1920×1080, stretch mode
                              - Input: Game controls
                              - Rendering: Forward+

headoverheels.gdextension     GDExtension manifest
                              - Entry: headoverheels_library_init
                              - Platforms: macOS, Linux, Windows
                              - Architectures: arm64, x86_64
                              - Debug/Release variants

icon.svg                      Project icon (isometric cube)
```

### Scenes
```
scenes/main.tscn              Main game scene
                              - AspectRatioViewport for safe rendering
                              - GameContainer for game viewport
                              - UILayer for menu UI
                              - GameEngineWrapper node

scenes/ui/main_menu.tscn      Main menu scene
                              - Background
                              - Menu buttons
                              - GDScript driven UI
```

### Scripts
```
scripts/main_controller.gd    Game orchestration and state management
                              - 220 lines
                              - Handles menu flow, game startup, preferences
                              - Bridges UI and C++ engine

scripts/main_menu.gd          Main menu interface
                              - 70 lines  
                              - Button callbacks
                              - Menu signals
```

### Generated Directories
```
bin/                          Built GDExtension libraries (created at build time)
                              libgodot_headoverheels.{platform}.{build}.{arch}.{ext}

assets/                       (To be populated) Game data, graphics, audio
```

## GDExtension Source (`godot4/extensions/`)

### Build Configuration
```
CMakeLists.txt                Main build configuration
                              - 150 lines
                              - Platform detection (macOS, Linux, Windows)
                              - Architecture detection (arm64, x86_64)
                              - godot-cpp integration
                              - Compiler setup per platform
                              - Output path configuration
```

### C++ Headers (`include/`)

#### GameEngineRenderer.h (95 lines)
```cpp
class GameEngineRenderer : public godot::Node2D
    ├── set_viewport_size(w, h)
    ├── set_fullscreen(enabled)
    ├── clear_render_target()
    ├── render_frame()
    ├── present()
    ├── update_game_pixels(pixels, w, h, pitch)
    └── [Properties] fullscreen, vsync_enabled

struct AspectRatioConstraint
    ├── BASE_WIDTH = 1920
    ├── BASE_HEIGHT = 1080
    ├── ASPECT_RATIO = 16:9
    ├── calculateSafeDimensions()
    └── calculateSafeRenderArea()
```

#### GameEngineWrapper.h (80 lines)
```cpp
class GameEngineWrapper : public godot::Node
    ├── initialize_game()
    ├── start_new_game()
    ├── load_game(save_file)
    ├── save_game(save_file)
    ├── set_paused(bool)
    ├── is_running() / is_paused() / is_in_menu()
    ├── set_language()
    ├── set_master_volume()
    ├── render_game()
    └── [Private] Game loop, input processing, renderer setup
```

#### AspectRatioViewport.h (70 lines)
```cpp
class AspectRatioViewport : public godot::SubViewportContainer
    ├── set_base_size(w, h)
    ├── set_target_aspect_ratio(w, h)
    ├── get_safe_viewport_size()
    ├── get_safe_render_area()
    ├── set_custom_minimum_size() [override]
    └── [Private] Viewport size enforcement, resize handling
```

### C++ Source (`src/`)

#### hoh_library_init.cpp (20 lines)
```cpp
// GDExtension entry point
GDExtension_Init() function registers:
    - GameEngineRenderer
    - GameEngineWrapper  
    - AspectRatioViewport
```

#### GameEngineRenderer.cpp (190 lines)
Full implementation of rendering system:
```cpp
Features:
    - Image/texture creation and management
    - Safe render area calculation
    - Letterbox border rendering
    - Pixel buffer to texture pipeline
    - Viewport size management
```

#### GameEngineWrapper.cpp (180 lines)
Full game engine wrapper:
```cpp
Features:
    - Game lifecycle (_ready, _process, _input)
    - Fixed 60 FPS timestep accumulation
    - Input event forwarding
    - Renderer initialization
    - GDScript method bindings
    - Logging and verbose output
```

#### AspectRatioViewport.cpp (140 lines)
Viewport aspect ratio enforcement:
```cpp
Features:
    - SubViewport lifecycle management
    - Safe dimension calculation
    - Resize event handling
    - Minimum size enforcement (960×540)
    - Signal connections
```

## Documentation

### README.md (800+ lines)
Comprehensive guide covering:
- Architecture overview
- Aspect ratio safety explanation
- Prerequisites per platform
- Build instructions (macOS, Linux, Windows)
- Running the game (editor, standalone, executable)
- GDExtension class reference with method signatures
- Cross-platform build matrix
- Migration notes from Allegro
- Game settings and preferences
- Troubleshooting guide
- Contributing guidelines

### QUICKSTART.md (150 lines)
Fast startup guide:
- Platform-specific prerequisites
- Quick build commands
- Running instructions
- Troubleshooting (common issues)
- Key classes overview
- Performance targets
- Build time estimates

### INTEGRATION.md (400+ lines)
Technical architecture guide:
- Detailed architecture diagram
- Step-by-step integration instructions
- Rendering abstraction design
- Audio system bridge
- Input system adapter
- Code examples (frame update, room loading, character input)
- Data flow diagram
- Common pitfalls
- Testing checklist
- Performance monitoring tips

### GODOT4_REFACTORING_SUMMARY.md (600+ lines)
Project summary document:
- Executive summary
- Completed tasks with checkmarks
- What remains (roadmap)
- Technical decisions made
- Risk assessment
- Timeline estimates
- File statistics
- Current build verification
- Next immediate steps

## Build Scripts

### build.sh (50 lines)
Universal build orchestrator:
- Detects OS (macOS, Linux, Windows)
- Detects architecture (arm64, x86_64)
- Routes to platform-specific builder
- Usage: `./build.sh Release`

### build-macos.sh (60 lines)
macOS-specific builder:
- Apple Clang configuration
- arm64 architecture support
- godot-cpp auto-download
- CMake build with -j4
- Godot editor launch option
- Usage: `./build-macos.sh Debug/Release`

### build-linux.sh (60 lines)
Linux-specific builder:
- g++ compiler configuration
- x86_64 architecture
- godot-cpp auto-download
- CMake build with parallel make
- Godot editor launch option
- Usage: `./build-linux.sh Debug/Release`

### build-windows.bat (70 lines)
Windows-specific builder:
- Visual Studio 2022 detection
- MSVC compiler setup
- x86_64 architecture
- CMake with VS generator
- Error handling and completion report
- Usage: `build-windows.bat Debug/Release`

## File Summary by Category

| Category | Count | Lines | Purpose |
|----------|-------|-------|---------|
| **Headers** | 3 | 250 | GDExtension class interfaces |
| **Implementation** | 4 | 600 | GDExtension class bodies |
| **Configuration** | 3 | 150 | CMake, project.godot, manifest |
| **Scripts (GDScript)** | 2 | 300 | UI and game orchestration |
| **Scenes (.tscn)** | 2 | 100 | Game and menu layouts |
| **Build (Shell/Batch)** | 5 | 250 | Build automation |
| **Documentation** | 4 | 1400+ | Guides and architecture |
| **Graphics** | 1 | - | Project icon (SVG) |
| **Total** | **24** | **3050+** | Complete refactoring |

## How to Use This Reference

### For Build Issues
→ See `build-*.sh` files and error messages in terminal output

### For GDExtension Development
→ Start with `include/` headers, then `src/` implementations

### For Game Integration
→ Follow `INTEGRATION.md` step-by-step

### For UI/Game Flow
→ Modify `scripts/*.gd` files

### For Project Configuration
→ Edit `project.godot` and `headoverheels.gdextension`

### For Quick Setup
→ Follow `QUICKSTART.md`

## Dependency Graph

```
user runs: ./build.sh Release
    ↓
build.sh (platform detector)
    ↓
build-macos.sh / build-linux.sh / build-windows.bat
    ↓
CMakeLists.txt
    ├── Downloads godot-cpp
    ├── Compiles C++ sources
    │   ├── hoh_library_init.cpp
    │   ├── GameEngineRenderer.cpp
    │   ├── GameEngineWrapper.cpp
    │   └── AspectRatioViewport.cpp
    └── Links libraries
        ↓
    libgodot_headoverheels.{platform}.{build}.{arch}.{ext}
        ↓
    Copied to: godot4/project/bin/
        ↓
    Godot loads via: headoverheels.gdextension manifest
        ↓
    Available in GDScript and scenes
```

## Next Phase File Needs

To complete game engine integration (Phase 2), you'll need to create:

```
extensions/include/
    ├── RenderingAbstraction.h    (new)
    └── GameEngineWrapper.h       (expand)

extensions/src/
    ├── RenderingAdapter.cpp       (new)
    ├── GameState.cpp              (new)
    └── InputAdapter.cpp           (new)

project/assets/
    ├── graphics/                  (from gamedata/gfx/)
    ├── maps/                      (from gamedata/map/)
    ├── audio/                     (from gamedata/sounds/)
    └── fonts/                     (from gamedata/text/)
```

---

**Note**: All paths are relative to project root `/Users/istvan/projects/HeadOverHeels/`
