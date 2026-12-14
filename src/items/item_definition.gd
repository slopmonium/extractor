class_name ItemDefinition
extends Resource
## What one kind of item is: data only, one resource file per item. Plain
## definitions are valuables, worth only their value; subclasses add what
## their category does.

enum Rarity { COMMON, UNCOMMON, RARE, RELIC }

## Saved in stashes: never change an item's id once players have it.
@export var id: StringName
@export var display_name := ""
@export var rarity := Rarity.COMMON
## Worth, in marks.
@export var value := 0
## How many fit in one stack (one slot).
@export_range(1, 99) var max_stack := 1


## The worn slot this item goes in, or &"" for items that are only carried.
func worn_slot() -> StringName:
	return &""


func category_name() -> String:
	return "Valuable"


## One line on what the item does, for lists.
func summary() -> String:
	return ""


## Whether a stack of this item keeps its own wear (and so never merges).
func has_durability() -> bool:
	return false


func max_durability() -> float:
	return 0.0
