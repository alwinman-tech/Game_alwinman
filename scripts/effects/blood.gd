extends Area2D
## Blood Effect - Visual gore effect that appears when enemies or player are hit
## Similar to spider trap but purely visual

@export var lifetime: float = 5.0  # How long blood exists before auto-destroying (seconds)

var lifetime_timer: float = 0.0
var has_played_created: bool = false
var variant: int = 1  # 1, 2, or 3 - determines which animation set to use
var is_destroying: bool = false
var has_switched_to_idle: bool = false  # Track if we've already switched to idle

@onready var animated_sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var sprite_2d: Sprite2D = get_node_or_null("Sprite2D")
@onready var sprite: ColorRect = $Sprite  # Fallback placeholder

func _ready() -> void:
	# Randomly choose variant 1, 2, or 3
	variant = randi_range(1, 3)
	
	# Try to load blood sprites
	load_blood_sprite()
	
	# Set fallback appearance if no sprites loaded
	if not animated_sprite or not animated_sprite.visible:
		if not sprite_2d or not sprite_2d.visible:
			if sprite:
				sprite.color = Color(0.8, 0.1, 0.1, 0.9)  # Red blood color
				sprite.visible = true
	
	# Set collision (blood doesn't collide with anything, just visual)
	collision_layer = 0
	collision_mask = 0
	
	z_index = GameConfig.Z_COLLECTIBLES  # Same layer as collectibles
	
	# Play "created_X" animation when blood spawns (only once, then switch to idle)
	if animated_sprite and animated_sprite.visible and animated_sprite.sprite_frames:
		var created_anim = "created_" + str(variant)
		# Check if animation exists before playing
		if animated_sprite.sprite_frames.has_animation(created_anim):
			# Ensure created animation doesn't loop (plays only once)
			animated_sprite.sprite_frames.set_animation_loop(created_anim, false)
			
			animated_sprite.play(created_anim)
			has_played_created = true
		else:
			print("⚠️ Created animation '", created_anim, "' not found for blood. Falling back to idle.")
			# If created animation doesn't exist, try to play idle directly
			var idle_anim = "idle_" + str(variant)
			if animated_sprite.sprite_frames.has_animation(idle_anim):
				animated_sprite.play(idle_anim)
				has_switched_to_idle = true  # Mark as switched since no creation anim
			else:
				print("❌ Neither created nor idle animation found for blood variant ", variant, ". Hiding sprite.")
				animated_sprite.visible = false

func load_blood_sprite() -> void:
	# Try to load SpriteFrames resource first
	var sprite_frames_path = "res://assets/animations/blood_animations.tres"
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
	var sprite_path = GameConfig.PATH_SPRITES_BLOOD + "blood_idle.png"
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
	if is_destroying:
		return  # Don't countdown if already destroying
	
	# Handle animation transitions: created_X plays once, then switch to idle_X
	if animated_sprite and animated_sprite.visible and animated_sprite.sprite_frames and not has_switched_to_idle:
		var created_anim = "created_" + str(variant)
		var idle_anim = "idle_" + str(variant)
		
		# Check if we're currently playing created animation
		if has_played_created and animated_sprite.animation == created_anim:
			# Check if created animation has finished (not playing or on last frame)
			var frame_count = animated_sprite.sprite_frames.get_frame_count(created_anim)
			var current_frame = animated_sprite.frame
			var is_finished = not animated_sprite.is_playing() or (current_frame >= frame_count - 1 and not animated_sprite.is_playing())
			
			# If animation finished or we're on the last frame, switch to idle
			if is_finished or (current_frame >= frame_count - 1):
				# Created animation finished, switch to matching idle
				if animated_sprite.sprite_frames.has_animation(idle_anim):
					# Ensure idle animation loops
					var anim_loop = animated_sprite.sprite_frames.get_animation_loop(idle_anim)
					if not anim_loop:
						animated_sprite.sprite_frames.set_animation_loop(idle_anim, true)
					
					animated_sprite.play(idle_anim)
					has_switched_to_idle = true  # Mark that we've switched, so we don't check again
				else:
					print("⚠️ Idle animation '", idle_anim, "' not found for blood variant ", variant, ". Stopping animation.")
					animated_sprite.stop()
	
	# Countdown lifetime
	lifetime_timer += delta
	if lifetime_timer >= lifetime:
		# Blood expires - fade out and destroy
		destroy_blood()

func destroy_blood() -> void:
	# This function is called when lifetime expires
	play_destroy_animation()

func play_destroy_animation() -> void:
	if is_destroying:
		return
	
	is_destroying = true
	
	# Fade out using idle animation (stay on idle_X and fade to transparent)
	var fade_duration: float = 1.0  # Fade out over 1 second
	
	# Ensure we're on the idle animation
	if animated_sprite and animated_sprite.visible and animated_sprite.sprite_frames:
		var idle_anim = "idle_" + str(variant)
		if animated_sprite.sprite_frames.has_animation(idle_anim):
			# Make sure we're playing the idle animation
			if animated_sprite.animation != idle_anim:
				animated_sprite.play(idle_anim)
			# Ensure it's looping while fading
			animated_sprite.sprite_frames.set_animation_loop(idle_anim, true)
		
		# Fade out the sprite
		var sprite_node = animated_sprite
		if sprite_node:
			var tween = create_tween()
			tween.tween_property(sprite_node, "modulate:a", 0.0, fade_duration)
			await tween.finished
	else:
		# Fallback: fade out other sprite types
		var sprite_node = null
		if sprite_2d and sprite_2d.visible:
			sprite_node = sprite_2d
		elif sprite and sprite.visible:
			sprite_node = sprite
		
		if sprite_node:
			var tween = create_tween()
			tween.tween_property(sprite_node, "modulate:a", 0.0, fade_duration)
			await tween.finished
	
	queue_free()
