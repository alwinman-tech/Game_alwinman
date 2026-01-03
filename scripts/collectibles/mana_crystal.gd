extends Area2D
## Mana Crystal - Collectible item that restores mana when collected

@export var mana_value: float = 20.0  # How much mana this crystal restores
@export var magnet_range: float = 50.0  # Distance at which crystal starts attracting
@export var magnet_strength: float = 200.0  # How fast crystal moves toward player
@export var collection_speed: float = 800.0  # Speed when moving to mana bar

var is_collected: bool = false
var is_magnetized: bool = false
var target_position: Vector2  # Target for collection animation (mana bar)

@onready var sprite: ColorRect = $Sprite
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	# Set up collision detection
	body_entered.connect(_on_body_entered)
	
	# Set crystal color to blue
	if sprite:
		sprite.color = Color(0.2, 0.4, 0.9, 1)  # Blue color

func _physics_process(delta: float) -> void:
	if is_collected:
		# Collection animation: move toward mana bar
		# Make sure target_position is valid
		if target_position == Vector2.ZERO:
			# Target not set, destroy immediately
			collect_crystal()
			return
		
		var direction = (target_position - global_position).normalized()
		global_position += direction * collection_speed * delta
		
		# Check if reached target (with some tolerance)
		if global_position.distance_to(target_position) < 5.0:
			collect_crystal()
		return
	
	# Magnetic attraction to player (only if not collected)
	if is_collected:
		return
	
	# Check if player can collect (mana must be under 100)
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return
	
	# Only attract if player needs mana
	var player_mana = player.current_mana if "current_mana" in player else 100.0
	if player_mana >= 100.0:
		return  # Don't attract if mana is full
	
	# Magnetic attraction to player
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
		# Check if player needs mana
		var player_mana = body.current_mana if "current_mana" in body else 100.0
		if player_mana < 100.0:
			start_collection_animation()

func start_collection_animation() -> void:
	if is_collected:
		return
	
	is_collected = true
	is_magnetized = false  # Stop magnetic attraction immediately
	
	# Disable collision immediately (use deferred to avoid physics query errors)
	if collision_shape:
		collision_shape.set_deferred("disabled", true)
	
	# Get mana bar position (bottom left of screen)
	# Convert screen coordinates to world coordinates using camera
	var camera = get_viewport().get_camera_2d()
	if camera:
		var viewport = get_viewport()
		var screen_size = viewport.get_visible_rect().size
		# Screen position of mana bar (bottom left area)
		var screen_pos = Vector2(70, screen_size.y - 30)
		# Convert to world position
		target_position = camera.get_screen_center_position() + (screen_pos - screen_size / 2) / camera.zoom
	else:
		# Fallback: use current position offset
		target_position = global_position + Vector2(-200, 200)
	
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

func collect_crystal() -> void:
	# Restore player mana
	var player = get_tree().get_first_node_in_group("player")
	if player and "restore_mana" in player:
		player.restore_mana(mana_value)
	
	# Remove crystal
	queue_free()

