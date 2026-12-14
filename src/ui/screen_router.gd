class_name ScreenRouter
extends Node
## Decides which screen is shown from where this machine is: the main menu
## outside a party; the lobby (or its loadout) in one; the spectator's view
## while its player is out of a raid the party is still in; and while its
## player is in the world, the raid's views, with the loot screen while
## looting and the pause menu whenever it isn't being played otherwise.

@export var main_menu: Control
@export var lobby: Control
@export var loadout: Control
@export var pause_menu: Control
@export var loot: Control
@export var spectate: Control
## Shown while this machine's player is in the world (HUDs).
@export var raid_views: Array[Control] = []

var in_party := false:
	set(value):
		in_party = value
		_apply()
var in_raid := false:
	set(value):
		in_raid = value
		_apply()
var playing := false:
	set(value):
		playing = value
		_apply()
## Out of the raid (dead), watching the others.
var spectating := false:
	set(value):
		spectating = value
		_apply()
## The loot screen is open in the raid.
var looting := false:
	set(value):
		looting = value
		_apply()
## The loadout is open over the lobby.
var loadout_open := false:
	set(value):
		loadout_open = value
		_apply()


func _ready() -> void:
	_apply()


func _apply() -> void:
	if not is_node_ready():
		return
	var raid_view := in_party and in_raid
	main_menu.visible = not in_party
	var in_lobby := in_party and not in_raid
	lobby.visible = in_lobby and not loadout_open and not spectating
	loadout.visible = in_lobby and loadout_open and not spectating
	spectate.visible = in_lobby and spectating
	loot.visible = raid_view and looting
	pause_menu.visible = raid_view and not playing and not looting
	for view in raid_views:
		view.visible = raid_view
