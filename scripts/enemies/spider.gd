extends CharacterBody2D
## Spider Enemy - Hairy spider that takes damage from bullets and drops loot

@export var max_health: float = 20.0
@export var xp_drop: int = 10  # XP dropped when killed
@export var coin_drop_min: int = 1  # Minimum coins dropped
@export var coin_drop_max: int = 3  # Maximum coins dropped
@export var health_potion_drop_chance: float = 0.1  # 10% chance to drop health potions
@export var health_potion_drop_max: int = 2  # Maximum health potions dropped

var current_health: float = 20.0
var is_dead: bool = false
var is_hurt: bool = false
var is_frozen: bool = false  # Freeze state (game over)
var player_in_range: bool = false
var damage_timer: float = 0.0
const DAMAGE_INTERVAL: float = 2.0  # Deal damage every 2 seconds while touching

# Death fade-out
var death_timer: float = 0.0
var death_display_time: float = 10.0  # Stay visible for 10 seconds
var fade_duration: float = 2.0  # Fade out over 2 seconds
var death_orientation: bool = false  # Store the orientation when spider dies (true = facing right)

# Movement
@export var move_speed: float = 40.0  # Movement speed in pixels per second
@export var detection_range: float = 300.0  # Distance at which spider detects player
var wander_direction: Vector2 = Vector2.ZERO
var wander_timer: float = 0.0
const WANDER_INTERVAL: float = 2.0  # Change direction every 2 seconds
const WANDER_SPEED: float = 20.0  # Slower speed when wandering

# Trap dropping
var trap_drop_timer: float = 0.0  # Timer for trap dropping

# Animation state
var is_moving: bool = false
var is_attacking: bool = false

@onready var animated_sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var sprite_2d: Sprite2D = get_node_or_null("Sprite2D")
@onready var sprite: ColorRect = $Sprite  # Fallback placeholder
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var hitbox: Area2D = $Hitbox

func _ready() -> void:
	current_health = max_health
	
	# Try to load spider sprites
	load_spider_sprite()
	
	# Set fallback appearance if no sprites loaded
	if not animated_sprite or not animated_sprite.visible:
		if not sprite_2d or not sprite_2d.visible:
			if sprite:
				sprite.color = Color(0.4, 0.3, 0.2, 1)  # Brown/gray color for spider
				sprite.visible = true
			else:
				sprite.visible = false
	
	# Connect hitbox signals (only connect if not already connected)
	if hitbox:
		if not hitbox.body_entered.is_connected(_on_hitbox_body_entered):
			hitbox.body_entered.connect(_on_hitbox_body_entered)
		if not hitbox.body_exited.is_connected(_on_hitbox_body_exited):
			hitbox.body_exited.connect(_on_hitbox_body_exited)
		if not hitbox.area_entered.is_connected(_on_hitbox_area_entered):
			hitbox.area_entered.connect(_on_hitbox_area_entered)
	
	# Set collision layers
	collision_layer = GameConfig.LAYER_ENEMY
	collision_mask = GameConfig.LAYER_WALLS_TREES | GameConfig.LAYER_SMALL_OBJECTS

func load_spider_sprite() -> void:
	# Try to load SpriteFrames resource first
	var sprite_frames_path = "res://assets/animations/spider_animations.tres"
	if ResourceLoader.exists(sprite_frames_path):
		var sprite_frames = load(sprite_frames_path)
		if sprite_frames and animated_sprite:
			animated_sprite.sprite_frames = sprite_frames
			# Check if idle_side animation exists, otherwise try just "idle"
			if sprite_frames.has_animation("idle_side"):
				animated_sprite.play("idle_side")
			elif sprite_frames.has_animation("idle"):
				animated_sprite.play("idle")
			animated_sprite.visible = true
			if sprite:
				sprite.visible = false
			if sprite_2d:
				sprite_2d.visible = false
			return
	
	# Fallback: Try to load individual sprite files
	var sprite_path = GameConfig.PATH_SPRITES_SPIDER + "spider_idle.png"
	if ResourceLoader.exists(sprite_path) and sprite_2d:
		sprite_2d.texture = load(sprite_path)
		if sprite_2d.texture:
			sprite_2d.offset = -sprite_2d.texture.get_size() / 2
			sprite_2d.visible = true
			if animated_sprite:
				animated_sprite.visible = false
			if sprite:
				sprite.visible = false
			return
	
	# No sprites found - use ColorRect placeholder
	if sprite:
		sprite.visible = true
	if animated_sprite:
		animated_sprite.visible = false
	if sprite_2d:
		sprite_2d.visible = false

