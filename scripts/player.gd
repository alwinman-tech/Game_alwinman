extends CharacterBody2D
## Player Controller - Top-down movement with aiming, shooting, sprinting, and jumping
## Uses AnimatedSprite2D with SpriteFrames for pixel art animations

# Movement speed in pixels per second (can be overridden in inspector)
@export var speed: float = GameConfig.PLAYER_SPEED
@export var sprint_speed: float = GameConfig.PLAYER_SPRINT_SPEED
@export var bullet_speed: float = GameConfig.BULLET_SPEED
@export var fire_rate: float = GameConfig.BULLET_FIRE_RATE

# Magic spell settings
@export var magic_mana_cost_percent: float = GameConfig.MAGIC_MANA_COST_PERCENT

# Stamina settings
@export var stamina_drain_rate: float = GameConfig.PLAYER_SPRINT_STAMINA_DRAIN
@export var stamina_regen_rate: float = GameConfig.PLAYER_STAMINA_REGEN
@export var stamina_exhausted_threshold: float = GameConfig.PLAYER_STAMINA_EXHAUSTED_THRESHOLD

# Jump settings
@export var jump_height: float = 8.0  # Base jump height (pixels)
@export var jump_duration: float = 0.3  # How long jump takes (seconds)
@export var double_jump_height_multiplier: float = 1.5  # Double jump height multiplier
var current_jump_height: float = 8.0  # Current jump height (can be modified for double jump)

# Animation settings
@export var invert_side_flip: bool = true  # If true, flips when moving right (for sprites facing left by default). Set to false if sprite faces right.

# Player stats
@export var max_health: float = GameConfig.PLAYER_MAX_HEALTH
@export var max_stamina: float = GameConfig.PLAYER_MAX_STAMINA
@export var max_bullets: int = GameConfig.PLAYER_MAX_BULLETS
@export var max_mana: float = GameConfig.PLAYER_MAX_MANA

var current_health: float
var current_stamina: float
var current_bullets: int
var current_mana: float
var wood_count: int = 0  # Wood inventory
var stone_count: int = 0  # Stone inventory
var spider_silk_count: int = 0  # Spider silk inventory

# Sprint state
var is_sprinting: bool = false
var is_exhausted: bool = false

# Shield system
var shields: int = 3  # Number of shields available
var is_shield_active: bool = false  # Is shield currently active
var shield_timer: float = 0.0
const SHIELD_DURATION: float = GameConfig.SHIELD_DURATION  # 5 seconds of invincibility per shield

# Invincibility state (used by shield)
var is_invincible: bool = false

# Slowness effect (from traps)
var slowness_multiplier: float = 1.0  # Speed multiplier (1.0 = normal, 0.5 = 50% speed)
var slowness_timer: float = 0.0  # Timer for slowness effect

# Animation state
var is_hurt: bool = false
var is_dead: bool = false
var hurt_timer: float = 0.0
const HURT_ANIMATION_DURATION: float = GameConfig.HURT_ANIMATION_DURATION  # How long hurt animation plays
@onready var red_flash_timer: Timer = $RedFlashTimer  # Timer for red flash effect

# Knockback state
var knockback_velocity: Vector2 = Vector2.ZERO
var knockback_decay: float = 0.85  # How fast knockback fades (0.85 = 15% reduction per frame)
const KNOCKBACK_FORCE: float = 200.0  # Base knockback force

# Jump state
var is_jumping: bool = false
var can_double_jump: bool = false  # Can perform double jump while in air
var has_double_jumped: bool = false  # Has already used double jump
var jump_timer: float = 0.0
var jump_height_z: float = 0.0
var is_on_stone: bool = false
var space_was_pressed: bool = false
var space_press_time: float = 0.0  # Track time since last space press for double-click detection
var last_space_press_time: float = -1.0  # Time of last space press
const DOUBLE_CLICK_TIME: float = 0.3  # Max time between presses for double-click (seconds)
var q_was_pressed: bool = false  # Track Q key for shield activation

# Animation state
var current_direction: DirectionUtils.Direction = DirectionUtils.Direction.DOWN
var last_movement_direction: Vector2 = Vector2.DOWN

# References
@onready var animated_sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var sprite_2d: Sprite2D = get_node_or_null("Sprite2D")
@onready var aim_indicator: Node2D = $AimIndicator
@onready var bullet_spawn: Marker2D = $AimIndicator/BulletSpawn
@onready var shadow: ColorRect = $Shadow
@onready var platform_detector: Area2D = $PlatformDetector
@onready var interaction_area: Area2D = $InteractionArea

# Scenes
var bullet_scene: PackedScene
var magic_circle_scene: PackedScene

# Shooting state
var can_shoot: bool = true
var can_cast_magic: bool = true
var can_chop: bool = true  # Can perform tree chopping attack
var is_chopping: bool = false  # Is currently chopping (prevents multiple simultaneous chops)

# Signals to update HUD
signal stats_changed(health: float, stamina: float, bullets: int, mana: float)
signal exhaustion_changed(is_exhausted: bool)
signal magic_cooldown_changed(on_cooldown: bool)
signal shields_changed(shields: int)
signal wood_changed(wood: int)
signal stone_changed(stone: int)
signal spider_silk_changed(silk: int)

func _ready() -> void:
	print("✅ Player ready!")
	bullet_scene = preload("res://scenes/bullet/bullet.tscn")
	magic_circle_scene = preload("res://scenes/spells/magic_circle.tscn")
	
	# Initialize stats
	current_health = max_health
	current_stamina = max_stamina
	current_bullets = max_bullets
	current_mana = max_mana
	
	# Set collision layers
	collision_layer = GameConfig.LAYER_PLAYER
	collision_mask = GameConfig.LAYER_WALLS_TREES | GameConfig.LAYER_SMALL_OBJECTS
	
	# Set z-index
	z_index = GameConfig.Z_PLAYER
	
	# Set sprite z-index to match player z-index
	if animated_sprite:
		animated_sprite.z_index = GameConfig.Z_PLAYER
	if sprite_2d:
		sprite_2d.z_index = GameConfig.Z_PLAYER
	
	# Set aim indicator z-index (above props)
	aim_indicator.z_index = GameConfig.Z_AIM_INDICATOR
	if aim_indicator.has_node("Arrow"):
		aim_indicator.get_node("Arrow").z_index = GameConfig.Z_AIM_INDICATOR
	
	# Setup platform detector
	setup_platform_detector()
	current_jump_height = jump_height  # Initialize current jump height
	
	# Initialize jump visuals (set shadow to ground state)
	jump_height_z = 0.0
	# Ensure shadow is properly initialized before calling update_jump_visuals
	if shadow:
		shadow.scale = Vector2(1.0, 0.5)
		shadow.modulate.a = 0.3
	update_jump_visuals()
	
	# Check if SpriteFrames has frames set up
	var has_frames = false
	if animated_sprite and animated_sprite.sprite_frames:
		if animated_sprite.sprite_frames.has_animation("idle_down"):
			var frame_count = animated_sprite.sprite_frames.get_frame_count("idle_down")
			if frame_count > 0:
				has_frames = true
				animated_sprite.visible = true
				play_animation("idle_down")
	
	# If no frames, use fallback with individual sprite files
	if not has_frames:
		load_fallback_sprite()
	
	# Emit initial stats
	call_deferred("emit_stats")
	call_deferred("emit_exhaustion")
	call_deferred("emit_shields")
	
	# Connect interaction area for enemy collision detection
	if interaction_area:
		# Set interaction area to player layer so enemy hitboxes can detect it
		interaction_area.collision_layer = GameConfig.LAYER_PLAYER
		interaction_area.collision_mask = GameConfig.LAYER_ENEMY
		interaction_area.body_entered.connect(_on_interaction_area_body_entered)
	
	# Setup red flash timer
	if red_flash_timer:
		red_flash_timer.one_shot = true
		red_flash_timer.wait_time = 0.1
		if not red_flash_timer.timeout.is_connected(_on_red_flash_timeout):
			red_flash_timer.timeout.connect(_on_red_flash_timeout)

