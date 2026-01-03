# Complete Beginner's Guide: Setting Up Player Animations

**No coding knowledge needed!** This guide assumes you've never done this before.

---

## ❓ Do I Need Additional Software?

**NO!** You don't need to download anything extra. Godot has everything built-in. You just need:
- ✅ Godot 4 (which you already have)
- ✅ Your sprite sheet PNG file (which you already have)

That's it! No image editors, no extra tools needed.

---

## 📋 What You're Going to Do

You have a sprite sheet (one big PNG image with many character frames). You need to tell Godot how to cut it into individual frames for animations.

Think of it like cutting a photo into smaller pieces - Godot will do the cutting, you just need to tell it:
- How big each piece should be
- How many pieces there are

---

## 🎯 Step 1: Find Your Sprite Sheet File

1. Look at the **left side** of Godot (the **FileSystem** panel)
2. Navigate to: `sprites` → `5Tiled_files`
3. Find `Character1.png` (or whichever sprite sheet you want to use)
4. **Remember this location** - you'll need it soon!

---

## 🎯 Step 2: Make Sure Sprite Sheet is Pixel-Perfect

**Why?** This prevents blurry sprites.

1. **Click once** on `Character1.png` in the FileSystem (left panel)
2. Look at the **bottom panel** - you should see tabs like "Import", "Node", etc.
3. **Click the "Import" tab**
4. You'll see a bunch of settings - don't worry about most of them!

5. Find the **"Filter"** dropdown menu
   - It probably says "Linear" or "Nearest"
   - **Change it to "Nearest"** (this makes sprites crisp, not blurry)

6. Find **"Generate Mipmaps"**
   - If there's a checkmark ✅, **click it to uncheck it**

7. Look for **"Compress"** dropdown
   - Change it to **"Lossless"** or **"VRAM Compressed"**

8. **Click the big "Reimport" button** at the bottom right
9. Wait a moment - Godot will process the file

**✅ Done!** Your sprite sheet is now set up correctly.

---

## 🎯 Step 3: Open the Animation Editor

1. In the **FileSystem** (left panel), navigate to: `assets` → `animations`
2. **Double-click** on `player_animations.tres`
3. The bottom panel will change - you'll see something called **"SpriteFrames"**
4. On the left side of this panel, you'll see a list of animations:
   - `idle_down`
   - `walk_down`
   - `attack_down`
   - `idle_side`
   - `walk_side`
   - `attack_side`
   - `idle_up`
   - `walk_up`
   - `attack_up`

**This is your animation list!**

---

## 🎯 Step 4: Figure Out Your Frame Size

**This is the most important step!** You need to know how big each frame is.

### Option A: Check the Sprite Sheet Documentation
- If Craftpix provided documentation, check it for frame size
- It might say something like "64x64 pixels" or "32x32 pixels"

### Option B: Calculate It Yourself
1. **Right-click** on `Character1.png` in FileSystem
2. Select **"Open in File Manager"** (or just open it in any image viewer)
3. Look at the image - you'll see multiple character frames arranged in a grid
4. Count how many frames are in one row (horizontal)
5. Count how many frames are in one column (vertical)
6. Look at the image properties - it will show total size (e.g., "256 x 256 pixels")

**Example:**
- If image is `256 x 256` pixels
- And has `4 frames across` and `4 frames down`
- Then each frame is: `256 ÷ 4 = 64 pixels`
- **Frame size = 64 x 64**

### Option C: Use Common Sizes
If you can't figure it out, try these common sizes:
- `32 x 32` (very small sprites)
- `64 x 64` (most common)
- `128 x 128` (larger sprites)

**Write down your frame size!** You'll need it in the next step.

---

## 🎯 Step 5: Add Frames to "idle_down" Animation

1. In the SpriteFrames editor (bottom panel), **click on `idle_down`** in the animation list (left side)
2. Look at the top of the SpriteFrames panel - you'll see buttons
3. Find the button that says **"Add frames from sprite sheet"** 
   - It might have a grid icon 📊 or say "Add frames..."
   - Hover over buttons to see their names
4. **Click that button**
5. A file browser window will open
6. Navigate to: `sprites` → `5Tiled_files`
7. **Click on `Character1.png`**
8. Click **"Open"**

---

## 🎯 Step 6: Slice the Sprite Sheet

After clicking "Open", a dialog box appears. This is where you tell Godot how to cut the sprite sheet.

### In the Dialog Box:

1. **Frame Size** section:
   - **Width**: Type your frame width (e.g., `64`)
   - **Height**: Type your frame height (e.g., `64`)
   - Use the frame size you figured out in Step 4!

2. **Margin** section:
   - **X**: Type `0`
   - **Y**: Type `0`
   - (This means no extra space around the edges)

3. **Separation** section:
   - **X**: Type `0`
   - **Y**: Type `0`
   - (This means no gaps between frames)

4. **Optional - Rows and Columns:**
   - If you know how many rows/columns, you can enter them
   - But it's okay to leave these blank - Godot will figure it out

5. **Preview:**
   - You should see a preview showing how Godot will slice the image
   - Check that the grid lines match up with your frames
   - If they don't match, adjust the Frame Size

