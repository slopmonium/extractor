extends Node
## Composition root: picks the session, connects the game's parts to each
## other and starts the raid. Holds no gameplay rules of its own.

## The menu's sensitivity slider is in thousandths of a radian per pixel.
const SENSITIVITY_SCALE := 0.001

@export var sensitivity := 2.5

var _session: Session

@onready var _spawner: PlayerSpawner = $PlayerSpawner
@onready var _raid: Raid = $Raid
@onready var _roster: RaidRoster = $RaidRoster
@onready var _overview_camera: Camera3D = $TestMap/OverviewCamera
@onready var _controls: PlayerControls = $PlayerControls
@onready var _mode_tracker: InputModeTracker = $InputModeTracker
@onready var _hud: Hud = $UI/Hud
@onready var _raid_hud: RaidHud = $UI/RaidHud
@onready var _net_debug: NetDebugOverlay = $UI/NetDebugOverlay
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
	_menu.network_panel.host_requested.connect(func() -> void: _switch_session(SessionFactory.host()))
	_menu.network_panel.join_requested.connect(func(target: String) -> void: _switch_session(SessionFactory.join(target)))
	_menu.network_panel.leave_requested.connect(func() -> void: _switch_session(SessionFactory.offline()))
	_controls.play_started.connect(_menu.close)
	_controls.play_stopped.connect(_menu.open)
	_orientation_guard.blocked_changed.connect(_on_orientation_blocked)
	_spawner.player_spawned.connect(_on_player_spawned)
	_raid_hud.raid = _raid
	for zone: ExtractionZone in get_tree().get_nodes_in_group(&"extraction_zones"):
		zone.completed.connect(func(_player: Player) -> void: _raid.request_extraction())
		zone.progress_changed.connect(_raid_hud.show_extraction_progress)
	_start_session(SessionFactory.from_arguments(OS.get_cmdline_user_args()))


func _start_session(session: Session) -> void:
	_session = session
	add_child(session)
	session.failed.connect(_on_session_failed)
	_roster.follow(session)
	if session.start() != OK:
		return  # failed has been emitted; _on_session_failed falls back.
	var online := not session is OfflineSession
	_hud.set_session_text(session.describe())
	_menu.network_panel.show_session(session.describe(), online)
	_net_debug.session = session
	if session.is_authority():
		_raid.start()
	print("Extractor ready (%s)" % session.describe())


## Leaves the current session, and everything in it, for another.
func _switch_session(session: Session) -> void:
	var old := _session
	_session = null
	old.stop()
	remove_child(old)
	old.queue_free()
	_spawner.despawn_all()
	_raid.reset()
	_start_session(session)


func _on_player_spawned(player: Player, is_local: bool) -> void:
	if is_local:
		_controls.attach(player)
		_hud.bind(player.health, player.weapon)
		# Watch the map while not in the raid.
		player.tree_exiting.connect(_overview_camera.make_current, CONNECT_ONE_SHOT)


func _set_sensitivity(value: float) -> void:
	sensitivity = value
	_controls.look_sensitivity = value * SENSITIVITY_SCALE


func _on_orientation_blocked(blocked: bool) -> void:
	if blocked:
		_controls.stop()


func _on_session_failed(reason: String) -> void:
	push_warning("%s. Playing offline instead." % reason)
	_switch_session.call_deferred(SessionFactory.offline())
