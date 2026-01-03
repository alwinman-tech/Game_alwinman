extends Node2D
## Test Room - Handles room-specific logic

@onready var instruction_label: Label = $CanvasLayer/DebugLabel
@onready var collectibles: Node2D = $Collectibles
@onready var game_over: CanvasLayer = $GameOver

func show_game_over_screen() -> void:
	print("🎯 test_room.show_game_over_screen() called")
	if game_over:
		print("   GameOver node found: ", game_over)
		print("   GameOver visible before: ", game_over.visible)
		game_over.show_game_over()
		print("   GameOver visible after: ", game_over.visible)
	else:
		print("   ❌ GameOver node is null!")

const COIN_SCENE = preload("res://scenes/collectibles/coin.tscn")
const MANA_CRYSTAL_SCENE = preload("res://scenes/collectibles/mana_crystal.tscn")
const HEALTH_POTION_SCENE = preload("res://scenes/collectibles/health_potion.tscn")
const SPIDER_SCENE = preload("res://scenes/enemies/spider.tscn")
const NUM_COINS = 5
const NUM_MANA_CRYSTALS = 3
const NUM_HEALTH_POTIONS = 3
const SPIDER_RESPAWN_INTERVAL: float = 20.0  # Respawn spider every 20 seconds

# Room boundaries (safe area for spawning)
# First room boundaries (where spiders spawn)
const ROOM_LEFT = 30.0
const ROOM_RIGHT = 610.0
const ROOM_TOP = 30.0
const ROOM_BOTTOM = 330.0  # End of first room

# Total room boundaries (both rooms combined)
const TOTAL_ROOM_LEFT = 30.0
const TOTAL_ROOM_RIGHT = 610.0
const TOTAL_ROOM_TOP = 30.0
const TOTAL_ROOM_BOTTOM = 690.0  # End of second room

# Safe zone around player at start (no collectibles spawn here)
const PLAYER_SAFE_ZONE_RADIUS: float = 80.0  # Pixels radius around player start position

# Minimum distance spiders must spawn from player
const SPIDER_MIN_DISTANCE_FROM_PLAYER: float = 50.0  # Pixels minimum distance

func _ready() -> void:
	# Randomly position coins
	randomize_coins()
	
	# Start spider respawn system
	start_spider_respawn_system()
	
	# Connect game over signals
	if game_over:
		game_over.restart_requested.connect(_on_restart_requested)
		game_over.quit_requested.connect(_on_quit_requested)
	
	# Hide instruction text after 10 seconds
	if instruction_label:
		await get_tree().create_timer(10.0).timeout
		instruction_label.visible = false

func start_spider_respawn_system() -> void:
	# Spawn first spider after 5 seconds
	await get_tree().create_timer(5.0).timeout
	spawn_spider()
	
	# Then respawn every 20 seconds
	while true:
		await get_tree().create_timer(SPIDER_RESPAWN_INTERVAL).timeout
		spawn_spider()

func randomize_coins() -> void:
	if not collectibles:
		return
	
	# Remove existing collectibles
	for child in collectibles.get_children():
		if child.is_in_group("coin") or child.is_in_group("mana_crystal") or child.is_in_group("health_potion"):
			child.queue_free()
	
	# Wait a frame for cleanup
	await get_tree().process_frame
	
	# Get player's starting position for safe zone check
	var player = get_tree().get_first_node_in_group("player")
	var player_start_pos: Vector2 = Vector2(320, 180)  # Default player start position
	if player:
		player_start_pos = player.global_position
	
	# Spawn coins at random positions (avoiding player safe zone)
	for i in range(NUM_COINS):
		var coin = COIN_SCENE.instantiate()
		coin.position = get_random_valid_position(player_start_pos, true)  # true = check safe zone
		collectibles.add_child(coin)
	
	# Spawn mana crystals at random positions (avoiding player safe zone)
	for i in range(NUM_MANA_CRYSTALS):
		var crystal = MANA_CRYSTAL_SCENE.instantiate()
		crystal.position = get_random_valid_position(player_start_pos, true)  # true = check safe zone
		collectibles.add_child(crystal)
	
	# Spawn health potions at random positions (avoiding player safe zone)
	for i in range(NUM_HEALTH_POTIONS):
		var potion = HEALTH_POTION_SCENE.instantiate()
		potion.position = get_random_valid_position(player_start_pos, true)  # true = check safe zone
		collectibles.add_child(potion)

