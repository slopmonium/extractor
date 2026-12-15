class_name Kit
extends RefCounted
## What one player takes into a raid: the gear they wear (weapon, armor,
## pack) and the stacks they carry. Enforces the slot rules and nothing else.

signal changed

## Carry slots without a pack.
const BASE_CARRY := 4
const WORN_SLOTS: Array[StringName] = [&"weapon", &"armor", &"pack"]

var _worn: Dictionary[StringName, ItemStack] = {}
## One entry per carry slot; null where a slot is empty.
var _carried: Array[ItemStack] = []
## Stacks left without a slot, until spill() collects them.
var _spilled: Array[ItemStack] = []


func _init() -> void:
	_carried.resize(BASE_CARRY)


func worn(slot: StringName) -> ItemStack:
	return _worn.get(slot)


func weapon() -> WeaponItem:
	var stack := worn(&"weapon")
	return stack.definition as WeaponItem if stack != null else null


func capacity() -> int:
	var pack := worn(&"pack")
	return BASE_CARRY + ((pack.definition as PackItem).extra_slots if pack != null else 0)


## The carry slots, empty ones as null. Don't change the array.
func carried() -> Array[ItemStack]:
	return _carried


func carried_at(index: int) -> ItemStack:
	return _carried[index] if index >= 0 and index < _carried.size() else null


## Puts stack on, returning what was worn there before (or null). Fails,
## returning stack itself, for items that aren't worn. Taking a pack off can
## leave stacks with no slot: collect them with spill().
func wear(stack: ItemStack) -> ItemStack:
	var slot := stack.definition.worn_slot()
	if slot.is_empty():
		return stack
	var previous: ItemStack = _worn.get(slot)
	_worn[slot] = stack
	_fit_carry()
	changed.emit()
	return previous


func take_off(slot: StringName) -> ItemStack:
	var stack: ItemStack = _worn.get(slot)
	if stack != null:
		_worn.erase(slot)
		_fit_carry()
		changed.emit()
	return stack


## Carries as much of stack as fits, topping up stacks of the same item
## first. stack.count is what is left over.
func carry(stack: ItemStack) -> void:
	for slot in _carried:
		if slot != null and stack.count > 0:
			slot.absorb(stack)
	for index in _carried.size():
		if _carried[index] == null and stack.count > 0:
			_carried[index] = ItemStack.of(stack.definition, 0)
			_carried[index].durability = stack.durability
			if stack.definition.has_durability():
				_carried[index].count = 1
				stack.count -= 1
			else:
				_carried[index].absorb(stack)
	changed.emit()


## Uses up one of item from the carried stacks, emptying the slot when it
## was the last. Returns false when none is carried.
func use_up(item: ItemDefinition) -> bool:
	for index in _carried.size():
		var stack := _carried[index]
		if stack != null and stack.definition == item:
			stack.count -= 1
			if stack.count <= 0:
				_carried[index] = null
			changed.emit()
			return true
	return false


## Tells listeners a stack in the kit changed in place, e.g. armor wore down.
func touch() -> void:
	changed.emit()


## Whether carry() would take any of stack.
func has_room_for(stack: ItemStack) -> bool:
	return _carried.any(func(slot: ItemStack) -> bool:
		return slot == null or (slot.definition == stack.definition and slot.room() > 0))


## Carry slots in use.
func used_slots() -> int:
	return _carried.size() - _carried.count(null)


func take_carried(index: int) -> ItemStack:
	var stack := carried_at(index)
	if stack != null:
		_carried[index] = null
		changed.emit()
	return stack


## Takes back what no longer has a slot after a pack came off.
func spill() -> Array[ItemStack]:
	var out := _spilled.duplicate()
	_spilled.clear()
	return out


## Everything in the kit, worn and carried.
func stacks() -> Array[ItemStack]:
	var out: Array[ItemStack] = []
	for slot in WORN_SLOTS:
		if _worn.has(slot):
			out.append(_worn[slot])
	for stack in _carried:
		if stack != null:
			out.append(stack)
	return out


func value() -> int:
	var total := 0
	for stack in stacks():
		total += stack.value()
	return total


func clear() -> void:
	_worn.clear()
	_carried.clear()
	_carried.resize(BASE_CARRY)
	_spilled.clear()
	changed.emit()


func to_dict() -> Dictionary:
	var worn := {}
	for slot in _worn:
		worn[String(slot)] = _worn[slot].to_dict()
	var carried := []
	for stack in _carried:
		carried.append(stack.to_dict() if stack != null else null)
	return {"worn": worn, "carried": carried}


## Stacks that no longer exist or don't fit come back in spill().
func load_dict(data: Dictionary, catalog: ItemCatalog) -> void:
	clear()
	var worn: Dictionary = data.get("worn", {})
	for slot in WORN_SLOTS:
		if worn.has(String(slot)):
			var stack := ItemStack.from_dict(worn[String(slot)], catalog)
			if stack != null and stack.definition.worn_slot() == slot:
				_worn[slot] = stack
	_fit_carry()
	var carried: Array = data.get("carried", [])
	for index in carried.size():
		if carried[index] is Dictionary:
			var stack := ItemStack.from_dict(carried[index], catalog)
			if stack == null:
				continue
			if index < _carried.size() and _carried[index] == null:
				_carried[index] = stack
			else:
				_spilled.append(stack)
	changed.emit()



## Resizes the carry slots to capacity, moving stacks from lost slots into
## free ones or, when none are free, aside for spill().
func _fit_carry() -> void:
	var size := capacity()
	var lost: Array[ItemStack] = []
	for index in range(size, _carried.size()):
		if _carried[index] != null:
			lost.append(_carried[index])
	_carried.resize(size)
	for stack in lost:
		var free := _carried.find(null)
		if free == -1:
			_spilled.append(stack)
		else:
			_carried[free] = stack
