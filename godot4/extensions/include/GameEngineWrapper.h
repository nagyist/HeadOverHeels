// Head over Heels - Godot 4 GDExtension
// Copyright © 2026 Douglas Mencken dougmencken@gmail.com
// Game engine wrapper - bridges original game logic with Godot

#ifndef GAMEENGINEWRAPPER_H
#define GAMEENGINEWRAPPER_H

#include <godot_cpp/classes/node.hpp>
#include <godot_cpp/variant/string.hpp>
#include <memory>

namespace headoverheels {

class GameEngineRenderer;

/**
 * Core game engine state wrapper
 * Encapsulates all the original Head over Heels game logic
 * while providing a Godot-friendly interface
 */
class GameEngineWrapper : public godot::Node {
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-parameter"
    GDCLASS(GameEngineWrapper, godot::Node)
#pragma GCC diagnostic pop

public:
    GameEngineWrapper();
    ~GameEngineWrapper();

    // Godot lifecycle
    void _ready() override;
    void _process(double delta) override;

    // Game control
    void initialize_game();
    void shutdown_game();
    
    void start_new_game();
    void load_game(const godot::String& save_file);
    void save_game(const godot::String& save_file);
    
    // Game state
    bool is_running() const { return game_running; }
    bool is_paused() const { return game_paused; }
    bool is_in_menu() const { return in_menu; }
    
    void set_paused(bool paused);
    void toggle_pause();
    
    // Configuration
    void set_room(const godot::String& room_name);
    void set_language(const godot::String& language_code);
    
    // Animation/Update
    double get_game_time() const { return game_time; }
    void update_game_state(double delta_time);
    void render_game();

    // Audio control
    void set_master_volume(float volume);
    void set_music_enabled(bool enabled);
    void set_sound_effects_enabled(bool enabled);

    // Settings
    void set_fullscreen(bool enabled);
    void get_screen_size(uint32_t& width, uint32_t& height) const;

    static void _bind_methods();

private:
    GameEngineRenderer* renderer = nullptr;
    
    bool game_running = false;
    bool game_paused = false;
    bool in_menu = true;
    
    double game_time = 0.0;
    double accumulated_time = 0.0;
    const double FIXED_TIMESTEP = 1.0 / 60.0; // 60 FPS game update
    
    godot::String current_room;
    godot::String current_language;

    void process_game_input(godot::Ref<godot::InputEvent> event);
    void update_game_logic(double delta);
    void setup_renderer();
};

} // namespace headoverheels

#endif // GAMEENGINEWRAPPER_H
