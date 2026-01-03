extends BaseCollectible
## Mana Crystal - Collectible item that restores mana when collected

@export var mana_value: float = 20.0  # How much mana this crystal restores

func setup_sprite() -> void:
	# Set crystal color to blue
	if sprite:
		sprite.color = Color(0.2, 0.4, 0.9, 1)  # Blue color

func should_attract_to_player() -> bool:
	# Only attract if player needs mana
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return false
	
	var player_mana = player.current_mana if "current_mana" in player else 100.0
	return player_mana < 100.0  # Don't attract if mana is full

func can_collect(player: Node2D) -> bool:
	# Check if player needs mana
	var player_mana = player.current_mana if "current_mana" in player else 100.0
	return player_mana < 100.0

func get_collection_target_position() -> Vector2:
	# Get mana bar position (bottom left of screen)
	# Convert screen coordinates to world coordinates using camera
	var camera = get_viewport().get_camera_2d()
	if camera:
		var viewport = get_viewport()
		var screen_size = viewport.get_visible_rect().size
		# Screen position of mana bar (bottom left area)
		var screen_pos = Vector2(70, screen_size.y - 30)
		# Convert to world position
		return camera.get_screen_center_position() + (screen_pos - screen_size / 2) / camera.zoom
	else:
		# Fallback: use current position offset
		return global_position + Vector2(-200, 200)

func collect_item() -> void:
	# Restore player mana
	var player = get_tree().get_first_node_in_group("player")
	if player and "restore_mana" in player:
		player.restore_mana(mana_value)
	
	# Remove crystal
	queue_free()

