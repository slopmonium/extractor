class_name EscapePod
extends Node
## The Executive Suite's escape pod: an extraction for everyone, closed until
## its power is back on (the breaker in the Server Chapel) and the pod key is
## in its console. The host decides both and tells everyone; each raid starts
## with neither.

@export var key: PodKey
@export var breaker: Interactable
@export var console: Interactable
@export var zone: ExtractionZone
## Lit green once power is back. Optional.
@export var power_lamp: GreyboxBlock
## Lit green once the key is in. Optional.
@export var key_lamp: GreyboxBlock
@export var off_color := Color(0.75, 0.2, 0.22)
@export var on_color := Color(0.3, 0.76, 0.54)

var powered := false
var keyed := false

var _raid: Raid
var _map: GameMap


func attach(raid: Raid, map: GameMap) -> void:
	_raid = raid
	_map = map
	raid.started.connect(func() -> void: _set_state.rpc(false, false))
	raid.state_changed.connect(_show)


func _ready() -> void:
	breaker.used.connect(func(_player: Player) -> void: _request_power.rpc_id(1))
	console.used.connect(func(_player: Player) -> void: _request_key.rpc_id(1))
	key.changed.connect(_show)
	multiplayer.peer_connected.connect(_on_peer_connected)
	_show()


func is_ready() -> bool:
	return powered and keyed


func _on_peer_connected(peer_id: int) -> void:
	if is_multiplayer_authority():
		_set_state.rpc_id(peer_id, powered, keyed)


@rpc("any_peer", "call_local", "reliable")
func _request_power() -> void:
	if is_multiplayer_authority() and _raid.is_running() and not powered:
		_set_state.rpc(true, keyed)


@rpc("any_peer", "call_local", "reliable")
func _request_key() -> void:
	var sender := multiplayer.get_remote_sender_id()
	if is_multiplayer_authority() and _raid.is_running() and not keyed and key.holder == sender:
		key.consume()
		_set_state.rpc(powered, true)


@rpc("authority", "call_local", "reliable")
func _set_state(is_powered: bool, is_keyed: bool) -> void:
	var was_ready := is_ready()
	var news := ""
	if is_powered and not powered:
		news = "Power restored to the escape pod"
	if is_keyed and not keyed:
		news = "The pod key is in"
	powered = is_powered
	keyed = is_keyed
	_show()
	if is_ready() and not was_ready:
		news = "The escape pod is ready"
	if not news.is_empty() and _raid.is_running():
		_map.announce(news)


func _show() -> void:
	var running := _raid != null and _raid.is_running()
	zone.enabled = running and is_ready()
	breaker.usable = running and not powered
	console.usable = running and not keyed and key.is_carried_here()
	console.unusable_prompt = "Needs the pod key" if running and not keyed else ""
	if power_lamp != null:
		power_lamp.color = on_color if powered else off_color
	if key_lamp != null:
		key_lamp.color = on_color if keyed else off_color
