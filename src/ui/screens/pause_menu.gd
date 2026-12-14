class_name PauseMenu
extends Control
## Shown in a raid while this machine's player isn't being controlled. The
## raid goes on behind it (it is multiplayer-safe); only reports what was
## chosen.

signal resume_requested
signal settings_requested
signal leave_requested

@onready var _resume_button: Button = %ResumeButton
@onready var _settings_button: Button = %SettingsButton
@onready var _leave_button: Button = %LeaveButton
@onready var _controls_hint: Label = %ControlsHint


func _ready() -> void:
	_resume_button.pressed.connect(resume_requested.emit)
	_settings_button.pressed.connect(settings_requested.emit)
	_leave_button.pressed.connect(leave_requested.emit)


func show_controls_hint(text: String) -> void:
	_controls_hint.text = text
