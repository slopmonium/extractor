class_name LootCache
extends RefCounted
## What one player's copy of a container holds, and how far they have
## searched it. Items turn up one at a time while it is searched; rarer ones
## take longer. Once everything is found, a last sweep tells the player it
## is empty of surprises. Taking and putting back only touch the found
## items.

## Something turned up, the search ended, or found items moved. Not
## emitted for progress alone: poll progress() for that.
signal changed

## Extra seconds to find an item, by rarity.
const RARITY_DELAY: Array[float] = [0.0, 0.3, 0.7, 1.2]
## The last sweep, as a share of the base time.
const SWEEP_SHARE := 0.6

## The stacks this copy can hold once searched; puts beyond that fail.
var capacity := 8

var _hidden: Array[ItemStack] = []
var _found: Array[ItemStack] = []
var _base := 0.6
var _progress := 0.0
var _searched := false


## base: seconds to find a common item.
func _init(stacks: Array[ItemStack] = [], base := 0.6) -> void:
	_hidden = stacks.duplicate()
	_base = base
	capacity = maxi(capacity, stacks.size())


func found() -> Array[ItemStack]:
	return _found


func is_searched() -> bool:
	return _searched


## How far the current find is along, 0 to 1.
func progress() -> float:
	return clampf(_progress / _step_time(), 0.0, 1.0) if not _searched else 1.0


## Searches for delta seconds.
func search(delta: float) -> void:
	if _searched:
		return
	_progress += delta
	var turned_up := false
	while not _searched and _progress >= _step_time():
		_progress -= _step_time()
		turned_up = true
		if _hidden.is_empty():
			_searched = true
			_progress = 0.0
		else:
			_found.append(_hidden.pop_front())
	if turned_up:
		changed.emit()


## Hides more stacks in it, to be found by searching again.
func add(stacks: Array[ItemStack]) -> void:
	if stacks.is_empty():
		return
	_hidden.append_array(stacks)
	capacity = maxi(capacity, _found.size() + _hidden.size())
	if _searched:
		_searched = false
		_progress = 0.0
	changed.emit()


## Takes a found stack out.
func take(index: int) -> ItemStack:
	if index < 0 or index >= _found.size():
		return null
	var stack: ItemStack = _found.pop_at(index)
	changed.emit()
	return stack


## Drops found stacks emptied in place, e.g. by carrying them.
func tidy() -> void:
	_found = _found.filter(func(stack: ItemStack) -> bool: return stack.count > 0)
	changed.emit()


## Whether put() would take any of stack.
func has_room_for(stack: ItemStack) -> bool:
	if not _searched:
		return false
	if _found.size() < capacity:
		return true
	return _found.any(func(existing: ItemStack) -> bool: return existing.definition == stack.definition and existing.room() > 0)


## Puts as much of stack back as there is room for; stack.count is what is
## left over. Only into a copy that has been searched.
func put(stack: ItemStack) -> void:
	if not _searched:
		return
	for existing in _found:
		existing.absorb(stack)
	if stack.count > 0 and _found.size() < capacity:
		var placed := ItemStack.of(stack.definition, stack.count)
		placed.durability = stack.durability
		stack.count = 0
		_found.append(placed)
	changed.emit()


func value() -> int:
	var total := 0
	for stack in _found + _hidden:
		total += stack.value()
	return total


func _step_time() -> float:
	if _hidden.is_empty():
		return _base * SWEEP_SHARE
	return _base + RARITY_DELAY[_hidden.front().definition.rarity]
