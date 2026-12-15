class_name TouchInputSource
extends LocalInputSource
## Reads the on-screen touch controls.

var _controls: TouchControls


func _init(controls: TouchControls) -> void:
	_controls = controls


func _ready() -> void:
	_controls.look_dragged.connect(_on_look_dragged)


func sample() -> PlayerInputFrame:
	var frame := super.sample()
	if not active:
		return frame
	frame.move = _controls.move
	frame.sprint = _controls.sprint
	frame.jump = _controls.jump
	frame.crouch = _controls.crouch
	frame.fire = _controls.fire
	frame.reload = _controls.reload
	frame.interact = _controls.use
	frame.use_med = _controls.med
	return frame


func _on_look_dragged(relative: Vector2) -> void:
	if active:
		_look(relative)
