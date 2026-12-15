extends Node
## Composition root: connects the game's parts to each other and moves this
## machine between the main menu (no session), a party's lobby and its
## raids. Holds no gameplay rules of its own.

## The settings' sensitivity slider is in thousandths of a radian per pixel.
const SENSITIVITY_SCALE := 0.001

@export var sensitivity := 2.5

var _session: Session
var _map: GameMap
## The local player's meds, while they are in the world.
var _meds: MedUser

@onready var _spawner: PlayerSpawner = $PlayerSpawner
@onready var _raid: Raid = $Raid
@onready var _roster: RaidRoster = $RaidRoster
@onready var _lobby: Lobby = $Lobby
@onready var _gear: GearKeeper = $GearKeeper
@onready var _hauls: RaidHauls = $RaidHauls
@onready var _steam: SteamPlatform = $SteamPlatform
@onready var _controls: PlayerControls = $PlayerControls
@onready var _mode_tracker: InputModeTracker = $InputModeTracker
@onready var _router: ScreenRouter = $ScreenRouter
@onready var _hud: Hud = $UI/Hud
@onready var _raid_hud: RaidHud = $UI/RaidHud
@onready var _net_debug: NetDebugOverlay = $UI/NetDebugOverlay
@onready var _main_menu: MainMenuScreen = $UI/MainMenuScreen
@onready var _lobby_screen: LobbyScreen = $UI/LobbyScreen
@onready var _loadout_screen: LoadoutScreen = $UI/LoadoutScreen
@onready var _loot_screen: LootScreen = $UI/LootScreen
@onready var _spectate_view: SpectateView = $UI/SpectateView
@onready var _spectator: Spectator = $Spectator
@onready var _pause_menu: PauseMenu = $UI/PauseMenu
@onready var _settings: SettingsDialog = $UI/SettingsDialog
@onready var _orientation_guard: OrientationGuard = $UI/OrientationGuard


func _ready() -> void:
	_gear.open(StashStore.from_arguments(OS.get_cmdline_user_args()))
	_load_map(MapCatalog.from_arguments(OS.get_cmdline_user_args()))
	_connect_menus()
	_connect_raid()
	_settings.set_sensitivity(sensitivity)
	_set_sensitivity(sensitivity)
	_show_controls_hint(_mode_tracker.mode)
	_mode_tracker.mode_changed.connect(_show_controls_hint)
	var direct := SessionFactory.supports_enet()
	_main_menu.set_online_options(_steam.available or direct, direct)
	if direct:  # A desktop build: say whether Steam can be used.
		_main_menu.show_platform("Steam", _steam.available, _steam.status)
	else:
		_main_menu.show_platform("", false, "")
	_steam.join_requested.connect(func(lobby_id: int) -> void: _enter(SessionFactory.steam_join(_steam, lobby_id)))
	var session := SessionFactory.from_arguments(OS.get_cmdline_user_args())
	if session != null:
		_enter(session)


## Every machine loads the same map, under the same name, so the map's
## networked parts find each other.
func _load_map(id: StringName) -> void:
	_map = MapCatalog.instantiate(id)
	_map.name = "Map"
	add_child(_map)
	move_child(_map, 0)
	_spawner.spawn_layout = _map.spawn_layout
	_spawner.respawns = _map.respawns_in_raids
	_map.attach(_raid)
	_map.announced.connect(_raid_hud.announce)
	_spectator.fallback = _map.overview_camera


func _connect_menus() -> void:
	_main_menu.host_requested.connect(_host_party)
	_main_menu.direct_host_requested.connect(func() -> void: _enter(SessionFactory.host()))
	_main_menu.join_requested.connect(func(target: String) -> void: _enter(SessionFactory.join(target)))
	_main_menu.solo_requested.connect(func() -> void: _enter(SessionFactory.offline()))
	_main_menu.settings_requested.connect(_settings.show)
	_main_menu.quit_requested.connect(get_tree().quit)
	_lobby_screen.bind(_lobby, _raid)
	_lobby_screen.show_map(_map.title, _map.blurb)
	_lobby_screen.begin_requested.connect(_begin_raid)
	_lobby_screen.ready_changed.connect(_lobby.set_ready)
	_lobby_screen.invite_requested.connect(func() -> void: _session.invite())
	_lobby_screen.leave_requested.connect(_leave)
	_lobby_screen.settings_requested.connect(_settings.show)
	_lobby_screen.bind_gear(_gear)
	_lobby_screen.bind_hauls(_hauls)
	_lobby_screen.loadout_requested.connect(func() -> void: _router.loadout_open = true)
	_loadout_screen.bind(_gear)
	_loadout_screen.closed.connect(func() -> void: _router.loadout_open = false)
	_pause_menu.resume_requested.connect(_controls.play)
	_pause_menu.settings_requested.connect(_settings.show)
	_pause_menu.leave_requested.connect(_leave)
	_settings.sensitivity_changed.connect(_set_sensitivity)
	_controls.bag_requested.connect(_open_loot.bind(null))
	_loot_screen.closed.connect(_on_loot_closed)
	_loot_screen.med_requested.connect(_use_med)
	_spectate_view.next_requested.connect(_spectator.next)
	_spectate_view.leave_requested.connect(_stop_spectating)
	_spectator.target_changed.connect(_on_spectator_target_changed)
	_controls.play_started.connect(func() -> void: _router.playing = true)
	_controls.play_stopped.connect(func() -> void: _router.playing = false)
	_orientation_guard.blocked_changed.connect(_on_orientation_blocked)


