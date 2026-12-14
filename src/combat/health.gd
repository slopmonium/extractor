class_name Health
extends Node
## Hit points for whatever it is a child of. Anything with a Health child can
## be damaged: weapons and hazards look for it with Health.find_on().

signal changed(current: float, maximum: float)
signal damaged(amount: float)
signal died

@export var max_health := 100.0

var current := 0.0
var is_dead: bool:
	get:
		return current <= 0.0


## The Health that is a direct child of node, or null.
static func find_on(node: Node) -> Health:
	if node == null:
		return null
	for child in node.get_children():
		if child is Health:
			return child
	return null


func _ready() -> void:
	reset()


## Removes hit points. Returns true if this damage killed it.
func take_damage(amount: float) -> bool:
	if is_dead or amount <= 0.0:
		return false
	current = maxf(current - amount, 0.0)
	damaged.emit(amount)
	changed.emit(current, max_health)
	if is_dead:
		died.emit()
		return true
	return false


## Back to full health.
func reset() -> void:
	current = max_health
	changed.emit(current, max_health)
