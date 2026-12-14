extends Session
## A match over ENet (UDP) by address: direct connect, for desktop builds.
## One machine hosts and plays; the others join it.
##
## Deliberately has no class_name and is loaded by path (SessionFactory): web
## builds leave the ENet module out, and this script must never be compiled
## there.

enum Mode { HOST, CLIENT }

const DEFAULT_PORT := 24565
## The host plus three: a party is at most four (Lobby.MAX_MEMBERS).
const MAX_CLIENTS := 3

var mode := Mode.HOST
var address := "127.0.0.1"
var port := DEFAULT_PORT


func start() -> Error:
	var peer := ENetMultiplayerPeer.new()
	var error: Error
	if mode == Mode.HOST:
		error = peer.create_server(port, MAX_CLIENTS)
	else:
		error = peer.create_client(address, port)
	if error != OK:
		failed.emit("Direct connect %s failed: %s" % [_mode_name(), error_string(error)])
		return error
	_use_peer(peer)
	if mode == Mode.HOST:
		_enter()
	return OK


func describe() -> String:
	if mode == Mode.HOST:
		return "hosting on port %d" % port
	return "joined %s:%d" % [address, port]


func round_trip_ms(peer_id: int) -> int:
	# Clients connect only to the host; others are reached through it.
	var enet := _peer as ENetMultiplayerPeer
	if enet == null or (mode == Mode.CLIENT and peer_id != 1) or not peer_id in multiplayer.get_peers():
		return -1
	var connection := enet.get_peer(peer_id)
	if connection == null:
		return -1
	return int(connection.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME))


func _connection_failed_reason() -> String:
	return "Could not connect to %s:%d" % [address, port]


func _mode_name() -> String:
	return "host" if mode == Mode.HOST else "join"
