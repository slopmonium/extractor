class_name RaidRoster
extends Node
## Decides who has a player in the world: on the host, the raid's
## participants while it runs, except those who have extracted, left or (on
## maps without respawns) died, whose bodies go after a moment. Whoever
## joins mid-raid waits in the lobby for the next one. Ends the raid once
## nobody is left in it. Other machines receive the players through the
## PlayerSpawner, so this does nothing there.

@export var raid: Raid
@export var spawner: PlayerSpawner
## Seconds a dead player's view stays on their body before they are out.
@export var body_linger := 2.5

var _session: Session


func _ready() -> void:
	raid.started.connect(_on_raid_started)
	raid.player_extracted.connect(_on_player_extracted)
	raid.ended.connect(spawner.despawn_all)
	spawner.player_spawned.connect(_on_player_spawned)


## Follows the peers of session from now on.
func follow(session: Session) -> void:
	_session = session
	session.peer_left.connect(_on_peer_left)


func _is_host() -> bool:
	return _session != null and _session.is_authority()


func _on_raid_started() -> void:
	if _is_host():
		spawner.choose_entry()
		for peer_id in raid.participants():
			spawner.spawn_player(peer_id)


func _on_peer_left(peer_id: int) -> void:
	if _is_host():
		spawner.despawn(peer_id)
		_finish_if_empty()


func _on_player_spawned(player: Player, _is_local: bool) -> void:
	player.health.died.connect(_on_player_died.bind(player.peer_id))


## On maps without respawns, death is the end of the raid for that player.
func _on_player_died(peer_id: int) -> void:
	if not _is_host() or spawner.respawns or not raid.is_inside(peer_id):
		return
	raid.mark_killed(peer_id)
	await get_tree().create_timer(body_linger, false).timeout
	if raid.is_running():
		spawner.despawn(peer_id)
		_finish_if_empty()


func _on_player_extracted(peer_id: int) -> void:
	spawner.despawn(peer_id)
	_finish_if_empty()


func _finish_if_empty() -> void:
	if raid.is_running() and spawner.player_count() == 0:
		raid.finish()
