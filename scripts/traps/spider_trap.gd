extends Area2D
## Spider Trap - Slows player when stepped on, disappears after 10 seconds or when triggered

@export var slowness_multiplier: float = 0.5  # Player speed is multiplied by this (0.5 = 50% speed)
@export var slowness_duration: float = 3.0  # How long the slowness effect lasts (seconds)
@export var lifetime: float = 10.0  # How long trap exists before auto-destroying (seconds)

var is_triggered: bool = false
var lifetime_timer: float = 0.0
var has_played_created: bool = false
var variant: int = 1  # 1 or 2, determines which animation set to use
var is_destroying: bool = false
var has_switched_to_idle: bool = false  # Track if we've already switched to idle

@export var max_health: float = GameConfig.SPIDER_TRAP_MAX_HEALTH
var current_health: float

@onready var animated_sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var sprite_2d: Sprite2D = get_node_or_null("Sprite2D")
@onready var sprite: ColorRect = $Sprite  # Fallback placeholder
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	# Add to spider_trap group for player detection
	add_to_group("spider_trap")
	
	# Initialize health
	current_health = max_health
	
	# Randomly choose variant 1 or 2
	variant = randi_range(1, 2)
	
	# Try to load trap sprites
	load_trap_sprite()
	
	# Set fallback appearance if no sprites loaded
	if not animated_sprite or not animated_sprite.visible:
		if not sprite_2d or not sprite_2d.visible:
			if sprite:
				sprite.color = Color(0.6, 0.5, 0.4, 0.8)  # Brown/tan semi-transparent
				sprite.visible = true
	
	# Connect body detection
	body_entered.connect(_on_body_entered)
	
	# Set collision to detect player
	collision_layer = 0  # Trap doesn't collide with anything
	collision_mask = GameConfig.LAYER_PLAYER  # Only detects player
	
	z_index = GameConfig.Z_COLLECTIBLES  # Same layer as collectibles
	
	# Play "created_X" animation when trap spawns (only once, then switch to idle)
	if animated_sprite and animated_sprite.visible and animated_sprite.sprite_frames:
		var created_anim = "created_" + str(variant)
		# Check if animation exists before playing
		if animated_sprite.sprite_frames.has_animation(created_anim):
			# Ensure created animation doesn't loop (plays only once)
			animated_sprite.sprite_frames.set_animation_loop(created_anim, false)
			
			animated_sprite.play(created_anim)
			has_played_created = true
		else:
			# If animation doesn't exist, try to play idle instead
			var idle_anim = "idle_" + str(variant)
			if animated_sprite.sprite_frames.has_animation(idle_anim):
				# Ensure idle loops
				animated_sprite.sprite_frames.set_animation_loop(idle_anim, true)
				animated_sprite.play(idle_anim)
				has_played_created = true  # Skip creation animation
				has_switched_to_idle = true  # Already on idle

func load_trap_sprite() -> void:
	# Use SpriteLoader utility to load sprite
	var sprite_frames_path = "res://assets/animations/trap_animations.tres"
	var fallback_sprite_path = GameConfig.PATH_SPRITES_TRAPS + "trap_idle.png"
	var default_color = Color(0.6, 0.5, 0.4, 0.8)  # Brown/tan semi-transparent
	
	SpriteLoader.load_sprite(
		animated_sprite,
		sprite_2d,
		sprite,
		sprite_frames_path,
		fallback_sprite_path,
		default_color
	)

func _process(delta: float) -> void:
	if is_triggered or is_destroying:
		return  # Don't countdown if already triggered or destroying
	
	# Handle animation transitions: created_X plays once, then switch to idle_X
	if animated_sprite and animated_sprite.visible and animated_sprite.sprite_frames and not has_switched_to_idle:
		var result = AnimationUtils.handle_created_to_idle_transition(
			animated_sprite,
			variant,
			has_played_created,
			has_switched_to_idle
		)
		has_switched_to_idle = result.has_switched_to_idle
	
	# Countdown lifetime
	lifetime_timer += delta
	if lifetime_timer >= lifetime:
		# Trap expires without being triggered
		destroy_trap()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not is_triggered:
		trigger_trap(body)