func update_animation() -> void:
	if is_dead:
		return  # Don't update animation when dead
	
	if not animated_sprite or not animated_sprite.visible or not animated_sprite.sprite_frames:
		return
	
	var anim_name: String = "idle_side"  # Default animation
	
	# Determine animation based on state
	if is_hurt:
		anim_name = "hurt_side"
	elif is_attacking:
		anim_name = "attack_side"
	elif is_moving:
		anim_name = "walk_side"
	else:
		anim_name = "idle_side"
	
	# Flip sprite based on movement direction
	# When moving right (velocity.x > 0), flip horizontally
	# When moving left (velocity.x < 0), don't flip
	if abs(velocity.x) > 0.1:  # Only flip if actually moving horizontally
		animated_sprite.flip_h = (velocity.x > 0)
	
	# Play animation if it exists and is different from current
	if animated_sprite.sprite_frames.has_animation(anim_name):
		if animated_sprite.animation != anim_name:
			animated_sprite.play(anim_name)

func _process(delta: float) -> void:
	# ABSOLUTE FIRST CHECK: If dead, handle fade-out and stop other processing
	if is_dead:
		# CRITICAL: Continuously enforce death orientation to prevent any resets
		# If playing dead_lying, invert flip_h because sprite is drawn facing opposite direction
		if animated_sprite and animated_sprite.visible:
			if animated_sprite.animation == "dead_lying":
				animated_sprite.flip_h = not death_orientation  # Invert for dead_lying
			else:
				animated_sprite.flip_h = death_orientation  # Normal for death_side
		
		# Reset player_in_range to prevent any damage
		if player_in_range:
			player_in_range = false
			damage_timer = 0.0
		
		# Handle death fade-out
		handle_death_fadeout(delta)
		return  # Exit immediately, don't process anything else
	
	if is_frozen or is_playing_death_animation():
		# If frozen or playing death animation, reset player_in_range to prevent damage
		if player_in_range:
			player_in_range = false
			damage_timer = 0.0
		return
	
	# Check player distance as fallback (in case hitbox doesn't detect)
	# This should never execute if is_dead is true due to check above
	
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var distance_to_player = global_position.distance_to(player.global_position)
		# If player is very close (within 15 pixels), consider them in range
		if distance_to_player < 15.0:
			if not player_in_range:
				# Player just got close, set range and deal immediate damage
				player_in_range = true
				damage_timer = 0.0
				deal_damage_to_player()
			else:
				# Player is still close, continue damage timer
				damage_timer += delta
				if damage_timer >= DAMAGE_INTERVAL:
					deal_damage_to_player()
					damage_timer = 0.0
		else:
			# Player moved away
			if player_in_range:
				player_in_range = false
				damage_timer = 0.0
	else:
		# No player found, reset range
		if player_in_range:
			player_in_range = false
			damage_timer = 0.0
	
	# Drop traps while moving
	if is_moving:
		trap_drop_timer += delta
		if trap_drop_timer >= GameConfig.TRAP_DROP_INTERVAL:
			trap_drop_timer = 0.0
			# Random chance to drop trap
			if randf() < GameConfig.TRAP_DROP_CHANCE:
				drop_trap()

func _physics_process(delta: float) -> void:
	if is_dead or is_frozen:
		if is_frozen:
			velocity = Vector2.ZERO
			move_and_slide()
		return
	
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		# No player found, just wander
		wander(delta)
		is_moving = velocity.length() > 5.0
		update_animation()
		return
	
	# Check distance to player
	var distance_to_player = global_position.distance_to(player.global_position)
	
	if distance_to_player <= detection_range:
		# Player detected - move toward player magnetically
		var direction_to_player = (player.global_position - global_position).normalized()
		velocity = direction_to_player * move_speed
		move_and_slide()
		is_moving = true
	else:
		# Player too far - wander around
		wander(delta)
		is_moving = velocity.length() > 5.0
	
	# Update animation based on movement state
	update_animation()

func wander(delta: float) -> void:
	# Update wander timer
	wander_timer += delta
	
	# Change direction periodically
	if wander_timer >= WANDER_INTERVAL:
		wander_timer = 0.0
		# Random direction
		var angle = randf() * TAU  # Random angle in radians
		wander_direction = Vector2(cos(angle), sin(angle))
	
	# Move in wander direction
	if wander_direction != Vector2.ZERO:
		velocity = wander_direction * WANDER_SPEED
		move_and_slide()
	else:
		velocity = Vector2.ZERO

