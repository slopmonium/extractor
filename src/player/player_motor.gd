class_name PlayerMotor
extends Node
## Moves a CharacterBody3D from input frames: walking, sprinting, crouching,
## jumping and gravity. Knows nothing about where the frames come from.

@export var body: CharacterBody3D
## The body's capsule. Its shape must be local to the scene, since crouching
## resizes it.
@export var collision: CollisionShape3D
@export var head: Node3D

@export_group("Speed")
@export var walk_speed := 5.0
@export var sprint_speed := 8.0
@export var crouch_speed := 2.5
@export var ground_acceleration := 50.0
@export var air_acceleration := 10.0
@export var jump_velocity := 5.0

@export_group("Height")
@export var stand_height := 1.8
@export var crouch_height := 1.1
## Distance from the top of the capsule down to the eyes.
@export var eye_offset := 0.15
## How fast crouching changes the height, in metres per second.
@export var crouch_rate := 6.0

var is_crouching := false
## The body's current height, between crouch_height and stand_height.
var height: float:
	get:
		return _height

var _height := 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)


func _ready() -> void:
	_set_height(stand_height)


func step(frame: PlayerInputFrame, delta: float) -> void:
	_update_crouch(frame.crouch, delta)

	var wish := Basis(Vector3.UP, frame.yaw) * Vector3(frame.move.x, 0.0, -frame.move.y)
	var target := wish.limit_length(1.0) * _speed_for(frame)
	var acceleration := ground_acceleration if body.is_on_floor() else air_acceleration
	var horizontal := Vector3(body.velocity.x, 0.0, body.velocity.z).move_toward(target, acceleration * delta)

	var vertical := body.velocity.y
	if body.is_on_floor():
		if frame.jump and not is_crouching:
			vertical = jump_velocity
	else:
		vertical -= _gravity * delta

	body.velocity = Vector3(horizontal.x, vertical, horizontal.z)
	body.move_and_slide()


## Stops all movement, e.g. on respawn.
func reset() -> void:
	body.velocity = Vector3.ZERO
	is_crouching = false
	_set_height(stand_height)


func _speed_for(frame: PlayerInputFrame) -> float:
	if is_crouching:
		return crouch_speed
	if frame.sprint and frame.move.y > 0.0:
		return sprint_speed
	return walk_speed


func _update_crouch(wants_crouch: bool, delta: float) -> void:
	var crouch := wants_crouch or (is_crouching and not _has_headroom())
	is_crouching = crouch
	var target := crouch_height if is_crouching else stand_height
	if not is_equal_approx(_height, target):
		_set_height(move_toward(_height, target, crouch_rate * delta))


func _has_headroom() -> bool:
	var rise := stand_height - _height
	return not body.test_move(body.global_transform, Vector3.UP * rise)


## Shows a height decided elsewhere, e.g. by a remote player's owner.
func show_height(value: float) -> void:
	if not is_equal_approx(_height, value):
		_set_height(value)


func _set_height(value: float) -> void:
	_height = value
	var capsule := collision.shape as CapsuleShape3D
	capsule.height = value
	collision.position.y = value * 0.5
	head.position.y = value - eye_offset
