class_name NetworkPanel
extends VBoxContainer
## The menu's co-op section: host a session, join one by address, or leave.
## Only reports what was chosen. Hidden where ENet isn't available (web).

signal host_requested
signal join_requested(target: String)
signal leave_requested

@onready var _address: LineEdit = %Address
@onready var _host_button: Button = %HostButton
@onready var _join_button: Button = %JoinButton
@onready var _leave_button: Button = %LeaveButton
@onready var _status: Label = %NetworkStatus


func _ready() -> void:
	visible = SessionFactory.supports_enet()
	_host_button.pressed.connect(host_requested.emit)
	_join_button.pressed.connect(_request_join)
	_address.text_submitted.connect(func(_text: String) -> void: _request_join())
	_leave_button.pressed.connect(leave_requested.emit)
	show_session("offline", false)


## Shows the current session; online, only leaving is offered.
func show_session(description: String, online: bool) -> void:
	_status.text = description
	_host_button.visible = not online
	_join_button.visible = not online
	_address.visible = not online
	_leave_button.visible = online


func _request_join() -> void:
	var target := _address.text.strip_edges()
	if target.is_empty():
		target = _address.placeholder_text
	join_requested.emit(target)
