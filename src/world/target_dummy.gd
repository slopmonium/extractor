class_name TargetDummy
extends StaticBody3D
## Something to shoot: flashes when hit, drops when killed and stands back up
## after a while. The host decides when it stands up; HealthSync shows that
## everywhere.

@export var mesh: MeshInstance3D
@export var collision: CollisionShape3D
@export var health: Health
@export var base_color := Color(0.85, 0.35, 0.2)
@export var hit_color := Color(1.0, 1.0, 1.0)
@export var respawn_delay := 4.0

var _material := StandardMaterial3D.new()
var _flash := 0.0


func _ready() -> void:
	_material.albedo_color = base_color
	mesh.material_override = _material
	health.damaged.connect(func(_amount: float) -> void: _flash = 1.0)
	health.changed.connect(func(current: float, _maximum: float) -> void: _set_standing(current > 0.0))
	health.died.connect(_on_died)


func _process(delta: float) -> void:
	_flash = move_toward(_flash, 0.0, delta * 8.0)
	_material.albedo_color = base_color.lerp(hit_color, _flash)


func _on_died() -> void:
	if not is_multiplayer_authority():
		return
	await get_tree().create_timer(respawn_delay, false).timeout
	health.reset()


func _set_standing(standing: bool) -> void:
	visible = standing
	collision.set_deferred(&"disabled", not standing)
