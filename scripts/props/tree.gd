extends Node2D
## Reusable Tree - Can be placed anywhere in the room
## Supports sprite-based visuals with collision
## Can be chopped down with F key

@export var tree_variant: int = 1  # Which tree sprite to use (1, 2, 3, etc.)
@export var trunk_variant: int = 1  # Which trunk sprite to use
@export var collision_offset_y: float = -5.0  # Manual Y offset for collision (negative = higher, positive = lower)
@export var auto_calculate_collision: bool = true  # If false, uses collision shape from scene file

@export var max_health: float = GameConfig.TREE_MAX_HEALTH
var current_health: float

@onready var leaves_sprite: Sprite2D = $LeavesSprite
@onready var trunk_sprite: Sprite2D = $TrunkSprite
@onready var collision_shape: CollisionShape2D = $TrunkCollision/CollisionShape2D
@onready var health_bar_container: Node2D = get_node_or_null("HealthBarContainer")

func _ready() -> void:
	# Add to tree group for player detection
	add_to_group("tree")
	
	# Initialize health
	current_health = max_health
	
	# Set z-index for proper depth sorting
	leaves_sprite.z_index = GameConfig.Z_PROPS_LEAVES
	trunk_sprite.z_index = GameConfig.Z_PROPS_TRUNK
	
	# Load sprites if they exist, otherwise use placeholder
	load_sprites()
	setup_collision()
	
	# Create health bar UI
	create_health_bar()

func load_sprites() -> void:
	# Remove any existing placeholder ColorRects first
	remove_placeholders()
	
	# Only load variant sprites if textures aren't already set in the scene
	# If scene has hardcoded textures, use those instead
	if not leaves_sprite.texture:
		# Try to load tree sprite
		var leaves_path := GameConfig.PATH_SPRITES_TREES + "tree_leaves_%02d.png" % tree_variant
		if ResourceLoader.exists(leaves_path):
			leaves_sprite.texture = load(leaves_path)
			leaves_sprite.visible = true
		else:
			# Use placeholder ColorRect as fallback
			create_placeholder_leaves()
	else:
		# Texture already set in scene, ensure it's visible
		leaves_sprite.visible = true
	
	if not trunk_sprite.texture:
		# Try to load trunk sprite
		var trunk_path := GameConfig.PATH_SPRITES_TREES + "tree_trunk_%02d.png" % trunk_variant
		if ResourceLoader.exists(trunk_path):
			trunk_sprite.texture = load(trunk_path)
			trunk_sprite.visible = true
		else:
			# Use placeholder ColorRect as fallback
			create_placeholder_trunk()
	else:
		# Texture already set in scene, ensure it's visible
		trunk_sprite.visible = true

func remove_placeholders() -> void:
	# Remove any ColorRect placeholder nodes that might exist
	for child in get_children():
		if child is ColorRect:
			child.queue_free()

func create_placeholder_leaves() -> void:
	# Only create placeholder if sprite doesn't have a texture
	if leaves_sprite.texture:
		return
	
	# Create a ColorRect as placeholder if sprite doesn't exist
	var placeholder = ColorRect.new()
	placeholder.color = Color(0.15, 0.35, 0.1, 1)
	placeholder.size = Vector2(40, 60)
	placeholder.position = Vector2(-20, -60)
	add_child(placeholder)
	placeholder.z_index = leaves_sprite.z_index - 1  # Behind sprite

func create_placeholder_trunk() -> void:
	# Only create placeholder if sprite doesn't have a texture
	if trunk_sprite.texture:
		return
	
	# Create a ColorRect as placeholder if sprite doesn't exist
	var placeholder = ColorRect.new()
	placeholder.color = Color(0.4, 0.25, 0.1, 1)
	placeholder.size = Vector2(16, 20)
	placeholder.position = Vector2(-8, -10)  # Centered at (0, 0) relative to tree root
	add_child(placeholder)
	placeholder.z_index = trunk_sprite.z_index - 1  # Behind sprite

