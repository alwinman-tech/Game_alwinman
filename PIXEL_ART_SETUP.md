# Pixel Art Setup Guide for Godot 4

This guide explains how to properly configure pixel art sprites and animations in Godot 4.

## 📋 Step 1: Configure Texture Import Settings

For **each sprite sheet** (Character1.png, Character2.png, etc.):

1. **Select the sprite sheet** in FileSystem (e.g., `sprites/5Tiled_files/Character1.png`)
2. **Click Import** tab in the bottom panel
3. **Configure these settings:**

### Critical Settings:
- **Filter**: Set to **"Nearest"** (not Linear) - This prevents blur
- **Mipmaps**: **Uncheck** "Generate Mipmaps" - Not needed for pixel art
- **Compress**: Set to **"Lossless"** or **"VRAM Compressed"** (not Lossy)

### Steps in Godot:
1. Select sprite sheet → Click **Import** tab
2. Under **"Filter"** section:
   - Change **"Filter"** dropdown to **"Nearest"**
   - **Uncheck** "Generate Mipmaps"
3. Click **"Reimport"** button

---

## 📋 Step 2: Create SpriteFrames Resource

### Option A: Using Individual Sprite Files (Current Setup)

If you have individual files like `D_Idle.png`, `D_Walk.png`, etc.:

1. **Create SpriteFrames resource:**
   - Right-click `assets/animations/` folder
   - **New Resource** → **SpriteFrames**
   - Name it `player_animations.tres`

2. **Add animations manually:**
   - Select `player_animations.tres` in FileSystem
   - In Inspector, click **"Add Animation"** button
   - Create these animations:
     - `idle_down`, `walk_down`, `attack_down`
     - `idle_side`, `walk_side`, `attack_side`
     - `idle_up`, `walk_up`, `attack_up`

3. **Add frames to each animation:**
   - Select an animation (e.g., `idle_down`)
   - Click **"Add Frame"** button
   - Select `sprites/1 Characters/1/D_Idle.png`
   - Repeat for all animations

4. **Configure animation settings:**
   - **Speed (FPS)**: 
     - Idle: `8 FPS` (slower)
     - Walk: `10 FPS` (medium)
     - Attack: `12 FPS` (faster)
   - **Loop**: 
     - Idle/Walk: **Checked** (loops)
     - Attack: **Unchecked** (plays once)

### Option B: Using Sprite Sheet (Recommended for Craftpix)

If you have a sprite sheet like `Character1.png`:

1. **Create SpriteFrames resource:**
   - Right-click `assets/animations/` folder
   - **New Resource** → **SpriteFrames**
   - Name it `player_animations.tres`

2. **Add frames from sprite sheet:**
   - Select `player_animations.tres` in FileSystem
   - In Inspector, click **"Add Animation"** → Name it `idle_down`
   - Click **"Add frames from sprite sheet"** button
   - Select your sprite sheet (e.g., `Character1.png`)

3. **Configure sprite sheet slicing:**
   - **Frame Size**: Enter frame dimensions (e.g., `64x64` or `32x32`)
   - **Margin**: Usually `0` (no margin)
   - **Separation**: Usually `0` (no gap between frames)
   - **Rows/Columns**: If known, specify (e.g., `4 rows, 4 columns`)
   - Click **"Add X Frames"** to slice the sheet

4. **Organize frames into animations:**
   - Drag frames to create animations:
     - `idle_down`: Frames 0-3 (first row)
     - `walk_down`: Frames 4-7 (second row)
     - `attack_down`: Frames 8-11 (third row)
     - Repeat for `side` and `up` directions

---

## 📋 Step 3: Frame Size, Margin, and Separation

### Where to Set These:

1. **Select SpriteFrames resource** (`player_animations.tres`)
2. **Click "Add frames from sprite sheet"**
3. **Dialog appears with these fields:**

| Setting | What It Means | Typical Value |
|---------|---------------|---------------|
| **Frame Size** | Width × Height of each frame | `64×64` or `32×32` |
| **Margin** | Pixels to skip at top-left | `0` (usually) |
| **Separation** | Gap between frames | `0` (usually) |
| **Rows** | Number of rows in sheet | `4` (if 4 rows) |
| **Columns** | Number of columns | `4` (if 4 columns) |

### How to Find Frame Size:

- **Check sprite sheet dimensions**: If sheet is `256×256` and has `4×4` frames:
  - Frame size = `256 ÷ 4 = 64×64`
- **Or measure in image editor**: Open sprite sheet and count pixels per frame

---

## 📋 Step 4: Animation FPS Settings

For each animation in SpriteFrames:

1. **Select animation** (e.g., `walk_down`)
2. **In Inspector, set:**
   - **Speed**: `10` (frames per second)
   - **Loop**: Checked for Idle/Walk, Unchecked for Attack

### Recommended FPS:

| Animation | FPS | Loop? |
|-----------|-----|-------|
| Idle | 6-8 | ✅ Yes |
| Walk | 10-12 | ✅ Yes |
| Attack | 12-15 | ❌ No |

---

## 📋 Step 5: Verify Pixel-Perfect Rendering

1. **Project Settings** → **Rendering** → **Textures**
2. **Default Texture Filter**: Set to **"Nearest"**
3. **This ensures all sprites are crisp**

---

## 🎮 How Animations Work in Code

The player script automatically:
- Plays `idle_down` when standing still facing down
- Plays `walk_down` when moving down
- Plays `attack_down` when shooting while facing down
- Same for `side` and `up` directions
- Flips sprite horizontally for left movement in `side` direction

---

## ✅ Checklist

- [ ] Texture import: Filter = Nearest, Mipmaps = OFF
- [ ] SpriteFrames resource created
- [ ] Animations added: idle_down, walk_down, attack_down, etc.
- [ ] Frames added to each animation
- [ ] FPS set for each animation
- [ ] Loop settings configured
- [ ] Player scene uses AnimatedSprite2D
- [ ] SpriteFrames assigned to AnimatedSprite2D

---

## 🐛 Troubleshooting

**Sprites look blurry?**
- Check texture import: Filter must be "Nearest"
- Check Project Settings → Rendering → Default Texture Filter = "Nearest"

**Animations not playing?**
- Verify SpriteFrames resource is assigned to AnimatedSprite2D
- Check animation names match code (`idle_down`, `walk_down`, etc.)
- Ensure `playing = true` in scene or call `play()` in code

**Frames not slicing correctly?**
- Double-check frame size (measure in image editor)
- Verify margin and separation values
- Try manual frame selection if auto-slice fails


