// Head over Heels - Godot 4 GDExtension
// Copyright © 2026 Douglas Mencken dougmencken@gmail.com
// Rendering abstraction layer for isometric engine

#ifndef GAMEENGINERENDERER_H
#define GAMEENGINERENDERER_H

#include <godot_cpp/classes/node2d.hpp>
#include <godot_cpp/classes/image.hpp>
#include <godot_cpp/classes/texture2d.hpp>
#include <godot_cpp/classes/sub_viewport.hpp>
#include <godot_cpp/classes/sub_viewport_container.hpp>
#include <godot_cpp/variant/vector2i.hpp>
#include <godot_cpp/variant/rect2i.hpp>
#include <memory>

namespace headoverheels {

/**
 * Aspect Ratio Constraint
 * All isometric rendering must maintain 16:9 aspect ratio (1920:1080)
 * This prevents stretching and distortion of the isometric perspective
 */
struct AspectRatioConstraint {
    static constexpr float ASPECT_RATIO = 16.0f / 9.0f; // 1.777...
    static constexpr uint32_t BASE_WIDTH = 1920;
    static constexpr uint32_t BASE_HEIGHT = 1080;
    
    /**
     * Calculate safe render dimensions maintaining aspect ratio
     * @param viewport_width Available width
     * @param viewport_height Available height
     * @return Dimensions that preserve 16:9 ratio and fit within available space
     */
    static godot::Vector2i calculateSafeDimensions(uint32_t viewport_width, uint32_t viewport_height);
    
    /**
     * Calculate letterbox/pillarbox padding
     * @param viewport_width Available width
     * @param viewport_height Available height
     * @return Rect2i with x,y offset and width,height for safe render area
     */
    static godot::Rect2i calculateSafeRenderArea(uint32_t viewport_width, uint32_t viewport_height);
};

/**
 * Renderer for the isometric game engine
 * Bridges between the original Allegro-based rendering and Godot 4's rendering
 */
class GameEngineRenderer : public godot::Node2D {
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-parameter"
    GDCLASS(GameEngineRenderer, godot::Node2D)
#pragma GCC diagnostic pop

public:
    GameEngineRenderer();
    ~GameEngineRenderer();

    // Godot lifecycle
    void _ready() override;
    void _process(double delta) override;
    void _draw() override;

    // Configuration
    void set_viewport_size(uint32_t width, uint32_t height);
    void set_fullscreen(bool fullscreen);
    void set_vsync_enabled(bool enabled);

    // Rendering control
    void clear_render_target();
    void render_frame();
    void present();

    // Game content rendering (called by game engine)
    /**
     * Copy game pixels to render target
     * @param pixels Image data (assumed to be in safe aspect ratio)
     * @param width Image width
     * @param height Image height
     * @param pitch Bytes per row
     */
    void update_game_pixels(const uint8_t* pixels, uint32_t width, uint32_t height, uint32_t pitch);

    // Getters
    uint32_t get_render_width() const { return render_width; }
    uint32_t get_render_height() const { return render_height; }
    uint32_t get_viewport_width() const { return viewport_width; }
    uint32_t get_viewport_height() const { return viewport_height; }

    static void _bind_methods();

private:
    uint32_t render_width = AspectRatioConstraint::BASE_WIDTH;
    uint32_t render_height = AspectRatioConstraint::BASE_HEIGHT;
    uint32_t viewport_width = AspectRatioConstraint::BASE_WIDTH;
    uint32_t viewport_height = AspectRatioConstraint::BASE_HEIGHT;
    
    godot::Rect2i safe_render_area;
    
    godot::Ref<godot::Image> game_image;
    godot::Ref<godot::Texture2D> game_texture;
    
    bool fullscreen_enabled = false;
    bool vsync_enabled = true;

    void update_safe_render_area();
    void ensure_render_texture();
};

} // namespace headoverheels

#endif // GAMEENGINERENDERER_H
