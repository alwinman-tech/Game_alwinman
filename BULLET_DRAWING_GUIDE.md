# Drawing Bullets with Godot's Internal Drawing System

This guide explains how to draw pixel art bullets using Godot's built-in `_draw()` function.

## How `_draw()` Works

The `_draw()` function is a special function in Godot that gets called whenever the node needs to be redrawn. It's perfect for drawing custom shapes, sprites, or pixel art directly with code.

### Key Concepts:

1. **Coordinate System**: 
   - `Vector2.ZERO` (0, 0) is the center of the node
   - Positive X goes right, Positive Y goes down
   - The origin is at the node's position in the world

2. **Drawing Functions**:
   - `draw_circle(position, radius, color)` - Draws a filled circle
   - `draw_rect(rect, color)` - Draws a filled rectangle
   - `draw_line(from, to, color, width)` - Draws a line
   - `draw_polygon(points, colors)` - Draws a filled polygon

3. **Colors**:
   - `Color.WHITE` = (1, 1, 1, 1) - Full white, fully opaque
   - `Color(1, 0, 0, 1)` - Red
   - `Color(1, 1, 1, 0.5)` - White, 50% transparent

## Step-by-Step: Drawing Our Bullet

Let's break down the current bullet drawing code:

```gdscript
func _draw() -> void:
    # Step 1: Draw the main bullet body (white circle)
    draw_circle(Vector2.ZERO, bullet_size / 2, bullet_color)
    
    # Step 2: Add a highlight for depth (smaller, semi-transparent circle)
    var highlight_color = Color(1.0, 1.0, 1.0, 0.5)
    draw_circle(Vector2(-bullet_size / 4, -bullet_size / 4), bullet_size / 4, highlight_color)
```

### Step 1: Main Bullet Circle

```gdscript
draw_circle(Vector2.ZERO, bullet_size / 2, bullet_color)
```

- **Position**: `Vector2.ZERO` = (0, 0) - Center of the bullet node
- **Radius**: `bullet_size / 2` = 4 / 2 = 2 pixels
- **Color**: `bullet_color` = `Color.WHITE`

This draws a white circle at the center, 4 pixels in diameter.

### Step 2: Highlight Circle

```gdscript
var highlight_color = Color(1.0, 1.0, 1.0, 0.5)  # Semi-transparent white
draw_circle(Vector2(-bullet_size / 4, -bullet_size / 4), bullet_size / 4, highlight_color)
```

- **Position**: `Vector2(-bullet_size / 4, -bullet_size / 4)` = (-1, -1)
  - This offsets the highlight slightly up and to the left
- **Radius**: `bullet_size / 4` = 1 pixel
- **Color**: Semi-transparent white (50% opacity)

This creates a small highlight that gives the bullet a 3D appearance.

## Visual Result

```
     ●  ← Highlight (small, semi-transparent)
    ╭─╮
    │○│  ← Main bullet (white circle)
    ╰─╯
```

## Customization Examples

### Example 1: Square Bullet

```gdscript
func _draw() -> void:
    var size = Vector2(4, 4)  # 4x4 pixel square
    var rect = Rect2(-size / 2, size)  # Centered rectangle
    draw_rect(rect, Color.WHITE)
    
    # Add highlight corner
    var highlight_rect = Rect2(-size / 2, size / 2)
    draw_rect(highlight_rect, Color(1, 1, 1, 0.5))
```

### Example 2: Star-Shaped Bullet

```gdscript
func _draw() -> void:
    var points = [
        Vector2(0, -2),      # Top
        Vector2(1, 1),        # Bottom right
        Vector2(-2, 0),       # Left
        Vector2(2, 0),        # Right
        Vector2(-1, 1)        # Bottom left
    ]
    draw_colored_polygon(points, Color.WHITE)
```

### Example 3: Bullet with Trail

```gdscript
func _draw() -> void:
    # Main bullet
    draw_circle(Vector2.ZERO, 2, Color.WHITE)
    
    # Trail (drawn behind)
    draw_line(Vector2(-3, 0), Vector2(-1, 0), Color(1, 1, 1, 0.3), 1.0)
```

### Example 4: Colored Bullet

```gdscript
func _draw() -> void:
    # Yellow bullet
    draw_circle(Vector2.ZERO, 2, Color.YELLOW)
    
    # Orange highlight
    draw_circle(Vector2(-0.5, -0.5), 0.5, Color(1, 0.5, 0, 0.8))
```

## When Does `_draw()` Get Called?

`_draw()` is called automatically when:
1. The node is first added to the scene
2. You call `queue_redraw()` manually
3. The node's visibility changes

In our bullet code, we call `queue_redraw()` in:
- `_ready()` - When bullet spawns
- `_physics_process()` - Every frame while moving (ensures smooth rendering)

## Tips for Pixel Art Drawing

1. **Use whole numbers**: For pixel art, use integer sizes (2, 4, 8 pixels) not decimals
2. **Keep it simple**: Pixel art bullets are usually 2-8 pixels
3. **Use opacity for effects**: Semi-transparent colors create glow/highlight effects
4. **Center everything**: Use `Vector2.ZERO` or `-size / 2` to center shapes
5. **Layer order matters**: Draw background elements first, then foreground

## Performance Notes

- `_draw()` is efficient for small, simple shapes
- For complex sprites, use `Sprite2D` with textures instead
- Don't call `queue_redraw()` every frame unless necessary (our bullet does this for smooth movement)

## Next Steps

Try modifying the `_draw()` function in `scripts/bullet.gd` to:
- Change colors
- Add more shapes
- Create different bullet designs
- Add animation effects (pulsing, rotating)

Experiment and see what looks good for your game!
