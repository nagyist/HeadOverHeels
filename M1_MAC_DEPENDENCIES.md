# M1 Mac External Dependencies Guide

## Overview
This document describes how to manage and solve external C++ library dependencies for compiling HeadOverHeels on Apple Silicon (M1/M2/M3).

## Current Configuration

### Installed Libraries (via Homebrew)
Located in `/opt/homebrew/Cellar`:

| Library | Version | Location | Usage |
|---------|---------|----------|-------|
| allegro | 5.2.11.3 | `/opt/homebrew/Cellar/allegro/5.2.11.3` | Game engine |
| libogg | 1.3.6 | `/opt/homebrew/Cellar/libogg/1.3.6` | Audio codec |
| libpng | 1.6.56 | `/opt/homebrew/Cellar/libpng/1.6.56` | Image format |
| libvorbis | 1.3.7 | `/opt/homebrew/Cellar/libvorbis/1.3.7` | Audio compression |
| tinyxml2 | 11.0.0 | `/opt/homebrew/Cellar/tinyxml2/11.0.0` | XML parsing |
| zlib | 1.3.1 | `/opt/homebrew/Cellar/zlib/1.3.1` | Compression |

## Method 1: Installing Missing Dependencies via Homebrew

### Quick Install All
```bash
brew install allegro libogg libpng libvorbis tinyxml2 zlib
```

### Install Individual Libraries
```bash
# Game engine
brew install allegro

# Audio libraries
brew install libogg libvorbis

# Image processing
brew install libpng zlib

# Data format
brew install tinyxml2
```

### Verify Installation
```bash
brew list | grep -E 'allegro|libogg|libpng|libvorbis|zlib|tinyxml2'
```

## Method 2: Updating Library Versions

### Check for Updates
```bash
brew upgrade allegro libogg libpng libvorbis tinyxml2 zlib
```

### View Available Versions
```bash
brew info allegro  # Shows current and available versions
```

### Switch to Different Version
If you need a specific version:
```bash
brew install allegro@5.0  # Install specific major version if available
```

## Method 3: Building from Source

If a library isn't available via Homebrew or you need custom compilation:

```bash
# Clone the repository
git clone https://github.com/liballegro/allegro5.git
cd allegro5

# Configure for M1 Mac
mkdir build && cd build
cmake .. \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_INSTALL_PREFIX=/opt/homebrew/opt/allegro

# Build and install
make -j4
sudo make install
```

## Method 4: Using pkg-config for Detection

### Verify Libraries are Discoverable
```bash
pkg-config --list-all | grep -E 'allegro|ogg|vorbis|png'
```

### Get Compiler/Linker Flags
```bash
# Get compilation flags
pkg-config --cflags allegro-5

# Get linker flags
pkg-config --libs allegro-5

# Combined
pkg-config --cflags --libs allegro-5
```

### Troubleshooting pkg-config
If a library isn't found, update PKG_CONFIG_PATH:
```bash
export PKG_CONFIG_PATH="/opt/homebrew/opt/allegro/lib/pkgconfig:$PKG_CONFIG_PATH"
```

## Method 5: Manual Library Path Configuration

### In build-osx.sh
The script uses explicit paths for maximum control:

```bash
brewDir="/opt/homebrew/Cellar"

# Define each library path
a5path="${brewDir}/allegro/5.2.11.3"
libogg_path="${brewDir}/libogg/1.3.6"
libpng_path="${brewDir}/libpng/1.6.56"
libvorbis_path="${brewDir}/libvorbis/1.3.7"
tinyxml2_path="${brewDir}/tinyxml2/11.0.0"
zlib_path="${brewDir}/zlib/1.3.1"

# Use in configure
LDFLAGS="-L${a5path}/lib -L${libogg_path}/lib -L${libpng_path}/lib ..."
CPPFLAGS="-I${a5path}/include -I${libogg_path}/include ..."
```

### Finding Library Paths
When updating versions, find the new paths:
```bash
ls /opt/homebrew/Cellar/allegro/
# Output: 5.2.11.3

ls /opt/homebrew/Cellar/libogg/
# Output: 1.3.5 1.3.6
```

