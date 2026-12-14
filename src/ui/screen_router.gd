class_name ScreenRouter
extends Node
## Decides which screen is shown from where this machine is: the main menu
## outside a party, the lobby in one, and while its player is in the world
## the raid's views, with the pause menu whenever it isn't being played.

@export var main_menu: Control
@export var lobby: Control
@export var pause_menu: Control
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


func _ready() -> void:
	_apply()


func _apply() -> void:
	if not is_node_ready():
		return
	var raid_view := in_party and in_raid
	main_menu.visible = not in_party
	lobby.visible = in_party and not in_raid
	pause_menu.visible = raid_view and not playing
	for view in raid_views:
		view.visible = raid_view
