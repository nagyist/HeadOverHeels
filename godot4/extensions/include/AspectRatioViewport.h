// Head over Heels - Godot 4 GDExtension
// Copyright © 2026 Douglas Mencken dougmencken@gmail.com
// Aspect ratio aware viewport control

#ifndef ASPECTRATIOVIEWPORT_H
#define ASPECTRATIOVIEWPORT_H

#include <godot_cpp/classes/sub_viewport_container.hpp>
#include <godot_cpp/classes/sub_viewport.hpp>
#include <godot_cpp/variant/vector2i.hpp>

namespace headoverheels {

/**
 * Specialized viewport container that enforces aspect ratio constraints
 * Prevents all pitfalls related to resolution and aspect ratio distortion
 * 
 * Ensures:
 * - 16:9 aspect ratio is always maintained
 * - Isometric projection is never stretched
 * - Letterboxing/pillarboxing is applied when needed
 * - Window resizing doesn't break the viewport
 */
class AspectRatioViewport : public godot::SubViewportContainer {
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-parameter"
    GDCLASS(AspectRatioViewport, godot::SubViewportContainer)
#pragma GCC diagnostic pop

public:
    AspectRatioViewport();
    ~AspectRatioViewport();

    // Godot lifecycle
    void _ready() override;
    void _process(double delta) override;

    // Configuration
    void set_base_size(uint32_t width, uint32_t height);
    void set_target_aspect_ratio(float width_ratio, float height_ratio);

    // Size information
    godot::Vector2i get_safe_viewport_size() const;
    godot::Rect2i get_safe_render_area() const;

    static void _bind_methods();

private:
    uint32_t base_width = 1920;
    uint32_t base_height = 1080;
    
    float aspect_ratio_w = 16.0f;
    float aspect_ratio_h = 9.0f;
    
    godot::SubViewport* viewport = nullptr;

    void update_viewport_size();
    void ensure_aspect_ratio_on_resize();
};

} // namespace headoverheels

#endif // ASPECTRATIOVIEWPORT_H
