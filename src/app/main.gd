extends Node
## Composition root: picks the session, connects the game's parts to each
## other and starts the match. Holds no gameplay rules of its own.

## The menu's sensitivity slider is in thousandths of a radian per pixel.
const SENSITIVITY_SCALE := 0.001

@export var sensitivity := 2.5

var _session: Session

@onready var _spawner: PlayerSpawner = $PlayerSpawner
@onready var _controls: PlayerControls = $PlayerControls
@onready var _mode_tracker: InputModeTracker = $InputModeTracker
@onready var _hud: Hud = $UI/Hud
@onready var _menu: GameMenu = $UI/GameMenu
@onready var _orientation_guard: OrientationGuard = $UI/OrientationGuard


func _ready() -> void:
	_menu.set_sensitivity(sensitivity)
	_set_sensitivity(sensitivity)
	_menu.show_controls_for(_mode_tracker.mode)
	_mode_tracker.mode_changed.connect(_menu.show_controls_for)
	_menu.play_requested.connect(_controls.play)
	_menu.quit_requested.connect(get_tree().quit)
	_menu.sensitivity_changed.connect(_set_sensitivity)
	_controls.play_started.connect(_menu.close)
	_controls.play_stopped.connect(_menu.open)
	_orientation_guard.blocked_changed.connect(_on_orientation_blocked)
	_spawner.player_spawned.connect(_on_player_spawned)
	_start_session(SessionFactory.from_arguments(OS.get_cmdline_user_args()))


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
	if is_local:
		_controls.attach(player)
		_hud.bind(player.health, player.weapon)


func _set_sensitivity(value: float) -> void:
	sensitivity = value
	_controls.look_sensitivity = value * SENSITIVITY_SCALE


func _on_orientation_blocked(blocked: bool) -> void:
	if blocked:
		_controls.stop()


func _on_session_failed(reason: String) -> void:
	push_warning("%s. Playing offline instead." % reason)
	_spawner.despawn_all()
	var old := _session
	old.stop()
	remove_child(old)
	old.queue_free()
	_start_session.call_deferred(OfflineSession.new())
