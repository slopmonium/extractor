class_name HitscanWeapon
extends Node
## A magazine-fed hitscan gun. Driven by input frames; fires a ray from the
## aim node along its -Z axis and damages the Health of whatever it hits.
## Presentation (view model, impacts, HUD) listens to its signals.

## A shot was fired. hit is false when nothing was in range.
signal fired(origin: Vector3, end: Vector3, normal: Vector3, hit: bool)
## A shot damaged something with Health.
signal hit_confirmed(killed: bool)
signal ammo_changed(in_magazine: int, magazine_size: int)
signal reload_started(duration: float)
signal reload_finished
## A gun was put in hand, or the hand emptied.
signal armed_changed(armed: bool)

## Shots start here and travel along its -Z axis: the head, as simulated
## on physics ticks (not the camera, which is presentation only).
@export var aim: Node3D
## Excluded from the shot, so it can't hit itself.
@export var shooter: CollisionObject3D
@export var damage := 25.0
## Shots per second while the trigger is held.
@export var fire_rate := 9.0
@export var max_range := 250.0
@export var magazine_size := 30
@export var reload_time := 1.6
@export_flags_3d_physics var hit_mask := 0b111

var ammo := 0
## False with no gun in hand: the trigger does nothing.
var armed := true
## The magazine in hand: none without a gun.
var held_magazine: int:
	get:
		return magazine_size if armed else 0
var is_reloading: bool:
	get:
		return _reload_left > 0.0

var _cooldown := 0.0
var _reload_left := 0.0


func _ready() -> void:
	reset()


## Advances timers and acts on the frame. Call from _physics_process.
func tick(frame: PlayerInputFrame, delta: float) -> void:
	if not armed:
		return
	_cooldown = maxf(_cooldown - delta, 0.0)
	if is_reloading:
		_reload_left -= delta
		if _reload_left <= 0.0:
			_finish_reload()
		return
	if frame.reload and ammo < magazine_size:
		_start_reload()
	elif frame.fire and _cooldown <= 0.0:
		if ammo > 0:
			_shoot()
		else:
			_start_reload()


## Takes these numbers for a gun put in hand, with a full magazine.
func load_gun(new_damage: float, new_fire_rate: float, new_magazine_size: int, new_reload_time: float) -> void:
	damage = new_damage
	fire_rate = new_fire_rate
	magazine_size = new_magazine_size
	reload_time = new_reload_time
	_set_armed(true)
	reset()


## Empties the hand.
func unload() -> void:
	_set_armed(false)
	reset()


## Full magazine, nothing in progress (e.g. on respawn).
func reset() -> void:
	ammo = held_magazine
	_cooldown = 0.0
	_reload_left = 0.0
	ammo_changed.emit(ammo, held_magazine)


func _shoot() -> void:
	ammo -= 1
	_cooldown = 1.0 / fire_rate
	ammo_changed.emit(ammo, magazine_size)

	var origin := aim.global_position
	var end := origin - aim.global_basis.z * max_range
	var query := PhysicsRayQueryParameters3D.create(origin, end, hit_mask)
	if shooter != null:
		query.exclude = [shooter.get_rid()]
	var result := aim.get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		fired.emit(origin, end, Vector3.ZERO, false)
		return

	fired.emit(origin, result.position, result.normal, true)
	var target_health := Health.find_on(result.collider)
	if target_health != null and not target_health.is_dead:
		hit_confirmed.emit(target_health.take_damage(damage))


func _set_armed(value: bool) -> void:
	if armed != value:
		armed = value
		armed_changed.emit(value)


func _start_reload() -> void:
	if ammo >= magazine_size:
		return
	_reload_left = reload_time
	reload_started.emit(reload_time)


func _finish_reload() -> void:
	_reload_left = 0.0
	ammo = magazine_size
	ammo_changed.emit(ammo, magazine_size)
	reload_finished.emit()
