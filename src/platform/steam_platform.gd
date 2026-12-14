class_name SteamPlatform
extends Node
## Steam, when this build has GodotSteam and the Steam client is running:
## starts the Steam API, reports whether it is usable, and asks to join a
## friend's lobby when the player accepts an invite, picks "Join game" in
## the friends list, or the game was launched to join one.
##
## Touches Steam only through Engine.get_singleton and dynamic calls, so it
## compiles and runs without the extension (web builds, fresh checkouts),
## and is simply unavailable there.

## The player asked to join this Steam lobby.
signal join_requested(lobby_id: int)

## Project setting with the Steam App ID. 480 is Valve's public test app
## (Spacewar): fine for development, replace it with the game's own.
const APP_ID_SETTING := "extractor/steam/app_id"
const DEFAULT_APP_ID := 480
const CONNECT_ARGUMENT := "+connect_lobby"

## True once the Steam API is up and the user is signed in.
var available := false
## Why Steam is or isn't usable, for the menu.
var status := "Not in this build"

var _steam: Object


func _ready() -> void:
	if not Engine.has_singleton("Steam"):
		return
	_steam = Engine.get_singleton("Steam")
	var app_id: int = ProjectSettings.get_setting(APP_ID_SETTING, DEFAULT_APP_ID)
	var result: Dictionary = _steam.steamInitEx(app_id, true)
	if result.get("status", -1) != 0:
		status = "Steam isn't running"
		print("Steam unavailable: %s" % result.get("verbal", "unknown"))
		return
	available = true
	status = "Signed in as %s" % _steam.getPersonaName()
	_steam.initRelayNetworkAccess()
	_steam.connect("join_requested", _on_lobby_join_requested)
	_steam.connect("join_game_requested", _on_join_game_requested)
	_request_launch_lobby.call_deferred()


## The Steam singleton, for SteamSession; null when unavailable.
func api() -> Object:
	return _steam if available else null


## A new transport for Steam's relay network.
func create_peer() -> MultiplayerPeer:
	return ClassDB.instantiate(&"SteamMultiplayerPeer")


## The lobby a command line such as "+connect_lobby 1234" asks to join, or 0.
static func lobby_in_arguments(args: PackedStringArray) -> int:
	var index := args.find(CONNECT_ARGUMENT)
	if index >= 0 and index + 1 < args.size():
		return args[index + 1].to_int()
	return 0


func _request_launch_lobby() -> void:
	var args := OS.get_cmdline_args()
	args.append_array(String(_steam.getLaunchCommandLine()).split(" ", false))
	var lobby_id := lobby_in_arguments(args)
	if lobby_id != 0:
		join_requested.emit(lobby_id)


func _on_lobby_join_requested(lobby_id: int, _friend_id: int) -> void:
	join_requested.emit(lobby_id)


func _on_join_game_requested(_friend_id: int, connect_string: String) -> void:
	var lobby_id := lobby_in_arguments(connect_string.split(" ", false))
	if lobby_id != 0:
		join_requested.emit(lobby_id)
