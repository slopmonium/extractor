@tool
class_name DamagePad
extends Area3D
## A marked patch of floor that hurts whoever stands on it, a little at a
## time, e.g. to try armor and meds on the test range. Each machine hurts
## only the hit points it owns, so every player is hurt once, by their own
## machine, and their armor takes its share there. Builds its own marking
## and the area it watches.

## Physics layer 2, players.
const PLAYERS := 1 << 1

@export var damage_per_second := 10.0
## Seconds between hurts.
@export var interval := 0.5
@export var size := Vector2(3.0, 3.0):
	set(value):
		size = value
		_rebuild()
## How high above the floor still counts as standing on it.
@export var reach := 1.0
@export var color := Color(0.78, 0.22, 0.16):
	set(value):
		color = value
		_rebuild()

var _left := 0.0
var _marking: MeshInstance3D
var _shape: CollisionShape3D


func _ready() -> void:
	collision_layer = 0
	collision_mask = PLAYERS
	monitorable = false
	_rebuild()
	set_physics_process(not Engine.is_editor_hint())


func _physics_process(delta: float) -> void:
	_left -= delta
	if _left > 0.0:
		return
	_left += interval
	for body in get_overlapping_bodies():
		var health := Health.find_on(body)
		if health != null and health.is_multiplayer_authority():
			health.take_damage(damage_per_second * interval)


func _rebuild() -> void:
	if not is_node_ready():
		return
	if _marking == null:
		_marking = MeshInstance3D.new()
		_shape = CollisionShape3D.new()
		# Internal children: generated, never saved into the scene.
		add_child(_marking, false, Node.INTERNAL_MODE_FRONT)
		add_child(_shape, false, Node.INTERNAL_MODE_FRONT)
	var mesh := BoxMesh.new()
	mesh.size = Vector3(size.x, 0.04, size.y)
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 0.4
	mesh.material = material
	_marking.mesh = mesh
	_marking.position.y = 0.02
	var box := BoxShape3D.new()
	box.size = Vector3(size.x, reach, size.y)
	_shape.shape = box
	_shape.position.y = reach * 0.5
