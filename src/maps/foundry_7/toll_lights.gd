class_name TollLights
extends Node
## What the Toll looks like: the foundry's lights, and its ambient light,
## gutter out and come back while the Lantern's light flares.

@export var toll: Toll
## Every Light3D under this node dims.
@export var dimmed: Node
## Flares while the others are dim, e.g. the furnace.
@export var flare: Light3D
## Its ambient light dims too. Optional.
@export var environment: WorldEnvironment
@export var duration := 2.5

var _energies: Dictionary[Light3D, float] = {}
var _ambient := 0.0


func _ready() -> void:
	for light: Light3D in dimmed.find_children("*", "Light3D"):
		_energies[light] = light.light_energy
	if flare != null:
		_energies[flare] = flare.light_energy
	if environment != null:
		_ambient = environment.environment.ambient_light_energy
	toll.rang.connect(_on_rang)


func _on_rang(_index: int) -> void:
	var tween := create_tween().set_parallel()
	for light in _energies:
		var normal := _energies[light]
		var peak := normal * (4.0 if light == flare else 0.08)
		light.light_energy = peak
		tween.tween_property(light, ^"light_energy", normal, duration) \
				.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	if environment != null:
		var env := environment.environment
		env.ambient_light_energy = _ambient * 0.15
		tween.tween_property(env, ^"ambient_light_energy", _ambient, duration) \
				.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
