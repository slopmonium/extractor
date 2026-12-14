class_name RaidRoster
extends Node
## Decides who has a player in the world: on the host, every connected peer
## while a raid runs, except those who have extracted. Ends the raid once
## nobody is left in it. Other machines receive the players through the
## PlayerSpawner, so this does nothing there.

@export var raid: Raid
@export var spawner: PlayerSpawner

var _session: Session


func _ready() -> void:
	raid.started.connect(_on_raid_started)
	raid.player_extracted.connect(_on_player_extracted)
	raid.ended.connect(spawner.despawn_all)


## Follows the peers of session from now on.
func follow(session: Session) -> void:
	_session = session
	session.peer_joined.connect(_on_peer_joined)
	session.peer_left.connect(_on_peer_left)


func _is_host() -> bool:
	return _session != null and _session.is_authority()


func _on_raid_started() -> void:
	if _is_host():
		for peer_id in _session.peer_ids():
			spawner.spawn_player(peer_id)


func _on_peer_joined(peer_id: int) -> void:
	if _is_host() and raid.is_running() and not raid.has_extracted(peer_id):
		spawner.spawn_player(peer_id)


func _on_peer_left(peer_id: int) -> void:
	if _is_host():
		spawner.despawn(peer_id)
		_finish_if_empty()


func _on_player_extracted(peer_id: int) -> void:
	spawner.despawn(peer_id)
	_finish_if_empty()


func _finish_if_empty() -> void:
	if raid.is_running() and spawner.player_count() == 0:
		raid.finish()