func load_fallback_sprite() -> void:
	# Fallback: Use individual sprite files if SpriteFrames not configured
	# Hide AnimatedSprite2D completely to prevent showing sprite sheet
	if animated_sprite:
		animated_sprite.visible = false
		animated_sprite.stop()  # Stop any animation attempts
	
	# Create or get Sprite2D node
	if not sprite_2d:
		sprite_2d = Sprite2D.new()
		sprite_2d.name = "Sprite2D"
		if animated_sprite:
			sprite_2d.position = animated_sprite.position
			sprite_2d.scale = animated_sprite.scale
			sprite_2d.z_index = animated_sprite.z_index
		add_child(sprite_2d)
		move_child(sprite_2d, 1)  # After Shadow
	
	# Load default sprite
	load_sprite_for_state("idle", "down")
	sprite_2d.visible = true

func load_sprite_for_state(state: String, direction: String) -> void:
	# Load individual sprite file based on state and direction
	if not sprite_2d or not sprite_2d.visible:
		return
	
	var dir_prefix: String
	match direction:
		"down":
			dir_prefix = "D"
		"side":
			dir_prefix = "S"
		"up":
			dir_prefix = "U"
		_:
			dir_prefix = "D"
	
	var state_suffix: String
	match state:
		"idle":
			state_suffix = "Idle"
		"walk":
			state_suffix = "Walk"
		"attack":
			state_suffix = "Attack"
		_:
			state_suffix = "Idle"
	
	var sprite_path: String = GameConfig.PATH_SPRITES_PLAYER + dir_prefix + "_" + state_suffix + ".png"
	if ResourceLoader.exists(sprite_path):
		sprite_2d.texture = load(sprite_path)
		if sprite_2d.texture:
			sprite_2d.offset = -sprite_2d.texture.get_size() / 2
	else:
		print("⚠️ Sprite not found: ", sprite_path)

func setup_platform_detector() -> void:
	if platform_detector:
		if not platform_detector.body_entered.is_connected(_on_platform_entered):
			platform_detector.body_entered.connect(_on_platform_entered)
		if not platform_detector.body_exited.is_connected(_on_platform_exited):
			platform_detector.body_exited.connect(_on_platform_exited)

func _on_platform_entered(body: Node2D) -> void:
	if body.is_in_group("stone_platform"):
		is_on_stone = true

func _on_platform_exited(body: Node2D) -> void:
	if body.is_in_group("stone_platform"):
		is_on_stone = false

func emit_stats() -> void:
	stats_changed.emit(current_health, current_stamina, current_bullets, current_mana)

func emit_exhaustion() -> void:
	exhaustion_changed.emit(is_exhausted)

func emit_magic_cooldown(on_cooldown: bool) -> void:
	magic_cooldown_changed.emit(on_cooldown)

func get_direction_from_movement(movement: Vector2) -> DirectionUtils.Direction:
	# Use DirectionUtils helper
	return DirectionUtils.get_direction_from_movement(movement)

func play_animation(anim_name: String) -> void:
	# Don't play animations if dead (except dead_all which is handled in die())
	if is_dead and anim_name != "dead_all":
		return
	if animated_sprite and animated_sprite.sprite_frames:
		if animated_sprite.sprite_frames.has_animation(anim_name):
			var frame_count = animated_sprite.sprite_frames.get_frame_count(anim_name)
			if frame_count > 0:
				# Make sure attack animations don't loop
				if anim_name.begins_with("attack"):
					# Force attack animations to play once
					animated_sprite.play(anim_name)
					# Ensure it doesn't loop by checking the animation settings
					# (This is handled in SpriteFrames, but we ensure it here too)
				else:
					animated_sprite.play(anim_name)
			else:
				print("⚠️ Animation '", anim_name, "' has no frames!")

