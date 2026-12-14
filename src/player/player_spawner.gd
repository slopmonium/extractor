class_name PlayerSpawner
extends MultiplayerSpawner
## Creates players on every machine and, where the map allows it, respawns
## them after they die.
##
## The host decides who has a player (spawn_player and despawn) and where a
## raid's party enters the map (choose_entry), and MultiplayerSpawner repeats
## that on the other machines, late joiners included. Each player is owned by
## its peer, which alone respawns it, at the same entry.

signal player_spawned(player: Player, is_local: bool)

@export var player_scene: PackedScene
## Where players appear: the map's, set once the map is loaded.
@export var spawn_layout: SpawnLayout
@export var respawn_delay := 3.0
## Whether the dead come back; set from the map.
var respawns := true

var _players: Dictionary[int, Player] = {}
var _next_spawn := 0
var _entry := 0


func _ready() -> void:
	spawn_function = _create_player


## Host only: picks where the next players enter the map, e.g. for a new raid.
func choose_entry() -> void:
	_entry = randi() % spawn_layout.entry_count()
	_next_spawn = 0


## Host only: gives peer_id a player, on every machine.
func spawn_player(peer_id: int) -> void:
	if not _players.has(peer_id):
		spawn([peer_id, _entry, _next_spawn])
		_next_spawn += 1


## Host only: removes the player of peer_id, on every machine.
func despawn(peer_id: int) -> void:
	var player: Player = _players.get(peer_id)
	if player != null:
		_remove(player)


## Removes every player: on the host, on every machine; elsewhere, on this
## machine only (e.g. when leaving a session).
func despawn_all() -> void:
	for player in _players.values():
		_remove(player)


func player_count() -> int:
	return _players.size()


func _create_player(data: Array) -> Node:
	var peer_id: int = data[0]
	var player: Player = player_scene.instantiate()
	player.name = "Player%d" % peer_id
	player.peer_id = peer_id
	player.set_multiplayer_authority(peer_id)
	player.ready.connect(_on_player_ready.bind(player, data[1], data[2]), CONNECT_ONE_SHOT)
	player.tree_exited.connect(_forget.bind(player))
	_players[peer_id] = player
	return player


func _on_player_ready(player: Player, entry: int, spawn_index: int) -> void:
	var is_local := player.peer_id == multiplayer.get_unique_id()
	if is_local:
		player.make_local()
	player.health.died.connect(_on_player_died.bind(player, entry))
	player.respawn(spawn_layout.point(entry, spawn_index))
	player_spawned.emit(player, is_local)


func _on_player_died(player: Player, entry: int) -> void:
	if not player.is_multiplayer_authority() or not respawns:
		return  # Its owner respawns it; the copies follow.
	await get_tree().create_timer(respawn_delay, false).timeout
	if is_instance_valid(player) and player.is_inside_tree():
		player.respawn(spawn_layout.point(entry, _next_spawn))
		_next_spawn += 1


func _remove(player: Player) -> void:
	_forget(player)
	player.get_parent().remove_child(player)
	player.queue_free()


func _forget(player: Player) -> void:
	if _players.get(player.peer_id) == player:
		_players.erase(player.peer_id)
