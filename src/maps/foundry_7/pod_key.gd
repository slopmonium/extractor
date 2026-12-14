class_name PodKey
extends Node3D
## The escape pod's key: one player carries it, and drops it where they die.
## Each raid it lies at one of its spots, picked by the host. The host
## decides who has it and tells everyone; the carrier's machine reports
## where it fell, since only it knows for sure.

## Who has it, where it lies or whether it is used up changed.
signal changed

## Each Node3D child is a place the key can start a raid at.
@export var spots: Node3D
## Players look at this to take it; it moves with the key.
@export var pickup: Interactable
## Shown while the key lies somewhere.
@export var model: Node3D
## Drops lower than this (fell out of the world) go back to a spot.
@export var lowest_drop := -5.0

## The peer carrying it; 0 when nobody does.
var holder := 0
## Used up (in the pod) for the rest of the raid.
var consumed := false

var _raid: Raid
var _map: GameMap
var _carrier: Player
# This machine's player that last asked to take the key.
var _taker: Player
var _was_running := false


func attach(raid: Raid, map: GameMap) -> void:
	_raid = raid
	_map = map
	raid.started.connect(_on_raid_started)
	raid.state_changed.connect(_show)


func _ready() -> void:
	pickup.used.connect(_on_pickup_used)
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	_show()


func is_carried_here() -> bool:
	return holder != 0 and holder == multiplayer.get_unique_id()


## Host only: the key goes into the pod, on every machine.
func consume() -> void:
	_set_state.rpc(0, global_position, true)


func _on_pickup_used(player: Player) -> void:
	_taker = player
	_request_pickup.rpc_id(1)


func _on_raid_started() -> void:
	_set_state.rpc(0, _random_spot(), false)


func _on_peer_connected(peer_id: int) -> void:
	if is_multiplayer_authority():
		_set_state.rpc_id(peer_id, holder, global_position, consumed)


func _on_peer_disconnected(peer_id: int) -> void:
	if is_multiplayer_authority() and holder == peer_id:
		_set_state.rpc(0, _random_spot(), false)


@rpc("any_peer", "call_local", "reliable")
func _request_pickup() -> void:
	if is_multiplayer_authority() and _raid.is_running() and holder == 0 and not consumed:
		_set_state.rpc(multiplayer.get_remote_sender_id(), global_position, false)


@rpc("any_peer", "call_local", "reliable")
func _request_drop(at: Vector3) -> void:
	if is_multiplayer_authority() and holder == multiplayer.get_remote_sender_id():
		_set_state.rpc(0, _landing_point(at), false)


@rpc("authority", "call_local", "reliable")
func _set_state(new_holder: int, at: Vector3, used_up: bool) -> void:
	var was_carried_here := is_carried_here()
	var dropped := holder != 0 and new_holder == 0 and not used_up
	holder = new_holder
	consumed = used_up
	global_position = at
	_follow_carrier()
	_show()
	changed.emit()
	if is_carried_here() and not was_carried_here:
		_map.announce("You have the pod key")
	elif dropped:
		_map.announce("The pod key was dropped")


## On the carrier's machine: watch its player, to drop the key where it dies
## or leaves the raid.
func _follow_carrier() -> void:
	if _carrier != null and is_instance_valid(_carrier):
		_carrier.health.died.disconnect(_drop_from_carrier)
		_carrier.tree_exiting.disconnect(_drop_from_carrier)
	_carrier = null
	if is_carried_here() and is_instance_valid(_taker) and _taker.is_inside_tree():
		_carrier = _taker
		_carrier.health.died.connect(_drop_from_carrier)
		_carrier.tree_exiting.connect(_drop_from_carrier)


func _drop_from_carrier() -> void:
	if _carrier != null and is_carried_here() and _raid.is_running():
		_request_drop.rpc_id(1, _carrier.global_position)


func _show() -> void:
	var lying := _raid != null and _raid.is_running() and holder == 0 and not consumed
	model.visible = lying
	pickup.usable = lying
	if _raid != null and _was_running and not _raid.is_running():
		holder = 0  # The raid is over: nobody keeps it.
		_follow_carrier()
	_was_running = _raid != null and _raid.is_running()


func _random_spot() -> Vector3:
	var points := spots.get_children().filter(func(node: Node) -> bool: return node is Node3D)
	return (points.pick_random() as Node3D).global_position


## Where a key dropped at "at" comes to rest: on the floor below it.
func _landing_point(at: Vector3) -> Vector3:
	if at.y < lowest_drop:
		return _random_spot()
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.5, at + Vector3.DOWN * 50.0, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.position + Vector3.UP * 0.05 if not hit.is_empty() else _random_spot()
