extends Area2D
## Coin - Collectible item that attracts to player and animates when collected

@export var coin_value: int = 1
@export var magnet_range: float = 50.0  # Distance at which coin starts attracting
@export var magnet_strength: float = 200.0  # How fast coin moves toward player
@export var collection_speed: float = 800.0  # Speed when moving to coin counter

var is_collected: bool = false
var is_magnetized: bool = false
var target_position: Vector2  # Target for collection animation (coin counter)

@onready var sprite: ColorRect = $Sprite
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	# Set up collision detection
	body_entered.connect(_on_body_entered)
	
	# Set coin color to yellow
	if sprite:
		sprite.color = Color(1, 0.85, 0, 1)  # Yellow/gold color

func _physics_process(delta: float) -> void:
	if is_collected:
		# Collection animation: move toward coin counter
		# Make sure target_position is valid
		if target_position == Vector2.ZERO:
			# Target not set, destroy immediately
			collect_coin()
			return
		
		var direction = (target_position - global_position).normalized()
		global_position += direction * collection_speed * delta
		
		# Check if reached target (with some tolerance)
		if global_position.distance_to(target_position) < 5.0:
			collect_coin()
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
	
	# Disable collision immediately to prevent multiple triggers (use deferred to avoid physics query errors)
	if collision_shape:
		collision_shape.set_deferred("disabled", true)
	
	# Count coin IMMEDIATELY when collection starts (before animation)
	# This ensures the coin is counted even if something goes wrong with the animation
	var hud = get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("add_coins"):
		hud.add_coins(coin_value)
		print("💰 Coin collected! Value: ", coin_value, " Total coins: ", hud.coins if "coins" in hud else "unknown")
	else:
		print("⚠️ Coin: HUD not found or doesn't have add_coins method!")
	
	# Get coin counter position (upper right of screen)
	# Convert screen coordinates to world coordinates using camera
	var camera = get_viewport().get_camera_2d()
	if camera:
		var viewport = get_viewport()
		var screen_size = viewport.get_visible_rect().size
		# Screen position of coin counter (upper right: x = screen_width - 50, y = 20)
		var screen_pos = Vector2(screen_size.x - 50, 20)
		# Convert to world position
		target_position = camera.get_screen_center_position() + (screen_pos - screen_size / 2) / camera.zoom
	else:
		# Fallback: use current position offset
		target_position = global_position + Vector2(500, -200)
	
	# Scale up animation
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprite, "scale", Vector2(1.5, 1.5), 0.1)
	
	# Then scale back and fade out as it moves
	await tween.finished
	var move_tween = create_tween()
	move_tween.set_parallel(true)
	move_tween.tween_property(sprite, "scale", Vector2(0.3, 0.3), 0.4)
	move_tween.tween_property(sprite, "modulate:a", 0.0, 0.4)

func collect_coin() -> void:
	# Coin was already counted in start_collection_animation()
	# Just remove the coin
	queue_free()
