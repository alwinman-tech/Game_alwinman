extends Node
## Game Configuration - Centralized constants and settings
## Autoload singleton accessible as GameConfig from anywhere
## This makes the game scalable and easy to balance

# Player Stats
const PLAYER_MAX_HEALTH: float = 100.0
const PLAYER_MAX_STAMINA: float = 100.0
const PLAYER_MAX_BULLETS: int = 30
const PLAYER_MAX_MANA: float = 100.0

# Player Movement
const PLAYER_SPEED: float = 100.0
const PLAYER_SPRINT_SPEED: float = 180.0
const PLAYER_SPRINT_STAMINA_DRAIN: float = 30.0  # Per second
const PLAYER_STAMINA_REGEN: float = 15.0  # Per second
const PLAYER_STAMINA_EXHAUSTED_THRESHOLD: float = 80.0

# Jumping
const PLAYER_JUMP_FORCE: float = -300.0  # Negative = upward
const PLAYER_GRAVITY: float = 800.0  # Gravity strength
const PLAYER_GROUND_Y: float = 0.0  # Ground level (Y position)
const STONE_PLATFORM_HEIGHT: float = -20.0  # Height of stone platforms
const JUMP_STAMINA_COST: float = 10.0  # Stamina cost for normal jump
const DOUBLE_JUMP_STAMINA_COST: float = 25.0  # Stamina cost for double jump
const DOUBLE_JUMP_HEIGHT_MULTIPLIER: float = 1.5  # Double jump is 1.5x higher

# Combat
const BULLET_SPEED: float = 200.0
const BULLET_FIRE_RATE: float = 0.3  # Seconds between shots
const MAGIC_MANA_COST_PERCENT: float = 0.3  # 30% of max mana
const MAGIC_COOLDOWN: float = 5.0  # Seconds

# Traps
const TRAP_DROP_CHANCE: float = 0.15  # 15% chance per second while spider moves (increased from 5%)
const TRAP_DROP_INTERVAL: float = 1.0  # Check every 1 second
const TRAP_SLOWNESS_MULTIPLIER: float = 0.5  # Player speed multiplier (0.5 = 50% speed)
const TRAP_SLOWNESS_DURATION: float = 3.0  # How long slowness lasts (seconds)
const TRAP_LIFETIME: float = 10.0  # How long trap exists before expiring (seconds)

# Collision Layers
const LAYER_WALLS_TREES: int = 1  # Walls and tree trunks (always block)
const LAYER_SMALL_OBJECTS: int = 2  # Stones and small objects (can jump over)
const LAYER_PLAYER: int = 1
const LAYER_BULLETS: int = 4
const LAYER_STONE_PLATFORM: int = 8  # Top surfaces of stones
const LAYER_ENEMY: int = 16  # Enemies

# Z-Index Layers
const Z_BACKGROUND: int = -1
const Z_COLLECTIBLES: int = 0  # Collectibles and traps (behind player, in front of background)
const Z_PLAYER: int = 2  # Player z-index
const Z_PROPS_TRUNK: int = 3  # Tree trunks (in front of player when player is behind)
const Z_PROPS_LEAVES: int = 4  # Tree leaves (in front of player and trunk)
const Z_PLAYER_JUMPING: int = 5  # Player when jumping (in front of leaves)
const Z_AIM_INDICATOR: int = 2  # Above props, below UI
const Z_UI: int = 10

# Paths (for easy asset management)
const PATH_SPRITES_TREES: String = "res://assets/sprites/trees/"
const PATH_SPRITES_ROCKS: String = "res://assets/sprites/rocks/"
const PATH_SPRITES_PLAYER: String = "res://sprites/1 Characters/1/"
const PATH_SPRITES_BULLETS: String = "res://sprites/Bullets/"
const PATH_SPRITES_SPIDER: String = "res://sprites/enemies/spider/"  # Path for spider sprites
const PATH_SPRITES_TRAPS: String = "res://sprites/traps/"  # Path for trap sprites
const PATH_SPRITES_BLOOD: String = "res://sprites/effects/blood/"  # Path for blood effect sprites
