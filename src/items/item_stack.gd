class_name ItemStack
extends RefCounted
## Some of one item, held in one slot: how many and, for items that wear,
## how worn.

var definition: ItemDefinition
var count := 1
## What wear is left, for items with durability; 0 otherwise.
var durability := 0.0


static func of(item: ItemDefinition, how_many := 1) -> ItemStack:
	var stack := ItemStack.new()
	stack.definition = item
	stack.count = how_many
	stack.durability = item.max_durability()
	return stack


## What it is worth; worn items lose value as they wear.
func value() -> int:
	if definition.has_durability() and definition.max_durability() > 0.0:
		return roundi(definition.value * count * durability / definition.max_durability())
	return definition.value * count


## How many more of the same item this stack could take.
func room() -> int:
	return 0 if definition.has_durability() else definition.max_stack - count


## Moves as many of other into this stack as fit; returns how many moved.
func absorb(other: ItemStack) -> int:
	if other.definition != definition:
		return 0
	var moved := mini(room(), other.count)
	count += moved
	other.count -= moved
	return moved


func to_dict() -> Dictionary:
	var data := {"id": String(definition.id), "count": count}
	if definition.has_durability():
		data["durability"] = durability
	return data


## Null when the item no longer exists.
static func from_dict(data: Dictionary, catalog: ItemCatalog) -> ItemStack:
	var item := catalog.find(StringName(data.get("id", "")))
	if item == null:
		push_warning("Unknown item %s dropped from the stash" % data.get("id"))
		return null
	var stack := ItemStack.of(item, clampi(int(data.get("count", 1)), 1, item.max_stack))
	if item.has_durability():
		stack.durability = clampf(float(data.get("durability", item.max_durability())), 0.0, item.max_durability())
	return stack
