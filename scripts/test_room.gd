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
const ROOM_LEFT = 30.0
const ROOM_RIGHT = 610.0
const ROOM_TOP = 30.0
const ROOM_BOTTOM = 330.0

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
	
	# Spawn coins at random positions
	for i in range(NUM_COINS):
		var coin = COIN_SCENE.instantiate()
		coin.position = get_random_valid_position()
		collectibles.add_child(coin)
	
	# Spawn mana crystals at random positions
	for i in range(NUM_MANA_CRYSTALS):
		var crystal = MANA_CRYSTAL_SCENE.instantiate()
		crystal.position = get_random_valid_position()
		collectibles.add_child(crystal)
	
	# Spawn health potions at random positions
	for i in range(NUM_HEALTH_POTIONS):
		var potion = HEALTH_POTION_SCENE.instantiate()
		potion.position = get_random_valid_position()
		collectibles.add_child(potion)

func get_random_valid_position() -> Vector2:
	# Try to find a valid position (not overlapping with obstacles)
	var max_attempts = 50
	var random_pos: Vector2
	
	for attempt in range(max_attempts):
		# Random position within room boundaries
		random_pos = Vector2(
			randf_range(ROOM_LEFT, ROOM_RIGHT),
			randf_range(ROOM_TOP, ROOM_BOTTOM)
		)
		
		# Check if position is valid (not too close to walls/obstacles)
		if is_position_valid(random_pos):
			return random_pos
	
	# Fallback: return a safe default position if all attempts fail
	return Vector2(320, 180)

func is_position_valid(pos: Vector2) -> bool:
	# Check distance from walls (keep coins away from edges)
	if pos.x < ROOM_LEFT + 20 or pos.x > ROOM_RIGHT - 20:
		return false
	if pos.y < ROOM_TOP + 20 or pos.y > ROOM_BOTTOM - 20:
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
	
	# Spawn spider at random position
	var spider = SPIDER_SCENE.instantiate()
	spider.position = get_random_valid_position()
	add_child(spider)

func _on_restart_requested() -> void:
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
