class_name SettingsDialog
extends Control
## The settings, over whichever screen opened them. Reports each change as
## it is made.

signal sensitivity_changed(value: float)

@onready var _sensitivity: HSlider = %Sensitivity
@onready var _sensitivity_value: Label = %SensitivityValue
@onready var _done_button: Button = %DoneButton


func _ready() -> void:
	hide()
	_sensitivity.value_changed.connect(_on_sensitivity_changed)
	_done_button.pressed.connect(hide)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		hide()
		get_viewport().set_input_as_handled()


## Sets the slider without emitting sensitivity_changed.
func set_sensitivity(value: float) -> void:
	_sensitivity.set_value_no_signal(value)
	_sensitivity_value.text = "%.1f" % value


func _on_sensitivity_changed(value: float) -> void:
	_sensitivity_value.text = "%.1f" % value
	sensitivity_changed.emit(value)
