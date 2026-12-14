class_name LootMoves
extends RefCounted
## The moves a player makes with their kit during a raid, with or without a
## container open. Nothing is ever dropped: a move that doesn't fit isn't
## made. Every move returns whether it was.


## From the container: worn if it is gear for an empty slot, else carried
## (as much as fits).
static func take(cache: LootCache, index: int, kit: Kit) -> bool:
	if index < 0 or index >= cache.found().size():
		return false
	var stack := cache.found()[index]
	var slot := stack.definition.worn_slot()
	if not slot.is_empty() and kit.worn(slot) == null:
		kit.wear(cache.take(index))
		return true
	if not kit.has_room_for(stack):
		return false
	kit.carry(stack)
	cache.tidy()
	return true


## A carried stack back into the container (as much as fits).
static func put_back(kit: Kit, index: int, cache: LootCache) -> bool:
	var stack := kit.carried_at(index)
	if stack == null or not cache.has_room_for(stack):
		return false
	kit.take_carried(index)
	cache.put(stack)
	if stack.count > 0:
		kit.carry(stack)
	return true


## Worn gear off: into the container when one is open, else into a free
## carry slot. A pack only comes off if what it carries still fits.
static func take_off(kit: Kit, slot: StringName, cache: LootCache) -> bool:
	var stack := kit.worn(slot)
	if stack == null:
		return false
	var lost_slots := (stack.definition as PackItem).extra_slots if stack.definition is PackItem else 0
	var capacity_after := kit.capacity() - lost_slots
	if cache != null:
		if not cache.has_room_for(stack) or kit.used_slots() > capacity_after:
			return false
		cache.put(kit.take_off(slot))
		return true
	if kit.used_slots() + 1 > capacity_after:
		return false
	kit.carry(kit.take_off(slot))
	return true


## A carried piece of gear on, swapping with what was worn, as long as
## everything carried still fits afterwards.
static func wear(kit: Kit, index: int) -> bool:
	var stack := kit.carried_at(index)
	if stack == null:
		return false
	var slot := stack.definition.worn_slot()
	if slot.is_empty():
		return false
	var previous := kit.worn(slot)
	var capacity_after := kit.capacity()
	if stack.definition is PackItem:
		capacity_after = Kit.BASE_CARRY + (stack.definition as PackItem).extra_slots
	var used_after := kit.used_slots() - 1 + (1 if previous != null else 0)
	if used_after > capacity_after:
		return false
	kit.take_carried(index)
	previous = kit.wear(stack)
	if previous != null:
		kit.carry(previous)
	return true
