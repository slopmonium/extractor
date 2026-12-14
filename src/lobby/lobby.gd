class_name Lobby
extends Node
## The party between raids: who is in the session, by name, and who is ready.
##
## The host keeps the list and sends all of it to every machine whenever it
## changes; the others ask the host to add them (once connected) and to
## change their ready flag. The host needs no ready flag: it begins the raid.

## The list changed, on any machine.
signal changed

const HOST_ID := 1
## The host plus three friends.
const MAX_MEMBERS := 4
const MAX_NAME_LENGTH := 24

## peer id -> {"name": String, "ready": bool}, in joining order.
var _members: Dictionary[int, Dictionary] = {}
var _session: Session


## Joins the lobby of session once this machine is in it, and drops whoever
## leaves.
func follow(session: Session) -> void:
	_session = session
	session.started.connect(_introduce_self)
	session.peer_left.connect(_on_peer_left)


## Forgets everyone on this machine only, e.g. when leaving a session.
func clear() -> void:
	_session = null
	_members.clear()
	changed.emit()


func member_ids() -> PackedInt32Array:
	return PackedInt32Array(_members.keys())


func has_member(peer_id: int) -> bool:
	return _members.has(peer_id)


func name_of(peer_id: int) -> String:
	return _members.get(peer_id, {}).get("name", "")


func is_ready(peer_id: int) -> bool:
	return peer_id == HOST_ID or _members.get(peer_id, {}).get("ready", false)


## True when every member but the host has readied up.
func is_everyone_ready() -> bool:
	return _members.keys().all(is_ready)


## Asks the host to set this machine's ready flag.
func set_ready(ready: bool) -> void:
	_request_ready.rpc_id(HOST_ID, ready)


## Host only: clears every ready flag, e.g. after a raid.
func reset_ready() -> void:
	if not is_multiplayer_authority():
		return
	for member: Dictionary in _members.values():
		member.ready = false
	_broadcast()


func _introduce_self() -> void:
	_introduce.rpc_id(HOST_ID, _session.local_display_name())


func _on_peer_left(peer_id: int) -> void:
	if is_multiplayer_authority() and _members.erase(peer_id):
		_broadcast()


func _broadcast() -> void:
	var packed: Array = []
	for peer_id in _members:
		packed.append([peer_id, _members[peer_id].name, _members[peer_id].ready])
	_set_members.rpc(packed)


@rpc("any_peer", "call_local", "reliable")
func _introduce(display_name: String) -> void:
	if not is_multiplayer_authority():
		return
	var peer_id := multiplayer.get_remote_sender_id()
	if not _members.has(peer_id) and _members.size() >= MAX_MEMBERS:
		return  # The transport limits the party too; this is a backstop.
	var clean := display_name.strip_edges().left(MAX_NAME_LENGTH)
	_members[peer_id] = {"name": clean if not clean.is_empty() else "Raider %d" % peer_id, "ready": false}
	_broadcast()


@rpc("any_peer", "call_local", "reliable")
func _request_ready(ready: bool) -> void:
	var peer_id := multiplayer.get_remote_sender_id()
	if is_multiplayer_authority() and _members.has(peer_id):
		_members[peer_id].ready = ready
		_broadcast()


@rpc("authority", "call_local", "reliable")
func _set_members(packed: Array) -> void:
	_members.clear()
	for entry: Array in packed:
		_members[int(entry[0])] = {"name": str(entry[1]), "ready": bool(entry[2])}
	changed.emit()
