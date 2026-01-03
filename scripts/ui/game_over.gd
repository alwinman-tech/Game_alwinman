extends CanvasLayer
## Game Over Screen - Displayed when player dies

signal restart_requested
signal quit_requested

@onready var dark_overlay: ColorRect = $DarkOverlay
@onready var game_over_label: Label = $GameOverLabel
@onready var restart_button: Button = $ButtonContainer/RestartButton
@onready var quit_button: Button = $ButtonContainer/QuitButton

func _ready() -> void:
	# Initially hide the game over screen
	visible = false
	
	# Connect button signals
	if restart_button:
		restart_button.pressed.connect(_on_restart_pressed)
	if quit_button:
		quit_button.pressed.connect(_on_quit_pressed)

func show_game_over() -> void:
	print("🎬 GameOver.show_game_over() called!")
	print("   Current visible state: ", visible)
	print("   CanvasLayer layer: ", layer)
	
	visible = true
	print("   Set visible to: ", visible)
	
	# Make sure all child nodes are visible
	if dark_overlay:
		dark_overlay.visible = true
		dark_overlay.modulate.a = 0.8  # Start at full opacity for now
		print("   DarkOverlay visible: ", dark_overlay.visible, ", alpha: ", dark_overlay.modulate.a)
	
	if game_over_label:
		game_over_label.visible = true
		print("   GameOverLabel visible: ", game_over_label.visible)
	
	if restart_button:
		restart_button.visible = true
		print("   RestartButton visible: ", restart_button.visible)
	
	if quit_button:
		quit_button.visible = true
		print("   QuitButton visible: ", quit_button.visible)
	
	# Fade in dark overlay (optional - for now just show it immediately)
	# if dark_overlay:
	# 	dark_overlay.modulate.a = 0.0
	# 	var tween = create_tween()
	# 	tween.tween_property(dark_overlay, "modulate:a", 0.8, 0.5)  # Fade to 80% opacity
	
	print("✅ GameOver screen should now be visible!")

func _on_restart_pressed() -> void:
	print("🔄 Restart button pressed!")
	
	# Store tree reference before doing anything
	var tree = get_tree()
	if not tree:
		print("❌ Cannot restart: tree is null")
		return
	
	# Hide everything immediately
	visible = false
	if dark_overlay:
		dark_overlay.visible = false
		dark_overlay.modulate.a = 0.0
	
	# Try to emit signal first (in case test_room is listening)
	restart_requested.emit()
	
	# Reload scene directly - don't use call_deferred since we have tree reference
	reload_scene_safe(tree)

func reload_scene_safe(tree: SceneTree) -> void:
	if not tree:
		print("❌ Cannot reload: tree is null")
		return
	
	# Hide and clean up this game over screen before reloading
	visible = false
	if dark_overlay:
		dark_overlay.visible = false
		dark_overlay.modulate.a = 0.0
	
	# Find and reload the current scene
	if tree.current_scene:
		print("✅ Reloading current scene: ", tree.current_scene.name)
		tree.reload_current_scene()
	else:
		# Find TestRoom scene
		var root = tree.root
		if root:
			for child in root.get_children():
				if child.name == "TestRoom":
					print("✅ Found TestRoom, reloading...")
					tree.current_scene = child
					tree.reload_current_scene()
					return
			print("❌ Could not find TestRoom scene to reload")

func _on_quit_pressed() -> void:
	print("🚪 Quit button pressed!")
	# Try to emit signal first (in case test_room is listening)
	quit_requested.emit()
	# Also quit directly as fallback
	get_tree().quit()

