class_name HealthSync
extends Node
## Keeps a Health the same on every machine. The health's multiplayer
## authority owns the hit points: damage dealt on any other machine is sent
## to it, and it tells everyone the result.

@export var health: Health

## The last value told to the others; the starting full health needs no
## message.
var _sent := -1.0


func _ready() -> void:
	_sent = health.max_health
	health.damage_requested.connect(_on_damage_requested)
	health.changed.connect(_on_changed)
	multiplayer.peer_connected.connect(_on_peer_connected)


func _on_damage_requested(amount: float) -> void:
	_damage.rpc_id(get_multiplayer_authority(), amount)


func _on_changed(current: float, _maximum: float) -> void:
	if is_multiplayer_authority() and current != _sent:
		_sent = current
		_apply.rpc(current)


func _on_peer_connected(peer_id: int) -> void:
	# Someone joined late: tell them unless they would assume it anyway.
	if is_multiplayer_authority() and health.current != health.max_health:
		_apply.rpc_id(peer_id, health.current)


@rpc("any_peer", "reliable")
func _damage(amount: float) -> void:
	if is_multiplayer_authority():
		health.take_damage(amount)


@rpc("authority", "reliable")
func _apply(value: float) -> void:
	health.set_current(value)
