class_name PlayerInputSource
extends Node
## Where a player's intent comes from. This base class is an idle player:
## it never moves and keeps looking where it was told to.
##
## Subclasses: LocalInputSource (this machine's keyboard, mouse or touch
## screen). Copies of remote players keep this idle source: their owner's
## machine simulates them (see PlayerStateSync).

## How far the view can tilt up or down.
const PITCH_LIMIT := deg_to_rad(89.0)

var _yaw := 0.0
var _pitch := 0.0


## The intent for the coming physics tick.
func sample() -> PlayerInputFrame:
	var frame := PlayerInputFrame.new()
	frame.yaw = _yaw
	frame.pitch = _pitch
	return frame


## The current view direction (x: yaw, y: pitch), read every rendered frame
## so the view turns as smoothly as the mouse moves.
func view_angles() -> Vector2:
	return Vector2(_yaw, _pitch)


## Points the view somewhere, e.g. when the player spawns.
func set_view(yaw: float, pitch: float) -> void:
	_yaw = wrapf(yaw, -PI, PI)
	_pitch = clampf(pitch, -PITCH_LIMIT, PITCH_LIMIT)