func _physics_process(delta: float) -> void:
	# --- MOVEMENT ---
	var input_direction := Vector2.ZERO
	
	# Arrow keys (built-in)
	if Input.is_action_pressed("ui_up"):
		input_direction.y -= 1
	if Input.is_action_pressed("ui_down"):
		input_direction.y += 1
	if Input.is_action_pressed("ui_left"):
		input_direction.x -= 1
	if Input.is_action_pressed("ui_right"):
		input_direction.x += 1
	
	# WASD keys (direct detection)
	if Input.is_physical_key_pressed(KEY_W):
		input_direction.y -= 1
	if Input.is_physical_key_pressed(KEY_S):
		input_direction.y += 1
	if Input.is_physical_key_pressed(KEY_A):
		input_direction.x -= 1
	if Input.is_physical_key_pressed(KEY_D):
		input_direction.x += 1
	
	input_direction = input_direction.normalized()
	
	# Get aim direction (mouse position)
	var mouse_pos := get_global_mouse_position()
	var aim_direction := (mouse_pos - global_position).normalized()
	
	# Update animation direction and state based on movement
	# Check if attack animation is still playing
	var is_attacking = false
	if animated_sprite and animated_sprite.sprite_frames and animated_sprite.visible:
		var current_anim = animated_sprite.animation
		if current_anim and current_anim.begins_with("attack"):
			# Check if attack is actually still playing and not finished
			var frame_count = animated_sprite.sprite_frames.get_frame_count(current_anim)
			var current_frame = animated_sprite.frame
			# Attack is done if we're on the last frame and not playing, or animation finished
			if animated_sprite.is_playing() and current_frame < frame_count - 1:
				is_attacking = true
			else:
				# Attack finished, force stop if still playing
				if animated_sprite.is_playing():
					animated_sprite.stop()
	
	# Only update animation if not attacking (attack will finish and then update naturally)
	if not is_attacking:
		if input_direction != Vector2.ZERO:
			# When moving: face movement direction
			last_movement_direction = input_direction
			current_direction = get_direction_from_movement(input_direction)
			update_animation("walk")
		else:
			# When not moving: face aim direction (mouse)
			current_direction = get_direction_from_movement(aim_direction)
			# Update last_movement_direction for flip logic when aiming
			if current_direction == DirectionUtils.Direction.SIDE:
				last_movement_direction = aim_direction
			update_animation("idle")
	
	# --- SPRINTING ---
	var current_speed := speed
	var is_moving := input_direction != Vector2.ZERO
	var shift_held := Input.is_physical_key_pressed(KEY_SHIFT)
	
	var can_sprint := not is_exhausted and current_stamina > 0
	
	if shift_held and is_moving and can_sprint:
		is_sprinting = true
		current_speed = sprint_speed
		current_stamina = max(0, current_stamina - stamina_drain_rate * delta)
		
		if current_stamina <= 0:
			is_exhausted = true
			emit_exhaustion()
		
		emit_stats()
	else:
		is_sprinting = false
		if current_stamina < max_stamina:
			current_stamina = min(max_stamina, current_stamina + stamina_regen_rate * delta)
			
			if is_exhausted and current_stamina >= stamina_exhausted_threshold:
				is_exhausted = false
				emit_exhaustion()
			
			emit_stats()
	
	# --- SLOWNESS EFFECT ---
	handle_slowness(delta)
	
	# Apply slowness multiplier to speed
	current_speed *= slowness_multiplier
	
	# Apply movement
	velocity = input_direction * current_speed
	
	# Apply knockback (adds to movement)
	velocity += knockback_velocity
	
	# Collision handling
	if is_jumping:
		collision_mask = GameConfig.LAYER_WALLS_TREES
		z_index = GameConfig.Z_PLAYER_JUMPING
	else:
		collision_mask = GameConfig.LAYER_WALLS_TREES | GameConfig.LAYER_SMALL_OBJECTS
		z_index = GameConfig.Z_PLAYER
	
	# Update sprite z-index to match player z-index
	if animated_sprite and animated_sprite.visible:
		animated_sprite.z_index = z_index
	elif sprite_2d and sprite_2d.visible:
		sprite_2d.z_index = z_index
	
	move_and_slide()
	
	# Apply knockback decay
	knockback_velocity *= knockback_decay
	# Stop knockback if it's very small
	if knockback_velocity.length() < 5.0:
		knockback_velocity = Vector2.ZERO
	
	# --- JUMPING ---
	handle_jumping(delta)
	handle_hurt_animation(delta) # Update hurt animation timer
	handle_shield(delta) # Update shield timer
	
	# Don't allow movement/actions if dead
	if is_dead:
		return
	
	# Don't allow movement/actions if hurt animation is playing
	if is_hurt:
		return
	
	# --- AIMING ---
	# (aim_direction already calculated above for animation direction)
	aim_indicator.rotation = aim_direction.angle()
	
	# --- SHOOTING ---
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and can_shoot and current_bullets > 0:
		shoot()
	
	# --- MAGIC SPELL ---
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and can_cast_magic:
		cast_magic_circle()
	
	# --- SHIELD ACTIVATION ---
	var q_pressed = Input.is_physical_key_pressed(KEY_Q)
	var q_just_pressed = q_pressed and not q_was_pressed
	q_was_pressed = q_pressed
	
	if q_just_pressed:
		activate_shield()
	
	# --- TREE CHOPPING ---
	var f_pressed = Input.is_physical_key_pressed(KEY_F)
	
	if f_pressed and can_chop and not is_chopping:
		chop_tree()

func update_animation(state: String) -> void:
	# Don't update animation if dead (dead_all is already playing)
	if is_dead:
		# Make sure dead_all is still playing if it exists
		if animated_sprite and animated_sprite.sprite_frames:
			# Don't restart death animations - only switch to dead_all if not already there
			var current_anim = animated_sprite.animation
			if current_anim and current_anim.begins_with("death_"):
				# Death animation is playing, don't interrupt it
				return
			
			if animated_sprite.sprite_frames.has_animation("dead_all"):
				if animated_sprite.animation != "dead_all":
					animated_sprite.play("dead_all")
					# Stop it immediately if it's a single frame
					var dead_all_frames = animated_sprite.sprite_frames.get_frame_count("dead_all")
					if dead_all_frames == 1:
						animated_sprite.stop()
		return
	# Don't update animation if hurt
	if is_hurt:
		return
	
	# Build direction string using DirectionUtils
	var dir_str: String = DirectionUtils.direction_to_string(current_direction)
	
	# If using SpriteFrames (AnimatedSprite2D)
	if animated_sprite and animated_sprite.sprite_frames and animated_sprite.visible:
		# Check current animation state
		var current_anim = animated_sprite.animation
		if current_anim and current_anim.begins_with("attack"):
			# Attack animations should NOT loop - check if it finished
			var frame_count = animated_sprite.sprite_frames.get_frame_count(current_anim)
			var current_frame = animated_sprite.frame
			
			# If we're on the last frame or animation stopped, force transition
			if current_frame >= frame_count - 1 or not animated_sprite.is_playing():
				# Attack finished - force stop and allow transition
				animated_sprite.stop()
				# Continue to play new animation below
			else:
				# Still playing attack, don't interrupt
				return
		
		var anim_name = DirectionUtils.build_animation_name(state, current_direction)
		play_animation(anim_name)
		
		# Flip sprite horizontally for left/right facing (Side direction only)
		if current_direction == DirectionUtils.Direction.SIDE:
			# Determine flip based on direction (left = flip, right = no flip)
			# last_movement_direction contains either movement or aim direction
			var should_flip = (last_movement_direction.x < 0)
			# Apply invert setting if needed
			animated_sprite.flip_h = not should_flip if invert_side_flip else should_flip
		else:
			# Reset flip for non-side directions (down/up)
			animated_sprite.flip_h = false
	
	# If using fallback (Sprite2D with individual files)
	elif sprite_2d and sprite_2d.visible:
		load_sprite_for_state(state, dir_str)
		
		# Flip sprite horizontally for left movement (Side direction only)
		if current_direction == DirectionUtils.Direction.SIDE:
			var should_flip = (last_movement_direction.x < 0)
			sprite_2d.flip_h = not should_flip if invert_side_flip else should_flip
		else:
			# Reset flip for non-side directions
			sprite_2d.flip_h = false

