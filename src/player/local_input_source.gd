class_name LocalInputSource
extends PlayerInputSource
## Input from a device on this machine. Idle until made active, i.e. while a
## menu is up. Subclasses: KeyboardMouseInputSource, TouchInputSource.

## Set by whoever decides that this machine is playing (PlayerControls).
var active := false

## Radians of view rotation per pixel the pointer or finger moves.
var look_sensitivity := 0.0025


## Turns the view by a pointer or finger movement, in pixels.
func _look(relative: Vector2) -> void:
	var delta := relative * look_sensitivity
	set_view(_yaw - delta.x, _pitch - delta.y)
