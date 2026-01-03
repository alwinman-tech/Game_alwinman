extends Node2D
## Magic Circle - Blue spell effect that appears around player

@export var duration: float = 1.0  # How long the circle lasts
@export var radius: float = 50.0  # Size of the circle
@export var pulse_speed: float = 3.0  # Animation speed
@export var damage: float = 15.0  # Damage dealt to enemies

var time_elapsed: float = 0.0
var has_damaged: bool = false  # Track if damage has been dealt (only damage once)

func _ready() -> void:
	# Deal damage to enemies in range immediately
	deal_damage_to_enemies()
	
	# Auto-destroy after duration
	await get_tree().create_timer(duration).timeout
	queue_free()

func deal_damage_to_enemies() -> void:
	if has_damaged:
		return
	
	has_damaged = true
	
	# Find all enemies in the scene
	var enemies = get_tree().get_nodes_in_group("enemy")
	
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		
		# Check if enemy is within range
		var distance = global_position.distance_to(enemy.global_position)
		if distance <= radius:
			# Deal damage to enemy
			if enemy.has_method("take_damage"):
				enemy.take_damage(damage)
			elif "current_health" in enemy:
				# Fallback: directly reduce health if take_damage method doesn't exist
				enemy.current_health -= damage
				if enemy.current_health <= 0 and enemy.has_method("die"):
					enemy.die()

func _process(delta: float) -> void:
	time_elapsed += delta
	queue_redraw()

func _draw() -> void:
	# Draw blue circle with pulsing effect
	var alpha := 0.7 - (sin(time_elapsed * pulse_speed) * 0.3)
	var color := Color(0.3, 0.6, 1.0, alpha)  # Bright blue
	
	# Draw outer circle
	draw_circle(Vector2.ZERO, radius, color)
	
	# Draw inner circle for depth
	var inner_radius := radius * 0.6
	var inner_color := Color(0.5, 0.7, 1.0, alpha * 0.5)
	draw_circle(Vector2.ZERO, inner_radius, inner_color)
	
	# Draw ring outline
	var outline_color := Color(0.2, 0.5, 1.0, alpha)
	draw_arc(Vector2.ZERO, radius, 0, TAU, 32, outline_color, 2.0)

