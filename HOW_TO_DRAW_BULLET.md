# How to Draw Your Bullet Design

## Option 1: Replace PlaceholderTexture2D with ImageTexture (Godot's Editor)

### Step 1: Replace the Texture
1. Select **Sprite2D** node (you already have it selected)
2. In Inspector, find **Texture** property
3. Click the **dropdown arrow** (▼) next to "PlaceholderTexture2D"
4. Select **New ImageTexture** from the menu
5. The PlaceholderTexture2D will be replaced

### Step 2: Create Image Resource
1. You'll now see **ImageTexture** in the Texture property
2. Look for an **Image** property below it (might be collapsed)
3. Click the **dropdown arrow** (▼) next to Image
4. Select **New Image**
5. A dialog will appear asking for image size

### Step 3: Set Image Size
1. In the dialog, set:
   - **Width**: `8` or `16`
   - **Height**: `8` or `16`
   - **Format**: `RGB8` or `RGBA8`
2. Click **OK**

### Step 4: Open Image Editor
1. After creating the Image, look for an **Edit** button next to the Image property
2. Click **Edit** - this should open Godot's image editor
3. If Edit doesn't work, try right-clicking the Image property → **Edit**

### Step 5: Draw Your Bullet
1. In the image editor, look for drawing tools (pencil, brush)
2. Select **white** color
3. Draw your bullet design pixel by pixel
4. Click **Save** or **Apply** when done

---

## Option 2: Create External Image File (EASIER!)

This is often easier than using Godot's built-in editor:

### Step 1: Create Image File
1. Open any image editor:
   - **Online**: Go to https://www.piskelapp.com (free pixel art editor)
   - **Desktop**: Paint, GIMP, Aseprite, or any image editor
2. Create new image: **8x8** or **16x16** pixels
3. Draw your bullet (white circle, square, or any design)
4. Save as `bullet.png`

### Step 2: Save to Project
1. Save the PNG file to: `res://assets/sprites/bullets/bullet.png`
   - If the folder doesn't exist, create it in your project
2. Or save it anywhere and we'll move it

### Step 3: Load in Godot
1. In Godot, select **Sprite2D** node
2. In Inspector → **Texture** property
3. Click the **dropdown arrow** (▼)
4. Select **Load...**
5. Navigate to your `bullet.png` file
6. Select it and click **Open**

### Step 4: Make it Pixel-Perfect
1. With Sprite2D selected, in Inspector
2. Find **Texture** section (expand it if needed)
3. Set **Filter** to **Nearest** (not Linear)
4. This prevents blurriness

---

## Which Option Should You Use?

- **Option 1** (Godot Editor): If you want everything in one place
- **Option 2** (External File): **RECOMMENDED** - Much easier and faster!

I recommend **Option 2** - use Piskel (online) or any image editor, then load the file into Godot. It's much simpler!

---

## Quick Piskel Tutorial (Online)

1. Go to https://www.piskelapp.com
2. Click **Create Sprite**
3. Set size to **8x8** or **16x16**
4. Use the pencil tool to draw
5. Click **Export** → **PNG**
6. Save the file
7. Load it in Godot using **Load...** option