func _connect_raid() -> void:
	_spawner.player_spawned.connect(_on_player_spawned)
	_raid.ended.connect(_lobby.reset_ready)
	_gear.kept.connect(_hauls.report)
	_raid.state_changed.connect(_on_raid_state_changed)
	_raid_hud.raid = _raid
	for zone: ExtractionZone in get_tree().get_nodes_in_group(&"extraction_zones"):
		zone.completed.connect(func(_player: Player) -> void: _raid.request_extraction())
		zone.progress_changed.connect(_raid_hud.show_extraction_progress)
	for container: LootContainer in get_tree().get_nodes_in_group(LootContainer.GROUP):
		container.opened.connect(_open_loot)


## Leaves any session for this one; the lobby shows once it has started.
func _enter(session: Session) -> void:
	_leave()
	_session = session
	add_child(session)
	session.started.connect(_on_session_started)
	session.failed.connect(_on_session_failed.bind(session))
	_roster.follow(session)
	_lobby.follow(session)
	_net_debug.session = session
	_main_menu.set_busy(true)
	_main_menu.show_message("Connecting…")
	session.start()


## Leaves the session, and everything in it, for the main menu.
func _leave() -> void:
	if _session == null:
		return
	var old := _session
	_session = null
	_controls.stop()
	old.stop()
	remove_child(old)
	old.queue_free()
	_spawner.despawn_all()
	_raid.reset()
	_lobby.clear()
	_net_debug.session = null
	_router.loadout_open = false
	_router.looting = false
	_stop_spectating()
	_router.in_party = false
	_main_menu.set_busy(false)


func _on_session_started() -> void:
	var description := _session.describe()
	_main_menu.set_busy(false)
	_main_menu.show_message("")
	_lobby_screen.show_session(description.left(1).to_upper() + description.substr(1), _session.can_invite())
	_router.in_party = true
	print("Extractor ready (%s)" % description)


func _on_session_failed(reason: String, session: Session) -> void:
	push_warning(reason)
	# Deferred: a session can fail inside start(), still being set up.
	(func() -> void:
		if _session == session:
			_leave()
			_main_menu.show_message(reason, true)
	).call_deferred()


## Hosts over Steam where it can, else by address.
func _host_party() -> void:
	_enter(SessionFactory.steam_host(_steam) if _steam.available else SessionFactory.host())


func _begin_raid() -> void:
	if _session != null and _session.is_authority() and _lobby.is_everyone_ready():
		_raid.start(_lobby.member_ids())


func _on_player_spawned(player: Player, is_local: bool) -> void:
	if not is_local:
		return
	player.inventory.kit = _gear.kit()
	_router.loadout_open = false
	_controls.attach(player)
	_hud.bind(player.health, player.weapon, player.interactor)
	_hud.bind_gear(player.armor, player.meds)
	_meds = player.meds
	player.tree_exiting.connect(_on_local_player_left, CONNECT_ONE_SHOT)
	player.health.died.connect(_loot_screen.close)
	_router.in_raid = true
	_controls.play()


## Shows this player's bag, beside container when one was opened. The
## player stands still until it closes.
func _open_loot(container: LootContainer) -> void:
	if not _router.in_raid or not _raid.is_inside(multiplayer.get_unique_id()):
		return
	_loot_screen.open(_gear.kit(), container)
	_router.looting = true
	_controls.stop()


## A med tapped in the bag: start it and get out of the way, or say why not.
func _use_med(index: int) -> void:
	if _meds == null:
		return
	var reason := _meds.start(index)
	if reason.is_empty():
		_loot_screen.close()
	else:
		_loot_screen.note(reason)


func _on_loot_closed() -> void:
	if _router.looting:
		_router.looting = false
		_controls.play()


## Out of the world: killed while the party is still in the raid, watch
## the others; otherwise (extracted, or the raid is over) back to the
## lobby, watching the map.
func _on_local_player_left() -> void:
	_meds = null
	_router.looting = false
	_loot_screen.close()
	_router.in_raid = false
	_controls.stop()
	if _raid.is_running() and _raid.has_died(multiplayer.get_unique_id()):
		_router.spectating = true
		_spectator.start()
	else:
		_map.overview_camera.make_current()


func _on_raid_state_changed() -> void:
	if not _raid.is_running():
		_stop_spectating()


func _stop_spectating() -> void:
	if not _spectator.is_watching():
		return
	_spectator.stop()
	_router.spectating = false
	_map.overview_camera.make_current()


func _on_spectator_target_changed(peer_id: int) -> void:
	_spectate_view.show_target(_lobby.name_of(peer_id) if peer_id != 0 else "", _spectator.target_count() > 1)


func _show_controls_hint(mode: InputModeTracker.Mode) -> void:
	var hint := ControlsHint.for_mode(mode)
	_hud.use_key = ControlsHint.use_key(mode)
	_main_menu.show_controls_hint(hint)
	_pause_menu.show_controls_hint(hint)


func _set_sensitivity(value: float) -> void:
	sensitivity = value
	_controls.look_sensitivity = value * SENSITIVITY_SCALE


func _on_orientation_blocked(blocked: bool) -> void:
	if blocked:
		_controls.stop()