func setup_collision() -> void:
	# Check if collision shape is already configured in scene file
	# If auto_calculate is false, respect manual settings from scene
	if not auto_calculate_collision:
		# Only apply Y offset if collision is manually set
		if collision_shape and collision_offset_y != 0.0:
			collision_shape.position.y += collision_offset_y
		return
	
	# If shape already exists in scene file, respect it (don't override)
	# This allows manual editing in the editor to take precedence
	if collision_shape and collision_shape.shape != null:
		# Only apply Y offset if needed
		if collision_offset_y != 0.0:
			collision_shape.position.y += collision_offset_y
		return
	
	# Set up collision shape for trunk (only the visible trunk area, not transparent PNG padding)
	if trunk_sprite.texture:
		var texture_size = trunk_sprite.texture.get_size()
		
		# Try to get the actual image data to find non-transparent bounds
		var image: Image = null
		if trunk_sprite.texture is ImageTexture:
			image = (trunk_sprite.texture as ImageTexture).get_image()
		elif trunk_sprite.texture.has_method("get_image"):
			image = trunk_sprite.texture.get_image()
		
		if image:
			# Find the bounding box of non-transparent pixels
			var min_x = texture_size.x
			var min_y = texture_size.y
			var max_x = 0
			var max_y = 0
			var found_pixel = false
			
			# Scan the image to find the actual visible area
			for y in range(texture_size.y):
				for x in range(texture_size.x):
					var pixel = image.get_pixel(x, y)
					if pixel.a > 0.1:  # Non-transparent pixel
						found_pixel = true
						min_x = min(min_x, x)
						min_y = min(min_y, y)
						max_x = max(max_x, x)
						max_y = max(max_y, y)
			
			# If we found pixels, use the actual bounds
			if found_pixel:
				var actual_width = max_x - min_x + 1
				var actual_height = max_y - min_y + 1
				var actual_size = Vector2(actual_width, actual_height)
				
				# Create collision shape based on actual visible area
				var shape = RectangleShape2D.new()
				shape.size = actual_size
				collision_shape.shape = shape
				
				# Position collision to match the visible trunk area
				# Account for sprite offset and the actual bounds
				# Sprite2D centers at (0,0), so we need to offset based on the bounding box
				var center_x = (min_x + max_x) / 2.0
				var center_y = (min_y + max_y) / 2.0
				var offset_x = center_x - (texture_size.x / 2.0)
				var offset_y = center_y - (texture_size.y / 2.0) + collision_offset_y
				collision_shape.position = trunk_sprite.position + Vector2(offset_x, offset_y)
			else:
				# Fallback: use texture size if we can't determine bounds
				var shape = RectangleShape2D.new()
				shape.size = texture_size
				collision_shape.shape = shape
				collision_shape.position = trunk_sprite.position + Vector2(0, collision_offset_y)
		else:
			# Fallback: use texture size if we can't get image data
			var shape = RectangleShape2D.new()
			shape.size = texture_size
			collision_shape.shape = shape
			collision_shape.position = trunk_sprite.position + Vector2(0, collision_offset_y)
	else:
		# Default collision for placeholder (16x20 at position 0,0)
		var shape = RectangleShape2D.new()
		shape.size = Vector2(16, 20)
		collision_shape.shape = shape
		collision_shape.position = trunk_sprite.position + Vector2(0, collision_offset_y)

func create_health_bar() -> void:
	# Create health bar container if it doesn't exist
	if not health_bar_container:
		health_bar_container = Node2D.new()
		health_bar_container.name = "HealthBarContainer"
		add_child(health_bar_container)
		health_bar_container.z_index = GameConfig.Z_UI - 1  # Just below UI layer
		health_bar_container.position = Vector2(0, -50)  # Above tree
	
	# Create background bar (dark)
	var bg_bar = ColorRect.new()
	bg_bar.name = "BackgroundBar"
	bg_bar.color = Color(0.2, 0.2, 0.2, 0.8)  # Dark background
	bg_bar.size = Vector2(40, 6)
	bg_bar.position = Vector2(-20, 0)
	bg_bar.visible = false  # Hidden until tree takes damage
	health_bar_container.add_child(bg_bar)
	
	# Create fill bar (green)
	var fill_bar = ColorRect.new()
	fill_bar.name = "FillBar"
	fill_bar.color = Color(0.2, 0.8, 0.2, 1)  # Green fill
	fill_bar.size = Vector2(40, 6)
	fill_bar.position = Vector2(-20, 0)
	fill_bar.visible = false  # Hidden until tree takes damage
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
	print("🪓 Tree took ", amount, " damage! Health: ", current_health, "/", max_health)
	
	# Show health bar when taking damage
	if health_bar_container:
		var bg_bar = health_bar_container.get_node_or_null("BackgroundBar")
		var fill_bar = health_bar_container.get_node_or_null("FillBar")
		if bg_bar and fill_bar:
			bg_bar.visible = true
			fill_bar.visible = true
	
	# Visual feedback: shake tree slightly
	var original_pos = position
	var shake_offset = Vector2(randf_range(-2, 2), randf_range(-2, 2))
	position += shake_offset
	await get_tree().create_timer(0.1).timeout
	position = original_pos
	
	if current_health <= 0:
		destroy_tree()

func destroy_tree() -> void:
	# Drop wood collectibles
	drop_wood()
	
	# Remove tree
	queue_free()

func drop_wood() -> void:
	# Load wood collectible scene
	var wood_scene = preload("res://scenes/collectibles/wood.tscn")
	if not wood_scene:
		print("⚠️ Wood collectible scene not found!")
		return
	
	# Drop random number of wood pieces (1-3)
	var wood_count = randi_range(GameConfig.TREE_WOOD_DROP_MIN, GameConfig.TREE_WOOD_DROP_MAX)
	print("🪵 Tree dropping ", wood_count, " wood pieces")
	
	for i in range(wood_count):
		var wood = wood_scene.instantiate()
		# Offset wood pieces so they don't overlap
		wood.global_position = global_position + Vector2(randf_range(-15, 15), randf_range(-15, 15))
		get_parent().add_child(wood)
