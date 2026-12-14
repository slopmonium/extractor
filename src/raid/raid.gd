class_name Raid
extends Node
## One raid: its participants have until the timer runs out to reach an
## extraction zone, and on maps without respawns, dying ends it for them.
## Then everyone is back in the lobby, with each participant's outcome kept
## until the next raid.
##
## The host runs the raid and tells everyone what happens; other machines
## follow along, counting the time down themselves. started,
## player_extracted, player_killed and ended are emitted on the host only, where the raid's
## consequences are decided; state_changed on every machine, for the UI.
## Who has a player in the world is RaidRoster's business.

signal started
signal player_extracted(peer_id: int)
signal player_killed(peer_id: int)
signal ended
## The phase, participants or outcomes changed, on any machine.
signal state_changed

enum Phase {
	## No raid is running: the party is in the lobby.
	LOBBY,
	RUNNING,
}

enum Outcome {
	## Not in the last raid, or it is still running.
	NONE,
	EXTRACTED,
	LEFT_BEHIND,
	KILLED,
}

## Length of a raid, in seconds.
@export var duration := 600.0

var phase := Phase.LOBBY
## Seconds until the raid ends.
var time_left := 0.0

var _participants := PackedInt32Array()
var _extracted: Dictionary[int, bool] = {}
var _killed: Dictionary[int, bool] = {}


func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)


func is_running() -> bool:
	return phase == Phase.RUNNING


## The peers in the current raid or, in the lobby, in the last one.
func participants() -> PackedInt32Array:
	return _participants


func is_participant(peer_id: int) -> bool:
	return peer_id in _participants


func has_extracted(peer_id: int) -> bool:
	return _extracted.has(peer_id)


## Died in this raid (or the last one), on a map without respawns.
func has_died(peer_id: int) -> bool:
	return _killed.has(peer_id)


## Still in the raid: neither out nor dead.
func is_inside(peer_id: int) -> bool:
	return is_running() and is_participant(peer_id) and not has_extracted(peer_id) and not has_died(peer_id)


## How the last raid went for peer_id; NONE while a raid runs.
func outcome_of(peer_id: int) -> Outcome:
	if is_running() or not is_participant(peer_id):
		return Outcome.NONE
	if has_extracted(peer_id):
		return Outcome.EXTRACTED
	return Outcome.KILLED if has_died(peer_id) else Outcome.LEFT_BEHIND


## Host only: starts a raid for these peers, on every machine.
func start(peer_ids: PackedInt32Array) -> void:
	if not is_running():
		_set_state.rpc(Phase.RUNNING, duration, peer_ids, PackedInt32Array(), PackedInt32Array())
		started.emit()


## Host only: ends the raid on every machine; whoever hasn't extracted is
## left behind.
func finish() -> void:
	if is_running():
		_set_state.rpc(Phase.LOBBY, 0.0, _participants, _extracted_ids(), _killed_ids())
		ended.emit()


## Forgets the raid on this machine only, e.g. when leaving a session.
func reset() -> void:
	_apply_state(Phase.LOBBY, 0.0, PackedInt32Array(), PackedInt32Array(), PackedInt32Array())


## Asks the host to extract this machine's player.
func request_extraction() -> void:
	_extract.rpc_id(1)


## Host only: peer_id died and is out of the raid, on every machine.
func mark_killed(peer_id: int) -> void:
	if is_multiplayer_authority() and is_inside(peer_id):
		_killed_one.rpc(peer_id)
		player_killed.emit(peer_id)


func _process(delta: float) -> void:
	if not is_running():
		return
	time_left = maxf(time_left - delta, 0.0)
	if time_left <= 0.0 and is_multiplayer_authority():
		finish()


func _on_peer_connected(peer_id: int) -> void:
	if is_multiplayer_authority() and not _participants.is_empty():
		_set_state.rpc_id(peer_id, phase, time_left, _participants, _extracted_ids(), _killed_ids())


@rpc("any_peer", "call_local", "reliable")
func _extract() -> void:
	var peer_id := multiplayer.get_remote_sender_id()
	if is_multiplayer_authority() and is_inside(peer_id):
		_extracted_one.rpc(peer_id)
		player_extracted.emit(peer_id)


@rpc("authority", "call_local", "reliable")
func _extracted_one(peer_id: int) -> void:
	_extracted[peer_id] = true
	state_changed.emit()


@rpc("authority", "call_local", "reliable")
func _killed_one(peer_id: int) -> void:
	_killed[peer_id] = true
	state_changed.emit()


@rpc("authority", "call_local", "reliable")
func _set_state(new_phase: Phase, seconds_left: float, peer_ids: PackedInt32Array, extracted: PackedInt32Array, killed: PackedInt32Array) -> void:
	_apply_state(new_phase, seconds_left, peer_ids, extracted, killed)


func _apply_state(new_phase: Phase, seconds_left: float, peer_ids: PackedInt32Array, extracted: PackedInt32Array, killed: PackedInt32Array) -> void:
	phase = new_phase
	time_left = seconds_left
	_participants = peer_ids
	_extracted.clear()
	for peer_id in extracted:
		_extracted[peer_id] = true
	_killed.clear()
	for peer_id in killed:
		_killed[peer_id] = true
	state_changed.emit()


func _extracted_ids() -> PackedInt32Array:
	return PackedInt32Array(_extracted.keys())


func _killed_ids() -> PackedInt32Array:
	return PackedInt32Array(_killed.keys())
