class_name NetDebugOverlay
extends Label
## A toggleable (net_debug action, F3) readout of the session: this
## machine's peer id and every other peer with its ping (ENet's smoothed
## estimate, which settles over the first seconds; "n/a" where the session
## has none, e.g. between ENet clients, which only reach each other via the
## host).

const REFRESH_INTERVAL := 0.25

var session: Session

var _refresh_in := 0.0


func _ready() -> void:
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"net_debug"):
		visible = not visible
		_refresh_in = 0.0
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_refresh_in -= delta
	if not visible or _refresh_in > 0.0:
		return
	_refresh_in = REFRESH_INTERVAL
	text = _describe()


func _describe() -> String:
	if session == null or not is_instance_valid(session):
		return "no session"
	var lines := PackedStringArray(["peer %d (you)" % session.local_peer_id()])
	for peer_id in multiplayer.get_peers():
		var ping := session.round_trip_ms(peer_id)
		lines.append("peer %d  %s" % [peer_id, "%d ms" % ping if ping >= 0 else "ping n/a"])
	return "\n".join(lines)
