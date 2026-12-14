class_name PackItem
extends ItemDefinition
## A backpack: more carry slots while worn.

@export var extra_slots := 4


func worn_slot() -> StringName:
	return &"pack"


func category_name() -> String:
	return "Pack"


func summary() -> String:
	return "+%d carry slots" % extra_slots
