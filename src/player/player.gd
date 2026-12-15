class_name Player
extends CharacterBody3D
## A player body. It holds no rules of its own: on the machine of the peer
## that owns it, every physics tick it takes one frame from its input source
## and hands it to the meds, the motor and the weapon. On other machines it
## is a copy that only shows what the owner reports (see PlayerStateSync).
## Spawning, respawning and who controls it are decided elsewhere.

## Render layer of the player's own body, hidden from its own camera.
const OWN_BODY_LAYER := 1 << 19

## The peer that owns and controls this player.
var peer_id := 1
## How many times the player has (re)spawned; tells copies to jump, not glide.
var spawn_count := 0

var input_source: PlayerInputSource

var _collision_layer := 0

@onready var motor: PlayerMotor = $Motor
@onready var look: PlayerLook = $Look
@onready var health: Health = $Health
@onready var weapon: HitscanWeapon = $Weapon
@onready var interactor: Interactor = $Interactor
@onready var inventory: Inventory = $Inventory
@onready var armor: BodyArmor = $Armor
@onready var meds: MedUser = $Meds
@onready var camera: FirstPersonCamera = $Head/Camera3D
@onready var view_model: Node3D = $Head/Camera3D/ViewModel
@onready var _third_person: Array[GeometryInstance3D] = [$BodyMesh, $Head/WorldGun]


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
	for geometry in _third_person:
		geometry.layers = OWN_BODY_LAYER
	camera.cull_mask &= ~OWN_BODY_LAYER


## Puts the player at a spawn point, alive and at rest.
func respawn(at: Transform3D) -> void:
	spawn_count += 1
	global_position = at.origin
	input_source.set_view(at.basis.get_euler().y, 0.0)
	look.apply(input_source.view_angles())
	motor.reset()
	weapon.reset()
	interactor.clear()
	meds.cancel()
	health.reset()
	# A teleport: don't smooth the jump from the old position.
	reset_physics_interpolation()


## On copies of a remote player: shows the state its owner reported.
func show_remote_state(at: Vector3, view: Vector2, height: float, teleported: bool) -> void:
	global_position = at
	look.apply(view)
	motor.show_height(height)
	if teleported:
		reset_physics_interpolation()


func _ready() -> void:
	_collision_layer = collision_layer
	view_model.visible = false
	health.changed.connect(_on_health_changed)
	if input_source == null:
		set_input_source(PlayerInputSource.new())


func _process(_delta: float) -> void:
	if camera.current:
		camera.show_view(input_source.view_angles())


func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority():
		return  # A copy: PlayerStateSync moves it.
	var frame := input_source.sample()
	if health.is_dead:
		# The dead can look around, nothing more.
		frame = PlayerInputFrame.new()
		frame.yaw = input_source.view_angles().x
		frame.pitch = input_source.view_angles().y
	meds.tick(frame, delta)
	look.apply(Vector2(frame.yaw, frame.pitch))
	motor.step(frame, delta)
	weapon.tick(frame, delta)
	if health.is_dead:
		interactor.clear()
	else:
		interactor.tick(frame)


func _on_health_changed(current: float, _maximum: float) -> void:
	# The dead are invisible and others pass through them; their own body
	# still stands on the world.
	var alive := current > 0.0
	for geometry in _third_person:
		geometry.visible = alive
	collision_layer = _collision_layer if alive else 0
