## Head over Heels - Main Game Controller
## Orchestrates game flow, UI transitions, and game state

extends Node

var game_engine: Node
var ui_layer: CanvasLayer
var is_transitioning = false

# Preferences
var game_preferences = {
	"language": "eng_USA",
	"master_volume": 0.8,
	"music_enabled": true,
	"sfx_enabled": true,
	"fullscreen": false,
	"screen_width": 1920,
	"screen_height": 1080
}

func _ready() -> void:
	print("Head over Heels - Godot 4 Edition")
	print("Version: 1.4")
	
	# Get references to main components
	var game_container = $GameContainer
	ui_layer = $UILayer
	
	# Find or create game engine wrapper
	game_engine = game_container.get_node_or_null("GameEngineWrapper")
	if not game_engine:
		game_engine = Node.new()
		game_engine.name = "GameEngineWrapper"
		game_container.add_child(game_engine)
	
	# Load preferences
	load_game_preferences()
	
	# Initialize UI
	setup_ui()
	
	# Show main menu
	show_main_menu()

func _process(_delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	# Global input handling
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_F11:
				toggle_fullscreen()
				get_tree().root.set_input_as_handled()
			KEY_ESCAPE:
				if game_engine.is_running():
					toggle_pause()
					get_tree().root.set_input_as_handled()

## Load preferences from saved configuration
func load_game_preferences() -> void:
	# TODO: Load from preferences file
	print("Default preferences loaded")

## Save preferences to configuration
func save_game_preferences() -> void:
	# TODO: Save to preferences file
	print("Preferences saved")

## Setup UI system
func setup_ui() -> void:
	print("UI system initialized")

## Show the main menu
func show_main_menu() -> void:
	if is_transitioning:
		return
	
	is_transitioning = true
	ui_layer.show()
	
	# Find main menu control in UI layer
	var main_menu = ui_layer.get_node_or_null("MainMenuUI")
	if main_menu:
		main_menu.show()
		main_menu.on_menu_shown.connect(_on_main_menu_shown)
	
	is_transitioning = false

## Callback when main menu is shown
func _on_main_menu_shown() -> void:
	print("Main menu displayed")

## Start a new game
func start_new_game() -> void:
	if is_transitioning:
		return
	
	is_transitioning = true
	
	# Hide UI
	ui_layer.hide()
	
	# Initialize game engine if available
	if game_engine and game_engine.has_method("start_new_game"):
		game_engine.start_new_game()
	
	is_transitioning = false

## Load a saved game
func load_saved_game(save_file: String) -> void:
	start_new_game()
	
	if game_engine and game_engine.has_method("load_game"):
		game_engine.load_game(save_file)

## Toggle fullscreen mode
func toggle_fullscreen() -> void:
	game_preferences["fullscreen"] = !game_preferences["fullscreen"]
	get_window().mode = Window.MODE_FULLSCREEN if game_preferences["fullscreen"] else Window.MODE_WINDOWED
	save_game_preferences()

## Pause/unpause game
func toggle_pause() -> void:
	if game_engine and game_engine.has_method("toggle_pause"):
		game_engine.toggle_pause()

## Return to main menu from game
func return_to_main_menu() -> void:
	if game_engine and game_engine.has_method("shutdown_game"):
		game_engine.shutdown_game()
	
	show_main_menu()

## Set master volume (0.0 - 1.0)
func set_master_volume(volume: float) -> void:
	game_preferences["master_volume"] = clamp(volume, 0.0, 1.0)
	if game_engine and game_engine.has_method("set_master_volume"):
		game_engine.set_master_volume(game_preferences["master_volume"])
	save_game_preferences()

## Set language
func set_language(language_code: String) -> void:
	game_preferences["language"] = language_code
	if game_engine and game_engine.has_method("set_language"):
		game_engine.set_language(language_code)
	save_game_preferences()

## Handle game quit
func quit_game() -> void:
	save_game_preferences()
	get_tree().quit()
