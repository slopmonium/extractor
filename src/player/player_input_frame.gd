class_name PlayerInputFrame
extends RefCounted
## What a player wants to do during one physics tick.
##
## Everything that drives a player goes through a frame, so the keyboard,
## the touch screen or a recording can stand in for one another. Keep it
## plain data.

## x: strafe right, y: forward. Length at most 1.
var move := Vector2.ZERO
## View direction in radians: yaw around +Y, pitch up from the horizon.
var yaw := 0.0
var pitch := 0.0
var jump := false
var sprint := false
var crouch := false
var fire := false
var reload := false
var interact := false
## Held: start using a med, or stop using one (on the press, not the hold).
var use_med := false
