// Head over Heels - Godot 4 GDExtension
// Copyright © 2026 Douglas Mencken dougmencken@gmail.com
// Rendering abstraction layer implementation

#include "GameEngineRenderer.h"
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/color.hpp>

using namespace godot;

namespace headoverheels {

Vector2i AspectRatioConstraint::calculateSafeDimensions(uint32_t viewport_width, uint32_t viewport_height) {
    float viewport_aspect = static_cast<float>(viewport_width) / static_cast<float>(viewport_height);
    
    Vector2i dimensions;
    
    if (viewport_aspect > ASPECT_RATIO) {
        dimensions.y = viewport_height;
        dimensions.x = static_cast<int>(viewport_height * ASPECT_RATIO);
    } else {
        dimensions.x = viewport_width;
        dimensions.y = static_cast<int>(viewport_width / ASPECT_RATIO);
    }
    
    // Enforce minimum size
    if (dimensions.x < 960) dimensions.x = 960;
    if (dimensions.y < 540) dimensions.y = 540;
    
    return dimensions;
}

Rect2i AspectRatioConstraint::calculateSafeRenderArea(uint32_t viewport_width, uint32_t viewport_height) {
    Vector2i safe_dims = calculateSafeDimensions(viewport_width, viewport_height);
    int offset_x = (viewport_width - safe_dims.x) / 2;
    int offset_y = (viewport_height - safe_dims.y) / 2;
    return Rect2i(offset_x, offset_y, safe_dims.x, safe_dims.y);
}

GameEngineRenderer::GameEngineRenderer() {
    set_name("GameEngineRenderer");
}

GameEngineRenderer::~GameEngineRenderer() {
}

void GameEngineRenderer::_ready() {
    update_safe_render_area();
}

void GameEngineRenderer::_process([[maybe_unused]] double delta) {
    // Phase 2: Resize event handling and updates
}

void GameEngineRenderer::_draw() {
    // Draw black background with safe render area
    Color black(0, 0, 0, 1);
    draw_rect(Rect2(0, 0, viewport_width, viewport_height), black);
    
    // Phase 2: Draw game texture with letterboxing
}

void GameEngineRenderer::set_viewport_size(uint32_t width, uint32_t height) {
    viewport_width = width;
    viewport_height = height;
    update_safe_render_area();
    queue_redraw();
}

void GameEngineRenderer::set_fullscreen([[maybe_unused]] bool fullscreen) {
    // Phase 2: Fullscreen support
}

void GameEngineRenderer::set_vsync_enabled([[maybe_unused]] bool enabled) {
    // Phase 2: VSync control
}

void GameEngineRenderer::clear_render_target() {
    // Phase 2: Rendering implementation
}

void GameEngineRenderer::render_frame() {
    queue_redraw();
}

void GameEngineRenderer::present() {
    queue_redraw();
}

void GameEngineRenderer::update_game_pixels(
    [[maybe_unused]] const uint8_t* pixels,
    [[maybe_unused]] uint32_t width,
    [[maybe_unused]] uint32_t height,
    [[maybe_unused]] uint32_t pitch) {
    // Phase 2: Pixel buffer implementation
}

void GameEngineRenderer::update_safe_render_area() {
    safe_render_area = AspectRatioConstraint::calculateSafeRenderArea(viewport_width, viewport_height);
}

void GameEngineRenderer::_bind_methods() {
    ClassDB::bind_method(D_METHOD("set_viewport_size", "width", "height"), &GameEngineRenderer::set_viewport_size);
    ClassDB::bind_method(D_METHOD("get_render_width"), &GameEngineRenderer::get_render_width);
    ClassDB::bind_method(D_METHOD("get_render_height"), &GameEngineRenderer::get_render_height);
}

} // namespace headoverheels