func get_random_valid_position(player_pos: Vector2 = Vector2.ZERO, check_safe_zone: bool = false, min_player_distance: float = 0.0, restrict_to_first_room: bool = false) -> Vector2:
	# Try to find a valid position (not overlapping with obstacles)
	var max_attempts = 100  # Increased attempts for spider spawning
	var random_pos: Vector2
	
	# Determine which room boundaries to use
	var left_bound = ROOM_LEFT
	var right_bound = ROOM_RIGHT
	var top_bound = ROOM_TOP
	var bottom_bound = ROOM_BOTTOM if restrict_to_first_room else TOTAL_ROOM_BOTTOM
	
	for attempt in range(max_attempts):
		# Random position within room boundaries
		random_pos = Vector2(
			randf_range(left_bound, right_bound),
			randf_range(top_bound, bottom_bound)
		)
		
		# Check if position is valid (not too close to walls/obstacles, and optionally not in safe zone)
		if is_position_valid(random_pos, player_pos, check_safe_zone, min_player_distance):
			return random_pos
	
	# Fallback: return a safe default position if all attempts fail
	# Try to find a position away from player even in fallback
	if player_pos != Vector2.ZERO and min_player_distance > 0.0:
		# Try corners of the room as fallback
		var corners = [
			Vector2(left_bound + 30, top_bound + 30),
			Vector2(right_bound - 30, top_bound + 30),
			Vector2(left_bound + 30, bottom_bound - 30),
			Vector2(right_bound - 30, bottom_bound - 30)
		]
		for corner in corners:
			if corner.distance_to(player_pos) >= min_player_distance:
				return corner
	
	return Vector2(320, 180)

func is_position_valid(pos: Vector2, player_pos: Vector2 = Vector2.ZERO, check_safe_zone: bool = false, min_player_distance: float = 0.0, restrict_to_first_room: bool = false) -> bool:
	# Determine which room boundaries to use
	var left_bound = ROOM_LEFT
	var right_bound = ROOM_RIGHT
	var top_bound = ROOM_TOP
	var bottom_bound = ROOM_BOTTOM if restrict_to_first_room else TOTAL_ROOM_BOTTOM
	
	# Check distance from walls (keep coins away from edges)
	if pos.x < left_bound + 20 or pos.x > right_bound - 20:
		return false
	if pos.y < top_bound + 20 or pos.y > bottom_bound - 20:
		return false
	
	# Check if position is within player's safe zone (only at start for collectibles)
	if check_safe_zone and player_pos != Vector2.ZERO:
		var distance_to_player = pos.distance_to(player_pos)
		if distance_to_player < PLAYER_SAFE_ZONE_RADIUS:
			return false
	
	# Check minimum distance from player (for spider spawning)
	if min_player_distance > 0.0 and player_pos != Vector2.ZERO:
		var distance_to_player = pos.distance_to(player_pos)
		if distance_to_player < min_player_distance:
			return false
	
	# Check distance from other collectibles (avoid clustering)
	if collectibles:
		for child in collectibles.get_children():
			if (child.is_in_group("coin") or child.is_in_group("mana_crystal") or child.is_in_group("health_potion")) and child.position.distance_to(pos) < 30:
				return false
	
	return true

func spawn_spider() -> void:
	# Check if spider is already alive
	if has_spider_alive():
		return  # Don't spawn if spider is still alive
	
	# Get player's current position to ensure spider spawns away from player
	var player = get_tree().get_first_node_in_group("player")
	var player_pos: Vector2 = Vector2(320, 180)  # Default fallback position
	if player:
		player_pos = player.global_position
	
	# Spawn spider at random position in FIRST ROOM ONLY (ensuring minimum distance from player)
	var spider = SPIDER_SCENE.instantiate()
	spider.position = get_random_valid_position(player_pos, false, SPIDER_MIN_DISTANCE_FROM_PLAYER, true)  # true = restrict to first room
	add_child(spider)

func _on_restart_requested() -> void:
	# Clean up game over screen from root before reloading
	var game_over_at_root = get_tree().root.get_node_or_null("GameOver")
	if game_over_at_root:
		game_over_at_root.queue_free()
	
	# Reload the current scene
	get_tree().reload_current_scene()

func _on_quit_requested() -> void:
	# Quit the game
	get_tree().quit()

func has_spider_alive() -> bool:
	# Check if there's a spider in the "spider" group that's still alive
	var tree = get_tree()
	if not tree:
		return false  # Tree is null (scene reloading), assume no spider
	
	var spiders = tree.get_nodes_in_group("spider")
	for spider in spiders:
		if is_instance_valid(spider) and not spider.is_dead:
			return true
	return false
