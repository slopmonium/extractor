class_name FirstPersonCamera
extends Camera3D
## What this machine's screen shows of its player, updated every rendered
## frame so it stays smooth at any refresh rate.
##
## The body moves on physics ticks (60 Hz) and physics interpolation smooths
## it in between. The camera can't simply ride along as a child: its rotation
## would be smoothed too, and the view would trail the mouse. So it is
## top_level with interpolation off, sits at the eye's interpolated position
## and takes the newest view angles directly.

## The simulated eye (the player's head).
@export var eye: Node3D


## Places the camera for this frame. view: x yaw, y pitch, in radians.
func show_view(view: Vector2) -> void:
	global_transform = Transform3D(
		Basis.from_euler(Vector3(view.y, view.x, 0.0)),
		eye.get_global_transform_interpolated().origin)
