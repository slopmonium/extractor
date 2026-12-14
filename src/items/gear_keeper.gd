class_name GearKeeper
extends Node
## This machine's player's gear: their stash, the kit they ready from it in
## the lobby, and what a raid does to that kit (kept on extraction, lost
## otherwise). Saves after every change. Knows nothing about raids or
## screens: RaidStakes and the loadout screen call it.

signal changed
## The kit came out of a raid, worth this many marks.
signal kept(value: int)

@export var catalog: ItemCatalog

var stash := Stash.new()

var _store: StashStore


## Loads the player's stash from store, or starts a new one.
func open(store: StashStore) -> void:
	_store = store
	stash = Stash.new()
	if not store.load_into(stash, catalog):
		for item in catalog.new_player_items:
			stash.add(ItemStack.of(item))
	if stash.at_risk:
		# The game quit during a raid: that kit never came out.
		stash.kit.clear()
		stash.at_risk = false
	_ensure_weapon()
	_save()


func kit() -> Kit:
	return stash.kit


func wear_from_stash(index: int) -> void:
	var stack := stash.take(index)
	if stack == null:
		return
	if stack.definition.worn_slot().is_empty():
		stash.add(stack)
		return
	stash.add(stash.kit.wear(stack))
	_settle()


func carry_from_stash(index: int) -> void:
	var stack := stash.take(index)
	if stack == null:
		return
	stash.kit.carry(stack)
	stash.add(stack)  # Whatever didn't fit.
	_settle()


func take_off(slot: StringName) -> void:
	stash.add(stash.kit.take_off(slot))
	_settle()


func uncarry(index: int) -> void:
	stash.add(stash.kit.take_carried(index))
	_settle()


## The kit goes into a raid: from now on it is lost unless kept.
func stake() -> void:
	stash.at_risk = true
	_settle()


## Came out: what was carried goes into the stash, worn gear stays on.
func keep() -> void:
	var value := stash.kit.value()
	stash.at_risk = false
	for index in stash.kit.capacity():
		stash.add(stash.kit.take_carried(index))
	_settle()
	kept.emit(value)


## Didn't come out: everything in the kit is gone.
func forfeit() -> void:
	stash.at_risk = false
	stash.kit.clear()
	_ensure_weapon()
	_settle()


func _settle() -> void:
	for stack in stash.kit.spill():
		stash.add(stack)
	_save()
	changed.emit()


## Nobody is ever left without a gun: with none at all, the starter weapon
## is given, and worn if the weapon slot is empty.
func _ensure_weapon() -> void:
	if stash.has_weapon() or catalog.starter_weapon == null:
		return
	var gun := ItemStack.of(catalog.starter_weapon)
	if stash.kit.weapon() == null:
		stash.kit.wear(gun)
	else:
		stash.add(gun)


func _save() -> void:
	if _store != null:
		_store.save(stash)
