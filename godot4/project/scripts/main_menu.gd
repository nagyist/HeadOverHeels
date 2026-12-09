## Head over Heels - Main Menu UI
## GDScript replacement for the original C++ GUI widget system

extends Control

signal on_menu_shown
signal on_new_game_pressed
signal on_load_game_pressed
signal on_settings_pressed
signal on_quit_pressed

@onready var main_controller = get_tree().root.get_node("Main")

func _ready() -> void:
	print("Main menu UI initialized")
	
	# Setup UI elements
	setup_ui()
	
	# Emit signal that menu is ready
	on_menu_shown.emit()

func setup_ui() -> void:
	# Create UI structure
	var vbox = VBoxContainer.new()
	vbox.anchor_right = 1.0
	vbox.anchor_bottom = 1.0
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(vbox)
	
	# Title
	var title = Label.new()
	title.text = "HEAD OVER HEELS"
	title.add_theme_font_size_override("font_size", 48)
	vbox.add_child(title)
	
	vbox.add_child(Control.new())  # Spacer
	
	# Buttons
	var new_game_btn = Button.new()
	new_game_btn.text = "New Game"
	new_game_btn.pressed.connect(_on_new_game)
	vbox.add_child(new_game_btn)
	
	var load_game_btn = Button.new()
	load_game_btn.text = "Load Game"
	load_game_btn.pressed.connect(_on_load_game)
	vbox.add_child(load_game_btn)
	
	var settings_btn = Button.new()
	settings_btn.text = "Settings"
	settings_btn.pressed.connect(_on_settings)
	vbox.add_child(settings_btn)
	
	var quit_btn = Button.new()
	quit_btn.text = "Quit"
	quit_btn.pressed.connect(_on_quit)
	vbox.add_child(quit_btn)

func _on_new_game() -> void:
	print("New game pressed")
	on_new_game_pressed.emit()
	if main_controller:
		main_controller.start_new_game()

func _on_load_game() -> void:
	print("Load game pressed")
	on_load_game_pressed.emit()

func _on_settings() -> void:
	print("Settings pressed")
	on_settings_pressed.emit()

func _on_quit() -> void:
	print("Quit pressed")
	on_quit_pressed.emit()
	if main_controller:
		main_controller.quit_game()
