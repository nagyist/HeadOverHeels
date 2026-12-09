# Godot 4 Integration Guide - Head over Heels

This guide explains how to integrate the original Head over Heels game engine with the Godot 4 GDExtension.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│              Godot 4 Editor & Runtime                        │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  GDScript Layer (UI, Game Flow)                     │   │
│  │  - main_controller.gd (orchestration)              │   │
│  │  - main_menu.gd (UI)                               │   │
│  │  - Game state management                           │   │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────────┐
│          C++ GDExtension Layer (Performance)                 │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  GameEngineWrapper                                  │   │
│  │  - Game state & lifecycle                          │   │
│  │  - Input handling                                  │   │
│  │  - 60 FPS update loop                             │   │
│  └──────────────────────────────────────────────────────┘   │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  GameEngineRenderer + AspectRatioViewport         │   │
│  │  - 16:9 Aspect ratio enforcement                  │   │
│  │  - Safe render area calculation                   │   │
│  │  - Letterbox/pillarbox rendering                 │   │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────────┐
│        Original Game Engine (to be integrated)               │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  Core Game Logic                                   │   │
│  │  - GameManager, GameMap, Room system              │   │
│  │  - Isomot isometric engine                       │   │
│  │  - Item, entity, physics management              │   │
│  │  - Save/load system                              │   │
│  └──────────────────────────────────────────────────────┘   │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  Rendering Abstraction                            │   │
│  │  - Replace WrappersAllegro with GDExtension       │   │
│  │  - Pixel buffer → Godot Image/Texture            │   │
│  └──────────────────────────────────────────────────────┘   │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  Audio System                                      │   │
│  │  - Replace libogg/libvorbis with Godot Audio       │   │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

## Integration Steps

### Step 1: Create Rendering Abstraction

Current: Direct Allegro calls in `main.cpp`, `GameManager.cpp`, `Picture.cpp`

Target: Abstract rendering interface

**File**: `godot4/extensions/include/RenderingAbstraction.h`

```cpp
namespace headoverheels {

class IRenderTarget {
public:
    virtual ~IRenderTarget() = default;
    
    virtual void clear(const Color& color) = 0;
    virtual void draw_image(const Image& image, int x, int y) = 0;
    virtual void draw_rect(const Rect& rect, const Color& color) = 0;
    virtual void present() = 0;
};

class GodotRenderTarget : public IRenderTarget {
private:
    godot::Ref<godot::Image> buffer;
    GameEngineRenderer* renderer;
    
public:
    GodotRenderTarget(GameEngineRenderer* r);
    void clear(const Color& color) override;
    void draw_image(const Image& image, int x, int y) override;
    void present() override;
};

} // namespace headoverheels
```

### Step 2: Adapt Game Engine

**Modify** `source/WrappersAllegro.hpp` and `source/WrappersAllegro.cpp`:

```cpp
// Before (Allegro-specific)
#include <allegro5/allegro.h>
class Pict { ALLEGRO_BITMAP* bitmap; };

// After (Abstraction layer)
#include "RenderingAbstraction.h"
class Pict { 
    std::shared_ptr<IRenderTarget> render_target;
};
```

### Step 3: Update Main Game Loop

**Current** `source/main.cpp`:
```cpp
int main(int argc, char** argv) {
    allegro::init();
    while (true) {
        // Allegro-based rendering
        GameManager::getInstance().drawOnScreen(...);
    }
}
```

**Target** GDScript in `game_engine_wrapper.gd`:
```gdscript
func _process(_delta: float):
    if game_running:
        # GDExtension C++ calls
        game_engine.update_game_state(delta)
        game_engine.render_frame()
```

### Step 4: Audio System Bridge

**Replace** `source/SoundManager.cpp` audio calls:

```cpp
// Before
#include <alogg/alogg.h>  // libogg bindings

// After
class GodotSoundManager {
    void play_music(const String& file) {
        auto stream = AudioStreamOggVorbis::load(file);
        godot::AudioStreamPlayer::play();
    }
};
```

### Step 5: Input System

**Create** `godot4/extensions/src/InputAdapter.cpp`:

```cpp
class InputAdapter {
private:
    GameManager* game_engine;
    
public:
    void on_input_event(const InputEvent* event) {
        Ref<InputEventKey> key = dynamic_cast<InputEventKey*>(event);
        if (key) {
            game_engine->handle_key(key->get_scancode(), key->is_pressed());
        }
    }
};
```

Integrate into `GameEngineWrapper::_input()`:

```cpp
void GameEngineWrapper::_input(Ref<InputEvent> event) {
    // Forward to game engine
    input_adapter.on_input_event(event);
}
```

