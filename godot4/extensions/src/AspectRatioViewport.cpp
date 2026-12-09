// Head over Heels - Godot 4 GDExtension
// Copyright © 2026 Douglas Mencken dougmencken@gmail.com
// Aspect ratio viewport implementation

#include "AspectRatioViewport.h"
#include <godot_cpp/core/class_db.hpp>

using namespace godot;

namespace headoverheels {

AspectRatioViewport::AspectRatioViewport() {
    set_name("AspectRatioViewport");
}

AspectRatioViewport::~AspectRatioViewport() {
}

void AspectRatioViewport::_ready() {
    // Phase 2: Viewport setup and configuration
}

void AspectRatioViewport::_process([[maybe_unused]] double delta) {
    // Phase 2: Handle resize events
}

void AspectRatioViewport::set_base_size(uint32_t width, uint32_t height) {
    base_width = width;
    base_height = height;
}

void AspectRatioViewport::set_target_aspect_ratio(float width_ratio, float height_ratio) {
    if (width_ratio > 0 && height_ratio > 0) {
        aspect_ratio_w = width_ratio;
        aspect_ratio_h = height_ratio;
    }
}

Vector2i AspectRatioViewport::get_safe_viewport_size() const {
    Vector2i safe_size(base_width, base_height);
    
    // Enforce minimum
    if (safe_size.x < 960) safe_size.x = 960;
    if (safe_size.y < 540) safe_size.y = 540;
    
    return safe_size;
}

Rect2i AspectRatioViewport::get_safe_render_area() const {
    Vector2i safe_size = get_safe_viewport_size();
    return Rect2i(0, 0, safe_size.x, safe_size.y);
}

void AspectRatioViewport::_bind_methods() {
    ClassDB::bind_method(D_METHOD("set_base_size", "width", "height"), &AspectRatioViewport::set_base_size);
    ClassDB::bind_method(D_METHOD("set_target_aspect_ratio", "width_ratio", "height_ratio"), &AspectRatioViewport::set_target_aspect_ratio);
    
    ClassDB::bind_method(D_METHOD("get_safe_viewport_size"), &AspectRatioViewport::get_safe_viewport_size);
    ClassDB::bind_method(D_METHOD("get_safe_render_area"), &AspectRatioViewport::get_safe_render_area);
}

} // namespace headoverheels
