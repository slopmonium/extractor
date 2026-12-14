@tool
class_name GreyboxBlock
extends StaticBody3D
## A box for blocking out levels. Set its size and colour; it builds its own
## mesh and, unless it isn't solid, its collision shape, in the editor too.

const SHADER := preload("res://src/world/greybox.gdshader")

@export var size := Vector3(2.0, 2.0, 2.0):
	set(value):
		size = value
		_rebuild()
@export var color := Color(0.55, 0.57, 0.6):
	set(value):
		color = value
		_rebuild()
## Off for things players and shots pass through: floor markings, small
## props they would otherwise snag on.
@export var solid := true:
	set(value):
		solid = value
		_rebuild()

# One material per colour, shared by every block.
static var _materials: Dictionary[Color, ShaderMaterial] = {}

var _mesh_instance: MeshInstance3D
var _collision: CollisionShape3D


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if not is_node_ready():
		return
	if _mesh_instance == null:
		_mesh_instance = MeshInstance3D.new()
		_collision = CollisionShape3D.new()
		# Internal children: generated, never saved into the scene.
		add_child(_mesh_instance, false, Node.INTERNAL_MODE_FRONT)
		add_child(_collision, false, Node.INTERNAL_MODE_FRONT)
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _material_for(color)
	_mesh_instance.mesh = mesh
	var shape := BoxShape3D.new()
	shape.size = size
	_collision.shape = shape
	_collision.disabled = not solid


static func _material_for(block_color: Color) -> ShaderMaterial:
	if not _materials.has(block_color):
		var material := ShaderMaterial.new()
		material.shader = SHADER
		material.set_shader_parameter(&"albedo", block_color)
		_materials[block_color] = material
	return _materials[block_color]
