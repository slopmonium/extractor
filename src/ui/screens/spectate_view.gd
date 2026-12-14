class_name SpectateView
extends Control
## Over the spectator's view: that this player is out of the raid, whom
## they are watching, and buttons to watch the next raider or go back to
## the lobby. Reports the choices; knows nothing about cameras.

signal next_requested
signal leave_requested

@onready var _watching: Label = %Watching
@onready var _next_button: Button = %NextButton
@onready var _leave_button: Button = %LeaveButton


func _ready() -> void:
	_next_button.pressed.connect(next_requested.emit)
	_leave_button.pressed.connect(leave_requested.emit)


## display_name: whom they are watching; empty when nobody is left.
func show_target(display_name: String, can_cycle: bool) -> void:
	_watching.text = "Watching %s" % display_name if not display_name.is_empty() else "Nobody left to watch"
	_next_button.visible = can_cycle
