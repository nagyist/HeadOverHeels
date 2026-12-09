#!/bin/bash

# Head over Heels - Master Build Script
# Detects platform and runs appropriate build

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

BUILD_TYPE="${1:-Release}"

echo "Head over Heels - Godot 4 Master Build"
echo "======================================="
echo ""

# Check for Godot installation
if ! command -v godot &> /dev/null; then
    echo "⚠️  WARNING: Godot not found in PATH"
    echo ""
    echo "To install Godot 4.1+:"
    echo "  macOS:  brew install godot"
    echo "  Linux:  snap install godot --classic"
    echo "  Download: https://godotengine.org/download"
    echo ""
    echo "You can still build the C++ extension, but you won't be able to run the game."
    echo ""
fi

# Detect platform
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "Platform: macOS detected"
    ARCH=$(uname -m)
    if [[ "$ARCH" == "arm64" ]]; then
        echo "Architecture: Apple Silicon (arm64)"
    else
        echo "Architecture: Intel (x86_64)"
    fi
    
    BUILDER="$PROJECT_ROOT/godot4/build-macos.sh"
    if [ ! -f "$BUILDER" ]; then
        echo "ERROR: $BUILDER not found"
        exit 1
    fi
    
    chmod +x "$BUILDER"
    exec "$BUILDER" "$BUILD_TYPE"
    
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    echo "Platform: Linux detected"
    ARCH=$(uname -m)
    echo "Architecture: $ARCH"
    
    BUILDER="$PROJECT_ROOT/godot4/build-linux.sh"
    if [ ! -f "$BUILDER" ]; then
        echo "ERROR: $BUILDER not found"
        exit 1
    fi
    
    chmod +x "$BUILDER"
    exec "$BUILDER" "$BUILD_TYPE"
    
elif [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
    echo "Platform: Windows detected"
    
    BUILDER="$PROJECT_ROOT/godot4/build-windows.bat"
    if [ ! -f "$BUILDER" ]; then
        echo "ERROR: $BUILDER not found"
        exit 1
    fi
    
    exec "$BUILDER" "$BUILD_TYPE"
    
else
    echo "ERROR: Unsupported platform: $OSTYPE"
    exit 1
fi
