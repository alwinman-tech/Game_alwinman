extends Node2D
## Reusable Rock - Can be placed anywhere in the room
## Supports sprite-based visuals with collision
## Can be broken with F key

@export var rock_variant: int = 1  # Which rock sprite to use (1, 2, 3, etc.)
@export var auto_calculate_collision: bool = false  # If false, uses collision shape from scene file

@export var max_health: float = GameConfig.STONE_MAX_HEALTH
var current_health: float

@onready var sprite: Sprite2D = $RockSprite
@onready var collision_shape: CollisionShape2D = $RockCollision/CollisionShape2D
@onready var platform_area: Area2D = $PlatformArea
@onready var platform_shape: CollisionShape2D = $PlatformArea/CollisionShape2D
@onready var health_bar_container: Node2D = get_node_or_null("HealthBarContainer")

func _ready() -> void:
	# Add to rock group for player detection
	add_to_group("rock")
	
	# Initialize health
	current_health = max_health
	
	load_sprite()
	setup_collision()
	
	# Create health bar UI
	create_health_bar()

func load_sprite() -> void:
	# Remove any existing placeholder ColorRects first
	remove_placeholders()
	
	# Only load variant sprite if texture isn't already set in the scene
	# If scene has hardcoded texture, use that instead
	if not sprite.texture:
		# Try to load rock sprite
		var rock_path := GameConfig.PATH_SPRITES_ROCKS + "rock_%02d.png" % rock_variant
		if ResourceLoader.exists(rock_path):
			sprite.texture = load(rock_path)
			sprite.visible = true
		else:
			# Use placeholder ColorRect as fallback
			create_placeholder()
	else:
		# Texture already set in scene, ensure it's visible
		sprite.visible = true
	
	# Don't modify sprite offset - respect what's set in scene file
	# The sprite is already positioned correctly in the scene file
	# Modifying offset would shift the visual position and break collision alignment
	# If you need to center the sprite, do it manually in the editor

func remove_placeholders() -> void:
	# Remove any ColorRect placeholder nodes that might exist
	for child in get_children():
		if child is ColorRect:
			child.queue_free()

func create_placeholder() -> void:
	# Only create placeholder if sprite doesn't have a texture
	if sprite.texture:
		return
	
	# Create a ColorRect as placeholder if sprite doesn't exist
	var placeholder = ColorRect.new()
	placeholder.color = Color(0.5, 0.5, 0.5, 1)
	placeholder.size = Vector2(20, 15)
	placeholder.position = Vector2(-10, -7.5)  # Centered at (0, 0)
	add_child(placeholder)
	placeholder.z_index = sprite.z_index

func setup_collision() -> void:
	# If auto_calculate is false, completely skip collision setup
	# This allows full manual control from the scene file
	if not auto_calculate_collision:
		return
	
	# If shape already exists in scene file, respect it completely
	# Check if position is also set (not at default 0,0) - if so, user has manually configured it
	if collision_shape and collision_shape.shape != null:
		# If position is manually set (not default), respect it completely
		# Otherwise, we'll still calculate position to match sprite
		if collision_shape.position != Vector2.ZERO:
			# User has manually set position - respect it completely
			return
		# Shape exists but position is default - we'll calculate position to match sprite
		# (fall through to position calculation below)
	
	# Set up collision shape based on sprite
	if sprite.texture:
		var texture_size = sprite.texture.get_size()
		
		# Only create new shape if one doesn't exist
		if not collision_shape.shape:
			var shape = RectangleShape2D.new()
			shape.size = texture_size
			collision_shape.shape = shape
		
		# Calculate collision position to match sprite's visual position
		# Position collision at sprite's world position (sprite.position already accounts for visual offset)
		# The collision shape position is relative to RockCollision StaticBody2D, which is at root (0,0)
		# So we just use sprite.position to match where the sprite appears
		collision_shape.position = sprite.position
		
		# Platform area should be on top of rock
		var platform_shape_obj = platform_shape.shape as RectangleShape2D
		if platform_shape_obj:
			platform_shape_obj.size = Vector2(texture_size.x, 2)
			platform_shape.position = Vector2(0, -texture_size.y / 2 - 1)
	else:
		# Default collision for placeholder (20x15 centered)
		var shape = RectangleShape2D.new()
		shape.size = Vector2(20, 15)
		collision_shape.shape = shape
		collision_shape.position = Vector2(0, 0)
		
		# Platform area on top
		var platform_shape_obj = platform_shape.shape as RectangleShape2D
		if platform_shape_obj:
			platform_shape_obj.size = Vector2(20, 2)
			platform_shape.position = Vector2(0, -8.5)  # Top of 15px tall rock

