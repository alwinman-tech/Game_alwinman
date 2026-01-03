extends BaseCollectible
## Coin - Collectible item that attracts to player and animates when collected

@export var coin_value: int = 1

func setup_sprite() -> void:
	# Set coin color to yellow
	if sprite:
		sprite.color = Color(1, 0.85, 0, 1)  # Yellow/gold color

func get_collection_target_position() -> Vector2:
	# Get coin counter position (upper right of screen)
	# Convert screen coordinates to world coordinates using camera
	var camera = get_viewport().get_camera_2d()
	if camera:
		var viewport = get_viewport()
		var screen_size = viewport.get_visible_rect().size
		# Screen position of coin counter (upper right: x = screen_width - 50, y = 20)
		var screen_pos = Vector2(screen_size.x - 50, 20)
		# Convert to world position
		return camera.get_screen_center_position() + (screen_pos - screen_size / 2) / camera.zoom
	else:
		# Fallback: use current position offset
		return global_position + Vector2(500, -200)

func collect_item() -> void:
	# Count coin IMMEDIATELY when collection starts (before animation)
	# This ensures the coin is counted even if something goes wrong with the animation
	var hud = get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("add_coins"):
		hud.add_coins(coin_value)
		print("💰 Coin collected! Value: ", coin_value, " Total coins: ", hud.coins if "coins" in hud else "unknown")
	else:
		print("⚠️ Coin: HUD not found or doesn't have add_coins method!")
	
	# Remove the coin
	queue_free()
