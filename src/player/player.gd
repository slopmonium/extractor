class_name Player
extends CharacterBody3D
## A player body. It holds no rules of its own: every physics tick it takes
## one frame from its input source and hands it to the motor and the weapon.
## Spawning, respawning and who controls it are decided elsewhere.

## Render layer of the player's own body, hidden from its own camera.
const OWN_BODY_LAYER := 1 << 19

## The peer that controls this player.
var peer_id := 1

var input_source: PlayerInputSource

@onready var motor: PlayerMotor = $Motor
@onready var look: PlayerLook = $Look
@onready var health: Health = $Health
@onready var weapon: HitscanWeapon = $Weapon
@onready var camera: FirstPersonCamera = $Head/Camera3D
@onready var view_model: Node3D = $Head/Camera3D/ViewModel
@onready var body_mesh: GeometryInstance3D = $BodyMesh


## Sets where this player's intent comes from, keeping the current view
## direction. The source becomes a child; the previous one is freed.
func set_input_source(source: PlayerInputSource) -> void:
	if input_source != null:
		var view := input_source.view_angles()
		source.set_view(view.x, view.y)
		input_source.queue_free()
	input_source = source
	add_child(source)


## Makes this the player seen through this machine's screen.
func make_local() -> void:
	camera.current = true
	view_model.visible = true
	body_mesh.layers = OWN_BODY_LAYER
	camera.cull_mask &= ~OWN_BODY_LAYER


## Puts the player at a spawn point, alive and at rest.
func respawn(at: Transform3D) -> void:
	global_position = at.origin
	input_source.set_view(at.basis.get_euler().y, 0.0)
	look.apply(input_source.view_angles())
	motor.reset()
	weapon.reset()
	health.reset()
	# A teleport: don't smooth the jump from the old position.
	reset_physics_interpolation()


func _ready() -> void:
	view_model.visible = false
	if input_source == null:
		set_input_source(PlayerInputSource.new())


func _process(_delta: float) -> void:
	if camera.current:
		camera.show_view(input_source.view_angles())


func _physics_process(delta: float) -> void:
	var frame := input_source.sample()
	if health.is_dead:
		# The dead can look around, nothing more.
		frame = PlayerInputFrame.new()
		frame.yaw = input_source.view_angles().x
		frame.pitch = input_source.view_angles().y
	look.apply(Vector2(frame.yaw, frame.pitch))
	motor.step(frame, delta)
	weapon.tick(frame, delta)