func handle_jumping(delta: float) -> void:
	var space_pressed = Input.is_physical_key_pressed(KEY_SPACE)
	var space_just_pressed = space_pressed and not space_was_pressed
	space_was_pressed = space_pressed
	
	# Track space press timing for double-click detection
	if space_just_pressed or Input.is_action_just_pressed("ui_accept"):
		var current_time = Time.get_ticks_msec() / 1000.0
		var time_since_last_press = current_time - last_space_press_time
		
		# Check for double-click (within DOUBLE_CLICK_TIME)
		var is_double_click = last_space_press_time >= 0 and time_since_last_press < DOUBLE_CLICK_TIME
		last_space_press_time = current_time
		
		# Normal jump (on ground)
		if not is_jumping:
			# Check if we have enough stamina
			if current_stamina >= GameConfig.JUMP_STAMINA_COST:
				is_jumping = true
				can_double_jump = true
				has_double_jumped = false
				jump_timer = 0.0
				jump_height_z = 0.0
				current_jump_height = jump_height  # Reset to base height
				# Consume stamina
				current_stamina -= GameConfig.JUMP_STAMINA_COST
				emit_stats()
		
		# Double jump (in air, double-click)
		elif is_jumping and can_double_jump and not has_double_jumped and is_double_click:
			# Check if we have enough stamina for double jump
			if current_stamina >= GameConfig.DOUBLE_JUMP_STAMINA_COST:
				# Perform double jump (higher jump)
				has_double_jumped = true
				can_double_jump = false
				jump_timer = 0.0  # Reset timer for new jump
				jump_height_z = 0.0  # Reset height
				# Increase jump height for double jump
				current_jump_height = jump_height * double_jump_height_multiplier
				# Consume stamina
				current_stamina -= GameConfig.DOUBLE_JUMP_STAMINA_COST
				emit_stats()
	
	if is_jumping:
		jump_timer += delta
		var progress = jump_timer / jump_duration
		
		if progress < 1.0:
			jump_height_z = sin(progress * PI) * current_jump_height
			update_jump_visuals()
		else:
			is_jumping = false
			can_double_jump = false
			has_double_jumped = false
			jump_height_z = 0.0
			current_jump_height = jump_height  # Reset to base height
			update_jump_visuals()
			
			if is_on_stone:
				jump_height_z = 5.0
				update_jump_visuals()

func update_jump_visuals() -> void:
	# Get sprite node (could be AnimatedSprite2D or Sprite2D)
	var sprite_node = null
	if animated_sprite and animated_sprite.visible:
		sprite_node = animated_sprite
	elif sprite_2d and sprite_2d.visible:
		sprite_node = sprite_2d
	
	if not sprite_node or not shadow:
		return
	
	# Calculate normalized height (0 = ground, 1 = max jump height)
	var normalized_height = jump_height_z / jump_height if jump_height > 0 else 0.0
	
	# Update sprite position (move up as Z increases)
	sprite_node.position.y = -jump_height_z * 0.5
	
	# Update sprite scale (bigger when jumping)
	var scale_factor = 1.0 + normalized_height * 0.15
	sprite_node.scale = Vector2(scale_factor, scale_factor)
	
	# Update shadow size (larger when jumping, smaller when on ground)
	# When normalized_height is 0 (ground), shadow_scale should be 1.0
	# When normalized_height is 1 (max jump), shadow_scale should be 1.5
	var shadow_scale = 1.0 + normalized_height * 0.5
	shadow.scale = Vector2(shadow_scale, shadow_scale * 0.5)
	
	# Update shadow opacity (darker when on ground, lighter when jumping)
	var shadow_alpha = 0.3 - normalized_height * 0.15
	shadow.modulate.a = max(0.1, shadow_alpha)

func shoot() -> void:
	can_shoot = false
	
	# Get aim direction (mouse position) for attack animation
	var shoot_mouse_pos := get_global_mouse_position()
	var aim_direction := (shoot_mouse_pos - global_position).normalized()
	var attack_direction = get_direction_from_movement(aim_direction)
	
	# Play attack animation facing aim direction
	var dir_str: String = DirectionUtils.direction_to_string(attack_direction)
	
	# Play attack animation directly (bypass the check in update_animation)
	if animated_sprite and animated_sprite.sprite_frames and animated_sprite.visible:
		var anim_name = DirectionUtils.build_animation_name("attack", attack_direction)
		play_animation(anim_name)
		# Set flip for side direction based on aim direction
		if attack_direction == DirectionUtils.Direction.SIDE:
			var should_flip = (aim_direction.x < 0)
			animated_sprite.flip_h = not should_flip if invert_side_flip else should_flip
		else:
			animated_sprite.flip_h = false
	elif sprite_2d and sprite_2d.visible:
		load_sprite_for_state("attack", dir_str)
		if attack_direction == DirectionUtils.Direction.SIDE:
			var should_flip = (aim_direction.x < 0)
			sprite_2d.flip_h = not should_flip if invert_side_flip else should_flip
		else:
			sprite_2d.flip_h = false
	
	# Wait for attack animation to finish
	var attack_duration = 0.3  # Default fallback
	if animated_sprite and animated_sprite.sprite_frames and animated_sprite.visible:
		var anim_name = DirectionUtils.build_animation_name("attack", attack_direction)
		if animated_sprite.sprite_frames.has_animation(anim_name):
			# Get animation length from SpriteFrames
			var frame_count = animated_sprite.sprite_frames.get_frame_count(anim_name)
			var fps = animated_sprite.sprite_frames.get_animation_speed(anim_name)
			if fps > 0 and frame_count > 0:
				attack_duration = frame_count / fps
			# Add small buffer to ensure animation fully completes
			attack_duration += 0.05
	
	await get_tree().create_timer(attack_duration).timeout
	
	# After attack finishes, get current input and aim direction, then update animation accordingly
	var current_input = Vector2.ZERO
	if Input.is_action_pressed("ui_up") or Input.is_physical_key_pressed(KEY_W):
		current_input.y -= 1
	if Input.is_action_pressed("ui_down") or Input.is_physical_key_pressed(KEY_S):
		current_input.y += 1
	if Input.is_action_pressed("ui_left") or Input.is_physical_key_pressed(KEY_A):
		current_input.x -= 1
	if Input.is_action_pressed("ui_right") or Input.is_physical_key_pressed(KEY_D):
		current_input.x += 1
	
	# Get current aim direction for idle facing
	var current_mouse_pos := get_global_mouse_position()
	var current_aim_dir := (current_mouse_pos - global_position).normalized()
	
	# Force update to idle/walk based on current movement
	if current_input != Vector2.ZERO:
		last_movement_direction = current_input.normalized()
		current_direction = get_direction_from_movement(current_input.normalized())
		update_animation("walk")
	else:
		# When idle, face aim direction
		current_direction = get_direction_from_movement(current_aim_dir)
		if current_direction == DirectionUtils.Direction.SIDE:
			last_movement_direction = current_aim_dir
		update_animation("idle")
	
	# Use a bullet
	current_bullets -= 1
	emit_stats()
	
	# Create bullet instance
	var bullet = bullet_scene.instantiate()
	bullet.global_position = bullet_spawn.global_position
	
	# Use the same aim direction calculated above for bullet direction
	bullet.direction = aim_direction
	bullet.speed = bullet_speed
	
	get_parent().add_child(bullet)
	
	await get_tree().create_timer(fire_rate).timeout
	can_shoot = true

