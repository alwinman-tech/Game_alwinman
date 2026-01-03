# SIMPLE STEPS TO DRAW YOUR BULLET

## Step 1: Create the Image Resource
1. In the **Inspector** panel, you should see **ImageTexture** selected
2. Look for the **Image** property (it might say "Empty" or show "0x0")
3. Click the **dropdown arrow** (▼) next to the Image field
4. Select **New Image**
5. This creates a new Image resource

## Step 2: Set the Image Size
1. After creating the Image, you'll see Image properties
2. Look for **Size** or **Create** button
3. Click **Create** or set size to **8x8** or **16x16** pixels
4. Choose format: **RGB8** or **RGBA8**

## Step 3: Open the Image Editor
1. Now look for an **Edit** button next to the Image property
2. Click **Edit** - this should open the image editor window
3. If you don't see Edit, try clicking the **folder icon** next to Image

## Alternative Method: Use External Editor
If Godot's built-in editor is too complicated:

1. Create a simple 8x8 pixel PNG image in any program (even MS Paint)
2. Save it as `bullet.png` in `res://assets/sprites/bullets/`
3. In Godot, select Sprite2D node
4. Drag the PNG file from FileSystem to the Texture property
5. Set Filter to **Nearest** in Inspector

## Still Stuck?
Try this:
1. Select **Sprite2D** node (not ImageTexture)
2. In Inspector, find **Texture** property
3. Click the **folder icon** (not dropdown)
4. Navigate to create a new image file
5. Or use **Load...** to load an existing image


