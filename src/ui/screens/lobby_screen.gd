class_name LobbyScreen
extends Control
## The party between raids: who is in, who is ready, how the last raid went
## for each, and the next raid. The host begins the raid once everyone is
## ready; the others ready up. Shows a raid in progress to those who joined
## too late for it, and what this player is taking in. Reads the Lobby,
## Raid, RaidHauls and GearKeeper; reports what was chosen.

signal begin_requested
signal ready_changed(ready: bool)
signal invite_requested
signal leave_requested
signal settings_requested
signal loadout_requested

var _lobby: Lobby
var _raid: Raid
var _rows: Array[LobbyMemberRow] = []
var _keeper: GearKeeper
var _hauls: RaidHauls

@onready var _eyebrow: Label = %Eyebrow
@onready var _lead: Label = %Lead
@onready var _count: Badge = %Count
@onready var _members: VBoxContainer = %Members
@onready var _raid_title: Label = %Title
@onready var _raid_facts: Label = %RaidFacts
@onready var _status: Label = %Status
@onready var _kit_summary: Label = %KitSummary
@onready var _loadout_button: Button = %LoadoutButton
@onready var _main_button: Button = %MainButton
@onready var _invite_button: Button = %InviteButton
@onready var _settings_button: Button = %SettingsButton
@onready var _leave_button: Button = %LeaveButton


func _ready() -> void:
	_main_button.pressed.connect(_on_main_pressed)
	_invite_button.pressed.connect(invite_requested.emit)
	_settings_button.pressed.connect(settings_requested.emit)
	_leave_button.pressed.connect(leave_requested.emit)
	_loadout_button.pressed.connect(loadout_requested.emit)
	visibility_changed.connect(_refresh)


## Shows lobby and raid from now on.
func bind(lobby: Lobby, raid: Raid) -> void:
	_lobby = lobby
	_raid = raid
	lobby.changed.connect(_refresh)
	raid.state_changed.connect(_refresh)
	show_map("", "")


## Shows what each raider brought out of the last raid, from now on.
func bind_hauls(hauls: RaidHauls) -> void:
	_hauls = hauls
	hauls.changed.connect(_refresh)


## Shows what this player is taking in, from keeper's kit, from now on.
func bind_gear(keeper: GearKeeper) -> void:
	_keeper = keeper
	keeper.changed.connect(_show_kit)
	_show_kit()


## Names the map the next raid is played on, with a line about it.
func show_map(title: String, blurb: String) -> void:
	if not title.is_empty():
		_raid_title.text = title
	var facts := "%s on the clock. Reach an extraction zone before it runs out." % _clock(_raid.duration)
	_raid_facts.text = facts if blurb.is_empty() else "%s %s" % [blurb, facts]


## Describes the session the party is in, and whether friends can be
## invited from here.
func show_session(description: String, can_invite: bool) -> void:
	_lead.text = description
	_invite_button.visible = can_invite


func _process(_delta: float) -> void:
	if visible and _raid != null and _raid.is_running():
		if _raid.has_died(multiplayer.get_unique_id()):
			_status.text = "You were lost in the foundry. The raid ends in %s." % _clock(_raid.time_left)
		else:
			_status.text = "Raid in progress · %s left. You join the next one." % _clock(_raid.time_left)


func _refresh() -> void:
	if _lobby == null or not is_visible_in_tree():
		return
	var me := multiplayer.get_unique_id()
	var ids := _lobby.member_ids()
	var host_name := _lobby.name_of(Lobby.HOST_ID)
	_eyebrow.text = "Lobby · %s" % ("your party" if me == Lobby.HOST_ID or host_name.is_empty() else "%s's party" % host_name)
	_count.text = "%d / %d" % [ids.size(), Lobby.MAX_MEMBERS]
	_show_rows(ids, me)
	_show_actions(me)


func _show_kit() -> void:
	var kit := _keeper.kit()
	var parts := PackedStringArray()
	for slot in Kit.WORN_SLOTS:
		var stack := kit.worn(slot)
		if stack != null:
			parts.append(stack.definition.display_name)
	if kit.weapon() == null:
		parts.insert(0, "No weapon")
	var carried := kit.carried()
	parts.append("%d / %d carried" % [carried.size() - carried.count(null), carried.size()])
	_kit_summary.text = "Your kit: %s. %d marks at stake." % [" · ".join(parts), kit.value()]


func _show_rows(ids: PackedInt32Array, me: int) -> void:
	while _rows.size() < ids.size():
		var row := LobbyMemberRow.new()
		_members.add_child(row)
		_rows.append(row)
	for index in _rows.size():
		var row := _rows[index]
		row.visible = index < ids.size()
		if row.visible:
			var peer_id := ids[index]
			row.show_member(_lobby.name_of(peer_id), peer_id == Lobby.HOST_ID, peer_id == me,
					_lobby.is_ready(peer_id), _raid.outcome_of(peer_id),
					_hauls.haul_of(peer_id) if _hauls != null else -1)


func _show_actions(me: int) -> void:
	var hosting := me == Lobby.HOST_ID
	var ready := _lobby.is_ready(me)
	if _raid.is_running():
		_main_button.visible = false
		return  # _process shows the time left.
	_main_button.visible = true
	if hosting:
		var everyone := _lobby.is_everyone_ready()
		_main_button.text = "Begin raid"
		_main_button.theme_type_variation = &"PrimaryButton"
		_main_button.disabled = not everyone
		_status.text = "Everyone is ready." if everyone else "Waiting for everyone to ready up."
	else:
		_main_button.text = "Not ready" if ready else "Ready up"
		_main_button.theme_type_variation = &"" if ready else &"PrimaryButton"
		_main_button.disabled = false
		_status.text = "Waiting for the host to begin." if ready else "Ready up when you are."


func _on_main_pressed() -> void:
	var me := multiplayer.get_unique_id()
	if me == Lobby.HOST_ID:
		begin_requested.emit()
	else:
		ready_changed.emit(not _lobby.is_ready(me))


static func _clock(seconds: float) -> String:
	var whole := ceili(seconds)
	return "%d:%02d" % [whole / 60, whole % 60]
