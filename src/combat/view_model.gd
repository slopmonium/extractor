class_name ViewModel
extends Node3D
## The first-person gun: kicks back when the weapon fires, flashes at the
## muzzle and dips while reloading. Purely visual.

@export var weapon: HitscanWeapon
@export var muzzle_flash: Node3D
## Hidden while the weapon has no gun in hand.
@export var gun: Node3D
@export var kick_distance := 0.06
@export var kick_angle := deg_to_rad(4.0)
## How fast the kick settles, per second.
@export var recovery := 14.0
@export var flash_time := 0.05

var _rest: Transform3D
var _kick := 0.0
var _reload_dip := 0.0
var _flash_left := 0.0


func _ready() -> void:
	_rest = transform
	muzzle_flash.visible = false
	weapon.fired.connect(_on_fired)
	weapon.reload_started.connect(func(_duration: float) -> void: _reload_dip = 1.0)
	weapon.reload_finished.connect(func() -> void: _reload_dip = 0.0)
	weapon.armed_changed.connect(func(armed: bool) -> void: gun.visible = armed)


func _process(delta: float) -> void:
	_kick = move_toward(_kick, 0.0, recovery * delta * maxf(_kick, 0.2))
	_flash_left -= delta
	muzzle_flash.visible = _flash_left > 0.0
	var dip := Vector3(0.0, -0.12, 0.05) * _reload_dip
	var offset := Transform3D(Basis(Vector3.RIGHT, _kick * kick_angle), Vector3(0.0, 0.0, _kick * kick_distance) + dip)
	transform = _rest * offset


func _on_fired(_origin: Vector3, _end: Vector3, _normal: Vector3, _hit: bool) -> void:
	_kick = 1.0
	_flash_left = flash_time