func trigger_trap(player: CharacterBody2D) -> void:
	if is_triggered or is_destroying:
		return
	
	is_triggered = true
	
	# Check if player has active shield - shield protects from trap effects
	var is_shielded: bool = false
	if "is_shield_active" in player:
		is_shielded = player.is_shield_active
	elif player.has_method("is_shield_active"):
		is_shielded = player.is_shield_active()
	
	# Only apply trap effects if player doesn't have active shield
	if not is_shielded:
		# Drain stamina to 0 immediately
		if player.has_method("drain_stamina"):
			player.drain_stamina()
		elif "current_stamina" in player:
			player.current_stamina = 0.0
			# Emit stats signal if available
			if player.has_method("emit_stats"):
				player.emit_stats()
		
		# Apply slowness effect to player
		if player.has_method("apply_slowness"):
			player.apply_slowness(slowness_multiplier, slowness_duration)
	else:
		# Shield is active - trap doesn't affect player, but still destroys itself
		print("🛡️ Shield protected player from spider trap!")
	
	# Play reverse creation animation before destroying
	play_destroy_animation()

func destroy_trap() -> void:
	# Play reverse creation animation before destroying
	play_destroy_animation()

func play_destroy_animation() -> void:
	if is_destroying:
		return
	
	is_destroying = true
	
	# Disable collision while destroying
	if collision_shape:
		collision_shape.set_deferred("disabled", true)
	
	# Play reverse creation animation using AnimationUtils
	if animated_sprite and animated_sprite.visible and animated_sprite.sprite_frames:
		var anim_duration = AnimationUtils.play_destroy_animation(animated_sprite, variant, 0.5)
		if anim_duration > 0.0:
			await get_tree().create_timer(anim_duration).timeout
			# Reset speed scale after animation
			if animated_sprite:
				animated_sprite.speed_scale = 1.0
	else:
		# Fallback: fade out if no animated sprite
		var sprite_node = SpriteLoader.get_current_sprite_node(animated_sprite, sprite_2d, sprite)
		
		if sprite_node:
			var tween = create_tween()
			tween.set_parallel(true)
			tween.tween_property(sprite_node, "modulate:a", 0.0, 0.2)
			tween.tween_property(sprite_node, "scale", Vector2(0.5, 0.5), 0.2)
			await tween.finished
	
	# Destroy trap
	queue_free()

func take_chop_damage(amount: float) -> void:
	if is_triggered or is_destroying or current_health <= 0:
		return  # Already destroyed or being destroyed
	
	current_health -= amount
	print("🕸️ Spider trap took ", amount, " damage! Health: ", current_health, "/", max_health)
	
	# Visual feedback: shake trap slightly
	var original_pos = position
	var shake_offset = Vector2(randf_range(-2, 2), randf_range(-2, 2))
	position += shake_offset
	await get_tree().create_timer(0.1).timeout
	position = original_pos
	
	if current_health <= 0:
		destroy_trap_with_drops()

func destroy_trap_with_drops() -> void:
	# Drop spider silk collectibles
	drop_spider_silk()
	
	# Destroy trap (use existing destroy method but skip the animation for chopping)
	is_destroying = true
	if collision_shape:
		collision_shape.set_deferred("disabled", true)
	queue_free()

func drop_spider_silk() -> void:
	# Load spider silk collectible scene
	var silk_scene = preload("res://scenes/collectibles/spider_silk.tscn")
	if not silk_scene:
		print("⚠️ Spider silk collectible scene not found!")
		return
	
	# Drop random number of spider silk pieces (1-1, so always 1)
	var silk_count = randi_range(GameConfig.SPIDER_TRAP_SILK_DROP_MIN, GameConfig.SPIDER_TRAP_SILK_DROP_MAX)
	print("🕸️ Spider trap dropping ", silk_count, " spider silk pieces")
	
	for i in range(silk_count):
		var silk = silk_scene.instantiate()
		# Offset silk pieces so they don't overlap
		silk.global_position = global_position + Vector2(randf_range(-10, 10), randf_range(-10, 10))
		get_parent().add_child(silk)
