class_name Session
extends Node
## How this game instance takes part in a match.
##
## A session owns the transport (the MultiplayerPeer) and reports who is
## playing. Gameplay code asks the session, never the transport, so offline,
## ENet and future transports are interchangeable. Subclasses override
## start() and describe().

## A player's machine joined the match. Also emitted for this machine.
signal peer_joined(peer_id: int)
## A player's machine left the match.
signal peer_left(peer_id: int)
## The session could not start or lost its connection.
signal failed(reason: String)

var _peer: MultiplayerPeer


## Sets up the transport and starts emitting peer_joined. Returns OK or the
## error that prevented it.
func start() -> Error:
	return ERR_UNAVAILABLE


## Tears the transport down. Safe to call more than once, and leaves alone a
## transport that another session has set up since.
func stop() -> void:
	if _peer == null:
		return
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


func _exit_tree() -> void:
	stop()


## Makes peer the tree's transport, owned by this session.
func _use_peer(peer: MultiplayerPeer) -> void:
	_peer = peer
	multiplayer.multiplayer_peer = peer
