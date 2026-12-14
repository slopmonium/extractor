class_name ArmorItem
extends ItemDefinition
## Body armor: takes a share of incoming damage until worn out.

## The share of each hit the armor takes, 0 to 1.
@export_range(0.0, 1.0) var share := 0.2
## How much damage it can take in all before it is worn out.
@export var durability := 60.0


func worn_slot() -> StringName:
	return &"armor"


func category_name() -> String:
	return "Armor"


func summary() -> String:
	return "Takes %d%% of damage" % roundi(share * 100.0)


func has_durability() -> bool:
	return true


func max_durability() -> float:
	return durability
