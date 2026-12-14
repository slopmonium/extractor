extends Node
## Composition root: picks the session, connects the game's parts to each
## other and starts the match. Holds no gameplay rules of its own.

## The menu's sensitivity slider is in thousandths of a radian per pixel.
const SENSITIVITY_SCALE := 0.001

@export var sensitivity := 2.5

var _session: Session
var _local_input: LocalInputSource

@onready var _spawner: PlayerSpawner = $PlayerSpawner
@onready var _hud: Hud = $UI/Hud
@onready var _menu: GameMenu = $UI/GameMenu
@onready var _mouse: MouseCapture = $MouseCapture


func _ready() -> void:
	_menu.set_sensitivity(sensitivity)
	_menu.play_requested.connect(_mouse.capture)
	_menu.quit_requested.connect(get_tree().quit)
	_menu.sensitivity_changed.connect(_set_sensitivity)
	_mouse.captured.connect(_menu.close)
	_mouse.released.connect(_menu.open)
	_spawner.player_spawned.connect(_on_player_spawned)
	_start_session(SessionFactory.from_arguments(OS.get_cmdline_user_args()))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"menu") and _mouse.is_captured:
		_mouse.release()
		get_viewport().set_input_as_handled()


func _start_session(session: Session) -> void:
	_session = session
	add_child(session)
	session.peer_joined.connect(_on_peer_joined)
	session.peer_left.connect(_spawner.despawn)
	session.failed.connect(_on_session_failed)
	if session.start() != OK:
		return  # failed has been emitted; _on_session_failed falls back.
	_hud.set_session_text(session.describe())
	print("Extractor ready (%s)" % session.describe())


func _on_peer_joined(peer_id: int) -> void:
	_spawner.spawn(peer_id, peer_id == _session.local_peer_id())


func _on_player_spawned(player: Player, is_local: bool) -> void:
	if not is_local:
		return
	_local_input = player.input_source as LocalInputSource
	_set_sensitivity(sensitivity)
	_hud.bind(player.health, player.weapon)


func _set_sensitivity(value: float) -> void:
	sensitivity = value
	if _local_input != null:
		_local_input.mouse_sensitivity = value * SENSITIVITY_SCALE


func _on_session_failed(reason: String) -> void:
	push_warning("%s. Playing offline instead." % reason)
	_spawner.despawn_all()
	_local_input = null
	var old := _session
	old.stop()
	remove_child(old)
	old.queue_free()
	_start_session.call_deferred(OfflineSession.new())
