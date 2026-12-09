# Quick Start - Head over Heels Godot 4 Edition

Get the game running in 5 minutes.

## Prerequisites

### Install Godot 4.1+

Download from https://godotengine.org/download

Or install via package manager:

**macOS (Homebrew):**
```bash
brew install godot
```

**Linux (Snap):**
```bash
sudo snap install godot --classic
```

**Windows:** Download installer from https://godotengine.org/download

### Build Tools

Choose your platform:

### macOS
```bash
brew install cmake
# Ensure Apple Clang is installed (comes with Xcode Command Line Tools)
xcode-select --install
```

### Linux (Ubuntu/Debian)
```bash
sudo apt update
sudo apt install build-essential cmake git
```

### Windows
- Download and install Visual Studio 2022 Community (select C++ workload)
- Download and install CMake from https://cmake.org/download/

## Quick Build

### All Platforms
```bash
# Navigate to the godot4 directory
cd godot4

# Run the universal build script
chmod +x build.sh  # macOS/Linux only
./build.sh Debug    # For Godot Editor (debug symbols)
# OR
./build.sh Release  # For production (optimized)
```

Or platform-specific:

**macOS:**
```bash
chmod +x build-macos.sh
./build-macos.sh Release
```

**Linux:**
```bash
chmod +x build-linux.sh
./build-linux.sh Release
```

**Windows:**
```cmd
build-windows.bat Release
```

The build process will:
1. ✅ Clone godot-cpp if needed
2. ✅ Compile the GDExtension C++ code
3. ✅ Place the library in `project/bin/`
4. ✅ Optionally launch Godot Editor (if installed and Godot is in PATH)

**Note:** For Godot Editor, use `Debug` build. For packaged games, use `Release` build.

## Running the Game

### Option A: Godot Editor
```bash
godot --editor godot4/project
```
Then press **Play** or **F5**.

### Option B: Standalone
```bash
godot godot4/project
```

### Option C: Build Executable
In Godot: Project → Export Project → Create export preset

## What's New in Godot 4 Edition

- **Modern Engine**: Godot 4.1+ with better rendering
- **Safe Aspect Ratio**: No stretching or distortion (16:9 locked)
- **Cross-Platform**: macOS, Linux, Windows with same codebase
- **Responsive UI**: GDScript-based menus (replaces old C++ Widget system)
- **Clear Architecture**: Separation between C++ engine and GDScript UI

## First Run Checklist

- [ ] Godot editor opens without errors
- [ ] Game scene loads and displays
- [ ] Main menu appears
- [ ] "New Game" button starts the game
- [ ] Game window resizes without distortion

## Troubleshooting

### Build fails with "cmake not found"
Install CMake:
- macOS: `brew install cmake`
- Linux: `sudo apt install cmake`
- Windows: https://cmake.org/download/

### Library not found when launching Godot
1. Close Godot editor
2. Run build script again
3. Reopen Godot

### Aspect ratio looks wrong
Check project settings:
- Window → Stretch → Mode = "canvas_items"
- Window → Stretch → Aspect = "keep"

## Structure

```
godot4/
├── project/          # The actual Godot project
│   ├── scenes/      # Scene files (.tscn)
│   ├── scripts/     # GDScript files
│   └── bin/         # Compiled libraries (auto-generated)
├── extensions/      # C++ source code
└── build-*.sh       # Build scripts
```

## Next Steps

1. **Explore the code**: Check `godot4/extensions/include/` for C++ classes
2. **Study the architecture**: Read `INTEGRATION.md` for how it works
3. **Add features**: Modify GDScript in `scripts/` or C++ in `extensions/src/`
4. **Test thoroughly**: Try different screen sizes and resolutions

## Key Classes

**C++ (GDExtension):**
- `GameEngineRenderer` - Handles isometric rendering
- `GameEngineWrapper` - Game engine interface
- `AspectRatioViewport` - Resolution/aspect ratio safety

**GDScript:**
- `main_controller.gd` - Game orchestration
- `main_menu.gd` - Menu UI

## Build Time

Typical build times:
- First build (includes godot-cpp): 3-5 minutes
- Rebuilds: 30-60 seconds

## Questions?

See `README.md` for full documentation and `INTEGRATION.md` for architecture details.

## Performance

Target: **60 FPS** on all platforms
- Minimum: 16.67ms per frame
- Fixed timestep: 60 updates per second
- Rendering: Godot's 2D renderer via GDExtension

Happy gaming! 🎮
