class_name LocalInputSource
extends PlayerInputSource
## Reads this machine's keyboard and mouse. Only active while the mouse is
## captured, so menus and lost pointer lock (web) leave the player idle.

## Radians of view rotation per pixel of mouse movement.
@export_range(0.0001, 0.02, 0.0001) var mouse_sensitivity := 0.0025

# Fire only once the button has been seen released while active, so the click
# that captures the mouse doesn't also shoot.
var _fire_armed := false


func _unhandled_input(event: InputEvent) -> void:
	if not _is_active():
		return
	var motion := event as InputEventMouseMotion
	if motion != null:
		var delta := motion.screen_relative * mouse_sensitivity
		set_view(_yaw - delta.x, _pitch - delta.y)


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
	var fire_held := Input.is_action_pressed(&"fire")
	if not fire_held:
		_fire_armed = true
	frame.fire = fire_held and _fire_armed
	return frame


func _is_active() -> bool:
	return Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
