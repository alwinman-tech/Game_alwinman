extends Area2D
## XP Orb - Collectible experience points that attract to player and animate when collected

@export var xp_value: int = 10  # How much XP this orb gives
@export var magnet_range: float = 50.0  # Distance at which orb starts attracting
@export var magnet_strength: float = 200.0  # How fast orb moves toward player
@export var collection_speed: float = 500.0  # Speed when moving to XP counter

var is_collected: bool = false
var is_magnetized: bool = false
var target_position: Vector2  # Target for collection animation (XP counter)

@onready var sprite: ColorRect = $Sprite
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	# Set up collision detection
	body_entered.connect(_on_body_entered)
	
	# Set XP orb color to light blue
	if sprite:
		sprite.color = Color(0.4, 0.7, 0.9, 1)  # Light blue color

func _physics_process(delta: float) -> void:
	if is_collected:
		# Collection animation: move toward XP counter
		# Make sure target_position is valid
		if target_position == Vector2.ZERO:
			# Target not set, destroy immediately
			collect_xp()
			return
		
		var direction = (target_position - global_position).normalized()
		global_position += direction * collection_speed * delta
		
		# Check if reached target (with some tolerance)
		if global_position.distance_to(target_position) < 5.0:
			collect_xp()
		return
	
	# Magnetic attraction to player (only if not collected)
	if is_collected:
		return
	
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var distance = global_position.distance_to(player.global_position)
		
		if distance < magnet_range:
			is_magnetized = true
			# Attract toward player
			var direction = (player.global_position - global_position).normalized()
			global_position += direction * magnet_strength * delta
		else:
			is_magnetized = false

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not is_collected:
		start_collection_animation()

func start_collection_animation() -> void:
	if is_collected:
		return
	
	is_collected = true
	is_magnetized = false  # Stop magnetic attraction immediately
	
	# Disable collision immediately (use deferred to avoid physics query errors)
	if collision_shape:
		collision_shape.set_deferred("disabled", true)
	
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
				target_position = camera.get_screen_center_position() + (ui_pos - get_viewport().get_visible_rect().size / 2)
			else:
				# Fallback: estimate position if camera not found
				var viewport = get_viewport()
				if viewport:
					var screen_size = viewport.get_visible_rect().size
					target_position = Vector2(screen_size.x - 150, 20)
		else:
			# Fallback: use screen top-right if XP counter not found
			var viewport = get_viewport()
			if viewport:
				var screen_size = viewport.get_visible_rect().size
				target_position = Vector2(screen_size.x - 150, 20)
	else:
		# Fallback: use screen top-right if HUD not found
		var viewport = get_viewport()
		if viewport:
			var screen_size = viewport.get_visible_rect().size
			target_position = Vector2(screen_size.x - 150, 20)
	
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

func collect_xp() -> void:
	# Notify HUD to add XP
	var hud = get_tree().get_first_node_in_group("hud")
	if hud:
		hud.add_xp(xp_value)
	
	# Remove XP orb
	queue_free()

