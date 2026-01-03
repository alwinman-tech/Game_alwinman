extends BaseCollectible
## XP Orb - Collectible experience points that attract to player and animate when collected

@export var xp_value: int = 10  # How much XP this orb gives

func _ready() -> void:
	super._ready()  # Call parent _ready first
	# XP orb uses slower collection speed
	collection_speed = 500.0  # Speed when moving to XP counter

func setup_sprite() -> void:
	# Set XP orb color to light blue
	if sprite:
		sprite.color = Color(0.4, 0.7, 0.9, 1)  # Light blue color

func get_collection_target_position() -> Vector2:
	# Get XP counter position (upper right of screen, next to coin counter)
	var hud = get_tree().get_first_node_in_group("hud")
	if hud:
		var xp_counter = hud.get_node_or_null("XPCounter")
		if xp_counter:
			# Get the player's camera to convert UI to world coordinates
			var player = get_tree().get_first_node_in_group("player")
			if player and player.get_node_or_null("Camera2D"):
				var camera = player.get_node("Camera2D")
				# Get UI position relative to viewport
				var ui_pos = xp_counter.global_position + xp_counter.size / 2
				# Convert to world position using camera
				return camera.get_screen_center_position() + (ui_pos - get_viewport().get_visible_rect().size / 2)
			else:
				# Fallback: estimate position if camera not found
				var viewport = get_viewport()
				if viewport:
					var screen_size = viewport.get_visible_rect().size
					return Vector2(screen_size.x - 150, 20)
		else:
			# Fallback: use screen top-right if XP counter not found
			var viewport = get_viewport()
			if viewport:
				var screen_size = viewport.get_visible_rect().size
				return Vector2(screen_size.x - 150, 20)
	else:
		# Fallback: use screen top-right if HUD not found
		var viewport = get_viewport()
		if viewport:
			var screen_size = viewport.get_visible_rect().size
			return Vector2(screen_size.x - 150, 20)
	
	return global_position + Vector2(500, -200)  # Final fallback

func play_collection_animation() -> void:
	# Scale up animation
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprite, "scale", Vector2(1.5, 1.5), 0.1)
	tween.tween_property(sprite, "modulate:a", 1.0, 0.1)
	
	# Then scale back and fade out as it moves
	await tween.finished
	var move_tween = create_tween()
	move_tween.set_parallel(true)
	move_tween.tween_property(sprite, "scale", Vector2(0.5, 0.5), 0.3)
	move_tween.tween_property(sprite, "modulate:a", 0.0, 0.3)

func collect_item() -> void:
	# Notify HUD to add XP
	var hud = get_tree().get_first_node_in_group("hud")
	if hud:
		hud.add_xp(xp_value)
	
	# Remove XP orb
	queue_free()
