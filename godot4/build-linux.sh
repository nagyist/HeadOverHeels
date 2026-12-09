#!/bin/bash

# Head over Heels - Godot 4 Build Script for Linux (x86_64)
# Builds the GDExtension and prepares the Godot project

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
GODOT4_DIR="$PROJECT_ROOT/godot4"
EXTENSIONS_DIR="$GODOT4_DIR/extensions"
PROJECT_DIR="$GODOT4_DIR/project"

BUILD_TYPE="${1:-Release}"
GODOT_BIN="${GODOT_BINARY:-godot}"

echo "=================================================="
echo "Head over Heels - Godot 4 Linux Build"
echo "=================================================="
echo "Build Type: $BUILD_TYPE"
echo "Project Root: $PROJECT_ROOT"
echo ""

# Check for required tools
if ! command -v cmake &> /dev/null; then
    echo "ERROR: cmake not found"
    echo "Install with: sudo apt install cmake"
    exit 1
fi

if ! command -v g++ &> /dev/null; then
    echo "ERROR: g++ not found"
    echo "Install with: sudo apt install build-essential"
    exit 1
fi

if ! command -v godot &> /dev/null; then
    echo "⚠️  WARNING: Godot not found in PATH"
    echo "Install with: snap install godot --classic"
    echo "Or download from: https://godotengine.org/download"
    echo ""
    echo "Continuing with C++ build (you'll need Godot to run the game)..."
    echo ""
fi

# Get godot-cpp if not present
if [ ! -d "$EXTENSIONS_DIR/godot-cpp" ]; then
    echo "Downloading godot-cpp..."
    cd "$EXTENSIONS_DIR"
    git clone https://github.com/godotengine/godot-cpp.git --depth 1 --branch 4.1
    cd -
fi

# Create build directory
BUILD_DIR="$EXTENSIONS_DIR/build"
mkdir -p "$BUILD_DIR"

echo "Building GDExtension..."
echo "Build directory: $BUILD_DIR"
echo "godot-cpp location: $EXTENSIONS_DIR/godot-cpp"
echo ""

cd "$BUILD_DIR"

# Generate build files
cmake -DCMAKE_BUILD_TYPE="$BUILD_TYPE" \
       -DCMAKE_CXX_COMPILER=g++ \
       -DCMAKE_C_COMPILER=gcc \
       ..

# Build
echo "Compiling..."
cmake --build . --config "$BUILD_TYPE" -j $(nproc)

echo ""
echo "GDExtension build complete!"

# Library is already in project/bin/ (set by CMakeLists.txt)
echo "✓ GDExtension library ready in project/bin/"

# Check if Godot is available
if command -v $GODOT_BIN &> /dev/null; then
    echo ""
    echo "=================================================="
    echo "Launching Godot Editor..."
    echo "=================================================="
    cd "$PROJECT_DIR"
    $GODOT_BIN --editor . &
else
    echo ""
    echo "=================================================="
    echo "Build complete!"
    echo "=================================================="
    echo "To test the project:"
    echo "1. Open the project in Godot 4.1+"
    echo "   godot --editor $PROJECT_DIR"
    echo ""
    echo "2. Or run the game:"
    echo "   godot $PROJECT_DIR"
fi