func chop_tree() -> void:
	if is_chopping:
		return  # Already chopping, prevent multiple simultaneous chops
	
	is_chopping = true
	
	# Get aim direction (mouse position) for attack animation
	var chop_mouse_pos := get_global_mouse_position()
	var aim_direction := (chop_mouse_pos - global_position).normalized()
	var attack_direction = get_direction_from_movement(aim_direction)
	
	# Play attack animation facing aim direction
	var dir_str: String = DirectionUtils.direction_to_string(attack_direction)
	
	# Play attack animation directly (bypass the check in update_animation)
	if animated_sprite and animated_sprite.sprite_frames and animated_sprite.visible:
		var anim_name = DirectionUtils.build_animation_name("attack", attack_direction)
		play_animation(anim_name)
		# Set flip for side direction based on aim direction
		if attack_direction == DirectionUtils.Direction.SIDE:
			var should_flip = (aim_direction.x < 0)
			animated_sprite.flip_h = not should_flip if invert_side_flip else should_flip
		else:
			animated_sprite.flip_h = false
	elif sprite_2d and sprite_2d.visible:
		load_sprite_for_state("attack", dir_str)
		if attack_direction == DirectionUtils.Direction.SIDE:
			var should_flip = (aim_direction.x < 0)
			sprite_2d.flip_h = not should_flip if invert_side_flip else should_flip
		else:
			sprite_2d.flip_h = false
	
	# Wait for attack animation to finish
	var attack_duration = 0.3  # Default fallback
	if animated_sprite and animated_sprite.sprite_frames and animated_sprite.visible:
		var anim_name = DirectionUtils.build_animation_name("attack", attack_direction)
		if animated_sprite.sprite_frames.has_animation(anim_name):
			var frame_count = animated_sprite.sprite_frames.get_frame_count(anim_name)
			var fps = animated_sprite.sprite_frames.get_animation_speed(anim_name)
			if fps > 0 and frame_count > 0:
				attack_duration = frame_count / fps
			attack_duration += 0.05
	
	await get_tree().create_timer(attack_duration).timeout
	
	# Get mouse position in world coordinates
	var mouse_pos = get_global_mouse_position()
	
	# Try to find tree first, then rock, then spider trap
	var target_tree = find_tree_at_mouse(mouse_pos)
	var target_rock = find_rock_at_mouse(mouse_pos)
	var target_trap = find_spider_trap_at_mouse(mouse_pos)
	
	# Damage the tree if found and mouse is pointing at it
	if target_tree and target_tree.has_method("take_chop_damage"):
		target_tree.take_chop_damage(GameConfig.TREE_CHOP_DAMAGE)
	# Damage the rock if found and mouse is pointing at it (prioritize tree if both found)
	elif target_rock and target_rock.has_method("take_chop_damage"):
		target_rock.take_chop_damage(GameConfig.STONE_CHOP_DAMAGE)
	# Damage the spider trap if found and mouse is pointing at it (lowest priority)
	elif target_trap and target_trap.has_method("take_chop_damage"):
		target_trap.take_chop_damage(GameConfig.SPIDER_TRAP_CHOP_DAMAGE)
	
	# After attack finishes, update animation
	var current_input = Vector2.ZERO
	if Input.is_action_pressed("ui_up") or Input.is_physical_key_pressed(KEY_W):
		current_input.y -= 1
	if Input.is_action_pressed("ui_down") or Input.is_physical_key_pressed(KEY_S):
		current_input.y += 1
	if Input.is_action_pressed("ui_left") or Input.is_physical_key_pressed(KEY_A):
		current_input.x -= 1
	if Input.is_action_pressed("ui_right") or Input.is_physical_key_pressed(KEY_D):
		current_input.x += 1
	
	var current_mouse_pos := get_global_mouse_position()
	var current_aim_dir := (current_mouse_pos - global_position).normalized()
	
	if current_input != Vector2.ZERO:
		last_movement_direction = current_input.normalized()
		current_direction = get_direction_from_movement(current_input.normalized())
		update_animation("walk")
	else:
		current_direction = get_direction_from_movement(current_aim_dir)
		if current_direction == DirectionUtils.Direction.SIDE:
			last_movement_direction = current_aim_dir
		update_animation("idle")
	
	# Reset chopping state - allows next chop when F is still held
	# The attack animation duration already provides the timing
	is_chopping = false

func find_tree_at_mouse(mouse_pos: Vector2) -> Node2D:
	var trees = get_tree().get_nodes_in_group("tree")
	
	for tree in trees:
		if not is_instance_valid(tree):
			continue
		
		# Check distance from player to tree
		var distance_to_tree = global_position.distance_to(tree.global_position)
		if distance_to_tree > GameConfig.TREE_CHOP_RANGE:
			continue  # Too far away
		
		# Check if mouse is pointing at this tree
		var trunk_collision = tree.get_node_or_null("TrunkCollision")
		if trunk_collision:
			var tree_collision_shape = trunk_collision.get_node_or_null("CollisionShape2D")
			if tree_collision_shape and tree_collision_shape.shape:
				var shape_rect = tree_collision_shape.shape.get_rect()
				var shape_global_pos = tree_collision_shape.global_position
				var shape_global_rect = Rect2(
					shape_global_pos.x - shape_rect.size.x / 2,
					shape_global_pos.y - shape_rect.size.y / 2,
					shape_rect.size.x,
					shape_rect.size.y
				)
				
				if shape_global_rect.has_point(mouse_pos):
					return tree
		else:
			# Fallback: check if mouse is close to tree center
			var distance_to_mouse = tree.global_position.distance_to(mouse_pos)
			if distance_to_mouse < 25.0:
				return tree
	
	return null

func find_rock_at_mouse(mouse_pos: Vector2) -> Node2D:
	var rocks = get_tree().get_nodes_in_group("rock")
	
	for rock in rocks:
		if not is_instance_valid(rock):
			continue
		
		# Check distance from player to rock
		var distance_to_rock = global_position.distance_to(rock.global_position)
		if distance_to_rock > GameConfig.STONE_CHOP_RANGE:
			continue  # Too far away
		
		# Check if mouse is pointing at this rock
		var rock_collision = rock.get_node_or_null("RockCollision")
		if rock_collision:
			var rock_collision_shape = rock_collision.get_node_or_null("CollisionShape2D")
			if rock_collision_shape and rock_collision_shape.shape:
				var shape_rect = rock_collision_shape.shape.get_rect()
				var shape_global_pos = rock_collision_shape.global_position
				var shape_global_rect = Rect2(
					shape_global_pos.x - shape_rect.size.x / 2,
					shape_global_pos.y - shape_rect.size.y / 2,
					shape_rect.size.x,
					shape_rect.size.y
				)
				
				if shape_global_rect.has_point(mouse_pos):
					return rock
		else:
			# Fallback: check if mouse is close to rock center
			var distance_to_mouse = rock.global_position.distance_to(mouse_pos)
			if distance_to_mouse < 20.0:  # Approximate rock sprite size
				return rock
	
	return null