## Method 6: Symlinks for Version Flexibility

### Create Symlinks (optional)
```bash
# Instead of hardcoding versions, use symlinks
cd /opt/homebrew/Cellar

# Create convenience symlinks
ln -s libpng/1.6.56 libpng-current
ln -s allegro/5.2.11.3 allegro-current

# Update build-osx.sh to use these
libpng_path="${brewDir}/libpng-current"
```

This allows updating versions by just changing the symlink target.

## Common Issues & Solutions

### Issue 1: "library not found for -lallegro"
**Cause**: Library path not in LDFLAGS
**Solution**: 
```bash
# Verify library exists
ls /opt/homebrew/Cellar/allegro/5.2.11.3/lib/

# Add to build-osx.sh LDFLAGS
LDFLAGS="-L/opt/homebrew/Cellar/allegro/5.2.11.3/lib ..."
```

### Issue 2: "allegro.h file not found"
**Cause**: Include path not in CPPFLAGS
**Solution**:
```bash
# Verify header exists
ls /opt/homebrew/Cellar/allegro/5.2.11.3/include/

# Add to build-osx.sh CPPFLAGS
CPPFLAGS="-I/opt/homebrew/Cellar/allegro/5.2.11.3/include ..."
```

### Issue 3: "zlib is keg-only" warning
**Cause**: zlib not symlinked to /opt/homebrew
**Solution**: Just use absolute path (already done in build-osx.sh)
```bash
zlib_path="/opt/homebrew/Cellar/zlib/1.3.1"
```

### Issue 4: Clang compilation errors
**Cause**: Variable-length arrays (VLA) or deprecated copy operators
**Solution**: Already fixed in the code:
- VLAs replaced with `std::vector`
- Copy assignment operators explicitly defined
- Unused parameters marked with `/* name */`

## Updating Dependencies

### Step-by-step Update Process

1. **Update Homebrew**
   ```bash
   brew update && brew upgrade
   ```

2. **Check new versions**
   ```bash
   brew info allegro  # See what version is available
   ```

3. **Update build-osx.sh paths**
   ```bash
   # Old:
   a5path="${brewDir}/allegro/5.2.11.3"
   
   # New (if upgraded):
   a5path="${brewDir}/allegro/5.2.12.0"
   ```

4. **Clean rebuild**
   ```bash
   rm -rf source/Makefile config.status
   bash build-osx.sh
   ```

5. **Verify binary**
   ```bash
   file headoverheelsroot/game/bin/headoverheels
   # Should show: Mach-O 64-bit executable arm64
   ```

## Environment Variables for Advanced Users

### Building with Custom Compiler Flags
```bash
# In build-osx.sh, add optimization flags:
export CXXFLAGS="-O3 -march=native"
export LDFLAGS="$LDFLAGS -flto"  # Link-time optimization
```

### Debugging Symbol Info
```bash
# Keep debug symbols for troubleshooting
export CXXFLAGS="-g -O0"
```

## References

- **Homebrew**: https://brew.sh/
- **Allegro**: https://liballegro.org/
- **libpng**: http://www.libpng.org/
- **libogg/libvorbis**: https://xiph.org/
- **tinyxml2**: https://github.com/leethomason/tinyxml2

## Quick Reference Commands

```bash
# List all installed Homebrew packages
brew list

# Check for outdated packages
brew outdated

# Update specific library
brew upgrade libpng

# Show library details
brew info libpng

# Clean up old versions
brew cleanup

# Check for broken installations
brew doctor

# Visual dependency graph (if graphviz installed)
brew deps allegro --graph
```

## Notes for Future Maintainers

- **Apple Silicon**: All libraries are compiled as ARM64 native code
- **Compiler**: Using Apple Clang from Xcode (no GCC needed)
- **Library Linking**: Uses symlinked `/opt/homebrew/opt` paths for runtime, but build uses versioned paths
- **Architecture**: Binary confirms with `file` and `lipo` commands

---

**Last Updated**: April 4, 2026  
**M1 Mac Compilation Status**: ✅ Fully Working
