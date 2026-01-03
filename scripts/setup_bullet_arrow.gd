extends EditorScript
## One-time setup script to create an editable arrow bullet image
## Run this once from Editor → Run Script

func _run() -> void:
	# Create a 16x16 pixel image for the arrow
	var image = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	
	# Fill with transparent background
	image.fill(Color(0, 0, 0, 0))
	
	# Draw arrow shape (Native American style - triangular head with shaft)
	var arrow_color = Color.WHITE
	
	# Arrow tip (point)
	image.set_pixel(13, 7, arrow_color)
	image.set_pixel(14, 7, arrow_color)
	image.set_pixel(15, 7, arrow_color)
	
	# Arrow head - top triangle
	image.set_pixel(11, 5, arrow_color)
	image.set_pixel(12, 6, arrow_color)
	image.set_pixel(13, 6, arrow_color)
	
	# Arrow head - bottom triangle
	image.set_pixel(11, 9, arrow_color)
	image.set_pixel(12, 8, arrow_color)
	image.set_pixel(13, 8, arrow_color)
	
	# Arrow shaft (horizontal line)
	for x in range(0, 12):
		image.set_pixel(x, 7, arrow_color)
	
	# Arrow fletching (feathers at the back)
	image.set_pixel(0, 5, arrow_color)
	image.set_pixel(0, 6, arrow_color)
	image.set_pixel(0, 8, arrow_color)
	image.set_pixel(0, 9, arrow_color)
	image.set_pixel(1, 6, arrow_color)
	image.set_pixel(1, 8, arrow_color)
	
	# Create ImageTexture from the image
	var image_texture = ImageTexture.new()
	image_texture.set_image(image)
	
	# Save as resource file
	var save_path = "res://assets/sprites/bullets/bullet_arrow.tres"
	var dir = DirAccess.open("res://")
	if not dir.dir_exists("res://assets/sprites/bullets/"):
		dir.make_dir_recursive("res://assets/sprites/bullets/")
	
	ResourceSaver.save(image_texture, save_path)
	print("✅ Arrow bullet image saved to: ", save_path)
	print("   You can now assign this to Sprite2D and edit it!")
