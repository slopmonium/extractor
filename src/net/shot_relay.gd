class_name ShotRelay
extends Node
## Shows one player's shots on every machine. Its owner fires the weapon and
## tells the others where each shot went; `shown` reports every shot, local
## or remote, for effects that everyone should see.

signal shown(origin: Vector3, end: Vector3, normal: Vector3, hit: bool)

@export var weapon: HitscanWeapon


func _ready() -> void:
	weapon.fired.connect(_on_fired)


func _on_fired(origin: Vector3, end: Vector3, normal: Vector3, hit: bool) -> void:
	shown.emit(origin, end, normal, hit)
	if is_multiplayer_authority():
		_show_remote.rpc(origin, end, normal, hit)


@rpc("authority", "call_remote", "unreliable_ordered")
func _show_remote(origin: Vector3, end: Vector3, normal: Vector3, hit: bool) -> void:
	shown.emit(origin, end, normal, hit)
