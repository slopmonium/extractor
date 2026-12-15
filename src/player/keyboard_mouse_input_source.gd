class_name KeyboardMouseInputSource
extends LocalInputSource
## Reads the keyboard and mouse through the input map. Only acts while active
## and the mouse is captured.

# Fire only once the button has been seen released while active, so the click
# that captures the mouse doesn't also shoot.
var _fire_armed := false
# Likewise interact, so the key that closed a panel doesn't open it again.
var _interact_armed := false


func _unhandled_input(event: InputEvent) -> void:
	var motion := event as InputEventMouseMotion
	if motion != null and _is_active():
		_look(motion.screen_relative)


func sample() -> PlayerInputFrame:
	var frame := super.sample()
	if not _is_active():
		_fire_armed = false
		_interact_armed = false
		return frame
	frame.move = Input.get_vector(&"move_left", &"move_right", &"move_back", &"move_forward")
	frame.jump = Input.is_action_pressed(&"jump")
	frame.sprint = Input.is_action_pressed(&"sprint")
	frame.crouch = Input.is_action_pressed(&"crouch")
	frame.reload = Input.is_action_pressed(&"reload")
	frame.use_med = Input.is_action_pressed(&"use_med")
	var interact_held := Input.is_action_pressed(&"interact")
	if not interact_held:
		_interact_armed = true
	frame.interact = interact_held and _interact_armed
	var fire_held := Input.is_action_pressed(&"fire")
	if not fire_held:
		_fire_armed = true
	frame.fire = fire_held and _fire_armed
	return frame


func _is_active() -> bool:
	return active and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
