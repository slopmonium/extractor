class_name ImpactSpawner
extends Node3D
## Leaves a small mark where a player's shots land, on every machine, and
## removes the oldest marks beyond a limit. Purely visual.

@export var shots: ShotRelay
@export var max_marks := 32
@export var mark_size := 0.06
@export var color := Color(0.1, 0.1, 0.1)

var _mesh: BoxMesh
var _marks: Array[Node3D] = []


func _ready() -> void:
	# Marks stay where they land when the player moves.
	top_level = true
	global_transform = Transform3D.IDENTITY
	_mesh = BoxMesh.new()
	_mesh.size = Vector3(mark_size, mark_size, mark_size * 0.2)
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mesh.material = material
	shots.shown.connect(_on_fired)


func _on_fired(_origin: Vector3, end: Vector3, normal: Vector3, hit: bool) -> void:
	if not hit:
		return
	var mark := MeshInstance3D.new()
	mark.mesh = _mesh
	mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mark)
	var up := Vector3.UP if absf(normal.dot(Vector3.UP)) < 0.99 else Vector3.FORWARD
	mark.global_transform = Transform3D(Basis.looking_at(-normal, up), end + normal * 0.005)
	_marks.append(mark)
	if _marks.size() > max_marks:
		_marks.pop_front().queue_free()