6. **Click "Add X Frames"** button (X will be the number of frames found)

**✅ Success!** Frames should now appear in the `idle_down` animation timeline!

---

## 🎯 Step 7: Select the Correct Frames for Each Animation

**Important:** Not all frames from the sprite sheet belong to each animation!

### Typical Craftpix Layout:
- **Row 1** (frames 0-3): Idle Down
- **Row 2** (frames 4-7): Walk Down  
- **Row 3** (frames 8-11): Attack Down
- **Row 4** (frames 12-15): Idle Side
- **Row 5** (frames 16-19): Walk Side
- **Row 6** (frames 20-23): Attack Side
- **Row 7** (frames 24-27): Idle Up
- **Row 8** (frames 28-31): Walk Up
- **Row 9** (frames 32-35): Attack Up

### For "idle_down":
1. You should see all frames in a preview
2. **Click and drag** to select frames 0-3 (first row)
3. Or **hold Shift** and click frame 0, then frame 3
4. **Delete** any frames that don't belong (select them and press Delete key)
5. Keep only the frames for idle_down (usually first 4 frames)

### Repeat for Other Animations:
1. **Click `walk_down`** in the animation list
2. Click "Add frames from sprite sheet" again
3. Select `Character1.png` again
4. Use the same frame size settings
5. This time, select frames 4-7 (second row) - the walk frames
6. Delete any frames that don't belong

**Repeat this process for ALL animations:**
- `attack_down` → frames 8-11
- `idle_side` → frames 12-15
- `walk_side` → frames 16-19
- `attack_side` → frames 20-23
- `idle_up` → frames 24-27
- `walk_up` → frames 28-31
- `attack_up` → frames 32-35

---

## 🎯 Step 8: Set Animation Speed (FPS)

For each animation, you need to set how fast it plays:

1. **Click on an animation** (e.g., `idle_down`)
2. Look at the **right panel** (Inspector)
3. Find **"Speed"** - it might say "FPS" or "Speed"
4. Set these values:
   - **idle_down, idle_side, idle_up**: `8` (slow, relaxed)
   - **walk_down, walk_side, walk_up**: `10` (medium speed)
   - **attack_down, attack_side, attack_up**: `12` (fast, snappy)

5. Find **"Loop"** checkbox:
   - ✅ **Check** for idle and walk animations (they repeat)
   - ❌ **Uncheck** for attack animations (they play once)

---

## 🎯 Step 9: Test It!

1. **Save** your work (Ctrl+S or Cmd+S)
2. **Click the Play button** ▶️ at the top of Godot
3. Your game should start
4. **Move your character** with WASD or arrow keys
5. You should see:
   - Character animates when walking
   - Character shows idle animation when standing still
   - Character shows attack animation when shooting

**If it works - you're done! 🎉**

---

## 🐛 Troubleshooting

### Problem: "I see the whole sprite sheet, not individual frames"
**Solution:** Make sure you:
1. Selected the correct frames for each animation
2. Deleted extra frames that don't belong
3. Set the frame size correctly

### Problem: "Frames are cut wrong - they're too big/small"
**Solution:** 
1. Go back to Step 4
2. Re-measure your frame size
3. Try different sizes (32, 64, 128)
4. Check the preview in the slicing dialog

### Problem: "Animation plays too fast/slow"
**Solution:**
1. Go to Step 8
2. Adjust the Speed (FPS) value
3. Lower number = slower animation
4. Higher number = faster animation

### Problem: "I can't find the 'Add frames from sprite sheet' button"
**Solution:**
1. Make sure you clicked on an animation name first (e.g., `idle_down`)
2. Look at the top toolbar of the SpriteFrames editor
3. The button might be in a dropdown menu - look for a small arrow ▼

### Problem: "I don't know which frames belong to which animation"
**Solution:**
1. Open your sprite sheet in any image viewer
2. Count the frames from top-left
3. Usually animations are in rows:
   - First row = first animation
   - Second row = second animation
   - etc.

---

## ✅ Checklist

Before you're done, make sure:

- [ ] Sprite sheet import settings: Filter = "Nearest", Mipmaps = OFF
- [ ] Frame size figured out (e.g., 64x64)
- [ ] All 9 animations have frames added
- [ ] Each animation has the correct frames (not mixed up)
- [ ] Animation speeds are set (idle=8, walk=10, attack=12)
- [ ] Loop is checked for idle/walk, unchecked for attack
- [ ] Game tested and animations work

---

## 💡 Tips

1. **Take your time** - this is a one-time setup
2. **Save often** - press Ctrl+S (Cmd+S on Mac) frequently
3. **Test as you go** - after setting up a few animations, test the game
4. **Don't worry about mistakes** - you can always delete frames and re-add them
5. **Frame numbers start at 0** - first frame is 0, not 1

---

## 🆘 Still Stuck?

If you're completely lost:
1. Check if Craftpix provided documentation with frame information
2. Try the common frame sizes: 32x32, 64x64, or 128x128
3. Look at the sprite sheet image - count how many characters you see in one row
4. Divide the image width by that number to get frame width

**Remember:** Godot does all the work - you're just telling it where to cut! ✂️
