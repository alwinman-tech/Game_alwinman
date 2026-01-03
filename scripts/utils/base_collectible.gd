extends Area2D
## Base Collectible - Handles common collectible behavior (magnetic attraction, collection animation)
## Extend this class for specific collectible types (coin, health potion, etc.)

class_name BaseCollectible

@export var magnet_range: float = GameConfig.COLLECTIBLE_MAGNET_RANGE  # Distance at which collectible starts attracting
@export var magnet_strength: float = GameConfig.COLLECTIBLE_MAGNET_STRENGTH  # How fast collectible moves toward player
@export var collection_speed: float = GameConfig.COLLECTIBLE_COLLECTION_SPEED  # Speed when moving to target

var is_collected: bool = false
var is_magnetized: bool = false
var target_position: Vector2  # Target for collection animation

@onready var sprite: ColorRect = $Sprite
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	# Set up collision detection
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	
	# Override in child classes to set sprite color
	setup_sprite()

func setup_sprite() -> void:
	# Override in child classes to set sprite color/appearance
	pass

func _physics_process(delta: float) -> void:
	if is_collected:
		handle_collection_animation(delta)
		return
	
	# Magnetic attraction to player (only if not collected)
	if should_attract_to_player():
		handle_magnetic_attraction(delta)

func should_attract_to_player() -> bool:
	# Override in child classes to add conditions (e.g., health potion only attracts if health < 100)
	return true

func handle_collection_animation(delta: float) -> void:
	# Collection animation: move toward target
	if target_position == Vector2.ZERO:
		# Target not set, destroy immediately
		collect_item()
		return
	
	var direction = (target_position - global_position).normalized()
	global_position += direction * collection_speed * delta
	
	# Check if reached target (with some tolerance)
	if global_position.distance_to(target_position) < 5.0:
		collect_item()

func handle_magnetic_attraction(delta: float) -> void:
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return
	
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
		if can_collect(body):
			start_collection_animation()

func can_collect(_player: Node2D) -> bool:
	# Override in child classes to add collection conditions
	return true

func start_collection_animation() -> void:
	if is_collected:
		return
	
	is_collected = true
	is_magnetized = false  # Stop magnetic attraction immediately
	
	# Disable collision immediately (use deferred to avoid physics query errors)
	if collision_shape:
		collision_shape.set_deferred("disabled", true)
	
	# Get target position for collection animation
	target_position = get_collection_target_position()
	
	# Play collection animation
	play_collection_animation()

func get_collection_target_position() -> Vector2:
	# Override in child classes to return target position (e.g., coin counter, health bar)
	return global_position + Vector2(500, -200)  # Default fallback

func play_collection_animation() -> void:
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

func collect_item() -> void:
	# Override in child classes to handle collection logic (add coins, heal player, etc.)
	queue_free()

