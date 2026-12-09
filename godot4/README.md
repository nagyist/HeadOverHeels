# Head over Heels - Godot 4.1+ Migration

This directory contains the Godot 4.1+ engine migration of the isometric puzzle game "Head over Heels" originally developed by Jon Ritman and Bernie Drummond.

## Overview

The refactoring maintains all original game functionality while modernizing to Godot 4 with C++ GDExtension bindings for performance-critical rendering and game logic.

### Key Architecture

```
godot4/
├── project/              # Main Godot project
│   ├── scenes/          # Godot scene files
│   ├── scripts/         # GDScript files (UI, game flow)
│   ├── assets/          # Images, audio, data files
│   ├── bin/             # Compiled GDExtension libraries (built output)
│   └── project.godot    # Project configuration
├── extensions/          # C++ GDExtension source
│   ├── include/         # Header files
│   ├── src/             # Implementation files
│   ├── CMakeLists.txt   # Build configuration
│   └── godot-cpp/       # GodotCPP submodule (downloaded at build)
└── build-*.sh/bat       # Platform-specific build scripts
```

## Aspect Ratio Management

**Critical**: This implementation prevents all aspect ratio and resolution pitfalls through:

1. **Enforced 16:9 Aspect Ratio**: The isometric projection is locked to 16:9 (1920×1080 base)
2. **Safe Render Area**: A `AspectRatioConstraint` class ensures safe rendering dimensions
3. **Letterboxing**: Automatic black borders when window doesn't match 16:9
4. **SubViewport Scaling**: Godot's SubViewportContainer handles scaling without distortion
5. **Minimum Size Enforcement**: No resolution below 960×540 to maintain quality

### Aspect Ratio Safety Features

- `AspectRatioConstraint::calculateSafeDimensions()` - Computes safe render size
- `AspectRatioConstraint::calculateSafeRenderArea()` - Provides centering + padding
- `AspectRatioViewport` - Godot Control that enforces ratio on resize
- Game always renders to internal 1920×1080 buffer
- Final output scaled to fit window while preserving aspect

## Building

### Prerequisites