## Implementation Priority

### Phase 1: Core Engine Setup
1. ✅ Create GDExtension foundation (done)
2. Create rendering abstraction interface
3. Compile original game engine as library
4. Link game library to GDExtension
5. Basic frame rendering to Godot

### Phase 2: Game Integration
1. Adapt input system to Godot InputMap
2. Implement save/load file handling
3. Connect room loading/unloading
4. Item management and physics
5. Character control and animation

### Phase 3: Audio & Polish
1. Audio manager integration
2. Music playback via Godot
3. Sound effects cuing
4. UI transitions and animations
5. Performance optimization

### Phase 4: Multiplayer & Features
1. Networking (if planned)
2. Settings/preferences UI
3. Leaderboards (if planned)
4. Platform-specific features

## Code Examples

### Example 1: Game Frame Update

```cpp
// In GameEngineWrapper::_process(double delta)
void GameEngineWrapper::_process(double delta) {
    if (game_running && !game_paused) {
        accumulated_time += delta;
        
        while (accumulated_time >= FIXED_TIMESTEP) {
            // Call original game update
            game_manager.update();
            
            // Update physics
            game_map.update_physics(FIXED_TIMESTEP);
            
            // Update entities
            room.update_entities(FIXED_TIMESTEP);
            
            accumulated_time -= FIXED_TIMESTEP;
        }
    }
    
    // Render current state
    render_game();
}
```

### Example 2: Room Loading

```cpp
// In GameEngineWrapper::set_room(const String& room_name)
void GameEngineWrapper::set_room(const String& room_name) {
    std::string room_file = room_name.utf8().get_data();
    
    // Load room from XML (original system)
    auto room_descriptor = RoomMaker::load_room(room_file);
    
    // Build room in game engine
    GameMap::getInstance().clear();
    GameMap::getInstance().load_room(room_descriptor);
    
    // Setup renderer for this room
    camera.reset_position();
    renderer->clear_render_target();
}
```

### Example 3: Character Input

```cpp
// In InputAdapter::process_keyboard(KeyCode key, bool pressed)
void InputAdapter::process_keyboard(KeyCode key, bool pressed) {
    AvatarItem& avatar = GameManager::active_player();
    
    switch(key) {
        case GODOT_KEY_UP:
            avatar.move_north(pressed);
            break;
        case GODOT_KEY_DOWN:
            avatar.move_south(pressed);
            break;
        case GODOT_KEY_LEFT:
            avatar.move_west(pressed);
            break;
        case GODOT_KEY_RIGHT:
            avatar.move_east(pressed);
            break;
        case GODOT_KEY_SPACE:
            if (pressed) avatar.jump();
            break;
    }
}
```

## Data Flow Diagram

```
User Input
    ↓
InputMap (Godot)
    ↓
GameEngineWrapper::_input()
    ↓
InputAdapter
    ↓
GameManager::handle_key()
    ↓
Character Movement
    ↓
GameMap::Physics Update
    ↓
GameEngineRenderer::render_frame()
    ↓
Draw to Godot Image
    ↓
Present to Viewport
    ↓
Display on Screen
```

## Common Pitfalls to Avoid

1. **Thread Safety**
   - Don't call GameManager from multiple threads
   - Godot _process() runs in main thread → safe

2. **Memory Management**
   - Use Godot object lifecycle (memdelete)
   - Don't mix new/delete with Godot patterns

3. **Aspect Ratio Changes**
   - Always use `AspectRatioConstraint::calculateSafeDimensions()`
   - Never assume viewport size = render size

4. **Save Game Compatibility**
   - Keep original savegame format if possible
   - Validate loaded data for version compatibility

5. **Performance**
   - 60 FPS target: ~16.67ms per frame
   - Profiling: Godot's built-in profiler
   - Physics should be deterministic (fixed timestep)

## Testing Checklist

- [ ] Game initializes without crashes
- [ ] Viewport resizes without aspect ratio distortion
- [ ] New game loads first room correctly
- [ ] Character responds to keyboard input
- [ ] Items can be picked up and interacted with
- [ ] Room transitions work smoothly
- [ ] Save game works and can be loaded
- [ ] Audio plays (music and SFX)
- [ ] 60 FPS maintained on target platforms
- [ ] No memory leaks during gameplay
- [ ] Settings persist (language, volume, etc.)

## Resources

- Godot 4.1 Documentation: https://docs.godotengine.org/
- GDExtension API: https://docs.godotengine.org/en/stable/tutorials/scripting/gdextension/
- My original project structure in `source/`
