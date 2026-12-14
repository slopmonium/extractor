class_name SessionFactory
extends RefCounted
## Chooses how this instance plays, from the command-line arguments that come
## after "--":
##
##     (none)                   offline
##     --host[=PORT]            host an ENet session (desktop only)
##     --join=ADDRESS[:PORT]    join an ENet session (desktop only)
##
## Web builds are always offline: browsers can't open UDP sockets.

const ENET_SESSION_SCRIPT := "res://src/session/enet_session.gd"


static func from_arguments(args: PackedStringArray) -> Session:
	for arg in args:
		if arg == "--host" or arg.begins_with("--host="):
			return _enet_session(true, "", _port_after(arg, "="))
		if arg.begins_with("--join="):
			var target := arg.trim_prefix("--join=")
			var host := target.get_slice(":", 0)
			return _enet_session(false, host, _port_after(target, ":"))
	return OfflineSession.new()


## True when this build can play over ENet.
static func supports_enet() -> bool:
	return not OS.has_feature("web") and ClassDB.class_exists(&"ENetMultiplayerPeer")


static func _enet_session(host: bool, address: String, port: int) -> Session:
	if not supports_enet():
		push_warning("ENet is not available in this build; playing offline.")
		return OfflineSession.new()
	var session: Session = load(ENET_SESSION_SCRIPT).new()
	session.set(&"mode", 0 if host else 1)
	if not address.is_empty():
		session.set(&"address", address)
	if port > 0:
		session.set(&"port", port)
	return session


static func _port_after(text: String, separator: String) -> int:
	if not text.contains(separator):
		return 0
	return text.get_slice(separator, text.count(separator)).to_int()
