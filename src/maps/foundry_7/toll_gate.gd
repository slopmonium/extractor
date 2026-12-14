class_name TollGate
extends Node
## Keeps an extraction zone closed until the Toll has rung enough times in
## the running raid.

@export var toll: Toll
@export var zone: ExtractionZone
## Opens once this many beats have rung.
@export var opens_after := 1

var _raid: Raid


func attach(raid: Raid, _map: GameMap) -> void:
	_raid = raid


func _process(_delta: float) -> void:
	zone.enabled = _raid != null and _raid.is_running() and toll.count >= opens_after
