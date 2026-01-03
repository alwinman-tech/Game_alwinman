extends Control
## Inventory Slot - Displays a collectible item with sprite and count

@onready var item_sprite: ColorRect = $ItemSprite
@onready var count_label: Label = $CountLabel

var item_type: String = ""  # "coin", "wood", "stone", "spider_silk"
var count: int = 0

# Item colors matching collectible sprites
const ITEM_COLORS = {
	"coin": Color(1, 0.85, 0, 1),  # Yellow/gold
	"wood": Color(0.6, 0.4, 0.2, 1),  # Brown
	"stone": Color(0.5, 0.5, 0.5, 1),  # Gray
	"spider_silk": Color(0.9, 0.9, 0.9, 1)  # White/gray
}

func setup_slot(type: String, amount: int) -> void:
	item_type = type
	count = amount
	update_display()

func update_display() -> void:
	if count > 0:
		# Show item sprite with appropriate color
		if item_sprite:
			item_sprite.visible = true
			if item_type in ITEM_COLORS:
				item_sprite.color = ITEM_COLORS[item_type]
			else:
				item_sprite.color = Color.WHITE
		
		# Show count label
		if count_label:
			count_label.visible = true
			count_label.text = str(count)
	else:
		# Hide sprite and label if count is 0
		if item_sprite:
			item_sprite.visible = false
		if count_label:
			count_label.visible = false

func update_count(new_count: int) -> void:
	count = new_count
	update_display()

