# How to Draw Pixel Art Directly in Godot

This guide shows you how to draw pixel art bullets (or any sprites) directly in Godot's built-in image editor.

## Step-by-Step Instructions

### Step 1: Open the Bullet Scene

1. In Godot, open `scenes/bullet/bullet.tscn`
2. Select the **Sprite2D** node in the scene tree

### Step 2: Create an ImageTexture

**Method 1: Using the Dropdown Menu**
1. In the **Inspector** panel (right side), find the **Texture** property
2. Click the **small dropdown arrow** (▼) next to the folder icon
3. In the dropdown menu, select **New ImageTexture**
4. A new **ImageTexture** resource will be created

**Method 2: Right-Click Method**
1. Right-click on the **Texture** property field
2. Select **New ImageTexture** from the context menu

**Method 3: Create Resource First**
1. In the Inspector, click the **folder icon** next to Texture
2. In the resource picker, click **New** at the top
3. Select **ImageTexture** from the list
4. Click **Create**

### Step 3: Open Godot's Image Editor

1. In the **Inspector**, you'll see the **ImageTexture** resource
2. Click the **Image** property (it will show "Empty")
3. Click the **Edit** button (or the small icon next to it)
4. This opens Godot's built-in **Image Editor** window

### Step 4: Set Up the Canvas

1. In the Image Editor, you'll see a toolbar at the top
2. Set the image size (recommended for bullets: **8x8** or **16x16** pixels):
   - Look for **Image → Resize** or use the canvas size controls
   - Enter width: `8`, height: `8`
   - Click **OK**

### Step 5: Enable Draw Mode

1. In the Image Editor toolbar, look for **Draw Mode** or a paintbrush icon
2. Click to enable **Draw Mode** (it should highlight/activate)
3. You should now see drawing tools available

### Step 6: Draw Your Pixel Art Bullet

1. **Select a color**: Use the color picker (usually shows current color)
   - For a white bullet: Select white `(255, 255, 255)`
   - Or any color you prefer!

2. **Choose your tool**:
   - **Pencil tool**: Draw individual pixels
   - **Brush tool**: Paint areas
   - **Eraser**: Remove pixels

3. **Draw your bullet**:
   - Click on the canvas to place pixels
   - Draw a simple circle, square, or any design you want
   - For a simple bullet: Draw a small white circle (3-4 pixels)

4. **Zoom in**: Use the zoom controls to see pixels clearly
   - Look for zoom buttons (`+` and `-`) or use mouse wheel
   - Zoom to 400% or 800% for pixel-perfect drawing

### Step 7: Save Your Drawing

1. Once you're happy with your bullet design:
2. Click **Save** or **Apply** in the Image Editor
3. Close the Image Editor window
4. Your bullet sprite should now appear in the scene!

### Step 8: Configure Pixel Art Settings (Important!)

To make your pixel art look crisp (not blurry):

1. Select the **Sprite2D** node
2. In the **Inspector**, find **Texture** → **ImageTexture** → **Image**
3. Click on the **Image** resource
4. In the **Inspector** for the Image resource:
   - Find **Import** settings or **Texture** settings
   - Set **Filter** to **Nearest** (not Linear)
   - Disable **Mipmaps** if available

Alternatively, configure the texture import:

1. Select the **Sprite2D** node
2. In the **Inspector**, expand the **Texture** property
3. Look for **Filter** option and set it to **Nearest**

## Tips for Drawing Pixel Art in Godot

### Pixel-Perfect Drawing

- **Zoom in**: Always zoom to 400-800% when drawing
- **Use grid**: Enable grid overlay in the Image Editor if available
- **Start small**: 8x8 or 16x16 pixels is perfect for bullets
- **Use whole pixels**: Don't use anti-aliasing for pixel art

### Color Tips

- **Limited palette**: Use 2-4 colors for simple bullets
- **High contrast**: Make bullets visible against backgrounds
- **White/light colors**: Work well for bullets (easy to see)

### Design Ideas

- **Simple circle**: 3-4 pixel radius, white
- **Circle with highlight**: White circle + small light gray highlight
- **Square bullet**: 4x4 pixel square
- **Star shape**: 5-pointed star
- **Glowing bullet**: Bright center + darker outline

## Troubleshooting

### The Image Editor doesn't open
- Make sure you clicked **Edit** on the Image property, not just the ImageTexture
- Try right-clicking the Image property and selecting "Edit"

### My drawing looks blurry
- Set texture filter to **Nearest** (see Step 8 above)
- Make sure you're drawing at 1:1 pixel scale (zoom in!)

### I can't see my drawing
- Make sure you saved/applied the changes in the Image Editor
- Check that the Sprite2D node is visible in the scene
- Verify the texture is assigned to the Sprite2D

### The canvas is too small/large
- Use **Image → Resize** to change canvas size
- Recommended sizes: 8x8, 16x16, or 32x32 for bullets

## Alternative: Import External Pixel Art

If you prefer to draw in an external program (like Aseprite, Piskel, or Photoshop):

1. Draw your bullet in your preferred program
2. Export as PNG (8x8, 16x16, or 32x32 pixels)
3. Save it to `res://assets/sprites/bullets/bullet.png`
4. In Godot, select the Sprite2D node
5. Drag the PNG file from the FileSystem to the Texture property
6. Configure import settings (Filter: Nearest, disable Mipmaps)

## Next Steps

Once you've drawn your bullet:
- Test it in-game by shooting
- Adjust colors or size as needed
- Create variations (different colors for different bullet types)
- Draw other sprites the same way!

## Quick Reference

**To draw pixel art in Godot:**
1. Sprite2D node → Inspector → Texture → New ImageTexture
2. Click **Edit** on the Image property
3. Resize canvas (8x8 recommended)
4. Enable **Draw Mode**
5. Draw with pencil/brush tool
6. Save/Apply
7. Set Filter to **Nearest** for crisp pixels

Happy pixel art drawing! 🎨
