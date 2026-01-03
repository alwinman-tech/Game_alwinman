extends BaseCollectible
## Health Potion - Collectible item that restores health when collected

@export var health_value: float = 20.0  # How much health this potion restores

func setup_sprite() -> void:
	# Set potion color to red
	if sprite:
		sprite.color = Color(0.9, 0.2, 0.2, 1)  # Red color

func should_attract_to_player() -> bool:
	# Only attract if player needs health
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return false
	
	var player_health = player.current_health if "current_health" in player else 100.0
	return player_health < 100.0  # Don't attract if health is full

func can_collect(player: Node2D) -> bool:
	# Check if player needs health
	var player_health = player.current_health if "current_health" in player else 100.0
	return player_health < 100.0

func get_collection_target_position() -> Vector2:
	# Get health bar position (bottom left of screen)
	# Convert screen coordinates to world coordinates using camera
	var camera = get_viewport().get_camera_2d()
	if camera:
		var viewport = get_viewport()
		var screen_size = viewport.get_visible_rect().size
		# Screen position of health bar (bottom left area, first bar)
		var screen_pos = Vector2(70, screen_size.y - 90)
		# Convert to world position
		return camera.get_screen_center_position() + (screen_pos - screen_size / 2) / camera.zoom
	else:
		# Fallback: use current position offset
		return global_position + Vector2(-200, 200)

func collect_item() -> void:
	# Restore player health
	var player = get_tree().get_first_node_in_group("player")
	if player and "heal" in player:
		player.heal(health_value)
	
	# Remove potion
	queue_free()

