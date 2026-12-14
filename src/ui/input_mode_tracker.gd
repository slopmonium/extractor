class_name InputModeTracker
extends Node
## Tracks whether the player is using a touch screen or a keyboard and mouse,
## from the last key, click or touch.

signal mode_changed(mode: Mode)

enum Mode { POINTER, TOUCH }

var mode := Mode.POINTER


func _ready() -> void:
	# Phones and tablets start in touch mode; any key or real mouse use
	# switches back.
	if OS.has_feature("web_android") or OS.has_feature("web_ios") or OS.has_feature("mobile"):
		mode = Mode.TOUCH


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		_set_mode(Mode.TOUCH)
	elif event is InputEventKey:
		_set_mode(Mode.POINTER)
	elif event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION:
		# Clicks made up from touches carry the emulation device id. Mouse
		# motion is no evidence either way: browsers report finger drags as
		# pointer moves, which reach Godot as ordinary mouse motion.
		_set_mode(Mode.POINTER)


func _set_mode(new_mode: Mode) -> void:
	if new_mode != mode:
		mode = new_mode
		mode_changed.emit(mode)
