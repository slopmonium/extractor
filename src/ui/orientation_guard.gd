class_name OrientationGuard
extends Control
## Covers the screen with a request to turn the device when a touch device is
## held in portrait: the game is landscape only.

signal blocked_changed(blocked: bool)

@export var mode_tracker: InputModeTracker

var is_blocking := false


func _ready() -> void:
	hide()
	get_viewport().size_changed.connect(_update)
	mode_tracker.mode_changed.connect(func(_mode: InputModeTracker.Mode) -> void: _update())
	_update()


func _update() -> void:
	var view := get_viewport_rect().size
	var blocking := mode_tracker.mode == InputModeTracker.Mode.TOUCH and view.y > view.x
	visible = blocking
	if blocking != is_blocking:
		is_blocking = blocking
		blocked_changed.emit(blocking)