func find_spider_trap_at_mouse(mouse_pos: Vector2) -> Node2D:
	var traps = get_tree().get_nodes_in_group("spider_trap")
	
	for trap in traps:
		if not is_instance_valid(trap):
			continue
		
		# Check distance from player to trap
		var distance_to_trap = global_position.distance_to(trap.global_position)
		if distance_to_trap > GameConfig.SPIDER_TRAP_CHOP_RANGE:
			continue  # Too far away
		
		# Check if mouse is pointing at this trap
		# Spider traps are Area2D, so check collision shape directly
		var trap_collision_shape = trap.get_node_or_null("CollisionShape2D")
		if trap_collision_shape and trap_collision_shape.shape:
			var shape_rect = trap_collision_shape.shape.get_rect()
			var shape_global_pos = trap_collision_shape.global_position
			var shape_global_rect = Rect2(
				shape_global_pos.x - shape_rect.size.x / 2,
				shape_global_pos.y - shape_rect.size.y / 2,
				shape_rect.size.x,
				shape_rect.size.y
			)
			
			if shape_global_rect.has_point(mouse_pos):
				return trap
		else:
			# Fallback: check if mouse is close to trap center
			var distance_to_mouse = trap.global_position.distance_to(mouse_pos)
			if distance_to_mouse < 15.0:  # Approximate trap sprite size
				return trap
	
	return null

func cast_magic_circle() -> void:
	var mana_cost := max_mana * magic_mana_cost_percent
	
	if current_mana < mana_cost or not can_cast_magic:
		return
	
	can_cast_magic = false
	current_mana -= mana_cost
	emit_stats()
	emit_magic_cooldown(true)  # Signal that magic is on cooldown
	
	var magic_circle = magic_circle_scene.instantiate()
	magic_circle.position = Vector2.ZERO
	add_child(magic_circle)
	
	await get_tree().create_timer(GameConfig.MAGIC_COOLDOWN).timeout
	can_cast_magic = true
	emit_magic_cooldown(false)  # Signal that magic is ready again

# Stats functions
func heal(amount: float) -> void:
	current_health = min(max_health, current_health + amount)
	emit_stats()

func reload_bullets(amount: int) -> void:
	current_bullets = min(max_bullets, current_bullets + amount)
	emit_stats()

func use_mana(amount: float) -> bool:
	if current_mana >= amount:
		current_mana -= amount
		emit_stats()
		return true
	return false

func restore_mana(amount: float) -> void:
	current_mana = min(max_mana, current_mana + amount)
	emit_stats()

func add_wood(amount: int) -> void:
	wood_count += amount
	wood_changed.emit(wood_count)
	print("🪵 Player wood inventory: ", wood_count)

func add_stone(amount: int) -> void:
	stone_count += amount
	stone_changed.emit(stone_count)
	print("🪨 Player stone inventory: ", stone_count)

func add_spider_silk(amount: int) -> void:
	spider_silk_count += amount
	spider_silk_changed.emit(spider_silk_count)
	print("🕸️ Player spider silk inventory: ", spider_silk_count)

func drain_stamina() -> void:
	# Drain stamina to 0 immediately (used by traps)
	current_stamina = 0.0
	is_exhausted = true
	emit_stats()
	emit_exhaustion()

func drop_blood(source_position: Vector2 = Vector2.ZERO) -> void:
	# Drop blood effect at player's position
	var blood_scene = preload("res://scenes/effects/blood.tscn")
	var blood = blood_scene.instantiate()
	
	# Offset blood slightly from player position
	# If source_position is provided, offset in that direction
	if source_position != Vector2.ZERO:
		var direction = (global_position - source_position).normalized()
		blood.global_position = global_position + direction * randf_range(5, 12)
	else:
		# Random offset if no source
		blood.global_position = global_position + Vector2(randf_range(-8, 8), randf_range(-8, 8))
	
	get_parent().add_child(blood)

func take_damage(amount: float, source_position: Vector2 = Vector2.ZERO) -> void:
	if is_dead:
		return  # Can't take damage when dead
	
	# Check if player is invincible (shield active)
	if is_invincible:
		return  # Shield protects from damage
	
	current_health = max(0, current_health - amount)
	emit_stats()
	
	# Check if player died FIRST (before other effects)
	if current_health <= 0:
		print("💀 Player health reached 0! Calling die()...")
		die()
		return  # Stop here if dead - don't play hurt animation or flash
	
	# Apply knockback away from source
	if source_position != Vector2.ZERO:
		var knockback_direction = (global_position - source_position).normalized()
		knockback_velocity = knockback_direction * KNOCKBACK_FORCE
	else:
		# Fallback: knockback in random direction if no source
		var random_angle = randf() * TAU
		knockback_velocity = Vector2(cos(random_angle), sin(random_angle)) * KNOCKBACK_FORCE
	
	# Play hurt animation
	play_hurt_animation()
	
	# Visual feedback: flash red briefly
	flash_red()
	
	# Drop blood effect
	drop_blood(source_position)

func flash_red() -> void:
	# Don't flash red if shield is active (player is invincible)
	if is_invincible:
		return
	
	var sprite_node = null
	if animated_sprite and animated_sprite.visible:
		sprite_node = animated_sprite
	elif sprite_2d and sprite_2d.visible:
		sprite_node = sprite_2d
	
	if not sprite_node:
		return
	
	# Cancel any existing red flash timer
	if red_flash_timer and is_instance_valid(red_flash_timer):
		# Stop the timer if it's running
		if red_flash_timer.time_left > 0:
			red_flash_timer.stop()
		# Disconnect signal if connected
		if red_flash_timer.timeout.is_connected(_on_red_flash_timeout):
			red_flash_timer.timeout.disconnect(_on_red_flash_timeout)
	
	# Reset color first (in case previous flash didn't complete)
	sprite_node.modulate = Color(1, 1, 1, 1)
	
	# Flash red immediately
	sprite_node.modulate = Color(1, 0.3, 0.3, 1)
	
	# Start timer to reset color
	if red_flash_timer and is_instance_valid(red_flash_timer):
		# Ensure timer is configured correctly
		red_flash_timer.one_shot = true
		red_flash_timer.wait_time = 0.1
		# Connect signal if not already connected
		if not red_flash_timer.timeout.is_connected(_on_red_flash_timeout):
			red_flash_timer.timeout.connect(_on_red_flash_timeout)
		# Start the timer
		red_flash_timer.start()

