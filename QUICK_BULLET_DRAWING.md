# Quick Guide: Drawing Bullet Pixel Art in Godot 4

## Step-by-Step (Simplified)

### Step 1: Select Sprite2D Node
- In the Scene tree (left side), click on **Sprite2D** (under Bullet)

### Step 2: Create ImageTexture
- In the **Inspector** (right side), find **Texture** property
- Click the **small dropdown arrow** (▼) next to the folder icon
- Select **New ImageTexture** from the dropdown menu

**Alternative:** Right-click on the Texture field → **New ImageTexture**

### Step 3: Open Image Editor
- After creating ImageTexture, you'll see an **Image** property below it
- Click the **Edit** button (or the small icon) next to **Image**
- This opens Godot's Image Editor

### Step 4: Set Canvas Size
- In Image Editor: **Image → Resize** (or look for size controls)
- Set to **8x8** or **16x16** pixels
- Click **OK**

### Step 5: Draw Your Bullet
- Look for **Draw Mode** button/tool in the toolbar (paintbrush icon)
- Click to enable drawing
- Select **white** color (or any color you want)
- Click on the canvas to draw pixels
- **Zoom in** (400-800%) to see pixels clearly

### Step 6: Save
- Click **Save** or **Apply** in the Image Editor
- Close the editor
- Your bullet should appear!

### Step 7: Make it Pixel-Perfect
- Select **Sprite2D** node again
- In Inspector, find **Texture** → expand it
- Set **Filter** to **Nearest** (not Linear)
- This prevents blurriness

## Troubleshooting

**Can't find "New ImageTexture"?**
- Make sure you clicked the **dropdown arrow** (▼), not the folder icon
- Try right-clicking the Texture field instead
- Alternative: Click folder icon → **New** → **ImageTexture**

**Image Editor doesn't open?**
- Make sure you created the ImageTexture first
- Click **Edit** on the **Image** property (not Texture)
- Try double-clicking the Image property

**Drawing looks blurry?**
- Set Filter to **Nearest** (see Step 7)
- Make sure you're drawing at 1:1 pixel scale
- Zoom in when drawing (400%+)

## Visual Guide

```
Inspector Panel:
┌─────────────────────────┐
│ Sprite2D                │
│ Texture: [folder] [▼]   │ ← Click the ▼ arrow here
│   └─ ImageTexture       │
│      Image: [Edit]      │ ← Then click Edit here
└─────────────────────────┘
```

Need more help? Check `DRAW_PIXEL_ART_IN_GODOT.md` for detailed instructions!


