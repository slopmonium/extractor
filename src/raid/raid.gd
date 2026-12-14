class_name Raid
extends Node
## One round of the game: players have until the timer runs out to reach an
## extraction zone. Then a short break, and the next raid begins.
##
## The host runs the raid and tells everyone what happens; other machines
## follow along, counting the time down themselves. The signals are emitted
## on the host only, where the raid's consequences are decided; who has a
## player in the world is RaidRoster's business.

signal started
signal player_extracted(peer_id: int)
signal ended

enum Phase {
	## Waiting for the host to say what is going on.
	WAITING,
	RUNNING,
	## Between raids.
	OVER,
}

## Length of a raid, in seconds.
@export var duration := 600.0
## Break between raids, in seconds.
@export var break_time := 8.0

var phase := Phase.WAITING
## Seconds until the raid ends or, when over, until the next one.
var time_left := 0.0

var _extracted: Dictionary[int, bool] = {}


func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)


func is_running() -> bool:
	return phase == Phase.RUNNING


func has_extracted(peer_id: int) -> bool:
	return _extracted.has(peer_id)


## Host only: starts a new raid on every machine.
func start() -> void:
	_set_state.rpc(Phase.RUNNING, duration, PackedInt32Array())
	started.emit()


## Host only: ends the raid on every machine; whoever hasn't extracted is
## left behind.
func finish() -> void:
	if is_running():
		_set_state.rpc(Phase.OVER, break_time, _extracted_ids())
		ended.emit()


## Forgets the raid on this machine only, e.g. when leaving a session.
func reset() -> void:
	_apply_state(Phase.WAITING, 0.0, PackedInt32Array())


## Asks the host to extract this machine's player.
func request_extraction() -> void:
	_extract.rpc_id(1)


func _process(delta: float) -> void:
	if phase == Phase.WAITING:
		return
	time_left = maxf(time_left - delta, 0.0)
	if time_left > 0.0 or not is_multiplayer_authority():
		return
	if is_running():
		finish()
	else:
		start()


func _on_peer_connected(peer_id: int) -> void:
	if is_multiplayer_authority() and phase != Phase.WAITING:
		_set_state.rpc_id(peer_id, phase, time_left, _extracted_ids())


@rpc("any_peer", "call_local", "reliable")
func _extract() -> void:
	var peer_id := multiplayer.get_remote_sender_id()
	if is_multiplayer_authority() and is_running() and not has_extracted(peer_id):
		_extracted_one.rpc(peer_id)
		player_extracted.emit(peer_id)


@rpc("authority", "call_local", "reliable")
func _extracted_one(peer_id: int) -> void:
	_extracted[peer_id] = true


@rpc("authority", "call_local", "reliable")
func _set_state(new_phase: Phase, seconds_left: float, extracted: PackedInt32Array) -> void:
	_apply_state(new_phase, seconds_left, extracted)


func _apply_state(new_phase: Phase, seconds_left: float, extracted: PackedInt32Array) -> void:
	phase = new_phase
	time_left = seconds_left
	_extracted.clear()
	for peer_id in extracted:
		_extracted[peer_id] = true


func _extracted_ids() -> PackedInt32Array:
	return PackedInt32Array(_extracted.keys())