func _on_red_flash_timeout() -> void:
	# Reset sprite color to normal (white) or blue if shield is active
	var sprite_node = null
	if animated_sprite and animated_sprite.visible:
		sprite_node = animated_sprite
	elif sprite_2d and sprite_2d.visible:
		sprite_node = sprite_2d
	
	if sprite_node and is_instance_valid(sprite_node):
		if is_invincible:
			# Keep blue if shield is active
			sprite_node.modulate = Color(0.3, 0.6, 1.0, 1)
		else:
			# Reset to white if shield is not active
			sprite_node.modulate = Color(1, 1, 1, 1)

func handle_hurt_animation(delta: float) -> void:
	if is_hurt:
		hurt_timer += delta
		if hurt_timer >= HURT_ANIMATION_DURATION:
			is_hurt = false
			hurt_timer = 0.0
			# Return to idle animation after hurt
			if not is_dead:
				update_animation("idle")

func handle_shield(delta: float) -> void:
	if is_shield_active:
		shield_timer -= delta
		
		# Keep player blue while shield is active
		var sprite_node = null
		if animated_sprite and animated_sprite.visible:
			sprite_node = animated_sprite
		elif sprite_2d and sprite_2d.visible:
			sprite_node = sprite_2d
		
		if sprite_node:
			sprite_node.modulate = Color(0.3, 0.6, 1.0, 1)  # Blue color while shield active
		
		if shield_timer <= 0.0:
			# Shield expired
			is_shield_active = false
			is_invincible = false
			shield_timer = 0.0
			
			# Reset sprite color to normal (white)
			if sprite_node and is_instance_valid(sprite_node):
				sprite_node.modulate = Color(1, 1, 1, 1)
	else:
		# Ensure sprite color is reset if shield not active
		var sprite_node = null
		if animated_sprite and animated_sprite.visible:
			sprite_node = animated_sprite
		elif sprite_2d and sprite_2d.visible:
			sprite_node = sprite_2d
		
		if sprite_node and sprite_node.modulate != Color(1, 1, 1, 1) and not is_hurt:
			sprite_node.modulate = Color(1, 1, 1, 1)  # Ensure reset if not hurt

func handle_slowness(delta: float) -> void:
	# Countdown slowness timer
	if slowness_multiplier < 1.0:
		slowness_timer -= delta
		if slowness_timer <= 0.0:
			# Slowness effect expired
			slowness_multiplier = 1.0
			slowness_timer = 0.0
			print("✅ Player slowness effect expired - speed restored to normal")

func apply_slowness(multiplier: float, duration: float) -> void:
	# Apply slowness effect (can stack by resetting timer)
	slowness_multiplier = multiplier
	slowness_timer = duration
	print("🐌 Player slowed! Speed multiplier: ", multiplier, " for ", duration, " seconds")

func activate_shield() -> void:
	# Can only activate if we have shields and shield is not already active
	if shields <= 0 or is_shield_active:
		return
	
	# Activate shield
	shields -= 1
	is_shield_active = true
	is_invincible = true
	shield_timer = SHIELD_DURATION
	
	# Emit signal to update HUD
	emit_shields()
	
	# Sprite will turn blue in handle_shield() function

func emit_shields() -> void:
	shields_changed.emit(shields)

func play_hurt_animation() -> void:
	if is_dead:
		return
	
	is_hurt = true
	hurt_timer = 0.0
	
	# Build direction string using DirectionUtils
	var dir_str: String = DirectionUtils.direction_to_string(current_direction)
	
	# Play hurt animation
	var anim_name = DirectionUtils.build_animation_name("hurt", current_direction)
	
	if animated_sprite and animated_sprite.sprite_frames and animated_sprite.visible:
		if animated_sprite.sprite_frames.has_animation(anim_name):
			animated_sprite.play(anim_name)
			# Set flip for side direction
			if current_direction == DirectionUtils.Direction.SIDE:
				var should_flip = (last_movement_direction.x < 0)
				animated_sprite.flip_h = not should_flip if invert_side_flip else should_flip
			else:
				animated_sprite.flip_h = false
	elif sprite_2d and sprite_2d.visible:
		load_sprite_for_state("hurt", dir_str)
		if current_direction == DirectionUtils.Direction.SIDE:
			var should_flip = (last_movement_direction.x < 0)
			sprite_2d.flip_h = not should_flip if invert_side_flip else should_flip
		else:
			sprite_2d.flip_h = false

