class_name RaidHauls
extends Node
## What each raider brought out of the last raid, in marks. Each machine
## reports its own player's haul to the host, which tells everyone; a new
## raid, or leaving the party, clears them.

signal changed

@export var raid: Raid

var _hauls: Dictionary[int, int] = {}
var _was_running := false


func _ready() -> void:
	raid.state_changed.connect(_on_raid_state_changed)
	multiplayer.peer_connected.connect(_on_peer_connected)


## What peer_id brought out of the last raid; -1 if nothing is known.
func haul_of(peer_id: int) -> int:
	return _hauls.get(peer_id, -1)


## Tells everyone what this machine's player brought out.
func report(value: int) -> void:
	_report.rpc_id(1, value)


func _on_raid_state_changed() -> void:
	var starting := raid.is_running() and not _was_running
	_was_running = raid.is_running()
	if starting or raid.participants().is_empty():
		_hauls.clear()
		changed.emit()


func _on_peer_connected(peer_id: int) -> void:
	if is_multiplayer_authority():
		for raider in _hauls:
			_set_haul.rpc_id(peer_id, raider, _hauls[raider])


@rpc("any_peer", "call_local", "reliable")
func _report(value: int) -> void:
	var peer_id := multiplayer.get_remote_sender_id()
	if is_multiplayer_authority() and raid.is_participant(peer_id):
		_set_haul.rpc(peer_id, maxi(value, 0))


@rpc("authority", "call_local", "reliable")
func _set_haul(peer_id: int, value: int) -> void:
	_hauls[peer_id] = value
	changed.emit()
