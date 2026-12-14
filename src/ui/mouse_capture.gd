class_name MouseCapture
extends Node
## Captures and releases the mouse, and reports when the capture is lost for
## any reason: Escape in the browser (which ends pointer lock by itself), the
## window losing focus, or release().

signal captured
signal released

var is_captured: bool:
	get:
		return Input.mouse_mode == Input.MOUSE_MODE_CAPTURED

var _was_captured := false


## On the web this must run while handling a click or key press: browsers
## only grant pointer lock from a user gesture.
func capture() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func release() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _process(_delta: float) -> void:
	if is_captured != _was_captured:
		_was_captured = is_captured
		if _was_captured:
			captured.emit()
		else:
			released.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		release()
