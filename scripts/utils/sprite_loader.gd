extends RefCounted
## Sprite Loader Utility - Centralized sprite loading logic
## Helps reduce code duplication across entities that need sprite loading

class_name SpriteLoader

## Load sprite from SpriteFrames resource or individual file
## Returns the sprite node that should be visible, or null if none found
static func load_sprite(
	animated_sprite: AnimatedSprite2D,
	sprite_2d: Sprite2D,
	fallback_sprite: ColorRect,
	sprite_frames_path: String,
	fallback_sprite_path: String,
	default_color: Color = Color.WHITE
) -> Node:
	# Try to load SpriteFrames resource first
	if ResourceLoader.exists(sprite_frames_path):
		var sprite_frames = load(sprite_frames_path)
		if sprite_frames and animated_sprite:
			animated_sprite.sprite_frames = sprite_frames
			animated_sprite.visible = true
			if fallback_sprite:
				fallback_sprite.visible = false
			if sprite_2d:
				sprite_2d.visible = false
			return animated_sprite
	
	# Fallback: Try to load individual sprite file
	if ResourceLoader.exists(fallback_sprite_path) and sprite_2d:
		var texture = load(fallback_sprite_path) as Texture2D
		if texture:
			sprite_2d.texture = texture
			sprite_2d.offset = -texture.get_size() / 2
			sprite_2d.visible = true
			if animated_sprite:
				animated_sprite.visible = false
			if fallback_sprite:
				fallback_sprite.visible = false
			return sprite_2d
	
	# No sprites found - use ColorRect placeholder
	if fallback_sprite:
		fallback_sprite.color = default_color
		fallback_sprite.visible = true
	if animated_sprite:
		animated_sprite.visible = false
	if sprite_2d:
		sprite_2d.visible = false
	return fallback_sprite

## Get the currently visible sprite node
static func get_current_sprite_node(
	animated_sprite: AnimatedSprite2D,
	sprite_2d: Sprite2D,
	fallback_sprite: ColorRect
) -> Node:
	if animated_sprite and animated_sprite.visible:
		return animated_sprite
	elif sprite_2d and sprite_2d.visible:
		return sprite_2d
	elif fallback_sprite and fallback_sprite.visible:
		return fallback_sprite
	return null

