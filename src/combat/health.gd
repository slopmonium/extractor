class_name Health
extends Node
## Hit points for whatever it is a child of. Anything with a Health child can
## be damaged: weapons and hazards look for it with Health.find_on().
##
## Only the multiplayer authority changes the hit points. Damage dealt on any
## other machine is reported with damage_requested (HealthSync sends it on),
## and the authority's value arrives through set_current().

signal changed(current: float, maximum: float)
signal damaged(amount: float)
signal died
## Damage was dealt on a machine that doesn't own these hit points.
signal damage_requested(amount: float)

@export var max_health := 100.0

var current := 0.0
## Each takes an amount of damage and returns how much gets through, e.g.
## armor taking its share. Run in order, on the authority only.
var _filters: Array[Callable] = []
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


## Removes hit points. Returns true if this damage killed it (on machines
## that don't own the hit points, a guess).
func take_damage(amount: float) -> bool:
	if is_dead or amount <= 0.0:
		return false
	if not is_multiplayer_authority():
		damage_requested.emit(amount)
		return amount >= current
	for filter in _filters:
		amount = maxf(filter.call(amount), 0.0)
	set_current(current - amount)
	return is_dead


## Has filter (float -> float) change all damage before it lands.
func add_damage_filter(filter: Callable) -> void:
	if not _filters.has(filter):
		_filters.append(filter)


func remove_damage_filter(filter: Callable) -> void:
	_filters.erase(filter)


## Adds hit points, up to the maximum; only on the authority.
func heal(amount: float) -> void:
	if is_dead or amount <= 0.0 or not is_multiplayer_authority():
		return
	set_current(current + amount)


## Sets the hit points, emitting what changed. Used by the authority, and on
## other machines to follow it.
func set_current(value: float) -> void:
	value = clampf(value, 0.0, max_health)
	if value == current:
		return
	var was_dead := is_dead
	var lost := current - value
	current = value
	if lost > 0.0:
		damaged.emit(lost)
	changed.emit(current, max_health)
	if is_dead and not was_dead:
		died.emit()


## Back to full health.
func reset() -> void:
	current = max_health
	changed.emit(current, max_health)