func die() -> void:
	if is_dead:
		return
	
	print("💀 Player died! Health: ", current_health)
	is_dead = true
	
	# Stop all movement and input
	velocity = Vector2.ZERO
	set_physics_process(false)
	set_process_input(false)
	
	# Freeze all enemies
	freeze_all_enemies()
	
	# Show game over screen IMMEDIATELY (don't wait for animation)
	print("🎮 Showing game over screen immediately...")
	show_game_over()
	
	# Build direction string using DirectionUtils
	var dir_str: String = DirectionUtils.direction_to_string(current_direction)
	
	# Play death animation (only once)
	var anim_name = DirectionUtils.build_animation_name("death", current_direction)
	var death_duration: float = 1.0  # Fallback duration
	
	if animated_sprite and animated_sprite.sprite_frames and animated_sprite.visible:
		if animated_sprite.sprite_frames.has_animation(anim_name):
			# Ensure animation plays only once (don't loop)
			# Stop any currently playing animation first
			if animated_sprite.is_playing():
				animated_sprite.stop()
			
			# Play the death animation
			animated_sprite.play(anim_name)
			
			# Set flip for side direction
			if current_direction == DirectionUtils.Direction.SIDE:
				var should_flip = (last_movement_direction.x < 0)
				animated_sprite.flip_h = not should_flip if invert_side_flip else should_flip
			else:
				animated_sprite.flip_h = false
			
			# Calculate animation duration
			var frame_count = animated_sprite.sprite_frames.get_frame_count(anim_name)
			var fps = animated_sprite.sprite_frames.get_animation_speed(anim_name)
			if fps > 0 and frame_count > 0:
				death_duration = frame_count / fps
			else:
				death_duration = 1.0  # Fallback duration
			
			# Monitor animation frame-by-frame to prevent looping
			# Wait until we reach the last frame, then stop immediately
			var last_frame = frame_count - 1
			var max_wait_time = death_duration + 0.5  # Safety timeout
			var elapsed_time = 0.0
			var last_frame_seen = -1
			
			# Monitor frames to detect when animation finishes or loops
			while elapsed_time < max_wait_time:
				if not is_inside_tree():
					# Scene tree is gone (scene reloaded), stop monitoring
					break
				
				var tree = get_tree()
				if not tree:
					# Scene tree is gone (scene reloaded), stop monitoring
					break
				
				await tree.process_frame
				elapsed_time += get_process_delta_time()
				
				var current_frame = animated_sprite.frame
				
				# Check if we've reached the last frame
				if current_frame >= last_frame:
					# We're on the last frame, wait a tiny bit then stop
					if is_inside_tree() and get_tree():
						await get_tree().create_timer(0.05).timeout
					break
				
				# Detect if animation looped (frame went backwards when it shouldn't)
				if last_frame_seen >= 0 and current_frame < last_frame_seen:
					# Frame went backwards - animation looped!
					print("⚠️ Death animation looped! Stopping it immediately.")
					break
				
				# Detect if animation reset to 0 after playing (looped)
				if current_frame == 0 and last_frame_seen > 0 and elapsed_time > death_duration * 0.3:
					# Animation looped back to start!
					print("⚠️ Death animation looped back to start! Stopping it.")
					break
				
				last_frame_seen = current_frame
			
			# Stop the death animation IMMEDIATELY to prevent looping
			animated_sprite.stop()
			print("✅ Death animation stopped, switching to dead_all")
			
			# Switch to dead_all animation (empty/blank sprite) immediately after death animation
			if animated_sprite.sprite_frames.has_animation("dead_all"):
				print("💀 Switching to dead_all animation")
				animated_sprite.play("dead_all")
				# Make sure it's visible and stays on dead_all
				animated_sprite.visible = true
				# If dead_all is a single frame or should not loop, stop it after showing
				# Otherwise, let it play (if it's meant to be animated)
				var dead_all_frame_count = animated_sprite.sprite_frames.get_frame_count("dead_all")
				if dead_all_frame_count == 1:
					# Single frame - stop immediately to show it
					if is_inside_tree():
						var tree = get_tree()
						if tree:
							await tree.process_frame
					animated_sprite.stop()
				# If multiple frames, let it play (or stop if you want it to show first frame only)
			else:
				print("⚠️ dead_all animation not found, hiding sprite")
				# If dead_all doesn't exist, just hide the sprite
				animated_sprite.visible = false
	elif sprite_2d and sprite_2d.visible:
		load_sprite_for_state("death", dir_str)
		if current_direction == DirectionUtils.Direction.SIDE:
			var should_flip = (last_movement_direction.x < 0)
			sprite_2d.flip_h = not should_flip if invert_side_flip else should_flip
		else:
			sprite_2d.flip_h = false
		# Wait for fallback duration
		await get_tree().create_timer(death_duration).timeout
	
	# Hide player sprites (make player disappear)
	# Note: animated_sprite is already handled above (switched to dead_all or hidden)
	if sprite_2d:
		sprite_2d.visible = false
	if shadow:
		shadow.visible = false
	if aim_indicator:
		aim_indicator.visible = false
	
	# Game over screen was already shown when die() was called
	print("✅ Player sprites hidden, game over screen should be visible")

func show_game_over() -> void:
	print("🎮 show_game_over() called")
	print("   Tree root: ", get_tree().root)
	print("   Root children: ", get_tree().root.get_children())
	
	# Always instantiate at root level for CanvasLayer to work properly
	# CanvasLayers work best when they're direct children of the scene root
	var game_over_scene = preload("res://scenes/ui/game_over.tscn")
	if not game_over_scene:
		print("❌ Could not load game_over.tscn scene")
		return
	
	print("✅ GameOver scene loaded successfully")
	
	# Check if GameOver already exists at root
	var existing_game_over = get_tree().root.get_node_or_null("GameOver")
	if existing_game_over:
		print("✅ Found existing GameOver at root: ", existing_game_over)
		print("   Existing GameOver visible: ", existing_game_over.visible)
		if existing_game_over.has_method("show_game_over"):
			print("   Calling show_game_over() method")
			existing_game_over.show_game_over()
		else:
			print("   Making visible directly")
			existing_game_over.visible = true
		return
	
	# Instantiate new GameOver - always add to root for viewport-relative positioning
	# CanvasLayer must be at root level to be camera-independent
	print("📦 Instantiating new GameOver...")
	var new_game_over = game_over_scene.instantiate()
	if not new_game_over:
		print("❌ Failed to instantiate GameOver scene")
		return
	
	new_game_over.name = "GameOver"  # Set name so we can find it later
	print("   New GameOver node created: ", new_game_over)
	print("   New GameOver type: ", new_game_over.get_class())
	
	# Always add to root - CanvasLayer needs to be at root level to be viewport-relative
	# This ensures it follows the camera and is visible regardless of player position
	get_tree().root.add_child(new_game_over)
	print("✅ Added GameOver to root (viewport-relative)")
	
	print("   New GameOver visible: ", new_game_over.visible)
	
	# Try to connect signals to test_room if it exists
	var test_room = get_tree().get_first_node_in_group("test_room")
	if test_room:
		print("   Connecting signals to test_room...")
		if new_game_over.has_signal("restart_requested"):
			new_game_over.restart_requested.connect(test_room._on_restart_requested)
			print("   ✅ Connected restart_requested signal")
		if new_game_over.has_signal("quit_requested"):
			new_game_over.quit_requested.connect(test_room._on_quit_requested)
			print("   ✅ Connected quit_requested signal")
	
	# Show it immediately
	if new_game_over.has_method("show_game_over"):
		print("✅ Calling show_game_over() on new instance")
		new_game_over.show_game_over()
	else:
		print("⚠️ No show_game_over() method, making visible directly")
		new_game_over.visible = true
		print("   Set visible to: ", new_game_over.visible)
		if new_game_over.has_node("DarkOverlay"):
			var dark_overlay = new_game_over.get_node("DarkOverlay")
			if dark_overlay:
				dark_overlay.visible = true
				dark_overlay.modulate.a = 0.8
				print("✅ Made DarkOverlay visible directly")
				print("   DarkOverlay visible: ", dark_overlay.visible)
				print("   DarkOverlay alpha: ", dark_overlay.modulate.a)
		else:
			print("❌ DarkOverlay node not found!")

func freeze_all_enemies() -> void:
	# Freeze all enemies when game over
	var enemies = get_tree().get_nodes_in_group("enemy")
	for enemy in enemies:
		if is_instance_valid(enemy):
			# Stop enemy movement and processing
			if enemy.has_method("freeze"):
				enemy.freeze()
			else:
				# Generic freeze: stop physics and process
				if enemy.has_method("set_physics_process"):
					enemy.set_physics_process(false)
				if enemy.has_method("set_process"):
					enemy.set_process(false)
				# Stop movement
				if "velocity" in enemy:
					enemy.velocity = Vector2.ZERO
				if enemy.has_method("set_velocity"):
					enemy.set_velocity(Vector2.ZERO)
	print("❄️ Frozen ", enemies.size(), " enemies")

func _on_interaction_area_body_entered(body: Node2D) -> void:
	# Check if it's an enemy
	if body.is_in_group("enemy"):
		# Pass enemy position for knockback direction
		take_damage(10.0, body.global_position)  # Spider deals 10 damage
