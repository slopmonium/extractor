class_name ItemCatalog
extends Resource
## Every item in the game, found by id (stashes are saved as ids).

@export var items: Array[ItemDefinition] = []
## Given whenever a player has no weapon at all, so nobody is locked out.
@export var starter_weapon: WeaponItem
## What a new player's stash starts with, besides the starter weapon (worn).
@export var new_player_items: Array[ItemDefinition] = []

var _by_id: Dictionary[StringName, ItemDefinition] = {}


func find(id: StringName) -> ItemDefinition:
	if _by_id.size() != items.size():
		_by_id.clear()
		for item in items:
			_by_id[item.id] = item
	return _by_id.get(id)
