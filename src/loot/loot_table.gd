class_name LootTable
extends Resource
## What a kind of container can hold: weighted entries, how many finds it
## has, and how often it has none. Rolls are random every time.

@export var entries: Array[LootEntry] = []
@export var min_finds := 1
@export var max_finds := 3
## The chance that a roll finds nothing at all.
@export_range(0.0, 1.0) var empty_chance := 0.15


## A fresh set of stacks. Finds of the same item share a stack while it has
## room.
func roll(rng: RandomNumberGenerator) -> Array[ItemStack]:
	var out: Array[ItemStack] = []
	if entries.is_empty() or rng.randf() < empty_chance:
		return out
	for find in rng.randi_range(min_finds, max_finds):
		var entry := _pick(rng)
		var stack := ItemStack.of(entry.item, clampi(rng.randi_range(entry.min_count, entry.max_count), 1, entry.item.max_stack))
		for existing in out:
			existing.absorb(stack)
		if stack.count > 0:
			out.append(stack)
	return out


func _pick(rng: RandomNumberGenerator) -> LootEntry:
	var total := 0.0
	for entry in entries:
		total += entry.weight
	var point := rng.randf() * total
	for entry in entries:
		point -= entry.weight
		if point < 0.0:
			return entry
	return entries.back()
