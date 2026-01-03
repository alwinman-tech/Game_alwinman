# How to Edit the Arrow Bullet in Godot

The bullet script now automatically creates a Native American-style arrow shape. Here's how to edit it:

## Step 1: Run the Game Once
1. Run your game (F5 or Play button)
2. Shoot a bullet so the arrow image is created
3. Stop the game

## Step 2: Make the Texture Editable
1. In Godot, open `scenes/bullet/bullet.tscn`
2. Select the **Sprite2D** node
3. In the **Inspector**, find the **Texture** property
4. You should see **ImageTexture** with the arrow image
5. Click the **dropdown arrow** (▼) next to Texture
6. Look for **"Make Unique"** or **"Save As"** option
7. Save it as `bullet_arrow.tres` in your project

## Step 3: Edit the Arrow Image
1. With the ImageTexture selected, find the **Image** property
2. Click the **Edit** button next to Image
3. This opens Godot's image editor
4. You can now edit the arrow pixel by pixel!

## Alternative: Save as PNG and Edit Externally
1. Select **Sprite2D** → **Texture** → **ImageTexture**
2. Find the **Image** property
3. Right-click on Image → **Save As...**
4. Save as `bullet_arrow.png`
5. Edit in any image editor (Piskel, Paint, etc.)
6. Reload it in Godot using **Load...**

## Arrow Design Details
The arrow is drawn as:
- **Tip**: Pointed end (pixels 13-15, row 7)
- **Head**: Triangular arrowhead (rows 5-9)
- **Shaft**: Horizontal line (pixels 0-11, row 7)
- **Fletching**: Feathers at back (pixels 0-1, rows 5-9)

You can modify any of these pixels in the editor!
