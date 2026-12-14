class_name ExtractionZone
extends Area3D
## A place to leave the raid: a living player who stays inside for
## extract_time is done. Only tracks the players this machine controls;
## what extracting means is up to whoever listens.

## How far along this machine's player is, from 0 to 1. 0 also on leaving.
signal progress_changed(fraction: float)
## A player of this machine stayed long enough.
signal completed(player: Player)

@export var extract_time := 5.0

var _inside: Dictionary[Player, float] = {}


func _ready() -> void:
	add_to_group(&"extraction_zones")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _physics_process(delta: float) -> void:
	for player in _inside.keys():
		if not is_instance_valid(player) or not player.is_inside_tree():
			_inside.erase(player)
			progress_changed.emit(0.0)
			continue
		var held := 0.0 if player.health.is_dead else _inside[player] + delta
		_inside[player] = held
		progress_changed.emit(minf(held / extract_time, 1.0))
		if held >= extract_time:
			_inside.erase(player)
			completed.emit(player)


func _on_body_entered(body: Node3D) -> void:
	var player := body as Player
	if player != null and player.is_multiplayer_authority():
		_inside[player] = 0.0


func _on_body_exited(body: Node3D) -> void:
	var player := body as Player
	if player != null and _inside.erase(player):
		progress_changed.emit(0.0)