func _on_hitbox_body_entered(body: Node2D) -> void:
	# ABSOLUTE FIRST CHECK: If dead, ignore completely
	if is_dead:
		print("❌ BLOCKED: Spider hitbox body_entered but spider is DEAD!")
		return
	
	# Check if it's the player
	if body.is_in_group("player") and not is_dead and not is_playing_death_animation():
		print("🕷️ Spider hitbox: Player entered! Distance: ", global_position.distance_to(body.global_position))
		player_in_range = true
		damage_timer = 0.0  # Reset timer when player enters
		# Deal immediate damage on first contact
		deal_damage_to_player()
	else:
		print("⚠️ Spider hitbox: body_entered but not player or spider is dead/animating")

func _on_hitbox_body_exited(body: Node2D) -> void:
	# Check if it's the player
	if body.is_in_group("player"):
		print("🕷️ Spider hitbox: Player exited!")
		# Only reset if spider is not dead (to prevent issues during death animation)
		if not is_dead and not is_playing_death_animation():
			player_in_range = false
			damage_timer = 0.0  # Reset timer when player leaves

func freeze() -> void:
	# Freeze the spider (called when game over)
	is_frozen = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	set_process(false)
	print("❄️ Spider frozen!")

func deal_damage_to_player() -> void:
	# ABSOLUTE FIRST CHECK: If dead, return immediately - no exceptions!
	if is_dead:
		print("❌ BLOCKED: Spider is DEAD - damage prevented!")
		return
	
	# Don't deal damage if frozen or playing death animation
	if is_frozen:
		print("⚠️ Spider: Attempted to deal damage but spider is frozen!")
		return
	if is_playing_death_animation():
		print("⚠️ Spider: Attempted to deal damage but spider is playing death animation!")
		return
	
	# Double-check hitbox is still monitoring
	if hitbox and not hitbox.monitoring:
		print("⚠️ Spider: Attempted to deal damage but hitbox is disabled!")
		return
	
	# Final safety check: if collision is disabled, don't deal damage
	if collision_shape and collision_shape.disabled:
		print("⚠️ Spider: Attempted to deal damage but collision is disabled!")
		return
	
	var player = get_tree().get_first_node_in_group("player")
	if player and player.has_method("take_damage"):
		# Pass spider position for knockback direction
		print("🕷️ Spider dealing damage to player! Distance: ", global_position.distance_to(player.global_position))
		player.take_damage(10.0, global_position)  # Spider deals 10 damage
	else:
		print("⚠️ Spider: Player not found or doesn't have take_damage method")

func is_playing_death_animation() -> bool:
	# Check if spider is currently playing death animation
	if animated_sprite and animated_sprite.visible and animated_sprite.sprite_frames:
		var current_anim = animated_sprite.animation
		if current_anim and (current_anim.begins_with("death") or current_anim == "dead_lying"):
			return true
	return false

func handle_death_fadeout(delta: float) -> void:
	# Handle the fade-out process for dead spider
	death_timer += delta
	
	# CRITICAL: Maintain the death orientation throughout fade-out
	# If playing dead_lying, invert flip_h because sprite is drawn facing opposite direction
	if animated_sprite and animated_sprite.visible:
		if animated_sprite.animation == "dead_lying":
			animated_sprite.flip_h = not death_orientation  # Invert for dead_lying
		else:
			animated_sprite.flip_h = death_orientation  # Normal for death_side
	
	# Calculate fade progress
	var fade_start_time = death_display_time - fade_duration
	if death_timer >= fade_start_time:
		# Start fading out
		var fade_progress = (death_timer - fade_start_time) / fade_duration
		fade_progress = clamp(fade_progress, 0.0, 1.0)
		
		# Calculate alpha (1.0 = fully visible, 0.0 = fully transparent)
		var alpha = 1.0 - fade_progress
		
		# Apply fade to sprite
		var sprite_node = get_current_sprite_node()
		if sprite_node:
			sprite_node.modulate.a = alpha
		
		# Destroy spider when fully faded
		if fade_progress >= 1.0:
			queue_free()
	else:
		# Not fading yet, ensure sprite is fully visible
		var sprite_node = get_current_sprite_node()
		if sprite_node:
			sprite_node.modulate.a = 1.0

func get_current_sprite_node() -> Node:
	# Helper function to get the current visible sprite node
	if animated_sprite and animated_sprite.visible:
		return animated_sprite
	elif sprite_2d and sprite_2d.visible:
		return sprite_2d
	elif sprite and sprite.visible:
		return sprite
	return null

func _on_hitbox_area_entered(area: Area2D) -> void:
	# Check if it's a bullet
	if area.is_in_group("bullet"):
		take_damage(5.0)  # Each bullet does 5 damage
		# Remove bullet
		area.queue_free()

