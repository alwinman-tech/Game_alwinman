# Scalability Guide

This document explains the scalable architecture of the game and how to extend it.

## 📁 Project Structure

```
new-game-project/
├── assets/
│   └── sprites/          # All sprite assets organized by type
│       ├── trees/        # tree_leaves_01.png, tree_trunk_01.png, etc.
│       ├── rocks/        # rock_01.png, rock_02.png, etc.
│       ├── player/       # player_idle.png, player_walk.png, etc.
│       └── bullets/      # bullet.png
├── scenes/
│   ├── player/          # Player character scene
│   ├── props/           # Reusable props (trees, rocks)
│   ├── rooms/           # Room/level scenes
│   ├── ui/              # UI elements (HUD)
│   ├── bullet/          # Bullet scene
│   └── spells/          # Magic effects
├── scripts/
│   ├── config/          # GameConfig.gd - Centralized constants
│   ├── props/           # Tree.gd, Rock.gd - Prop scripts
│   ├── player.gd        # Player controller
│   ├── bullet.gd        # Bullet behavior
│   ├── hud.gd           # HUD controller
│   └── magic_circle.gd  # Magic spell effect
└── project.godot        # Project settings
```

## 🎨 Adding New Sprites

### Trees
1. Add sprite files to `assets/sprites/trees/`:
   - `tree_leaves_01.png`, `tree_leaves_02.png`, etc.
   - `tree_trunk_01.png`, `tree_trunk_02.png`, etc.
2. In Godot, select a Tree instance in a room scene
3. Change `tree_variant` and `trunk_variant` in Inspector
4. The sprite will load automatically!

### Rocks
1. Add sprite files to `assets/sprites/rocks/`:
   - `rock_01.png`, `rock_02.png`, etc.
2. Select a Rock instance in a room scene
3. Change `rock_variant` in Inspector

### Player
1. Add sprite to `assets/sprites/player/player_idle.png`
2. Player will automatically load it on start

### Bullets
1. Add sprite to `assets/sprites/bullets/bullet.png`
2. Bullets will automatically use it

## ⚙️ Game Configuration

All game constants are in `scripts/config/game_config.gd`:

- **Player Stats**: Health, stamina, bullets, mana
- **Movement**: Speed, sprint speed, stamina drain/regen
- **Combat**: Bullet speed, fire rate, magic costs
- **Collision Layers**: World, player, bullets
- **Z-Index Layers**: Background, player, props, UI
- **Asset Paths**: All sprite paths centralized

**To change game balance**, edit `GameConfig.gd` - no need to hunt through multiple files!

## 🏗️ Creating New Rooms

1. Duplicate `scenes/rooms/test_room.tscn`
2. Rename to your room name
3. Add Tree/Rock instances from the scene library
4. Position them where you want
5. Set variants for visual variety

## 🔧 Adding New Props

1. Create scene in `scenes/props/`
2. Add script that extends `Node2D`
3. Use `GameConfig.PATH_SPRITES_*` for sprite paths
4. Add collision if needed
5. Set z_index using `GameConfig.Z_*` constants

## 📊 Benefits of This Architecture

✅ **Scalable**: Easy to add new content without breaking existing code
✅ **Maintainable**: Constants in one place
✅ **Artist-Friendly**: Just drop sprites in folders
✅ **Reusable**: Props can be used in any room
✅ **Flexible**: Easy to swap sprites or adjust balance

## 🚀 Next Steps for Full Scalability

- [ ] Add animation system for player sprites
- [ ] Create room manager for multiple levels
- [ ] Add save/load system
- [ ] Create enemy system (similar to props)
- [ ] Add sound manager
- [ ] Create dialogue system (for NPCs)


