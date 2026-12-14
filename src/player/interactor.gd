class_name Interactor
extends Node
## Lets a player use Interactables. The one it looks at, within reach and in
## plain sight, is in focus; pressing interact uses it. Driven by input
## frames, on the machine that owns the player only.

## What is in focus changed; null when nothing is.
signal focus_changed(interactable: Interactable)

## Looks along this node's -Z axis: the head.
@export var aim: Node3D
## Who uses things, and is excluded from the look.
@export var player: Player
@export var reach := 2.5
## What blocks the look (the world) and what can be used.
@export_flags_3d_physics var mask := 1 | Interactable.LAYER

var focus: Interactable

var _was_pressed := true


## Updates the focus and acts on the frame. Call from _physics_process.
func tick(frame: PlayerInputFrame) -> void:
	_set_focus(_look())
	# Only a fresh press counts, so holding the key doesn't use things in turn.
	if frame.interact and not _was_pressed and focus != null:
		focus.use(player)
	_was_pressed = frame.interact


## Nothing in focus, e.g. while dead.
func clear() -> void:
	_set_focus(null)
	_was_pressed = true


func _look() -> Interactable:
	var origin := aim.global_position
	var query := PhysicsRayQueryParameters3D.create(origin, origin - aim.global_basis.z * reach, mask)
	query.collide_with_areas = true
	query.exclude = [player.get_rid()]
	var result := aim.get_world_3d().direct_space_state.intersect_ray(query)
	var found := result.get("collider") as Interactable
	return found if found != null and found.is_focusable() else null


func _set_focus(interactable: Interactable) -> void:
	if interactable == focus:
		return
	if focus != null and is_instance_valid(focus):
		focus.changed.disconnect(_on_focus_changed)
	focus = interactable
	if focus != null:
		focus.changed.connect(_on_focus_changed)
	focus_changed.emit(focus)


func _on_focus_changed() -> void:
	if focus.is_focusable():
		focus_changed.emit(focus)
	else:
		_set_focus(null)
