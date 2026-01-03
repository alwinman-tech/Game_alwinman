extends Node2D
## Reusable Rock - Can be placed anywhere in the room
## Supports sprite-based visuals with collision

@export var rock_variant: int = 1  # Which rock sprite to use (1, 2, 3, etc.)

@onready var sprite: Sprite2D = $RockSprite
@onready var collision_shape: CollisionShape2D = $RockCollision/CollisionShape2D
@onready var platform_area: Area2D = $PlatformArea
@onready var platform_shape: CollisionShape2D = $PlatformArea/CollisionShape2D

func _ready() -> void:
	load_sprite()
	setup_collision()

func load_sprite() -> void:
	# Try to load rock sprite
	var rock_path := GameConfig.PATH_SPRITES_ROCKS + "rock_%02d.png" % rock_variant
	if ResourceLoader.exists(rock_path):
		sprite.texture = load(rock_path)
		# Center sprite if texture exists
		if sprite.texture:
			sprite.offset = -sprite.texture.get_size() / 2
	else:
		# Use placeholder ColorRect as fallback
		create_placeholder()

func create_placeholder() -> void:
	# Create a ColorRect as placeholder if sprite doesn't exist
	var placeholder = ColorRect.new()
	placeholder.color = Color(0.5, 0.5, 0.5, 1)
	placeholder.size = Vector2(20, 15)
	placeholder.position = Vector2(-10, -7.5)  # Centered at (0, 0)
	add_child(placeholder)
	placeholder.z_index = sprite.z_index

func setup_collision() -> void:
	# Set up collision shape based on sprite
	if sprite.texture:
		var texture_size = sprite.texture.get_size()
		var shape = RectangleShape2D.new()
		shape.size = texture_size
		collision_shape.shape = shape
		# Collision should be centered at sprite position (0, 0)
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
