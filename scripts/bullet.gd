extends Area2D
## Bullet - Moves in a direction and disappears on hit or timeout
## Uses arrow sprite from sprites/Bullets/arrow1.png
## Sticks to walls/trees/stones for 10 seconds before disappearing

var direction := Vector2.RIGHT
var speed := GameConfig.BULLET_SPEED
var lifetime := 3.0  # Seconds before auto-destroy (only used if not stuck)
var stuck_lifetime := 10.0  # Seconds to stay stuck before disappearing

var is_stuck: bool = false  # Is the arrow stuck in something?
var stuck_timer: float = 0.0  # Timer for stuck duration
var fade_duration: float = 2.0  # How long the fade-out takes (seconds)

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	# Set collision layers
	collision_layer = GameConfig.LAYER_BULLETS
	collision_mask = GameConfig.LAYER_WALLS_TREES | GameConfig.LAYER_SMALL_OBJECTS | GameConfig.LAYER_ENEMY
	
	# Enable monitoring and monitorable for Area2D collisions
	monitoring = true  # Detect when other areas enter this bullet
	monitorable = true  # Allow other areas to detect this bullet
	
	# Add to bullet group for enemy detection
	add_to_group("bullet")
	
	# Connect area_entered signal for enemy detection
	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)
	# Connect body_entered signal for wall/tree/stone collision
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	
	# Load arrow sprite
	load_arrow_sprite()
	
	# Rotate arrow to face movement direction
	update_rotation()
	
	# Auto-destroy after lifetime (only if not stuck)
	if not is_stuck:
		await get_tree().create_timer(lifetime).timeout
		if not is_stuck:  # Check again in case it got stuck during the wait
			queue_free()

func load_arrow_sprite() -> void:
	# Load arrow sprite from file
	var arrow_path = GameConfig.PATH_SPRITES_BULLETS + "arrow1.png"
	
	if ResourceLoader.exists(arrow_path):
		var texture = load(arrow_path) as Texture2D
		if texture and sprite:
			sprite.texture = texture
			# Center the sprite
			sprite.offset = -texture.get_size() / 2
			sprite.visible = true
			print("✅ Loaded arrow sprite from: ", arrow_path)
		else:
			print("⚠️ Failed to load arrow texture from: ", arrow_path)
	else:
		print("❌ Arrow sprite not found at: ", arrow_path)
		# Fallback: create a simple placeholder
		if sprite:
			sprite.visible = false

func update_rotation() -> void:
	# Rotate arrow to face the direction it's moving
	# Arrow sprite points right by default, so we calculate angle from right (0 degrees)
	if sprite and direction.length() > 0:
		# Calculate angle from right direction (Vector2.RIGHT = 0 degrees)
		var angle = direction.angle()
		sprite.rotation = angle
		print("🎯 Arrow rotated to angle: ", rad_to_deg(angle), " degrees")

func _physics_process(delta: float) -> void:
	# If stuck, countdown timer, fade out, and don't move
	if is_stuck:
		stuck_timer += delta
		
		# Calculate fade progress (0.0 = just stuck, 1.0 = fully faded)
		var fade_start_time = stuck_lifetime - fade_duration
		if stuck_timer >= fade_start_time:
			# Start fading out
			var fade_progress = (stuck_timer - fade_start_time) / fade_duration
			fade_progress = clamp(fade_progress, 0.0, 1.0)
			
			# Calculate alpha (1.0 = fully visible, 0.0 = fully transparent)
			var alpha = 1.0 - fade_progress
			
			# Apply fade to sprite
			if sprite:
				sprite.modulate.a = alpha
			
			# Destroy arrow when fully faded
			if fade_progress >= 1.0:
				queue_free()
		else:
			# Not fading yet, ensure sprite is fully visible
			if sprite:
				sprite.modulate.a = 1.0
		
		return  # Don't move if stuck
	
	# Move in direction (only if not stuck)
	position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	# If stuck, check if player is collecting the arrow
	if is_stuck:
		if body.is_in_group("player"):
			collect_arrow(body)
			return
	
	# Hit something - check what it is
	if body.name == "Player":
		return  # Don't stick to player
	
	# Check if it's a wall, tree trunk collision, or rock collision
	# Trees have TrunkCollision as StaticBody2D, Rocks have RockCollision
	var is_wall = body.name == "Walls" or body.name.begins_with("Wall")
	var is_tree = body.name == "TrunkCollision" or body.name.begins_with("Tree")
	var is_stone = body.name == "RockCollision" or body.name.begins_with("Rock") or body.is_in_group("stone_platform")
	
	# Also check parent nodes for groups
	var parent = body.get_parent()
	if parent:
		is_tree = is_tree or parent.name.begins_with("Tree") or parent.is_in_group("tree")
		is_stone = is_stone or parent.name.begins_with("Rock") or parent.is_in_group("stone_platform")
	
	if is_wall or is_tree or is_stone:
		# Hit a wall/tree/stone - stick to it
		stick_to_surface(body)
	else:
		# Hit something else - destroy immediately
		queue_free()

func stick_to_surface(surface: Node2D) -> void:
	# Stop movement and stick the arrow
	is_stuck = true
	speed = 0.0  # Stop moving
	direction = Vector2.ZERO  # Clear direction
	
	# Re-enable monitoring to detect player for collection
	# Change collision mask to only detect player (for collection)
	collision_mask = GameConfig.LAYER_PLAYER
	set_deferred("monitoring", true)
	set_deferred("monitorable", false)  # Player doesn't need to detect arrow
	
	# Ensure sprite is fully visible when first stuck
	if sprite:
		sprite.modulate.a = 1.0
	
	print("🏹 Arrow stuck in: ", surface.name)
	
	# Start stuck timer
	stuck_timer = 0.0

func collect_arrow(player: CharacterBody2D) -> void:
	# Player collected the stuck arrow - restore ammo
	if player.has_method("reload_bullets"):
		player.reload_bullets(1)  # Restore 1 bullet
		print("🏹 Arrow collected! Ammo restored.")
	else:
		# Fallback: directly modify current_bullets if method doesn't exist
		if "current_bullets" in player and "max_bullets" in player:
			player.current_bullets = min(player.max_bullets, player.current_bullets + 1)
			# Emit stats signal if available
			if player.has_method("emit_stats"):
				player.emit_stats()
			print("🏹 Arrow collected! Ammo restored.")
	
	# Destroy arrow after collection
	queue_free()

func _on_area_entered(area: Area2D) -> void:
	# Hit an enemy hitbox - deal damage and destroy bullet
	# Don't stick to enemies, just damage them
	if is_stuck:
		return  # Already stuck, don't process enemy hits
	
	var enemy = area.get_parent()
	if enemy and enemy.is_in_group("enemy"):
		# Deal 5 damage to enemy
		if enemy.has_method("take_damage"):
			enemy.take_damage(5.0)
		queue_free()  # Destroy arrow after hitting enemy
