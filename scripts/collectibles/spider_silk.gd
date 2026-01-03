extends BaseCollectible
## Spider Silk - Collectible resource dropped when spider traps are chopped
## Goes to player inventory

@export var silk_value: int = 1  # Amount of spider silk this collectible gives

func setup_sprite() -> void:
	# Set spider silk color to white/gray
	if sprite:
		sprite.color = Color(0.9, 0.9, 0.9, 1)  # White/gray color

func get_collection_target_position() -> Vector2:
	# Spider silk goes to inventory (we'll add an inventory counter later)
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
	# Add spider silk to player inventory
	var player = get_tree().get_first_node_in_group("player")
	if player and player.has_method("add_spider_silk"):
		player.add_spider_silk(silk_value)
		print("🕸️ Spider silk collected! Amount: ", silk_value)
	
	# Remove spider silk
	queue_free()

