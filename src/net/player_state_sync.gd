class_name PlayerStateSync
extends Node
## Keeps the other machines' copies of a player where its owner says it is.
##
## On the owner, publishes the player's state every physics tick; a
## MultiplayerSynchronizer sends `state` to the other machines. There, the
## copy plays the received states back slightly in the past, interpolating
## between them, so remote players move smoothly despite network jitter.

@export var player: Player
## How far behind its owner a remote player is shown. Longer hides more
## jitter and packet loss, at the cost of delay.
@export var playback_delay := 0.1

## [sent_at, position, yaw, pitch, height, spawn_count], replicated.
var state: Array = []:
	set(value):
		state = value
		if not is_multiplayer_authority() and value.size() == 6:
			_buffer.push(value[0], value)

var _buffer := SnapshotBuffer.new()
var _shown_spawn := -1


func _physics_process(_delta: float) -> void:
	if is_multiplayer_authority():
		_publish()
	else:
		_play_back()


func _publish() -> void:
	var view := player.input_source.view_angles()
	state = [
		Time.get_ticks_usec() / 1_000_000.0,
		player.global_position,
		view.x,
		view.y,
		player.motor.height,
		player.spawn_count,
	]


func _play_back() -> void:
	var pair := _buffer.sample(playback_delay)
	if pair.is_empty():
		return
	var from: Array = pair[0]
	var to: Array = pair[1]
	var weight: float = pair[2]
	if from[5] != to[5]:
		from = to  # The owner respawned in between: jump, don't glide.
	var teleported: bool = to[5] != _shown_spawn
	_shown_spawn = to[5]
	player.show_remote_state(
		(from[1] as Vector3).lerp(to[1], weight),
		Vector2(lerp_angle(from[2], to[2], weight), lerpf(from[3], to[3], weight)),
		lerpf(from[4], to[4], weight),
		teleported,
	)
