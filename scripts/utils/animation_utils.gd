extends RefCounted
## Animation Utilities - Common animation state management helpers

class_name AnimationUtils

## Handle created_X -> idle_X animation transition pattern
## Returns true if transition happened, false otherwise
static func handle_created_to_idle_transition(
	animated_sprite: AnimatedSprite2D,
	variant: int,
	has_played_created: bool,
	has_switched_to_idle: bool
) -> Dictionary:
	# Returns: { "transitioned": bool, "has_switched_to_idle": bool }
	
	if not animated_sprite or not animated_sprite.visible or not animated_sprite.sprite_frames:
		return { "transitioned": false, "has_switched_to_idle": has_switched_to_idle }
	
	if has_switched_to_idle:
		return { "transitioned": false, "has_switched_to_idle": true }
	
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
				return { "transitioned": true, "has_switched_to_idle": true }
			else:
				# If idle animation doesn't exist, just stop
				animated_sprite.stop()
				return { "transitioned": true, "has_switched_to_idle": true }
	
	return { "transitioned": false, "has_switched_to_idle": has_switched_to_idle }

## Play destroy animation (reverse of created animation)
## Returns the duration of the animation (caller should await this duration)
static func play_destroy_animation(
	animated_sprite: AnimatedSprite2D,
	variant: int,
	destroy_duration: float = 0.5
) -> float:
	if not animated_sprite or not animated_sprite.visible or not animated_sprite.sprite_frames:
		return 0.0
	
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
		var anim_duration = frame_count / fps if fps > 0 and frame_count > 0 else destroy_duration
		
		# Return duration so caller can await
		return anim_duration
	
	return 0.0

