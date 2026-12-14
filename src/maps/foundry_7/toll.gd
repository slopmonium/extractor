class_name Toll
extends Node
## The Bell: as a raid runs out, the Lantern pulses and the whole foundry
## rings, at set times. Every machine counts the beats from the raid's own
## clock; whoever joins mid-raid doesn't hear the ones already past.

## A beat rang now; index counts from 0.
signal rang(index: int)

## When each beat rings, in seconds left in the raid, latest first.
@export var beats_at: PackedFloat32Array = [300.0, 60.0]
## What everyone is told as each beat rings.
@export var announcements: PackedStringArray = [
	"The Bell tolls · the airlock is open",
	"The Bell tolls again · one minute left",
]

## How many beats have rung in this raid.
var count := 0

var _raid: Raid
var _map: GameMap
var _listening := false


func attach(raid: Raid, map: GameMap) -> void:
	_raid = raid
	_map = map


func _process(_delta: float) -> void:
	if _raid == null or not _raid.is_running():
		_listening = false
		count = 0
		return
	var now := _count_at(_raid.time_left)
	if not _listening:
		_listening = true
		count = now
		return
	while count < now:
		count += 1
		rang.emit(count - 1)
		if count - 1 < announcements.size():
			_map.announce(announcements[count - 1])


func _count_at(seconds_left: float) -> int:
	var rung := 0
	for at in beats_at:
		if seconds_left <= at:
			rung += 1
	return rung
