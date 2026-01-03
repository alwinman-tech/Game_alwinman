extends Node2D
## Reusable Tree - Can be placed anywhere in the room
## Supports sprite-based visuals with collision

@export var tree_variant: int = 1  # Which tree sprite to use (1, 2, 3, etc.)
@export var trunk_variant: int = 1  # Which trunk sprite to use

@onready var leaves_sprite: Sprite2D = $LeavesSprite
@onready var trunk_sprite: Sprite2D = $TrunkSprite
@onready var collision_shape: CollisionShape2D = $TrunkCollision/CollisionShape2D

func _ready() -> void:
	# Load sprites if they exist, otherwise use placeholder
	load_sprites()
	setup_collision()

func load_sprites() -> void:
	# Try to load tree sprite
	var leaves_path := GameConfig.PATH_SPRITES_TREES + "tree_leaves_%02d.png" % tree_variant
	if ResourceLoader.exists(leaves_path):
		leaves_sprite.texture = load(leaves_path)
	else:
		# Use placeholder ColorRect as fallback
		create_placeholder_leaves()
	
	# Try to load trunk sprite
	var trunk_path := GameConfig.PATH_SPRITES_TREES + "tree_trunk_%02d.png" % trunk_variant
	if ResourceLoader.exists(trunk_path):
		trunk_sprite.texture = load(trunk_path)
	else:
		# Use placeholder ColorRect as fallback
		create_placeholder_trunk()

func create_placeholder_leaves() -> void:
	# Create a ColorRect as placeholder if sprite doesn't exist
	var placeholder = ColorRect.new()
	placeholder.color = Color(0.15, 0.35, 0.1, 1)
	placeholder.size = Vector2(40, 60)
	placeholder.position = Vector2(-20, -60)
	add_child(placeholder)
	placeholder.z_index = leaves_sprite.z_index

func create_placeholder_trunk() -> void:
	# Create a ColorRect as placeholder if sprite doesn't exist
	var placeholder = ColorRect.new()
	placeholder.color = Color(0.4, 0.25, 0.1, 1)
	placeholder.size = Vector2(16, 20)
	placeholder.position = Vector2(-8, -10)  # Centered at (0, 0) relative to tree root
	add_child(placeholder)
	placeholder.z_index = trunk_sprite.z_index

func setup_collision() -> void:
	# Set up collision shape for trunk (match trunk sprite position and size)
	if trunk_sprite.texture:
		var texture_size = trunk_sprite.texture.get_size()
		var shape = RectangleShape2D.new()
		shape.size = texture_size
		collision_shape.shape = shape
		# Match trunk sprite position exactly
		collision_shape.position = trunk_sprite.position
	else:
		# Default collision for placeholder (16x20 at position 0,0)
		var shape = RectangleShape2D.new()
		shape.size = Vector2(16, 20)
		collision_shape.shape = shape
		collision_shape.position = trunk_sprite.position  # Should be (0, 0)
