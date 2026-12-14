class_name GameMenu
extends Control
## The menu shown when not in control of the player: at start, on Escape and
## when the mouse is released. The match keeps running behind it (it is
## multiplayer-safe), and it only reports what was chosen.

signal play_requested
signal quit_requested
signal sensitivity_changed(value: float)

const KEYBOARD_HINT := "WASD move · Space jump · Shift sprint · Ctrl/C crouch\nLeft click fire · R reload · Esc menu"
const TOUCH_HINT := "Left thumb moves (push up fully to sprint)\nDrag on the right to look · Drag on FIRE to aim while firing"

## Host, join and leave co-op sessions.
@onready var network_panel: NetworkPanel = %NetworkPanel
@onready var _play_button: Button = %PlayButton
@onready var _quit_button: Button = %QuitButton
@onready var _sensitivity: HSlider = %Sensitivity
@onready var _sensitivity_value: Label = %SensitivityValue
@onready var _controls_hint: Label = %ControlsHint


func _ready() -> void:
	_play_button.pressed.connect(play_requested.emit)
	_quit_button.pressed.connect(quit_requested.emit)
	# A browser tab can't be closed by the page.
	_quit_button.visible = not OS.has_feature("web")
	_sensitivity.value_changed.connect(_on_sensitivity_changed)


## Sets the slider without emitting sensitivity_changed.
func set_sensitivity(value: float) -> void:
	_sensitivity.set_value_no_signal(value)
	_sensitivity_value.text = "%.1f" % value


## Explains the controls of the given InputModeTracker.Mode.
func show_controls_for(mode: InputModeTracker.Mode) -> void:
	_controls_hint.text = TOUCH_HINT if mode == InputModeTracker.Mode.TOUCH else KEYBOARD_HINT


func open() -> void:
	show()
	_play_button.grab_focus()


func close() -> void:
	_play_button.text = "Resume"
	hide()


func _on_sensitivity_changed(value: float) -> void:
	_sensitivity_value.text = "%.1f" % value
	sensitivity_changed.emit(value)
