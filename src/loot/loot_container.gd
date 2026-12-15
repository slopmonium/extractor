@tool
class_name LootContainer
extends Node3D
## Something in a map players search: a crate, a locker, a desk. Each raid,
## every player gets their own copy of its contents, rolled at random on
## their own machine and never sent anywhere. A sealed one starts each raid
## shut and empty until something stocks it. Using it opens it; what is
## shown and how is up to whoever listens to opened. Builds its own box and
## the area players aim at.

## This machine's player opened it.
signal opened(container: LootContainer)

const GROUP := &"loot_containers"

## What it holds, rolled anew for this player every raid.
@export var table: LootTable
## What it is called in prompts, e.g. "Locker".
@export var title := "Crate"
## Seconds to find a common item in it; bigger containers take longer.
@export var search_time := 0.6
@export var size := Vector3(1.0, 1.0, 1.0):
	set(value):
		size = value
		_rebuild()
@export var color := Color(0.45, 0.38, 0.3):
	set(value):
		color = value
		_rebuild()
## Shut each raid until stock() puts something in it.
@export var sealed := false
## What a player looking at it is told while it is shut.
@export var sealed_prompt := "Sealed"

## This player's copy; null outside a raid they are in.
var cache: LootCache
## Whether this player is searching it now (it is open in front of them).
var searching := false:
	set(value):
		searching = value
		set_process(value)

var _raid: Raid
var _shut := false
var _block: GreyboxBlock
var _pickup: Interactable
var _shape: CollisionShape3D


func _ready() -> void:
	add_to_group(GROUP)
	add_to_group(GameMap.FEATURE_GROUP)
	_rebuild()
	set_process(false)
	if not Engine.is_editor_hint():
		_pickup.used.connect(func(_player: Player) -> void: opened.emit(self))
		_show()


func _process(delta: float) -> void:
	if cache != null:
		cache.search(delta)


func attach(raid: Raid, _map: GameMap) -> void:
	_raid = raid
	raid.state_changed.connect(_on_raid_state_changed)
	_on_raid_state_changed()


func _on_raid_state_changed() -> void:
	var inside := _raid.is_running() and _raid.is_participant(multiplayer.get_unique_id())
	if inside and cache == null:
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		var stacks: Array[ItemStack] = []
		if table != null:
			stacks = table.roll(rng)
		cache = LootCache.new(stacks, search_time)
		cache.changed.connect(_show)
		_shut = sealed
	elif not inside:
		cache = null
		searching = false
	_show()


## Hides stacks in this player's copy and opens it if it was shut. Does
## nothing outside a raid this player is in.
func stock(stacks: Array[ItemStack]) -> void:
	if cache == null:
		return
	_shut = false
	cache.add(stacks)
	_show()


## Whether it is shut until stocked.
func is_shut() -> bool:
	return cache != null and _shut


func _show() -> void:
	if _pickup == null:
		return
	_pickup.usable = cache != null and not _shut
	_pickup.unusable_prompt = sealed_prompt if is_shut() else ""
	if cache == null:
		return
	if not cache.is_searched():
		_pickup.prompt = "Search " + title.to_lower()
	elif cache.found().is_empty():
		_pickup.prompt = "Open %s (empty)" % title.to_lower()
	else:
		_pickup.prompt = "Open " + title.to_lower()


func _rebuild() -> void:
	if not is_node_ready():
		return
	if _block == null:
		_block = GreyboxBlock.new()
		_pickup = Interactable.new()
		_shape = CollisionShape3D.new()
		_pickup.add_child(_shape)
		# Internal children: generated, never saved into the scene.
		add_child(_block, false, Node.INTERNAL_MODE_FRONT)
		add_child(_pickup, false, Node.INTERNAL_MODE_FRONT)
	_block.size = size
	_block.color = color
	var shape := BoxShape3D.new()
	shape.size = size + Vector3.ONE * 0.1
	_shape.shape = shape