func take_damage(amount: float) -> void:
	if is_dead:
		return
	
	current_health -= amount
	
	# Play hurt animation
	is_hurt = true
	update_animation()
	
	# Visual feedback: flash red briefly
	var sprite_node = null
	if animated_sprite and animated_sprite.visible:
		sprite_node = animated_sprite
	elif sprite_2d and sprite_2d.visible:
		sprite_node = sprite_2d
	elif sprite and sprite.visible:
		sprite_node = sprite
	
	if sprite_node:
		if sprite_node is ColorRect:
			var original_color = sprite_node.color
			sprite_node.color = Color(1, 0.3, 0.3, 1)  # Red flash
			await get_tree().create_timer(0.1).timeout
			if is_instance_valid(sprite_node):
				sprite_node.color = original_color
		else:
			# For AnimatedSprite2D or Sprite2D, use modulate
			var original_modulate = sprite_node.modulate
			sprite_node.modulate = Color(1, 0.3, 0.3, 1)  # Red flash
			await get_tree().create_timer(0.1).timeout
			if is_instance_valid(sprite_node):
				sprite_node.modulate = original_modulate
	
	# Drop blood effect
	drop_blood()
	
	# Reset hurt state after animation
	await get_tree().create_timer(0.3).timeout
	is_hurt = false
	update_animation()
	
	if current_health <= 0:
		die()

func die() -> void:
	if is_dead:
		return
	
	# CRITICAL: Set is_dead FIRST before anything else
	is_dead = true
	
	# CRITICAL: Stop processing immediately to prevent any damage checks
	set_process(false)
	set_physics_process(false)
	
	# CRITICAL: Reset player_in_range FIRST to prevent any damage processing
	player_in_range = false
	damage_timer = 0.0
	
	# Capture the current facing direction before stopping movement
	var facing_right: bool = false
	if animated_sprite and animated_sprite.visible:
		# Use current flip_h state if available, otherwise use velocity direction
		if abs(velocity.x) > 0.1:
			facing_right = (velocity.x > 0)
		else:
			# If not moving, use current flip_h state
			facing_right = animated_sprite.flip_h
	
	# Store death orientation for the entire death sequence
	death_orientation = facing_right
	
	# Stop all movement immediately
	velocity = Vector2.ZERO
	
	# Disable main collision shape to prevent any collision
	if collision_shape:
		collision_shape.set_deferred("disabled", true)
		collision_shape.disabled = true
	
	# Disable hitbox immediately to prevent any damage (use call_deferred for immediate effect)
	if hitbox:
		# Disconnect signals to prevent any queued signals from triggering
		if hitbox.body_entered.is_connected(_on_hitbox_body_entered):
			hitbox.body_entered.disconnect(_on_hitbox_body_entered)
		if hitbox.body_exited.is_connected(_on_hitbox_body_exited):
			hitbox.body_exited.disconnect(_on_hitbox_body_exited)
		if hitbox.area_entered.is_connected(_on_hitbox_area_entered):
			hitbox.area_entered.disconnect(_on_hitbox_area_entered)
		
		# Disable monitoring immediately using call_deferred to avoid physics errors
		hitbox.call_deferred("set_monitoring", false)
		hitbox.call_deferred("set_monitorable", false)
		# Also set directly as backup
		hitbox.monitoring = false
		hitbox.monitorable = false
		
		# Disable hitbox collision shape as well
		var hitbox_collision = hitbox.get_node_or_null("CollisionShape2D")
		if hitbox_collision:
			hitbox_collision.set_deferred("disabled", true)
			hitbox_collision.disabled = true
	
	# Play death_side animation first, then switch to dead_lying
	if animated_sprite and animated_sprite.visible and animated_sprite.sprite_frames:
		if animated_sprite.sprite_frames.has_animation("death_side"):
			# Apply the correct horizontal orientation before playing death animation
			animated_sprite.flip_h = death_orientation
			
			# Play death_side animation first (non-looping)
			animated_sprite.sprite_frames.set_animation_loop("death_side", false)
			animated_sprite.play("death_side")
			
			# Disable hitbox again after animation starts (extra safety)
			if hitbox:
				hitbox.set_deferred("monitoring", false)
				hitbox.set_deferred("monitorable", false)
			
			# Wait for death_side animation to finish
			var frame_count = animated_sprite.sprite_frames.get_frame_count("death_side")
			var fps = animated_sprite.sprite_frames.get_animation_speed("death_side")
			var death_duration = frame_count / fps if fps > 0 and frame_count > 0 else 1.0
			
			# Monitor animation to detect when it finishes
			var elapsed_time = 0.0
			var max_wait_time = death_duration + 0.5  # Safety timeout
			
			while elapsed_time < max_wait_time:
				if not is_inside_tree():
					break
				
				var tree = get_tree()
				if not tree:
					break
				
				await tree.process_frame
				elapsed_time += get_process_delta_time()
				
				# Check if animation finished (not playing anymore or reached last frame)
				if not animated_sprite.is_playing() or animated_sprite.frame >= frame_count - 1:
					# Wait a tiny bit to ensure last frame is shown
					if is_inside_tree() and get_tree():
						await get_tree().create_timer(0.05).timeout
					break
			
			# Switch to dead_lying after death_side finishes
			# IMPORTANT: dead_lying sprite is drawn facing opposite direction, so invert flip_h
			if animated_sprite.sprite_frames.has_animation("dead_lying"):
				# Invert the flip because dead_lying is drawn facing opposite direction
				animated_sprite.flip_h = not death_orientation  # Invert to match visual orientation
				animated_sprite.sprite_frames.set_animation_loop("dead_lying", true)
				animated_sprite.play("dead_lying")
				# CRITICAL: Immediately set flip_h again after play() (play() can reset it)
				animated_sprite.flip_h = not death_orientation
				
				# Ensure flip persists by checking multiple times after play()
				if is_inside_tree() and get_tree():
					await get_tree().process_frame
					animated_sprite.flip_h = not death_orientation
					await get_tree().process_frame
					animated_sprite.flip_h = not death_orientation
					await get_tree().process_frame
					animated_sprite.flip_h = not death_orientation
			else:
				# If dead_lying doesn't exist, just stop
				animated_sprite.stop()
		elif animated_sprite.sprite_frames.has_animation("dead_lying"):
			# Fallback: if death_side doesn't exist, play dead_lying directly
			# IMPORTANT: dead_lying sprite is drawn facing opposite direction, so invert flip_h
			animated_sprite.flip_h = not death_orientation  # Invert to match visual orientation
			animated_sprite.play("dead_lying")
			animated_sprite.sprite_frames.set_animation_loop("dead_lying", true)
			animated_sprite.flip_h = not death_orientation  # Ensure it's set after play()
	
	# Ensure sprite is fully visible when first dead
	var sprite_node = get_current_sprite_node()
	if sprite_node:
		sprite_node.modulate.a = 1.0
	
	# Drop loot immediately
	drop_loot()
	
	# Start death fade-out process (re-enable _process for fade-out)
	set_process(true)
	death_timer = 0.0

