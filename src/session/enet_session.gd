extends Session
## A match over ENet (UDP), for desktop builds. One machine hosts and plays;
## the others join it.
##
## Deliberately has no class_name and is loaded by path (SessionFactory): web
## builds leave the ENet module out, and this script must never be compiled
## there.

enum Mode { HOST, CLIENT }

const DEFAULT_PORT := 24565
const MAX_CLIENTS := 15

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
		failed.emit("ENet %s failed: %s" % [_mode_name(), error_string(error)])
		return error

	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	_use_peer(peer)

	if mode == Mode.HOST:
		peer_joined.emit(local_peer_id())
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


func _mode_name() -> String:
	return "host" if mode == Mode.HOST else "join"


func _on_peer_connected(peer_id: int) -> void:
	peer_joined.emit(peer_id)


func _on_peer_disconnected(peer_id: int) -> void:
	peer_left.emit(peer_id)


func _on_connected_to_server() -> void:
	peer_joined.emit(local_peer_id())


func _on_connection_failed() -> void:
	failed.emit("Could not connect to %s:%d" % [address, port])


func _on_server_disconnected() -> void:
	failed.emit("The host closed the session")
