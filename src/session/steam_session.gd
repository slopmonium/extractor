class_name SteamSession
extends Session
## A match in a friends-only Steam lobby, over Steam's relay network
## (GodotSteam's SteamMultiplayerPeer): no addresses or open ports. The host
## creates the lobby; friends join it from an invite or the friends list, and
## every member connects to every other.

enum Mode { HOST, CLIENT }

const LOBBY_TYPE_FRIENDS_ONLY := 1
const RESULT_OK := 1  # EResult k_EResultOK
const ENTER_SUCCESS := 1  # EChatRoomEnterResponse
const ENTER_FULL := 4

var mode := Mode.HOST
## The lobby to join (CLIENT), or the one created (HOST); 0 until known.
var lobby_id := 0

var _platform: SteamPlatform
var _steam: Object


func _init(platform: SteamPlatform, hosting: bool, lobby := 0) -> void:
	_platform = platform
	mode = Mode.HOST if hosting else Mode.CLIENT
	lobby_id = lobby


func start() -> Error:
	_steam = _platform.api()
	if _steam == null:
		failed.emit("Steam is not available: %s" % _platform.status)
		return ERR_UNAVAILABLE
	if mode == Mode.HOST:
		_steam.connect("lobby_created", _on_lobby_created, CONNECT_ONE_SHOT)
		_steam.createLobby(LOBBY_TYPE_FRIENDS_ONLY, Lobby.MAX_MEMBERS)
	else:
		_steam.connect("lobby_joined", _on_lobby_joined)
		_steam.joinLobby(lobby_id)
	return OK


func stop() -> void:
	if _steam != null:
		for event in [["lobby_created", _on_lobby_created], ["lobby_joined", _on_lobby_joined]]:
			if _steam.is_connected(event[0], event[1]):
				_steam.disconnect(event[0], event[1])
		if lobby_id != 0:
			_steam.leaveLobby(lobby_id)
			_steam.clearRichPresence()
		lobby_id = 0
	super.stop()


func describe() -> String:
	return "hosting a Steam friends lobby" if mode == Mode.HOST else "in a friend's Steam lobby"


func local_display_name() -> String:
	return _steam.getPersonaName() if _steam != null else super.local_display_name()


func can_invite() -> bool:
	return _steam != null and lobby_id != 0


func invite() -> void:
	if can_invite():
		_steam.activateGameOverlayInviteDialog(lobby_id)


func _on_lobby_created(result: int, created_id: int) -> void:
	if result != RESULT_OK:
		failed.emit("Steam could not create a lobby (result %d)" % result)
		return
	lobby_id = created_id
	_steam.setLobbyJoinable(lobby_id, true)
	_advertise()
	var peer := _platform.create_peer()
	var error: Error = peer.call(&"host_with_lobby", lobby_id)
	if error != OK:
		failed.emit("Could not host the Steam lobby: %s" % error_string(error))
		return
	_use_peer(peer)
	_enter()


func _on_lobby_joined(joined_id: int, _permissions: int, _locked: bool, response: int) -> void:
	if joined_id != lobby_id:
		return
	_steam.disconnect("lobby_joined", _on_lobby_joined)
	if response != ENTER_SUCCESS:
		lobby_id = 0  # Not in it: nothing to leave.
		failed.emit("The party is full" if response == ENTER_FULL else "Could not join the Steam lobby (response %d)" % response)
		return
	_advertise()
	var peer := _platform.create_peer()
	var error: Error = peer.call(&"connect_to_lobby", lobby_id)
	if error != OK:
		failed.emit("Could not connect to the Steam lobby: %s" % error_string(error))
		return
	_use_peer(peer)  # started follows once the host is reached.


## Lets friends join from the friends list ("Join game"), through any member.
func _advertise() -> void:
	_steam.setRichPresence("connect", "%s %d" % [SteamPlatform.CONNECT_ARGUMENT, lobby_id])


func _on_peer_disconnected(peer_id: int) -> void:
	super._on_peer_disconnected(peer_id)
	# Members connect to each other directly, so losing the host may not
	# end the connection as a whole: the party is over all the same.
	if peer_id == 1 and mode == Mode.CLIENT:
		failed.emit("The host closed the session")
