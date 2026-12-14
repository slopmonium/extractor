class_name PlayerControls
extends Node
## Decides how this machine controls its player, keyboard and mouse or touch,
## gives the local player the matching input source, and starts and stops
## play: capturing the mouse, or showing the touch controls.

signal play_started
signal play_stopped
## The player asked for their bag while playing (Tab or I, or BAG).
signal bag_requested

@export var mode_tracker: InputModeTracker
@export var mouse: MouseCapture
@export var touch_controls: TouchControls

## Radians of view rotation per pixel, for whichever source is in use.
var look_sensitivity := 0.0025:
	set(value):
		look_sensitivity = value
		if _source != null:
			_source.look_sensitivity = value

var is_playing := false

var _player: Player
var _source: LocalInputSource
var _touch_mode := false


func _ready() -> void:
	touch_controls.hide()
	touch_controls.pause_pressed.connect(stop)
	touch_controls.bag_pressed.connect(bag_requested.emit)
	mouse.captured.connect(_on_mouse_captured)
	mouse.released.connect(_on_mouse_released)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"menu") and is_playing:
		stop()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"inventory") and is_playing:
		bag_requested.emit()
		get_viewport().set_input_as_handled()


## Controls this player from now on, until it leaves the world.
func attach(player: Player) -> void:
	_player = player
	_source = null
	player.tree_exiting.connect(_on_player_removed.bind(player), CONNECT_ONE_SHOT)
	_install_source()


## Starts play with whatever the player last used. With a mouse, play starts
## once the mouse is captured (browsers grant that only from a click).
func play() -> void:
	_touch_mode = mode_tracker.mode == InputModeTracker.Mode.TOUCH
	_install_source()
	if _touch_mode:
		if OS.has_feature("web"):
			# Hides the browser's bars on phones; ignored where not allowed.
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		_set_playing(true)
	else:
		mouse.capture()


func stop() -> void:
	if not is_playing:
		return
	if _touch_mode:
		_set_playing(false)
	else:
		mouse.release()  # Stops play through _on_mouse_released.


func _on_player_removed(player: Player) -> void:
	if _player == player:
		_player = null
		_source = null  # Freed with the player.


func _install_source() -> void:
	if _player == null:
		return
	var wanted: Script = TouchInputSource if _touch_mode else KeyboardMouseInputSource
	if _source != null and _source.get_script() == wanted:
		return
	_source = TouchInputSource.new(touch_controls) if _touch_mode else KeyboardMouseInputSource.new()
	_source.look_sensitivity = look_sensitivity
	_source.active = is_playing
	_player.set_input_source(_source)


func _set_playing(playing: bool) -> void:
	if playing == is_playing:
		return
	is_playing = playing
	if _source != null:
		_source.active = playing
	touch_controls.visible = playing and _touch_mode
	if playing:
		play_started.emit()
	else:
		play_stopped.emit()


func _on_mouse_captured() -> void:
	if not _touch_mode:
		_set_playing(true)


func _on_mouse_released() -> void:
	if not _touch_mode:
		_set_playing(false)
