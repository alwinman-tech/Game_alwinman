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

@onready var animated_sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var sprite_2d: Sprite2D = get_node_or_null("Sprite2D")
@onready var sprite: ColorRect = $Sprite  # Fallback placeholder
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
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
	# Try to load SpriteFrames resource first
	var sprite_frames_path = "res://assets/animations/trap_animations.tres"
	if ResourceLoader.exists(sprite_frames_path):
		var sprite_frames = load(sprite_frames_path)
		if sprite_frames and animated_sprite:
			animated_sprite.sprite_frames = sprite_frames
			animated_sprite.visible = true
			if sprite:
				sprite.visible = false
			if sprite_2d:
				sprite_2d.visible = false
			return
	
	# Fallback: Try to load individual sprite files
	var sprite_path = GameConfig.PATH_SPRITES_TRAPS + "trap_idle.png"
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

func _process(delta: float) -> void:
	if is_triggered or is_destroying:
		return  # Don't countdown if already triggered or destroying
	
	# Handle animation transitions: created_X plays once, then switch to idle_X
	if animated_sprite and animated_sprite.visible and animated_sprite.sprite_frames and not has_switched_to_idle:
		var created_anim = "created_" + str(variant)
		var idle_anim = "idle_" + str(variant)
		
		# Check if we're currently playing created animation
		if has_played_created and animated_sprite.animation == created_anim:
			var frame_count = animated_sprite.sprite_frames.get_frame_count(created_anim)
			var current_frame = animated_sprite.frame
			
			# Check if created animation has finished (not playing or on last frame)
			if not animated_sprite.is_playing() or current_frame >= frame_count - 1:
				# Created animation finished, switch to matching idle
				if animated_sprite.sprite_frames.has_animation(idle_anim):
					# Ensure idle animation loops
					var anim_loop = animated_sprite.sprite_frames.get_animation_loop(idle_anim)
					if not anim_loop:
						animated_sprite.sprite_frames.set_animation_loop(idle_anim, true)
					
					animated_sprite.play(idle_anim)
					has_switched_to_idle = true  # Mark that we've switched, so we don't check again
				else:
					# If idle animation doesn't exist, just stop
					animated_sprite.stop()
					has_switched_to_idle = true
	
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
	
	# Play reverse creation animation
	if animated_sprite and animated_sprite.visible and animated_sprite.sprite_frames:
		var created_anim = "created_" + str(variant)
		if animated_sprite.sprite_frames.has_animation(created_anim):
			# Stop current animation
			if animated_sprite.is_playing():
				animated_sprite.stop()
			
			# Set to last frame and play backwards
			var frame_count = animated_sprite.sprite_frames.get_frame_count(created_anim)
			animated_sprite.frame = frame_count - 1  # Start from last frame
			animated_sprite.speed_scale = -1.0  # Play backwards
			animated_sprite.play(created_anim)
			
			# Calculate animation duration
			var fps = animated_sprite.sprite_frames.get_animation_speed(created_anim)
			var anim_duration = frame_count / fps if fps > 0 and frame_count > 0 else 0.5
			
			# Wait for reverse animation to finish
			await get_tree().create_timer(anim_duration).timeout
			
			# Reset speed scale
			animated_sprite.speed_scale = 1.0
		else:
			# Fallback: fade out if animation not found
			var sprite_node = null
			if animated_sprite and animated_sprite.visible:
				sprite_node = animated_sprite
			elif sprite_2d and sprite_2d.visible:
				sprite_node = sprite_2d
			elif sprite and sprite.visible:
				sprite_node = sprite
			
			if sprite_node:
				var tween = create_tween()
				tween.set_parallel(true)
				tween.tween_property(sprite_node, "modulate:a", 0.0, 0.2)
				tween.tween_property(sprite_node, "scale", Vector2(0.5, 0.5), 0.2)
				await tween.finished
	else:
		# Fallback: fade out if no animated sprite
		var sprite_node = null
		if sprite_2d and sprite_2d.visible:
			sprite_node = sprite_2d
		elif sprite and sprite.visible:
			sprite_node = sprite
		
		if sprite_node:
			var tween = create_tween()
			tween.set_parallel(true)
			tween.tween_property(sprite_node, "modulate:a", 0.0, 0.2)
			tween.tween_property(sprite_node, "scale", Vector2(0.5, 0.5), 0.2)
			await tween.finished
	
	# Destroy trap
	queue_free()
