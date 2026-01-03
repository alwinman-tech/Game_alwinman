extends Node2D
## Reusable Rock - Can be placed anywhere in the room
## Supports sprite-based visuals with collision

@export var rock_variant: int = 1  # Which rock sprite to use (1, 2, 3, etc.)
@export var auto_calculate_collision: bool = false  # If false, uses collision shape from scene file

@onready var sprite: Sprite2D = $RockSprite
@onready var collision_shape: CollisionShape2D = $RockCollision/CollisionShape2D
@onready var platform_area: Area2D = $PlatformArea
@onready var platform_shape: CollisionShape2D = $PlatformArea/CollisionShape2D

func _ready() -> void:
	load_sprite()
	setup_collision()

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
