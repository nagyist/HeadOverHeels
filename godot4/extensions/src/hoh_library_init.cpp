// Head over Heels - Godot 4 GDExtension
// Copyright © 2026 Douglas Mencken dougmencken@gmail.com
// Library initialization

#include <godot_cpp/godot.hpp>

using namespace godot;

// Module initialization callback
void initialize_headoverheels_module([[maybe_unused]] ModuleInitializationLevel p_level) {
	// Nothing to initialize at this stage for Phase 1
}

// Module termination callback  
void terminate_headoverheels_module([[maybe_unused]] ModuleInitializationLevel p_level) {
	// Nothing to terminate at this stage for Phase 1
}

// Entry point - godot-cpp provides this automatically when including godot.hpp
// Just define these functions and godot-cpp's macro system will handle the rest
extern "C" {
	GDExtensionBool GDE_EXPORT headoverheels_library_init(
		GDExtensionInterface *p_interface,
		GDExtensionClassLibraryPtr p_library,
		GDExtensionInitialization *r_initialization) {
		
		GDExtensionBinding::InitObject init_obj(p_interface, p_library, r_initialization);
		init_obj.register_initializer(initialize_headoverheels_module);
		init_obj.register_terminator(terminate_headoverheels_module);
		return init_obj.init();
	};
}