func drop_loot() -> void:
	# Drop coins (1-3 random)
	var coin_count = randi_range(coin_drop_min, coin_drop_max)
	var coin_scene = preload("res://scenes/collectibles/coin.tscn")
	
	for i in range(coin_count):
		var coin = coin_scene.instantiate()
		# Offset coins slightly so they don't overlap
		coin.global_position = global_position + Vector2(randf_range(-10, 10), randf_range(-10, 10))
		get_parent().add_child(coin)
	
	# Drop XP
	var xp_scene = preload("res://scenes/collectibles/xp_orb.tscn")
	var xp = xp_scene.instantiate()
	xp.global_position = global_position + Vector2(randf_range(-5, 5), randf_range(-5, 5))
	xp.xp_value = xp_drop
	get_parent().add_child(xp)
	
	# Drop health potions (10% chance, up to 2)
	if randf() < health_potion_drop_chance:
		var health_potion_count = randi_range(1, health_potion_drop_max)
		var health_potion_scene = preload("res://scenes/collectibles/health_potion.tscn")
		
		for i in range(health_potion_count):
			var health_potion = health_potion_scene.instantiate()
			# Offset health potions slightly so they don't overlap
			health_potion.global_position = global_position + Vector2(randf_range(-10, 10), randf_range(-10, 10))
			get_parent().add_child(health_potion)

func drop_trap() -> void:
	# Drop trap at spider's current position
	var trap_scene = preload("res://scenes/traps/spider_trap.tscn")
	var trap = trap_scene.instantiate()
	trap.global_position = global_position + Vector2(randf_range(-5, 5), randf_range(-5, 5))
	get_parent().add_child(trap)

func drop_blood() -> void:
	# Drop blood effect at spider's current position
	var blood_scene = preload("res://scenes/effects/blood.tscn")
	var blood = blood_scene.instantiate()
	# Offset blood slightly from spider position (random offset)
	blood.global_position = global_position + Vector2(randf_range(-8, 8), randf_range(-8, 8))
	get_parent().add_child(blood)
