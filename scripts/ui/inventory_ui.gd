extends CanvasLayer
## Inventory UI - Opens with I key, shows 4 menus: Inventory, Equipment, Levels, Craft

var is_open: bool = false

@onready var ui_container: Control = $UIContainer
@onready var inventory_panel: Panel = $UIContainer/GridContainer/InventoryPanel
@onready var equipment_panel: Panel = $UIContainer/GridContainer/EquipmentPanel
@onready var levels_panel: Panel = $UIContainer/GridContainer/LevelsPanel
@onready var craft_panel: Panel = $UIContainer/GridContainer/CraftPanel
@onready var inventory_grid: GridContainer = $UIContainer/GridContainer/InventoryPanel/InventoryGrid

var inventory_slot_scene = preload("res://scenes/ui/inventory_slot.tscn")
var inventory_slots: Array[Control] = []

# Track inventory items
var inventory_items: Dictionary = {
	"coin": 0,
	"wood": 0,
	"stone": 0,
	"spider_silk": 0
}

func _ready() -> void:
	# Start with UI hidden
	ui_container.visible = false
	is_open = false
	
	# Set z-index higher than HUD
	layer = 11  # Above HUD which is layer 10
	
	# Process input even when paused so we can toggle UI
	set_process_mode(Node.PROCESS_MODE_ALWAYS)
	
	# Setup inventory grid
	setup_inventory_grid()
	
	# Connect to player/HUD signals to update inventory
	call_deferred("connect_to_inventory")

func setup_inventory_grid() -> void:
	if not inventory_grid:
		return
	
	# Create 20 inventory slots (4 rows x 5 columns)
	for i in range(20):
		var slot = inventory_slot_scene.instantiate()
		inventory_grid.add_child(slot)
		inventory_slots.append(slot)
	
	# Initialize slots with current inventory
	update_inventory_display()

func connect_to_inventory() -> void:
	# Connect to HUD for coin updates
	var hud = get_tree().get_first_node_in_group("hud")
	if hud:
		# We'll need to check inventory when UI opens
		pass
	
	# Connect to player for resource updates
	var player = get_tree().get_first_node_in_group("player")
	if player:
		if player.has_signal("wood_changed"):
			player.wood_changed.connect(_on_wood_changed)
		if player.has_signal("stone_changed"):
			player.stone_changed.connect(_on_stone_changed)
		if player.has_signal("spider_silk_changed"):
			player.spider_silk_changed.connect(_on_spider_silk_changed)
	
	# Also connect to HUD for coins
	if hud:
		# We'll update coins when UI opens since HUD doesn't have a signal
		pass

func _on_wood_changed(count: int) -> void:
	inventory_items["wood"] = count
	update_inventory_display()

func _on_stone_changed(count: int) -> void:
	inventory_items["stone"] = count
	update_inventory_display()

func _on_spider_silk_changed(count: int) -> void:
	inventory_items["spider_silk"] = count
	update_inventory_display()

func update_inventory_display() -> void:
	# Get current inventory from player and HUD
	var player = get_tree().get_first_node_in_group("player")
	var hud = get_tree().get_first_node_in_group("hud")
	
	if player:
		inventory_items["wood"] = player.wood_count if "wood_count" in player else 0
		inventory_items["stone"] = player.stone_count if "stone_count" in player else 0
		inventory_items["spider_silk"] = player.spider_silk_count if "spider_silk_count" in player else 0
	
	if hud:
		inventory_items["coin"] = hud.coins if "coins" in hud else 0
	
	# Clear all slots first
	for slot in inventory_slots:
		if slot.has_method("setup_slot"):
			slot.setup_slot("", 0)
	
	# Fill slots with items that have count > 0
	var slot_index = 0
	for item_type in ["coin", "wood", "stone", "spider_silk"]:
		var count = inventory_items.get(item_type, 0)
		if count > 0 and slot_index < inventory_slots.size():
			var slot = inventory_slots[slot_index]
			if slot.has_method("setup_slot"):
				slot.setup_slot(item_type, count)
			slot_index += 1

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_I and event.pressed:
		toggle_ui()

func toggle_ui() -> void:
	is_open = not is_open
	ui_container.visible = is_open
	
	# Update inventory display when opening
	if is_open:
		update_inventory_display()
	
	# Pause game when UI is open
	get_tree().paused = is_open
