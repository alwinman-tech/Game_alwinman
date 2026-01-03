extends RefCounted
## Direction Utilities - Common direction conversion helpers

class_name DirectionUtils

enum Direction { DOWN, SIDE, UP }

## Convert movement vector to Direction enum
static func get_direction_from_movement(movement: Vector2) -> Direction:
	# Determine sprite direction based on movement
	if abs(movement.y) > abs(movement.x):
		# Vertical movement dominates
		if movement.y < 0:
			return Direction.UP
		else:
			return Direction.DOWN
	else:
		# Horizontal movement dominates
		return Direction.SIDE

## Convert Direction enum to string
static func direction_to_string(direction: Direction) -> String:
	match direction:
		Direction.DOWN:
			return "down"
		Direction.SIDE:
			return "side"
		Direction.UP:
			return "up"
		_:
			return "down"

## Build animation name from state and direction
static func build_animation_name(state: String, direction: Direction) -> String:
	return state + "_" + direction_to_string(direction)

