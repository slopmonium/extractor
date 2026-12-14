class_name MainMenuScreen
extends Control
## The title screen: host a co-op party, play solo, or connect directly by
## address. Only reports what was chosen; the composition root decides which
## options this build offers and what they do.

signal host_requested
signal solo_requested
signal direct_host_requested
signal join_requested(target: String)
signal settings_requested
signal quit_requested

@onready var _host_button: Button = %HostButton
@onready var _solo_button: Button = %SoloButton
@onready var _settings_button: Button = %SettingsButton
@onready var _quit_button: Button = %QuitButton
@onready var _platform_badge: Badge = %PlatformBadge
@onready var _platform_status: Label = %PlatformStatus
@onready var _direct_card: Control = %DirectCard
@onready var _address: LineEdit = %Address
@onready var _join_button: Button = %JoinButton
@onready var _direct_host_button: Button = %DirectHostButton
@onready var _controls_card: Control = %ControlsCard
@onready var _controls_hint: Label = %ControlsHint
@onready var _message: Label = %Message


func _ready() -> void:
	_host_button.pressed.connect(host_requested.emit)
	_solo_button.pressed.connect(solo_requested.emit)
	_settings_button.pressed.connect(settings_requested.emit)
	_quit_button.pressed.connect(quit_requested.emit)
	_join_button.pressed.connect(_request_join)
	_address.text_submitted.connect(func(_text: String) -> void: _request_join())
	_direct_host_button.pressed.connect(direct_host_requested.emit)
	# A browser tab can't be closed by the page.
	_quit_button.visible = not OS.has_feature("web")
	show_message("")


## Which ways to play together this build has. Without any, solo is the
## main action and the controls are explained instead.
func set_online_options(can_host: bool, can_connect_directly: bool) -> void:
	_host_button.visible = can_host
	_direct_card.visible = can_connect_directly
	_controls_card.visible = not can_connect_directly
	_solo_button.theme_type_variation = &"" if can_host else &"PrimaryButton"


## Shows the online platform's state next to its name, or nothing when
## the platform is empty.
func show_platform(platform: String, available: bool, detail: String) -> void:
	_platform_badge.get_parent().visible = not platform.is_empty()
	_platform_badge.text = platform
	_platform_badge.tone = ArcanePalette.SUCCESS if available else ArcanePalette.MUTED_FOREGROUND
	_platform_status.text = detail


func show_controls_hint(text: String) -> void:
	_controls_hint.text = text


## Shows a status line under the options; errors in Ember.
func show_message(text: String, is_error := false) -> void:
	_message.text = text
	_message.visible = not text.is_empty()
	_message.add_theme_color_override(&"font_color", ArcanePalette.HEALTH if is_error else ArcanePalette.MUTED_FOREGROUND)


## Disables the options while a session is being set up.
func set_busy(busy: bool) -> void:
	for button: Button in [_host_button, _solo_button, _join_button, _direct_host_button]:
		button.disabled = busy


func _request_join() -> void:
	var target := _address.text.strip_edges()
	join_requested.emit(target if not target.is_empty() else _address.placeholder_text)
