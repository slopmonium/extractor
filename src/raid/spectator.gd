class_name Spectator
extends Camera3D
## The view of a player who is out of the raid but whose party is still in
## it: follows a living raider from over their shoulder, or shows the
## fallback view when nobody is left. Picks the next raider when asked, or
## when the one watched dies or leaves.

## Whom it watches changed; 0 when nobody.
signal target_changed(peer_id: int)

## Where the players are.
@export var players: Node
## Behind and above the watched player's head.
@export var distance := 2.6
@export var height := 0.45
## What blocks the camera (the world).
@export_flags_3d_physics var mask := 1

## Shown when nobody is left to watch, e.g. the map's overview.
var fallback: Camera3D

var _target: Player
var _watching := false


func _ready() -> void:
	set_process(false)


func start() -> void:
	_watching = true
	set_process(true)
	_pick(0)
	make_current()


func stop() -> void:
	_watching = false
	set_process(false)
	_set_target(null)
	clear_current(false)


func is_watching() -> bool:
	return _watching


## How many raiders could be watched.
func target_count() -> int:
	return _candidates().size()


## The raider after the one watched.
func next() -> void:
	_pick(_target.peer_id if _is_valid(_target) else 0)


func _process(_delta: float) -> void:
	if not _is_valid(_target):
		_pick(0)
	if _target == null:
		if fallback != null:
			global_transform = fallback.global_transform
			fov = fallback.fov
		return
	var head: Node3D = _target.get_node("Head")
	var view := head.get_global_transform_interpolated()
	var forward := -view.basis.z
	var eye := view.origin
	var wanted := eye - forward * distance + Vector3.UP * height
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye, wanted, mask))
	if not hit.is_empty():
		wanted = hit.position + (eye - wanted).normalized() * 0.2
	global_position = wanted
	look_at(eye + forward * 4.0)


## The first living raider after peer_id (by id, wrapping round).
func _pick(after: int) -> void:
	var candidates := _candidates()
	var chosen: Player = null
	for player in candidates:
		if player.peer_id > after:
			chosen = player
			break
	if chosen == null and not candidates.is_empty():
		chosen = candidates[0]
	_set_target(chosen)


func _candidates() -> Array[Player]:
	var out: Array[Player] = []
	if players == null:
		return out
	for node in players.get_children():
		var player := node as Player
		if _is_valid(player):
			out.append(player)
	out.sort_custom(func(a: Player, b: Player) -> bool: return a.peer_id < b.peer_id)
	return out


func _is_valid(player: Player) -> bool:
	return player != null and is_instance_valid(player) and player.is_inside_tree() \
			and not player.is_queued_for_deletion() and not player.health.is_dead \
			and player.peer_id != multiplayer.get_unique_id()


func _set_target(player: Player) -> void:
	if player == _target:
		return
	_target = player
	target_changed.emit(player.peer_id if player != null else 0)
