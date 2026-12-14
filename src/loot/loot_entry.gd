class_name LootEntry
extends Resource
## One line of a loot table: an item, how likely it is against the table's
## other lines, and how many come in one find.

@export var item: ItemDefinition
@export var weight := 1.0
@export var min_count := 1
@export var max_count := 1
