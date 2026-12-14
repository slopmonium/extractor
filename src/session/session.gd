class_name Session
extends Node
## How this game instance takes part in a match.
##
## A session owns the transport (the MultiplayerPeer) and reports who is
## playing. Gameplay code asks the session, never the transport, so offline,
## ENet, Steam and future transports are interchangeable. Subclasses override
## start() and describe(), call _use_peer() with their transport, and
## _enter() once this machine is in.

## This machine is in the session: hosting, or connected to the host.
signal started
## A player's machine joined the match. Also emitted for this machine.
signal peer_joined(peer_id: int)
## A player's machine left the match.
signal peer_left(peer_id: int)
## The session could not start or lost its connection.
signal failed(reason: String)

var _peer: MultiplayerPeer


## Sets up the transport; started follows, now or once connected. Returns
## OK or the error that prevented it (failed is emitted too).
func start() -> Error:
	return ERR_UNAVAILABLE


## Tears the transport down. Safe to call more than once, and leaves alone a
## transport that another session has set up since.
func stop() -> void:
	if _peer == null:
		return
	_watch_multiplayer(false)
	_peer.close()
	if multiplayer.multiplayer_peer == _peer:
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	_peer = null


## The peer id of this machine.
func local_peer_id() -> int:
	return multiplayer.get_unique_id()


## True on the machine that runs the match: the host, or offline.
func is_authority() -> bool:
	return multiplayer.is_server()


## Every machine in the match, this one included.
func peer_ids() -> PackedInt32Array:
	var ids := multiplayer.get_peers()
	ids.insert(0, local_peer_id())
	return ids


## Round-trip time to peer_id in milliseconds, or -1 when unknown.
func round_trip_ms(_peer_id: int) -> int:
	return -1


## A short human-readable description, for logs and the UI.
func describe() -> String:
	return "none"


## The name this machine's player goes by in the lobby.
func local_display_name() -> String:
	var user := OS.get_environment("USERNAME" if OS.has_feature("windows") else "USER")
	return user.capitalize() if not user.is_empty() else "Raider"


## True when friends can be invited from inside the game.
func can_invite() -> bool:
	return false


## Opens the transport's invite dialog, if it has one.
func invite() -> void:
	pass


func _exit_tree() -> void:
	stop()


## Makes peer the tree's transport, owned by this session.
func _use_peer(peer: MultiplayerPeer) -> void:
	_peer = peer
	multiplayer.multiplayer_peer = peer
	_watch_multiplayer(true)


## Reports that this machine is in, once it is.
func _enter() -> void:
	started.emit()
	peer_joined.emit(local_peer_id())


## Why a connection attempt failed, for the failed signal.
func _connection_failed_reason() -> String:
	return "Could not connect"


func _watch_multiplayer(watching: bool) -> void:
	var api := multiplayer
	var links: Array[Array] = [
		[api.peer_connected, _on_peer_connected],
		[api.peer_disconnected, _on_peer_disconnected],
		[api.connected_to_server, _enter],
		[api.connection_failed, _on_connection_failed],
		[api.server_disconnected, _on_server_disconnected],
	]
	for link in links:
		var event: Signal = link[0]
		var handler: Callable = link[1]
		if watching and not event.is_connected(handler):
			event.connect(handler)
		elif not watching and event.is_connected(handler):
			event.disconnect(handler)


func _on_peer_connected(peer_id: int) -> void:
	peer_joined.emit(peer_id)


func _on_peer_disconnected(peer_id: int) -> void:
	peer_left.emit(peer_id)


func _on_connection_failed() -> void:
	failed.emit(_connection_failed_reason())


func _on_server_disconnected() -> void:
	failed.emit("The host closed the session")
