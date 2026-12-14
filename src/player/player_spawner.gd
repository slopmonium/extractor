class_name PlayerSpawner
extends Node
## Creates a player for each peer, places it at a spawn point and brings it
## back after it dies.

signal player_spawned(player: Player, is_local: bool)

@export var player_scene: PackedScene
## Players are added here.
@export var players_root: Node3D
## Each Node3D child is a spawn point; its position and yaw are used.
@export var spawn_points: Node3D
@export var respawn_delay := 3.0

var _players: Dictionary[int, Player] = {}
var _next_spawn := 0


## Spawns the player of peer_id. The local one reads this machine's input.
func spawn(peer_id: int, is_local: bool) -> Player:
	if _players.has(peer_id):
		return _players[peer_id]
	var player: Player = player_scene.instantiate()
	player.name = "Player%d" % peer_id
	player.peer_id = peer_id
	player.set_input_source(LocalInputSource.new() if is_local else PlayerInputSource.new())
	players_root.add_child(player)
	if is_local:
		player.make_local()
	player.health.died.connect(_on_player_died.bind(player))
	player.respawn(_next_spawn_point())
	_players[peer_id] = player
	player_spawned.emit(player, is_local)
	return player


func despawn(peer_id: int) -> void:
	var player: Player = _players.get(peer_id)
	if player != null:
		_players.erase(peer_id)
		player.get_parent().remove_child(player)
		player.queue_free()


func despawn_all() -> void:
	for peer_id in _players.keys():
		despawn(peer_id)


func _on_player_died(player: Player) -> void:
	await get_tree().create_timer(respawn_delay, false).timeout
	if is_instance_valid(player):
		player.respawn(_next_spawn_point())


func _next_spawn_point() -> Transform3D:
	var points := spawn_points.get_children().filter(func(node: Node) -> bool: return node is Node3D)
	if points.is_empty():
		return Transform3D.IDENTITY
	var point: Node3D = points[_next_spawn % points.size()]
	_next_spawn += 1
	return point.global_transform