func create_health_bar() -> void:
	# Create health bar container if it doesn't exist
	if not health_bar_container:
		health_bar_container = Node2D.new()
		health_bar_container.name = "HealthBarContainer"
		add_child(health_bar_container)
		health_bar_container.z_index = GameConfig.Z_UI - 1  # Just below UI layer
		health_bar_container.position = Vector2(0, -40)  # Above rock
	
	# Create background bar (dark)
	var bg_bar = ColorRect.new()
	bg_bar.name = "BackgroundBar"
	bg_bar.color = Color(0.2, 0.2, 0.2, 0.8)  # Dark background
	bg_bar.size = Vector2(40, 6)
	bg_bar.position = Vector2(-20, 0)
	bg_bar.visible = false  # Hidden until rock takes damage
	health_bar_container.add_child(bg_bar)
	
	# Create fill bar (green)
	var fill_bar = ColorRect.new()
	fill_bar.name = "FillBar"
	fill_bar.color = Color(0.2, 0.8, 0.2, 1)  # Green fill
	fill_bar.size = Vector2(40, 6)
	fill_bar.position = Vector2(-20, 0)
	fill_bar.visible = false  # Hidden until rock takes damage
	health_bar_container.add_child(fill_bar)

func _process(_delta: float) -> void:
	# Update health bar fill based on health
	if health_bar_container:
		var bg_bar = health_bar_container.get_node_or_null("BackgroundBar")
		var fill_bar = health_bar_container.get_node_or_null("FillBar")
		
		if bg_bar and fill_bar:
			var health_percent = current_health / max_health if max_health > 0 else 0.0
			
			# Update fill bar width based on health
			fill_bar.size.x = 40 * health_percent
			fill_bar.position.x = -20 + (40 - fill_bar.size.x) / 2  # Center the fill
			
			# Update fill color based on health percentage
			if health_percent > 0.6:
				fill_bar.color = Color(0.2, 0.8, 0.2, 1)  # Green
			elif health_percent > 0.3:
				fill_bar.color = Color(0.8, 0.8, 0.2, 1)  # Yellow
			else:
				fill_bar.color = Color(0.8, 0.2, 0.2, 1)  # Red

func take_chop_damage(amount: float) -> void:
	if current_health <= 0:
		return  # Already destroyed
	
	current_health -= amount
	print("⛏️ Rock took ", amount, " damage! Health: ", current_health, "/", max_health)
	
	# Show health bar when taking damage
	if health_bar_container:
		var bg_bar = health_bar_container.get_node_or_null("BackgroundBar")
		var fill_bar = health_bar_container.get_node_or_null("FillBar")
		if bg_bar and fill_bar:
			bg_bar.visible = true
			fill_bar.visible = true
	
	# Visual feedback: shake rock slightly
	var original_pos = position
	var shake_offset = Vector2(randf_range(-2, 2), randf_range(-2, 2))
	position += shake_offset
	await get_tree().create_timer(0.1).timeout
	position = original_pos
	
	if current_health <= 0:
		destroy_rock()

func destroy_rock() -> void:
	# Drop stone collectibles
	drop_stone()
	
	# Remove rock
	queue_free()

func drop_stone() -> void:
	# Load stone collectible scene
	var stone_scene = preload("res://scenes/collectibles/stone.tscn")
	if not stone_scene:
		print("⚠️ Stone collectible scene not found!")
		return
	
	# Drop random number of stone pieces (1-3)
	var stone_count = randi_range(GameConfig.STONE_DROP_MIN, GameConfig.STONE_DROP_MAX)
	print("🪨 Rock dropping ", stone_count, " stone pieces")
	
	for i in range(stone_count):
		var stone = stone_scene.instantiate()
		# Offset stone pieces so they don't overlap
		stone.global_position = global_position + Vector2(randf_range(-15, 15), randf_range(-15, 15))
		get_parent().add_child(stone)
