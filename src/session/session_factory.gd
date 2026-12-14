class_name SessionFactory
extends RefCounted
## Creates the session this instance plays in: from the menu (solo, Steam,
## direct connect) or from the command-line arguments that come after "--":
##
##     (none)                   none: start at the main menu
##     --host[=PORT]            host an ENet session (desktop only)
##     --join=ADDRESS[:PORT]    join an ENet session (desktop only)
##
## Web builds are always offline: browsers can't open UDP sockets.

const ENET_SESSION_SCRIPT := "res://src/session/enet_session.gd"


static func from_arguments(args: PackedStringArray) -> Session:
	for arg in args:
		if arg == "--host" or arg.begins_with("--host="):
			return host(_port_after(arg, "="))
		if arg.begins_with("--join="):
			return join(arg.trim_prefix("--join="))
	return null


## Solo play: a session with only this machine in it.
static func offline() -> Session:
	return OfflineSession.new()


## Hosts on port, or the default port when 0.
static func host(port := 0) -> Session:
	return _enet_session(true, "", port)


## Joins "ADDRESS" or "ADDRESS:PORT".
static func join(target: String) -> Session:
	var address := target.get_slice(":", 0).strip_edges()
	return _enet_session(false, address, _port_after(target, ":"))


## Hosts a friends-only Steam lobby.
static func steam_host(platform: SteamPlatform) -> Session:
	return SteamSession.new(platform, true)


## Joins a friend's Steam lobby.
static func steam_join(platform: SteamPlatform, lobby_id: int) -> Session:
	return SteamSession.new(platform, false, lobby_id)


## True when this build can play over ENet.
static func supports_enet() -> bool:
	return not OS.has_feature("web") and ClassDB.class_exists(&"ENetMultiplayerPeer")


static func _enet_session(hosting: bool, address: String, port: int) -> Session:
	if not supports_enet():
		push_warning("ENet is not available in this build; playing offline.")
		return offline()
	var session: Session = load(ENET_SESSION_SCRIPT).new()
	session.set(&"mode", 0 if hosting else 1)
	if not address.is_empty():
		session.set(&"address", address)
	if port > 0:
		session.set(&"port", port)
	return session


static func _port_after(text: String, separator: String) -> int:
	if not text.contains(separator):
		return 0
	return text.get_slice(separator, text.count(separator)).to_int()
