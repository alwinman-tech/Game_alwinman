extends BaseCollectible
## Stone - Collectible resource dropped when rocks are broken
## Goes to player inventory

@export var stone_value: int = 1  # Amount of stone this collectible gives

func setup_sprite() -> void:
	# Set stone color to gray
	if sprite:
		sprite.color = Color(0.5, 0.5, 0.5, 1)  # Gray color

func get_collection_target_position() -> Vector2:
	# Stone goes to inventory (we'll add an inventory counter later)
	# For now, use a position near the top-left of screen
	var camera = get_viewport().get_camera_2d()
	if camera:
		var viewport = get_viewport()
		var screen_size = viewport.get_visible_rect().size
		var screen_pos = Vector2(70, 50)  # Top-left area
		return camera.get_screen_center_position() + (screen_pos - screen_size / 2) / camera.zoom
	else:
		return global_position + Vector2(-200, -200)

func collect_item() -> void:
	# Add stone to player inventory
	var player = get_tree().get_first_node_in_group("player")
	if player and player.has_method("add_stone"):
		player.add_stone(stone_value)
		print("🪨 Stone collected! Amount: ", stone_value)
	
	# Remove stone
	queue_free()

