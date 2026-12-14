class_name KeyboardMouseInputSource
extends LocalInputSource
## Reads the keyboard and mouse through the input map. Only acts while active
## and the mouse is captured.

# Fire only once the button has been seen released while active, so the click
# that captures the mouse doesn't also shoot.
var _fire_armed := false


func _unhandled_input(event: InputEvent) -> void:
	var motion := event as InputEventMouseMotion
	if motion != null and _is_active():
		_look(motion.screen_relative)


func sample() -> PlayerInputFrame:
	var frame := super.sample()
	if not _is_active():
		_fire_armed = false
		return frame
	frame.move = Input.get_vector(&"move_left", &"move_right", &"move_back", &"move_forward")
	frame.jump = Input.is_action_pressed(&"jump")
	frame.sprint = Input.is_action_pressed(&"sprint")
	frame.crouch = Input.is_action_pressed(&"crouch")
	frame.reload = Input.is_action_pressed(&"reload")
	frame.interact = Input.is_action_pressed(&"interact")
	var fire_held := Input.is_action_pressed(&"fire")
	if not fire_held:
		_fire_armed = true
	frame.fire = fire_held and _fire_armed
	return frame


func _is_active() -> bool:
	return active and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
