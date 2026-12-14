class_name ExtractionZone
extends Area3D
## A place to leave the raid: a living player who stays inside for
## extract_time is done. Only tracks the players this machine controls;
## what extracting means is up to whoever listens. A closed zone is hidden
## and lets nobody out until it opens.

## How far along this machine's player is, from 0 to 1. 0 also on leaving.
signal progress_changed(fraction: float)
## A player of this machine stayed long enough.
signal completed(player: Player)

@export var extract_time := 5.0
## Size of the zone, in metres.
@export var radius := 2.5:
	set(value):
		radius = value
		if is_node_ready():
			_apply_radius()
## Whether players can extract here now.
@export var enabled := true:
	set(value):
		if value == enabled:
			return
		enabled = value
		if is_node_ready():
			_apply_enabled()

var _inside: Dictionary[Player, float] = {}

@onready var _shape: CollisionShape3D = $Shape
@onready var _mesh: MeshInstance3D = $Mesh


func _ready() -> void:
	add_to_group(&"extraction_zones")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_apply_radius()
	_apply_enabled()


func _physics_process(delta: float) -> void:
	for player in _inside.keys():
		if not is_instance_valid(player) or not player.is_inside_tree():
			_inside.erase(player)
			progress_changed.emit(0.0)
			continue
		var held := 0.0 if player.health.is_dead else _inside[player] + delta
		_inside[player] = held
		progress_changed.emit(minf(held / extract_time, 1.0))
		if held >= extract_time:
			_inside.erase(player)
			completed.emit(player)


func _apply_radius() -> void:
	# Own copies: the scene's shape and mesh are shared by every zone.
	var shape := _shape.shape.duplicate() as CylinderShape3D
	shape.radius = radius
	_shape.shape = shape
	var mesh := _mesh.mesh.duplicate() as CylinderMesh
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	_mesh.mesh = mesh


func _apply_enabled() -> void:
	_mesh.visible = enabled
	if enabled:
		# Whoever already stands here starts now.
		for body in get_overlapping_bodies():
			_on_body_entered(body)
	else:
		for player in _inside.keys():
			_inside.erase(player)
			progress_changed.emit(0.0)


func _on_body_entered(body: Node3D) -> void:
	var player := body as Player
	if enabled and player != null and player.is_multiplayer_authority() and not _inside.has(player):
		_inside[player] = 0.0


func _on_body_exited(body: Node3D) -> void:
	var player := body as Player
	if player != null and _inside.erase(player):
		progress_changed.emit(0.0)