**All Platforms:**
- **Godot 4.1+** ([Download](https://godotengine.org/download) | [Snap](https://godotengine.org/download) | `brew install godot`)
- **CMake 3.20+**
- **Git** (for cloning godot-cpp)

**macOS (Apple Silicon):**
```bash
brew install cmake
```

**Linux (Ubuntu/Debian):**
```bash
sudo apt install build-essential cmake git
```

**Windows:**
- Visual Studio 2022 with C++ build tools
- CMake from https://cmake.org/download/

### Build Instructions

#### macOS
```bash
cd godot4
chmod +x build-macos.sh
./build-macos.sh Debug    # For editor (includes debug symbols)
```

Or:
```bash
./build-macos.sh Release  # For distribution (optimized)
```

#### Linux
```bash
cd godot4
chmod +x build-linux.sh
./build-linux.sh Debug    # For editor
```

Or:
```bash
./build-linux.sh Release  # For distribution
```

#### Windows
```cmd
cd godot4
build-windows.bat Debug    # For editor
```

Or:
```cmd
build-windows.bat Release  # For distribution
```

### Output

Build artifacts are placed in:
```
godot4/project/bin/libgodot_headoverheels.{platform}.{build_type}.{arch}.{ext}
```

Examples:
- `libgodot_headoverheels.macos.debug.arm64.dylib` (Godot Editor on macOS)
- `libgodot_headoverheels.macos.release.arm64.dylib` (Distribution on macOS)
- `libgodot_headoverheels.linux.debug.x86_64.so` (Godot Editor on Linux)
- `libgodot_headoverheels.linux.release.x86_64.so` (Distribution on Linux)
- `libgodot_headoverheels.windows.debug.x86_64.dll` (Godot Editor on Windows)
- `libgodot_headoverheels.windows.release.x86_64.dll` (Distribution on Windows)

**For Godot Editor:** Use the `debug` build (includes debugging symbols)
**For Packaged Games:** Use the `release` build (optimized, smaller size)

## Running the Game

### From Godot Editor
```bash
godot --editor godot4/project
```

Then press Play or F5 to run.

### Standalone Executable
```bash
godot godot4/project
```

## GDExtension Classes

### GameEngineRenderer
Manages isometric rendering with aspect ratio safety:
- `set_viewport_size(width, height)` - Update viewport
- `clear_render_target()` - Clear frame
- `render_frame()` / `present()` - Render and display
- Built-in letterboxing for non-16:9 displays

### GameEngineWrapper
Wraps the core game engine (game logic, state, input):
- `initialize_game()` - Setup game state
- `start_new_game()` / `load_game(file)` - Game control
- `is_running()`, `is_paused()`, `is_in_menu()` - State queries
- `set_language()`, `set_master_volume()` - Configuration
- Fixed 60 FPS update with smooth rendering

### AspectRatioViewport
Godot SubViewportContainer that enforces aspect ratio:
- Prevents stretching when window resized
- Automatic letterboxing/pillarboxing
- Minimum size constraints (960×540)
- Safe render area calculation

## GDScript/UI System

Replaces the original C++ Widget/Slide system with Godot's CanvasLayer and Control nodes:

- `main_controller.gd` - Game orchestration and state
- `main_menu.gd` - Main menu UI (replaces GuiManager)
- Supports game pause, settings, save/load

## Cross-Platform Build Matrix

| Platform | Architecture | Status | Output |
|----------|--------------|--------|--------|
| macOS | arm64 (M1+) | ✅ Ready | .dylib |
| macOS | x86_64 | Planned | .dylib |
| Linux | x86_64 | ✅ Ready | .so |
| Windows | x86_64 | ✅ Ready | .dll |

## Migration Notes

### From Allegro to Godot

1. **Rendering**: Allegro → Godot RenderingServer via GDExtension
2. **Input**: Allegro keyboard → Godot InputMap
3. **Audio**: libogg/libvorbis → Godot AudioStreamPlayer
4. **UI**: Custom Widget system → GDScript + Godot Control nodes
5. **Threading**: Allegro → Godot threading (if needed)

### Game Engine Core

The original game engine logic remains largely unchanged:
- Isomot engine for isometric projection
- GameMap and room system
- Item and entity management
- Physics and collision detection
- Save/load system

Only the rendering adapter and UI have been replaced.

## Configuration

### Game Preferences
Stored in `game_preferences` dict in `main_controller.gd`:
```gdscript
var game_preferences = {
    "language": "eng_USA",
    "master_volume": 0.8,
    "music_enabled": true,
    "sfx_enabled": true,
    "fullscreen": false,
    "screen_width": 1920,
    "screen_height": 1080
}
```

### Resolution Constraints

- **Minimum**: 960×540 (2× downscale from base)
- **Base**: 1920×1080 (16:9)
- **Aspect Ratio**: Always 16:9 (letterboxing applied if needed)

## Troubleshooting

### Build fails with "godot-cpp not found"
The build system automatically clones godot-cpp. Ensure you have internet and git installed.

### Library not loading in Godot
1. Check `project/headoverheels.gdextension` paths match compiled output
2. Verify Godot version is 4.1+
3. Ensure correct architecture (arm64 for M1 Mac, x86_64 for Intel/Linux/Windows)

### Aspect ratio issues
- Verify `AspectRatioConstraint::BASE_WIDTH` and `BASE_HEIGHT` are 1920×1080
- Check `AspectRatioViewport` is in the scene tree
- In Godot, set project settings: Display → Window → Stretch Mode = "canvas_items"

## Contributing

When adding new features:
1. UI and game flow → GDScript in `godot4/project/scripts/`
2. Performance-critical rendering → C++ GDExtension in `godot4/extensions/src/`
3. Aspect ratio changes → Update `AspectRatioConstraint` in `GameEngineRenderer.h`
4. New GDExtension classes → Register in `hoh_library_init.cpp`

## License

Same as original: GNU General Public License v3.0
