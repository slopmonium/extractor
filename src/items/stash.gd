class_name Stash
extends RefCounted
## Everything one player owns: the items kept between raids, and the kit
## they have ready from them.

signal changed

## Kept items, in the order they came in.
var items: Array[ItemStack] = []
var kit := Kit.new()
## True from when the kit goes into a raid until the raid is settled. A
## stash saved like this lost its kit (the game quit during a raid).
var at_risk := false


## Keeps stack, topping up stacks of the same item first.
func add(stack: ItemStack) -> void:
	if stack == null or stack.count <= 0:
		return
	for kept in items:
		kept.absorb(stack)
		if stack.count == 0:
			break
	if stack.count > 0:
		items.append(stack)
	changed.emit()


func take(index: int) -> ItemStack:
	if index < 0 or index >= items.size():
		return null
	var stack := items[index]
	items.remove_at(index)
	changed.emit()
	return stack


## Everything owned, kept and in the kit.
func value() -> int:
	var total := kit.value()
	for stack in items:
		total += stack.value()
	return total


func has_weapon() -> bool:
	if kit.weapon() != null:
		return true
	for stack in items:
		if stack.definition is WeaponItem:
			return true
	return false


func to_dict() -> Dictionary:
	var kept := []
	for stack in items:
		kept.append(stack.to_dict())
	return {"version": 1, "at_risk": at_risk, "items": kept, "kit": kit.to_dict()}


func load_dict(data: Dictionary, catalog: ItemCatalog) -> void:
	items.clear()
	at_risk = bool(data.get("at_risk", false))
	for entry: Variant in data.get("items", []):
		if entry is Dictionary:
			add(ItemStack.from_dict(entry, catalog))
	kit.load_dict(data.get("kit", {}), catalog)
	for stack in kit.spill():
		add(stack)
	changed.emit()
